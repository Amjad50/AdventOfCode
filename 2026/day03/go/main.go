package main

import (
	"fmt"
	"os"
	"strings"
)

type Board [][]bool

func flatBox(board Board, x, y int) int {
	if !board[y][x] {
		return 0
	}

	boxes := 0
	size := 1
	for x+size < len(board) && y+size < len(board) {
		if board[y+size][x] && board[y][x+size] && board[y+size][x+size] {
			boxes += 1
		}
		size += 1
	}
	return boxes
}

func rotatableBox(board Board, x, y int) int {
	if !board[y][x] {
		return 0
	}

	boxes := 0
	size := 2
	for y+size < len(board) {
		for rot := 1; rot < size; rot++ {
			if x-rot >= 0 &&
				x+size-rot < len(board) &&
				board[y+size-rot][x-rot] &&
				board[y+rot][x+size-rot] &&
				board[y+size][x+size-2*rot] {
				boxes += 1
			}
		}
		size += 1
	}
	return boxes
}

func part1(board Board) int {
	boxes := 0
	for y := range board {
		for x := range board[0] {
			boxes += flatBox(board, x, y)
		}
	}
	return boxes
}

func part2(board Board) int {
	boxes := 0
	for y := range board {
		for x := range board[0] {
			boxes += flatBox(board, x, y) + rotatableBox(board, x, y)
		}
	}
	return boxes
}

func main() {
	data, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	inp := string(data)

	var board Board
	for _, line := range strings.Split(strings.TrimSpace(inp), "\n") {
		row := make([]bool, len(line))
		for x, c := range line {
			row[x] = c == '#'
		}
		board = append(board, row)
	}
	if !(len(board) > 0 && len(board) == len(board[0])) {
		panic("board must be square")
	}

	fmt.Println("Part 1:", part1(board))
	fmt.Println("Part 2:", part2(board))
}
