package main

import (
	"fmt"
	"os"
)

func part1(inp string) int {
	return 0
}

func part2(inp string) int {
	return 0
}

func main() {
	data, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	inp := string(data)
	fmt.Println("Part 1:", part1(inp))
	fmt.Println("Part 2:", part2(inp))
}
