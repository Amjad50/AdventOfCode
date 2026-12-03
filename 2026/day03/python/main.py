from sys import argv


def flat_box(board, x, y):
    if not board[y][x]:
        return 0

    boxes = 0

    size = 1
    while x + size < len(board) and y + size < len(board):
        if board[y + size][x] and board[y][x + size] and board[y + size][x + size]:
            boxes += 1
        size += 1

    return boxes


def rotatable_box(board, x, y):
    if not board[y][x]:
        return 0

    boxes = 0

    size = 2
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


def part1(board):
    return sum(flat_box(board, x, y) for y in range(len(board)) for x in range(len(board[0])))


def part2(board):
    return sum(
        flat_box(board, x, y) + rotatable_box(board, x, y)
        for y in range(len(board))
        for x in range(len(board[0]))
    )


def main():
    with open(argv[1]) as f:
        board = [[c == "#" for c in line] for line in f.read().splitlines()]
    assert len(board) > 0 and len(board) == len(board[0])

    print("Part 1:", part1(board))
    print("Part 2:", part2(board))


if __name__ == "__main__":
    main()
