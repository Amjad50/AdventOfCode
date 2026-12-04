package main

import "core:fmt"
import "core:os"
import "core:strings"

Board :: [][]bool

flat_box :: proc(board: Board, x, y: int) -> int {
	if !board[y][x] {
		return 0
	}

	boxes := 0
	size := 1
	for x + size < len(board) && y + size < len(board) {
		if board[y + size][x] && board[y][x + size] && board[y + size][x + size] {
			boxes += 1
		}
		size += 1
	}
	return boxes
}

rotatable_box :: proc(board: Board, x, y: int) -> int {
	if !board[y][x] {
		return 0
	}

	boxes := 0
	size := 2
	for y + size < len(board) {
		for rot in 1 ..< size {
			if x - rot >= 0 &&
			   x + size - rot < len(board) &&
			   board[y + size - rot][x - rot] &&
			   board[y + rot][x + size - rot] &&
			   board[y + size][x + size - 2 * rot] {
				boxes += 1
			}
		}
		size += 1
	}
	return boxes
}

part1 :: proc(board: Board) -> int {
	boxes := 0
	for y in 0 ..< len(board) {
		for x in 0 ..< len(board[0]) {
			boxes += flat_box(board, x, y)
		}
	}
	return boxes
}

part2 :: proc(board: Board) -> int {
	boxes := 0
	for y in 0 ..< len(board) {
		for x in 0 ..< len(board[0]) {
			boxes += flat_box(board, x, y) + rotatable_box(board, x, y)
		}
	}
	return boxes
}

main :: proc() {
	data, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil {
		fmt.eprintln("can't read input:", err)
		os.exit(1)
	}
	inp := strings.trim_right_space(string(data))

	lines, _ := strings.split_lines(inp)
	board := make(Board, len(lines))
	for line, y in lines {
		board[y] = make([]bool, len(line))
		for c, x in line {
			board[y][x] = c == '#'
		}
	}
	assert(len(board) > 0 && len(board) == len(board[0]))

	fmt.println("Part 1:", part1(board))
	fmt.println("Part 2:", part2(board))
}
