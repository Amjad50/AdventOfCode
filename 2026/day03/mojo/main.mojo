from std.sys import argv


def flat_box(board: List[List[Bool]], x: Int, y: Int) -> Int:
    if not board[y][x]:
        return 0

    var boxes = 0

    var size = 1
    while x + size < len(board) and y + size < len(board):
        if (
            board[y + size][x]
            and board[y][x + size]
            and board[y + size][x + size]
        ):
            boxes += 1
        size += 1

    return boxes


def rotatable_box(board: List[List[Bool]], x: Int, y: Int) -> Int:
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


def part1(board: List[List[Bool]]) -> Int:
    var rows = len(board)
    var cols = len(board[0])

    var boxes = 0

    for y in range(rows):
        for x in range(cols):
            boxes += flat_box(board, x, y)
    return boxes


def part2(board: List[List[Bool]]) -> Int:
    var rows = len(board)
    var cols = len(board[0])

    var boxes = 0

    for y in range(rows):
        for x in range(cols):
            boxes += flat_box(board, x, y) + rotatable_box(board, x, y)
    return boxes


def main() raises:
    var inp: String
    with open(argv()[1], "r") as f:
        inp = f.read()

    var lines = inp.splitlines()
    var board = List[List[Bool]]()
    for line in lines:
        board.append(
            List(
                map[
                    lambda (x: UInt8) -> Bool: True if x
                    == UInt8(ord("#")) else False
                ](line.as_bytes())
            )
        )
    assert len(board) > 0 and len(board) == len(board[0])

    print("Part 1:", part1(board))
    print("Part 2:", part2(board))
