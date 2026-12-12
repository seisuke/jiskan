const std = @import("std");

pub fn build(b: *std.Build) void {
    const pack = b.addExecutable(.{
        .name = "pack-jiskan",
        .root_module = b.createModule(.{
            .root_source_file = b.path("wasm/pack.zig"),
            .target = b.graph.host,
            .optimize = .ReleaseSafe,
        }),
    });
    const wasm = b.resolveTargetQuery(.{ .cpu_arch = .wasm32, .os_tag = .freestanding });
    const install = b.addUpdateSourceFiles();
    const test_step = b.step("test", "Compare the font lookup and pixels with the source BDFs");
    for ([_]u32{ 16, 24 }) |size| {
        const dir = b.fmt("upstream/{d}px/", .{size});
        const run = b.addRunArtifact(pack);
        run.addArg(b.fmt("{d}", .{size}));
        const year: u32 = if (size == 16) 2004 else 2003;
        const inputs = [_]std.Build.LazyPath{
            b.path(b.fmt("{s}{d}x{d}.bdf", .{ dir, size / 2, size })),
            b.path(b.fmt("{s}jiskan{d}-{d}-1.bdf.gz", .{ dir, size, year })),
            b.path(b.fmt("{s}jiskan{d}-2000-2.bdf.gz", .{ dir, size })),
            b.path("upstream/jisx0213-2004-std.txt"),
        };
        for (inputs) |input| run.addFileArg(input);
        run.addFileArg(b.path("upstream/COPYING-Sony"));
        run.addFileArg(b.path("LICENSE"));
        const data = run.addOutputDirectoryArg("font");

        const name = b.fmt("jiskan{d}", .{size});
        const exe = b.addExecutable(.{
            .name = name,
            .root_module = b.createModule(.{
                .root_source_file = b.path("wasm/font.zig"),
                .target = wasm,
                .optimize = .ReleaseSmall,
                .strip = true,
            }),
        });
        exe.root_module.addAnonymousImport("font_data", .{ .root_source_file = data.path(b, "layout.zig") });
        exe.entry = .disabled;
        exe.root_module.export_symbol_names = &.{ "font_height", "glyph", "glyph_pair", "glyph_jis", "glyph_width", "glyph_row" };
        exe.export_memory = true;
        exe.stack_size = 0;
        exe.max_memory = if (size == 16) 384 * 1024 else 640 * 1024;
        install.addCopyFileToSource(exe.getEmittedBin(), b.fmt("wasm/{s}.wasm", .{name}));

        const tests = b.addTest(.{ .root_module = b.createModule(.{
            .root_source_file = b.path("wasm/font.zig"),
            .target = b.graph.host,
            .optimize = .ReleaseSafe,
        }) });
        tests.root_module.addAnonymousImport("font_data", .{ .root_source_file = data.path(b, "layout.zig") });
        for (inputs, [_][]const u8{ "sony", "plane1", "plane2", "mapping" }) |input, label| {
            tests.root_module.addAnonymousImport(label, .{ .root_source_file = input });
        }
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }
    b.getInstallStep().dependOn(&install.step);
}
