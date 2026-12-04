use std::{env, fs};

type Board = Vec<Vec<bool>>;

fn flat_box(board: &Board, x: usize, y: usize) -> u64 {
    if !board[y][x] {
        return 0;
    }

    let mut boxes = 0;
    let mut size = 1;
    while x + size < board.len() && y + size < board.len() {
        if board[y + size][x] && board[y][x + size] && board[y + size][x + size] {
            boxes += 1;
        }
        size += 1;
    }
    boxes
}

fn rotatable_box(board: &Board, x: usize, y: usize) -> u64 {
    if !board[y][x] {
        return 0;
    }

    let mut boxes = 0;
    let mut size = 2;
    while y + size < board.len() {
        for rot in 1..size {
            if x >= rot
                && x + size - rot < board.len()
                && board[y + size - rot][x - rot]
                && board[y + rot][x + size - rot]
                && board[y + size][x + size - 2 * rot]
            {
                boxes += 1;
            }
        }
        size += 1;
    }
    boxes
}

fn part1(board: &Board) -> u64 {
    let mut boxes = 0;
    for y in 0..board.len() {
        for x in 0..board[0].len() {
            boxes += flat_box(board, x, y);
        }
    }
    boxes
}

fn part2(board: &Board) -> u64 {
    let mut boxes = 0;
    for y in 0..board.len() {
        for x in 0..board[0].len() {
            boxes += flat_box(board, x, y) + rotatable_box(board, x, y);
        }
    }
    boxes
}

fn main() {
    let inp = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();
    let board: Board = inp
        .lines()
        .map(|line| line.chars().map(|c| c == '#').collect())
        .collect();
    assert!(!board.is_empty() && board.len() == board[0].len());

    println!("Part 1: {}", part1(&board));
    println!("Part 2: {}", part2(&board));
}
