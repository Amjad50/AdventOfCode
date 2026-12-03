const std = @import("std");

fn part1(inp: []const u8) u64 {
    _ = inp;
    return 0;
}

fn part2(inp: []const u8) u64 {
    _ = inp;
    return 0;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const inp = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], arena, .unlimited);

    var buf: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buf);
    try stdout.interface.print("Part 1: {d}\nPart 2: {d}\n", .{ part1(inp), part2(inp) });
    try stdout.interface.flush();
}
