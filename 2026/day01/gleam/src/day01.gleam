import argv
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/order
import gleam/pair
import gleam/result
import gleam/string
import simplifile

fn most_common(a, b) {
  int.compare(pair.second(b), pair.second(a))
}

fn least_common(a, b) {
  int.compare(pair.second(a), pair.second(b))
}

fn count_loop(
  list: List(Int),
  occ: dict.Dict(Int, Int),
  compare: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) {
  case list {
    [] -> {
      dict.to_list(occ)
      |> list.sort(compare)
      |> list.take(3)
      |> list.map(pair.first)
      |> list.fold(1, int.multiply)
    }
    [first, ..rest] -> {
      count_loop(
        rest,
        dict.upsert(occ, first, fn(exist) {
          case exist {
            option.Some(value) -> value + 1
            option.None -> 0
          }
        }),
        compare,
      )
    }
  }
}

pub fn part1(input: List(Int)) -> Int {
  let occ = dict.new()
  count_loop(input, occ, most_common)
}

pub fn part2(input: List(Int)) -> Int {
  let occ = dict.new()
  count_loop(input, occ, least_common)
}

pub fn main() {
  let assert [path] = argv.load().arguments
  let assert Ok(input) = simplifile.read(path)
  let assert Ok(nums) =
    result.all(list.map(string.split(string.trim(input), on: "\n"), int.parse))

  io.println("Part 1: " <> int.to_string(part1(nums)))
  io.println("Part 2: " <> int.to_string(part2(nums)))
}
