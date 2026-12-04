from std.sys import argv

comptime Board = List[List[Bool]]


def flat_box(board: Board, x: Int, y: Int) -> Int:
    if not board[y][x]:
        return 0

    var boxes = 0
    var size = 1
    while x + size < len(board) and y + size < len(board):
        if board[y + size][x] and board[y][x + size] and board[y + size][x + size]:
            boxes += 1
        size += 1
    return boxes


def rotatable_box(board: Board, x: Int, y: Int) -> Int:
    if not board[y][x]:
        return 0

    var boxes = 0
    var size = 2
    while y + size < len(board):
        for rot in range(1, size):
            if (
                x - rot >= 0
                and x + size - rot < len(board)
                and board[y + size - rot][x - rot]
                and board[y + rot][x + size - rot]
                and board[y + size][x + size - 2 * rot]
            ):
                boxes += 1
        size += 1
    return boxes


def part1(board: Board) -> Int:
    var boxes = 0
    for y in range(len(board)):
        for x in range(len(board[0])):
            boxes += flat_box(board, x, y)
    return boxes


def part2(board: Board) -> Int:
    var boxes = 0
    for y in range(len(board)):
        for x in range(len(board[0])):
            boxes += flat_box(board, x, y) + rotatable_box(board, x, y)
    return boxes


def main() raises:
    var board: Board
    with open(argv()[1], "r") as f:
        board = [[c == "#" for c in line.codepoint_slices()] for line in f.read().splitlines()]
    assert len(board) > 0 and len(board) == len(board[0])

    print("Part 1:", part1(board))
    print("Part 2:", part2(board))
