use std::{collections::HashSet, env, fs};

#[derive(Debug, Clone, Copy)]
enum Button {
    Oct,
    Backspace,
    Change { from: usize, to: usize },
    Divide(usize),
    Multiply(usize),
    Digit(usize),
}

fn parse_input(input: &str) -> Vec<Button> {
    input
        .split_ascii_whitespace()
        .map(|f| match f {
            "[bksp]" => Button::Backspace,
            "[oct]" => Button::Oct,
            _ => {
                let stripped = &f[1..f.len() - 1];
                assert!(!stripped.is_empty());
                if let Some(rest) = stripped.strip_prefix('*') {
                    Button::Multiply(rest.parse().expect("Failed to parse"))
                } else if let Some(rest) = stripped.strip_prefix('/') {
                    Button::Divide(rest.parse().expect("Failed to parse"))
                } else if let Some((first, second)) = stripped.split_once("->") {
                    Button::Change {
                        from: first.parse().expect("Failed to parse"),
                        to: second.parse().expect("Failed to parse"),
                    }
                } else {
                    Button::Digit(stripped.parse().expect("Failed to parse"))
                }
            }
        })
        .collect()
}

fn buttons_recursive<const LIMIT_DEPTH: bool>(
    buttons: &[Button],
    set: &mut HashSet<usize>,
    input_number: usize,
    depth: usize,
) {
    if !set.insert(input_number) {
        return;
    }
    if LIMIT_DEPTH && depth == 3 {
        return;
    }

    for button in buttons {
        let mut number = input_number;
        match button {
            Button::Oct => {
                number = format!("{number:o}").parse().unwrap();
            }
            Button::Backspace => number /= 10,
            Button::Change { from, to } => {
                number = format!("{number}")
                    .replace(&from.to_string(), &to.to_string())
                    .parse()
                    .unwrap()
            }
            Button::Divide(value) => number /= value,
            Button::Multiply(value) => number *= value,
            Button::Digit(value) => number = number * 10 + value,
        }
        if number <= 9999 {
            buttons_recursive::<LIMIT_DEPTH>(buttons, set, number, depth + 1);
        }
    }
}

fn part1(buttons: &[Button]) -> u64 {
    let mut set = HashSet::<usize>::new();
    buttons_recursive::<true>(buttons, &mut set, 0, 0);
    set.iter().sum::<usize>() as _
}

fn part2(buttons: &[Button]) -> u64 {
    let mut set = HashSet::<usize>::new();
    buttons_recursive::<false>(buttons, &mut set, 0, 0);
    set.iter().sum::<usize>() as _
}

fn main() {
    let input = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();
    let buttons = parse_input(&input);
    println!("buttons: {buttons:?}");
    println!("Part 1: {}", part1(&buttons));
    println!("Part 2: {}", part2(&buttons));
}
