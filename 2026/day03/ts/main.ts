import { readFileSync } from "node:fs";

type Board = boolean[][];

function flatBox(board: Board, x: number, y: number): number {
  if (!board[y][x]) {
    return 0;
  }

  let boxes = 0;
  let size = 1;
  while (x + size < board.length && y + size < board.length) {
    if (board[y + size][x] && board[y][x + size] && board[y + size][x + size]) {
      boxes += 1;
    }
    size += 1;
  }
  return boxes;
}

function rotatableBox(board: Board, x: number, y: number): number {
  if (!board[y][x]) {
    return 0;
  }

  let boxes = 0;
  let size = 2;
  while (y + size < board.length) {
    for (let rot = 1; rot < size; rot++) {
      if (
        x - rot >= 0 &&
        x + size - rot < board.length &&
        board[y + size - rot][x - rot] &&
        board[y + rot][x + size - rot] &&
        board[y + size][x + size - 2 * rot]
      ) {
        boxes += 1;
      }
    }
    size += 1;
  }
  return boxes;
}

function part1(board: Board): number {
  let boxes = 0;
  for (let y = 0; y < board.length; y++) {
    for (let x = 0; x < board[0].length; x++) {
      boxes += flatBox(board, x, y);
    }
  }
  return boxes;
}

function part2(board: Board): number {
  let boxes = 0;
  for (let y = 0; y < board.length; y++) {
    for (let x = 0; x < board[0].length; x++) {
      boxes += flatBox(board, x, y) + rotatableBox(board, x, y);
    }
  }
  return boxes;
}

const inp = readFileSync(process.argv[2], "utf8");
const board: Board = inp
  .split("\n")
  .filter((line) => line)
  .map((line) => [...line].map((c) => c === "#"));
if (!(board.length > 0 && board.length === board[0].length)) throw new Error("board must be square");

console.log(`Part 1: ${part1(board)}`);
console.log(`Part 2: ${part2(board)}`);
