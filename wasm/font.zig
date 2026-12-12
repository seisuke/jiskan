const std = @import("std");
const font = @import("font_data");

fn read16(pos: u32) u32 {
    return std.mem.readInt(u16, font.data[pos..][0..2], .little);
}

// A page stores its number, the rank of its first key, and 256 presence bits.
fn rank(start: u32, end: u32, key: u32) ?u32 {
    var lo: u32 = 0;
    var hi = (end - start) / 36;
    while (lo < hi) {
        const mid = lo + (hi - lo) / 2;
        if (read16(start + 36 * mid) < key >> 8) lo = mid + 1 else hi = mid;
    }
    const pos = start + 36 * lo;
    if (pos == end or read16(pos) != key >> 8) return null;
    const slot = (key & 255) / 8;
    const mask = @as(u8, 1) << @as(u3, @truncate(key));
    const bits = font.data[pos + 4 + slot];
    if (bits & mask == 0) return null;
    var index = read16(pos + 2);
    for (font.data[pos + 4 ..][0..slot]) |byte| index += @popCount(byte);
    return index + @popCount(bits & (mask - 1));
}

export fn glyph(cp: u32) u32 {
    if (cp > 0x10ffff) return 0;
    const index = rank(0, font.ids, cp) orelse return 0;
    return read16(font.ids + 2 * index);
}

export fn glyph_pair(first: u32, second: u32) u32 {
    var pos: u32 = font.pairs;
    while (pos < font.refs) : (pos += 6) {
        if (read16(pos) == first and read16(pos + 2) == second) return read16(pos + 4);
    }
    return 0;
}

export fn glyph_jis(plane: u32, row: u32, cell: u32) u32 {
    if (plane -% 1 >= 2 or row -% 1 >= 94 or cell -% 1 >= 94) return 0;
    const key = ((plane - 1) * 94 + row - 1) * 94 + cell - 1;
    var id: u32 = font.half + 1;
    var pos: u32 = font.jis;
    while (pos < font.pairs) : (pos += 4) {
        const first = read16(pos);
        const last = read16(pos + 2);
        if (key < first) return 0;
        if (key <= last) return id + (key - first);
        id += last - first + 1;
    }
    return 0;
}

export fn font_height() u32 {
    return font.height;
}

export fn glyph_width(id: u32) u32 {
    if (id == 0 or id > font.last_id) return 0;
    return if (id <= font.half) font.height / 2 else font.height;
}

export fn glyph_row(id: u32, y: u32) u32 {
    if (id == 0 or id > font.bitmap_count or y >= font.height) return 0;
    const width = glyph_width(id);
    const half_stride = (font.height / 2 + 7) / 8;
    const stride = (width + 7) / 8;
    const half_before = @min(id - 1, font.half);
    const columns_before = half_before * half_stride + (id - 1 - half_before) * stride;
    const first = columns_before * (font.height / font.tile_height) + (y / font.tile_height) * stride;
    var bits: u32 = 0;
    for (0..stride) |col| {
        const tile = read16(font.refs + 2 * (first + @as(u32, @intCast(col))));
        bits = (bits << 8) | font.data[font.tiles + tile * font.tile_height + y % font.tile_height];
    }
    return bits >> @intCast(stride * 8 - width);
}

test "all glyphs, Unicode codepoints and JIS positions match the source font" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const source = try @import("pack.zig").loadFont(
        arena.allocator(),
        font.height,
        @embedFile("sony"),
        @embedFile("plane1"),
        @embedFile("plane2"),
        @embedFile("mapping"),
    );
    try std.testing.expectEqual(11454, source.glyphs.items.len);
    try std.testing.expectEqual(25, source.pairs.items.len);
    for (source.unicode, 0..) |id, cp| try std.testing.expectEqual(id, glyph(@intCast(cp)));
    for (source.pairs.items) |pair| try std.testing.expectEqual(pair.id, glyph_pair(pair.first, pair.second));
    for (source.jis, 0..) |id, i| {
        const key: u32 = @intCast(i);
        try std.testing.expectEqual(id, glyph_jis(key / (94 * 94) + 1, key / 94 % 94 + 1, key % 94 + 1));
    }
    for (source.glyphs.items, 0..) |bitmap, i| {
        const id: u32 = @intCast(i + 1);
        const width: u32 = if (i < source.half) font.height / 2 else font.height;
        try std.testing.expectEqual(width, glyph_width(id));
        const stride = (width + 7) / 8;
        for (0..font.height) |y| {
            var expected: u32 = 0;
            for (bitmap[y * stride ..][0..stride]) |byte| expected = (expected << 8) | byte;
            try std.testing.expectEqual(expected >> @intCast(stride * 8 - width), glyph_row(id, @intCast(y)));
        }
    }
    try std.testing.expectEqual(0, glyph(0x110000));
    try std.testing.expectEqual(0, glyph_pair(0x304b, 0x304b));
    try std.testing.expectEqual(0, glyph_jis(0, 1, 1));
    const space = glyph(0x3000);
    try std.testing.expectEqual(font.height, glyph_width(space));
    for (0..font.height) |y| try std.testing.expectEqual(0, glyph_row(space, @intCast(y)));
    try std.testing.expectEqual(0, glyph_width(font.last_id + 1));
    try std.testing.expectEqual(0, glyph_row(0, 0));
    try std.testing.expectEqual(0, glyph_row(1, font.height));
}
