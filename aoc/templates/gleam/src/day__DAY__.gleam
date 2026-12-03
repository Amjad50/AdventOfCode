import argv
import gleam/int
import gleam/io
import simplifile

pub fn part1(input: String) -> Int {
  0
}

pub fn part2(input: String) -> Int {
  0
}

pub fn main() {
  let assert [path] = argv.load().arguments
  let assert Ok(input) = simplifile.read(path)
  io.println("Part 1: " <> int.to_string(part1(input)))
  io.println("Part 2: " <> int.to_string(part2(input)))
}
