const std = @import("std");
const Allocator = std.mem.Allocator;
const Bytes = std.ArrayList(u8);
const Bdf = std.AutoHashMap(u16, []const u8);
const tile_height = 4;
const Pair = struct { first: u16, second: u16, id: u16 };

fn unpack(allocator: Allocator, gzip: []const u8) ![]const u8 {
    var input = std.Io.Reader.fixed(gzip);
    var window: [std.compress.flate.max_window_len]u8 = undefined;
    var stream = std.compress.flate.Decompress.init(&input, .gzip, &window);
    return stream.reader.allocRemaining(allocator, .limited(16 * 1024 * 1024));
}

// BDF BITMAP rows are hexadecimal, most significant bit first, padded to whole bytes.
fn parseBdf(allocator: Allocator, text: []const u8, height: usize, width: usize) !Bdf {
    var records = Bdf.init(allocator);
    const stride = (width + 7) / 8;
    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    var count: ?usize = null;
    var encoding: ?u16 = null;
    while (lines.next()) |line| {
        if (std.mem.startsWith(u8, line, "CHARS ")) {
            count = try std.fmt.parseInt(usize, line[6..], 10);
        } else if (std.mem.startsWith(u8, line, "ENCODING ")) {
            encoding = try std.fmt.parseInt(u16, line[9..], 10);
        } else if (std.mem.eql(u8, line, "BITMAP")) {
            const key = encoding orelse return error.MissingEncoding;
            if (records.contains(key)) return error.DuplicateEncoding;
            const bitmap = try allocator.alloc(u8, height * stride);
            for (0..height) |y| {
                const row = lines.next() orelse return error.MissingRow;
                if (row.len != 2 * stride) return error.InvalidRowWidth;
                _ = try std.fmt.hexToBytes(bitmap[y * stride ..][0..stride], row);
            }
            if (!std.mem.eql(u8, lines.next() orelse "", "ENDCHAR")) return error.InvalidBitmap;
            try records.put(key, bitmap);
            encoding = null;
        }
    }
    if (count == null or records.count() != count.?) return error.InvalidGlyphCount;
    return records;
}

pub const Font = struct {
    glyphs: std.ArrayList([]const u8) = .empty,
    half: usize = 0,
    unicode: []u16,
    jis: []u16,
    pairs: std.ArrayList(Pair) = .empty,
};

pub fn loadFont(allocator: Allocator, height: usize, sony: []const u8, plane1: []const u8, plane2: []const u8, mapping: []const u8) !Font {
    const half = try parseBdf(allocator, sony, height, height / 2);
    const planes = [_]Bdf{
        try parseBdf(allocator, try unpack(allocator, plane1), height, height),
        try parseBdf(allocator, try unpack(allocator, plane2), height, height),
    };
    var font: Font = .{
        .unicode = try allocator.alloc(u16, 0x110000),
        .jis = try allocator.alloc(u16, 2 * 94 * 94),
    };
    @memset(font.unicode, 0);
    @memset(font.jis, 0);
    for (0..256) |cp| {
        if (half.get(@intCast(cp))) |bitmap| {
            try font.glyphs.append(allocator, bitmap);
            font.unicode[cp] = @intCast(font.glyphs.items.len);
        }
    }
    font.half = font.glyphs.items.len;

    // The mapping lists the two planes in row/cell order. Preserve that order for glyph_jis.
    var last_key: ?usize = null;
    var lines = std.mem.tokenizeAny(u8, mapping, "\r\n");
    while (lines.next()) |line| {
        if (!std.mem.startsWith(u8, line, "3-") and !std.mem.startsWith(u8, line, "4-")) continue;
        var fields = std.mem.splitScalar(u8, line, '\t');
        const pos = fields.next().?;
        const value = fields.next() orelse return error.MissingMapping;
        if (value.len == 0) continue;
        if (!std.mem.startsWith(u8, value, "U+")) return error.InvalidMapping;
        const plane: usize = pos[0] - '3';
        const code = try std.fmt.parseInt(u16, pos[2..], 16);
        const row: usize = code >> 8;
        const cell: usize = code & 255;
        if (row < 33 or row > 126 or cell < 33 or cell > 126) return error.InvalidJisPosition;
        const key = (plane * 94 + row - 33) * 94 + cell - 33;
        if (last_key != null and last_key.? >= key) return error.UnsortedMapping;
        last_key = key;
        try font.glyphs.append(allocator, planes[plane].get(code) orelse return error.MissingGlyph);
        const id: u16 = @intCast(font.glyphs.items.len);
        font.jis[key] = id;
        var cps = std.mem.splitScalar(u8, value[2..], '+');
        const first = try std.fmt.parseInt(u21, cps.next().?, 16);
        if (cps.next()) |second| {
            try font.pairs.append(allocator, .{
                .first = @intCast(first),
                .second = try std.fmt.parseInt(u16, second, 16),
                .id = id,
            });
        } else if (font.unicode[first] == 0) {
            font.unicode[first] = id; // Sony takes precedence for duplicate widths.
        }
        while (fields.next()) |field| {
            const prefix = "Fullwidth: U+";
            if (std.mem.startsWith(u8, field, prefix)) {
                const cp = try std.fmt.parseInt(u21, field[prefix.len..], 16);
                font.unicode[cp] = id;
            }
        }
    }
    std.mem.sort(Pair, font.pairs.items, {}, struct {
        fn less(_: void, a: Pair, b: Pair) bool {
            return a.first < b.first or (a.first == b.first and a.second < b.second);
        }
    }.less);
    // Preserve the JIS bitmap. A visible ideographic space needs a separate
    // full-width ID for Unicode; its rows are all zero and need no storage.
    const space = font.unicode[0x3000];
    if (space == 0) return error.MissingIdeographicSpace;
    if (!std.mem.allEqual(u8, font.glyphs.items[space - 1], 0)) {
        font.unicode[0x3000] = @intCast(font.glyphs.items.len + 1);
    }
    return font;
}

