import java.io.File

typealias Board = List<BooleanArray>

fun flatBox(board: Board, x: Int, y: Int): Long {
    if (!board[y][x]) {
        return 0
    }

    var boxes = 0L
    var size = 1
    while (x + size < board.size && y + size < board.size) {
        if (board[y + size][x] && board[y][x + size] && board[y + size][x + size]) {
            boxes += 1
        }
        size += 1
    }
    return boxes
}

fun rotatableBox(board: Board, x: Int, y: Int): Long {
    if (!board[y][x]) {
        return 0
    }

    var boxes = 0L
    var size = 2
    while (y + size < board.size) {
        for (rot in 1 until size) {
            if (x - rot >= 0 &&
                x + size - rot < board.size &&
                board[y + size - rot][x - rot] &&
                board[y + rot][x + size - rot] &&
                board[y + size][x + size - 2 * rot]
            ) {
                boxes += 1
            }
        }
        size += 1
    }
    return boxes
}

fun part1(board: Board): Long {
    var boxes = 0L
    for (y in board.indices) {
        for (x in board[0].indices) {
            boxes += flatBox(board, x, y)
        }
    }
    return boxes
}

fun part2(board: Board): Long {
    var boxes = 0L
    for (y in board.indices) {
        for (x in board[0].indices) {
            boxes += flatBox(board, x, y) + rotatableBox(board, x, y)
        }
    }
    return boxes
}

fun main(args: Array<String>) {
    val inp = File(args[0]).readText()
    val board: Board = inp.lines().filter { it.isNotEmpty() }.map { line -> BooleanArray(line.length) { line[it] == '#' } }
    check(board.isNotEmpty() && board.size == board[0].size)

    println("Part 1: ${part1(board)}")
    println("Part 2: ${part2(board)}")
}
