import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string
import simplifile

/// cells = positions #(x, y) of every '#', len = width = height
pub type Board {
  Board(cells: Set(#(Int, Int)), len: Int)
}

fn at(board: Board, x: Int, y: Int) -> Bool {
  set.contains(board.cells, #(x, y))
}

fn count(found: Bool) -> Int {
  case found {
    True -> 1
    False -> 0
  }
}

fn flat_box(board: Board, x: Int, y: Int) -> Int {
  case at(board, x, y) {
    False -> 0
    True -> flat_box_loop(board, x, y, 1, 0)
  }
}

fn flat_box_loop(board: Board, x: Int, y: Int, size: Int, boxes: Int) -> Int {
  case x + size < board.len && y + size < board.len {
    False -> boxes
    True -> {
      let found =
        at(board, x, y + size)
        && at(board, x + size, y)
        && at(board, x + size, y + size)
      flat_box_loop(board, x, y, size + 1, boxes + count(found))
    }
  }
}

fn rotatable_box(board: Board, x: Int, y: Int) -> Int {
  case at(board, x, y) {
    False -> 0
    True -> rotatable_box_loop(board, x, y, 2, 0)
  }
}

fn rotatable_box_loop(
  board: Board,
  x: Int,
  y: Int,
  size: Int,
  boxes: Int,
) -> Int {
  case y + size < board.len {
    False -> boxes
    True -> {
      let boxes =
        int.range(from: 1, to: size, with: boxes, run: fn(boxes, rot) {
          let found =
            x - rot >= 0
            && x + size - rot < board.len
            && at(board, x - rot, y + size - rot)
            && at(board, x + size - rot, y + rot)
            && at(board, x + size - 2 * rot, y + size)
          boxes + count(found)
        })
      rotatable_box_loop(board, x, y, size + 1, boxes)
    }
  }
}

fn sum_cells(board: Board, f: fn(Int, Int) -> Int) -> Int {
  use boxes, y <- int.range(from: 0, to: board.len, with: 0)
  use boxes, x <- int.range(from: 0, to: board.len, with: boxes)
  boxes + f(x, y)
}

pub fn part1(board: Board) -> Int {
  sum_cells(board, fn(x, y) { flat_box(board, x, y) })
}

pub fn part2(board: Board) -> Int {
  sum_cells(board, fn(x, y) {
    flat_box(board, x, y) + rotatable_box(board, x, y)
  })
}

pub fn main() {
  let assert [path] = argv.load().arguments
  let assert Ok(inp) = simplifile.read(path)

  let lines = string.split(string.trim(inp), "\n")
  let cells =
    list.index_map(lines, fn(line, y) {
      string.to_graphemes(line)
      |> list.index_map(fn(c, x) { #(#(x, y), c == "#") })
    })
    |> list.flatten
    |> list.filter_map(fn(cell) {
      case cell.1 {
        True -> Ok(cell.0)
        False -> Error(Nil)
      }
    })
    |> set.from_list
  let assert [first, ..] = lines
  let board = Board(cells:, len: list.length(lines))
  assert board.len == string.length(first)

  io.println("Part 1: " <> int.to_string(part1(board)))
  io.println("Part 2: " <> int.to_string(part2(board)))
}
