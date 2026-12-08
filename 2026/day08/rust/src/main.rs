use std::{env, fs};

#[derive(Debug, Clone, Copy)]
struct Input<'a> {
    seed: &'a str,
    start: usize,
    size: usize,
}

fn part1(input: Input<'_>) -> String {
    let mut password = input.seed.to_owned();

    let mut i = 1;
    while password.len() < input.start + input.size {
        let start_i = i - 1;
        for j in (start_i..start_i + i).rev() {
            password.push(password.chars().nth(j).unwrap());
        }
        i += 1;
    }
    password[input.start - 1..input.start - 1 + input.size].to_owned()
}

fn step_base(step: usize) -> usize {
    (step * step + step) / 2
}

fn get_step(pad_needed: usize) -> usize {
    for i in (pad_needed * 2).isqrt()..(pad_needed * 2).isqrt() + 3 {
        if step_base(i) > pad_needed {
            return i;
        }
    }

    panic!("Couldn't find {pad_needed}");
}

fn get_recursive(seed: &str, needed: usize) -> char {
    if seed.len() > needed {
        return seed.chars().nth(needed).unwrap();
    }

    let pad = needed - seed.len();
    let step = get_step(pad);

    let start_char = step - 1;
    // let end_char = start_char + step;
    let needed_of_step = step_base(step) - pad - 1;

    // println!(
    //     "needed: {needed}, start: {start_char} end: {end_char}, step: {step}, base-start: {}, needed_of_step: {needed_of_step}",
    //     step_base(step) + 5
    // );

    let new_needed_index = start_char + needed_of_step;
    get_recursive(seed, new_needed_index)
}

fn part2(mut input: Input<'_>) -> String {
    let mut password = String::new();

    input.start += 100000000000000;

    for i in input.start - 1..input.start - 1 + input.size {
        password.push(get_recursive(input.seed, i));
    }

    password
}

fn main() {
    let input = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();

    let mut lines = input.lines();

    let seed = lines.next().unwrap().strip_prefix("Seed: ").unwrap();
    let start = lines
        .next()
        .unwrap()
        .strip_prefix("Password start: ")
        .unwrap()
        .parse()
        .unwrap();
    let size = lines
        .next()
        .unwrap()
        .strip_prefix("Password length: ")
        .unwrap()
        .parse()
        .unwrap();

    let input = Input { seed, start, size };

    println!("Part 1: {}", part1(input));
    println!("Part 2: {}", part2(input));
}
