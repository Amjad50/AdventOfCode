use std::{env, fs};

fn pattern_match(barcode: &str, pattern: &str) -> bool {
    let mut pattern = pattern.bytes().collect::<Vec<_>>();
    let mut barcode = barcode.as_bytes().iter();

    'outside: loop {
        for pat_c in &mut pattern {
            let Some(bar_c) = barcode.next() else {
                break 'outside;
            };

            match (&pat_c, bar_c) {
                (b'?', b'?') | (_, b'?') => {}
                (b'?', _) => *pat_c = *bar_c,
                (a, b) if *a == b => {}
                _ => return false,
            }
        }
    }
    true
}

fn shortest_instructions(barcode: &str) -> u64 {
    let trimmed = barcode.trim_matches('?');
    if trimmed.len() <= 1 {
        return 1;
    };

    let right_trimmed = barcode.trim_end_matches('?');

    let mut sequence = &barcode[..1];
    while sequence.len() <= barcode.len() {
        if pattern_match(right_trimmed, sequence) {
            return sequence.len() as _;
        }
        sequence = &barcode[..sequence.len() + 1];
    }

    panic!("Shoudln't happen, can't match {barcode}")
}

fn part1(input: &str) -> u64 {
    input.lines().map(shortest_instructions).sum()
}

fn part2(input: &str) -> u64 {
    let new_str = input.replace('\n', "");
    shortest_instructions(&new_str)
}

fn main() {
    let input = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();
    println!("Part 1: {}", part1(&input));
    println!("Part 2: {}", part2(&input));
}
