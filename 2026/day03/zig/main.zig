const std = @import("std");

const Board = []const []const bool;

fn flatBox(board: Board, x: usize, y: usize) u64 {
    if (!board[y][x]) {
        return 0;
    }

    var boxes: u64 = 0;
    var size: usize = 1;
    while (x + size < board.len and y + size < board.len) : (size += 1) {
        if (board[y + size][x] and board[y][x + size] and board[y + size][x + size]) {
            boxes += 1;
        }
    }
    return boxes;
}

fn rotatableBox(board: Board, x: usize, y: usize) u64 {
    if (!board[y][x]) {
        return 0;
    }

    var boxes: u64 = 0;
    var size: usize = 2;
    while (y + size < board.len) : (size += 1) {
        for (1..size) |rot| {
            if (x >= rot and
                x + size - rot < board.len and
                board[y + size - rot][x - rot] and
                board[y + rot][x + size - rot] and
                board[y + size][x + size - 2 * rot])
            {
                boxes += 1;
            }
        }
    }
    return boxes;
}

fn part1(board: Board) u64 {
    var boxes: u64 = 0;
    for (0..board.len) |y| {
        for (0..board[0].len) |x| {
            boxes += flatBox(board, x, y);
        }
    }
    return boxes;
}

fn part2(board: Board) u64 {
    var boxes: u64 = 0;
    for (0..board.len) |y| {
        for (0..board[0].len) |x| {
            boxes += flatBox(board, x, y) + rotatableBox(board, x, y);
        }
    }
    return boxes;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const inp = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], arena, .unlimited);

    var rows: std.ArrayList([]const bool) = .empty;
    var lines = std.mem.tokenizeScalar(u8, inp, '\n');
    while (lines.next()) |line| {
        const row = try arena.alloc(bool, line.len);
        for (line, row) |c, *cell| cell.* = c == '#';
        try rows.append(arena, row);
    }
    const board: Board = rows.items;
    if (!(board.len > 0 and board.len == board[0].len)) return error.BoardNotSquare;

    var buf: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buf);
    try stdout.interface.print("Part 1: {d}\nPart 2: {d}\n", .{ part1(board), part2(board) });
    try stdout.interface.flush();
}
