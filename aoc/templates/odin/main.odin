package main

import "core:fmt"
import "core:os"

part1 :: proc(input: string) -> int {
	return 0
}

part2 :: proc(input: string) -> int {
	return 0
}

main :: proc() {
	data, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil {
		fmt.eprintln("can't read input:", err)
		os.exit(1)
	}
	input := string(data)
	fmt.println("Part 1:", part1(input))
	fmt.println("Part 2:", part2(input))
}