fn append16(out: *Bytes, allocator: Allocator, value: u16) !void {
    try out.appendSlice(allocator, &std.mem.toBytes(std.mem.nativeToLittle(u16, value)));
}

fn appendPages(out: *Bytes, allocator: Allocator, ids: []const u16) !void {
    var page_start: usize = 0;
    var rank: u16 = 0;
    while (page_start < ids.len) : (page_start += 256) {
        const first = rank;
        var bits: [32]u8 = @splat(0);
        for (ids[page_start..][0..@min(256, ids.len - page_start)], 0..) |id, slot| {
            if (id == 0) continue;
            bits[slot / 8] |= @as(u8, 1) << @intCast(slot % 8);
            rank += 1;
        }
        if (rank == first) continue;
        try append16(out, allocator, @intCast(page_start / 256));
        try append16(out, allocator, first);
        try out.appendSlice(allocator, &bits);
    }
}

fn appendTiles(out: *Bytes, allocator: Allocator, font: Font, height: usize) !usize {
    var tiles: std.array_hash_map.Auto([tile_height]u8, void) = .empty;
    for (font.glyphs.items) |bitmap| {
        const stride = bitmap.len / height;
        var y: usize = 0;
        while (y < height) : (y += tile_height) {
            for (0..stride) |column| {
                var tile: [tile_height]u8 = undefined;
                for (&tile, 0..) |*byte, dy| byte.* = bitmap[(y + dy) * stride + column];
                const entry = try tiles.getOrPut(allocator, tile);
                try append16(out, allocator, @intCast(entry.index));
            }
        }
    }
    const start = out.items.len;
    try out.appendSlice(allocator, std.mem.sliceAsBytes(tiles.keys()));
    return start;
}

fn readFile(io: std.Io, allocator: Allocator, path: []const u8) ![]const u8 {
    return std.Io.Dir.cwd().readFileAlloc(io, path, allocator, .limited(16 * 1024 * 1024));
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 9) return error.ExpectedSizeFontsMappingNoticesAndOutput;
    const height = try std.fmt.parseInt(u8, args[1], 10);
    if (height != 16 and height != 24) return error.InvalidHeight;
    const mapping = try readFile(io, allocator, args[5]);
    const font = try loadFont(
        allocator,
        height,
        try readFile(io, allocator, args[2]),
        try readFile(io, allocator, args[3]),
        try readFile(io, allocator, args[4]),
        mapping,
    );

    var bytes: Bytes = .empty;
    try appendPages(&bytes, allocator, font.unicode);
    const ids = bytes.items.len;
    for (font.unicode) |id| {
        if (id != 0) try append16(&bytes, allocator, id);
    }
    const jis = bytes.items.len;
    // Glyph IDs are consecutive throughout every assigned run in JIS order.
    var key: usize = 0;
    while (key < font.jis.len) {
        if (font.jis[key] == 0) {
            key += 1;
            continue;
        }
        const first = key;
        while (key < font.jis.len and font.jis[key] != 0) key += 1;
        try append16(&bytes, allocator, @intCast(first));
        try append16(&bytes, allocator, @intCast(key - 1));
    }
    const pairs = bytes.items.len;
    for (font.pairs.items) |pair| {
        for ([_]u16{ pair.first, pair.second, pair.id }) |word| try append16(&bytes, allocator, word);
    }
    const refs = bytes.items.len;
    const tiles = try appendTiles(&bytes, allocator, font, height);

    try bytes.appendSlice(allocator, "jiskan WebAssembly code:\n");
    try bytes.appendSlice(allocator, try readFile(io, allocator, args[7]));
    try bytes.appendSlice(allocator, "\nSony bitmap fonts:\n");
    try bytes.appendSlice(allocator, "Copyright (c) 1987, 1988 Sony Corp.\n");
    try bytes.appendSlice(allocator, try readFile(io, allocator, args[6]));
    var lines = std.mem.splitScalar(u8, mapping, '\n');
    while (lines.next()) |line| {
        if (std.mem.startsWith(u8, line, "## \t")) {
            try bytes.appendSlice(allocator, line[4..]);
            try bytes.append(allocator, '\n');
        }
    }
    try bytes.appendSlice(allocator, if (height == 16)
        "JIS X 0213 16x16: Toshiyuki Imamura & HANATAKA Shinya. Public Domain.\n"
    else
        "jiskan24 BDF: from JIS X 9052-1983, by permission to use\nThis file is public domain.\n");

    const dir = try std.Io.Dir.cwd().createDirPathOpen(io, args[8], .{});
    defer dir.close(io);
    try dir.writeFile(io, .{ .sub_path = "font.bin", .data = bytes.items });
    const layout = try std.fmt.allocPrint(allocator,
        \\pub const data = @embedFile("font.bin");
        \\pub const height: u32 = {d};
        \\pub const tile_height: u32 = {d};
        \\pub const bitmap_count: u32 = {d};
        \\pub const last_id: u32 = {d};
        \\pub const half: u32 = {d};
        \\pub const ids: u32 = {d};
        \\pub const jis: u32 = {d};
        \\pub const pairs: u32 = {d};
        \\pub const refs: u32 = {d};
        \\pub const tiles: u32 = {d};
        \\
    , .{ height, tile_height, font.glyphs.items.len, @max(font.glyphs.items.len, font.unicode[0x3000]), font.half, ids, jis, pairs, refs, tiles });
    try dir.writeFile(io, .{ .sub_path = "layout.zig", .data = layout });
}
