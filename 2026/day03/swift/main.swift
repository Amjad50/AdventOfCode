import Foundation

typealias Board = [[Bool]]

func flatBox(_ board: Board, _ x: Int, _ y: Int) -> Int {
    if !board[y][x] {
        return 0
    }

    var boxes = 0
    var size = 1
    while x + size < board.count && y + size < board.count {
        if board[y + size][x] && board[y][x + size] && board[y + size][x + size] {
            boxes += 1
        }
        size += 1
    }
    return boxes
}

func rotatableBox(_ board: Board, _ x: Int, _ y: Int) -> Int {
    if !board[y][x] {
        return 0
    }

    var boxes = 0
    var size = 2
    while y + size < board.count {
        for rot in 1..<size {
            if x - rot >= 0
                && x + size - rot < board.count
                && board[y + size - rot][x - rot]
                && board[y + rot][x + size - rot]
                && board[y + size][x + size - 2 * rot]
            {
                boxes += 1
            }
        }
        size += 1
    }
    return boxes
}

func part1(_ board: Board) -> Int {
    var boxes = 0
    for y in 0..<board.count {
        for x in 0..<board[0].count {
            boxes += flatBox(board, x, y)
        }
    }
    return boxes
}

func part2(_ board: Board) -> Int {
    var boxes = 0
    for y in 0..<board.count {
        for x in 0..<board[0].count {
            boxes += flatBox(board, x, y) + rotatableBox(board, x, y)
        }
    }
    return boxes
}

let inp = try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
let board: Board = inp.split(separator: "\n").map { line in line.map { $0 == "#" } }
precondition(board.count > 0 && board.count == board[0].count)

print("Part 1: \(part1(board))")
print("Part 2: \(part2(board))")
