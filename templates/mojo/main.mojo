from std.sys import argv


def part1(input: String) -> Int:
    return 0


def part2(input: String) -> Int:
    return 0


def main() raises:
    var input: String
    with open(argv()[1], "r") as f:
        input = f.read()
    print("Part 1:", part1(input))
    print("Part 2:", part2(input))
