package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:unicode/utf8"

base :: "roygbv"

index :: proc(r: rune) -> int {
	switch r {
	case 'r':
		return 0
	case 'o':
		return 1
	case 'y':
		return 2
	case 'g':
		return 3
	case 'b':
		return 4
	case 'v':
		return 5
	}

	panic("shouldn't reach")
}

part1 :: proc(input: string) -> int {
	current := 0
	result := 0
	for c in input {
		i := index(c)
		// g := (i - current)
		// if g <= 0 {
		// 	result += 6 + g
		// } else {
		// 	result += g
		// }
    result += (i - current + 5) % 6 + 1
		current = i
	}
	return result
}

part2 :: proc(input: string) -> int {
	runes := utf8.string_to_runes(input)
	slice.sort_by(runes, proc(a: rune, b: rune) -> bool {
		return a == 'r' || (b != 'r' && index(a) > index(b))
	})

	return part1(utf8.runes_to_string(runes))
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
