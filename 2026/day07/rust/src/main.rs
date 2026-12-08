use std::{
    collections::{HashMap, HashSet},
    env, fs,
};

fn part1(input: &str) -> String {
    let mut lines = input.lines().collect::<HashSet<_>>();
    // lines.sort_by(|a, b| {
    //     if a.contains(" at ") {
    //         std::cmp::Ordering::Less
    //     } else if b.contains(" at ") {
    //         std::cmp::Ordering::Greater
    //     } else {
    //         if a.contains("between") {
    //             std::cmp::Ordering::Greater
    //         } else if b.contains("between") {
    //             std::cmp::Ordering::Less
    //         } else {
    //             std::cmp::Ordering::Equal
    //         }
    //     }
    // });

    println!("{lines:?}");

    let mut locations = HashMap::<&str, (i64, i64)>::new();

    let mut needed = lines.clone();
    let mut last_needed = 0;
    while !needed.is_empty() && last_needed != needed.len() {
        println!("{last_needed} {}", needed.len());

        let processing_now = needed.clone();
        last_needed = needed.len();

        needed.clear();
        for line in &processing_now {
            let (c, rest) = line.split_once(" is ").unwrap();
            if let Some(cc) = locations.get(c) {
                if let Some((dists, from)) = rest.split_once(" from ") {
                    if !locations.contains_key(from) {
                        let (x, y) = dists.split_once(',').unwrap();
                        let x = x.parse::<i64>().unwrap();
                        let y = y.parse::<i64>().unwrap();
                        locations.insert(from, (cc.0 - x, cc.1 - y));
                    }
                } else if rest.contains("between") {
                    let (first, second) = rest
                        .strip_prefix("between ")
                        .unwrap()
                        .split_once(" and ")
                        .unwrap();

                    if locations.contains_key(first) ^ locations.contains_key(second) {
                        // let point = locations.get(first).or(locations.get(second)).unwrap();
                        if let Some(first) = locations.get(first) {
                            locations.insert(second, (cc.0 * 2 - first.0, cc.1 * 2 - first.1));
                        } else if let Some(second) = locations.get(second) {
                            locations.insert(first, (cc.0 * 2 - second.0, cc.1 * 2 - second.1));
                        }
                    }
                }

                continue;
            }

            if let Some(nums) = rest.strip_prefix("at ") {
                // println!("nums: {nums}");
                let (x, y) = nums.split_once(',').unwrap();
                let x = x.parse::<i64>().unwrap();
                let y = y.parse::<i64>().unwrap();
                locations.insert(c, (x, y));
            } else if let Some((dists, from)) = rest.split_once(" from ") {
                let Some(from) = locations.get(from) else {
                    if let Some(s) = lines.iter().find(|f| f.starts_with(&format!("{from} "))) {
                        needed.insert(*s);
                    }
                    needed.insert(line);
                    continue;
                };
                // println!("dists: {dists}, from: {from}");
                let (x, y) = dists.split_once(',').unwrap();
                let x = x.parse::<i64>().unwrap();
                let y = y.parse::<i64>().unwrap();
                locations.insert(c, (from.0 + x, from.1 + y));
            } else {
                let (first, second) = rest
                    .strip_prefix("between ")
                    .unwrap()
                    .split_once(" and ")
                    .unwrap();
                // println!("{first} {second}");
                let Some(first) = locations.get(first) else {
                    if let Some(s) = lines.iter().find(|f| f.starts_with(&format!("{first} "))) {
                        needed.insert(*s);
                    }
                    needed.insert(line);
                    continue;
                };
                let Some(second) = locations.get(second) else {
                    if let Some(s) = lines.iter().find(|f| f.starts_with(&format!("{second} "))) {
                        needed.insert(*s);
                    }
                    needed.insert(line);
                    continue;
                };

                locations.insert(c, ((first.0 + second.0) / 2, ((first.1 + second.1) / 2)));
            }
        }
    }

    println!();
    println!();
    for line in needed {
        // println!("{line}");
        let (c, rest) = line.split_once(" is ").unwrap();
        assert!(!locations.contains_key(c));
        if let Some((dists, from)) = rest.split_once(" from ") {
            assert!(!locations.contains_key(from));
            // println!("{c} from {from} = {}", locations.contains_key(from));
        } else {
            let (first, second) = rest
                .strip_prefix("between ")
                .unwrap()
                .split_once(" and ")
                .unwrap();

            println!(
                "{c} between {first}, {second} = {} {}",
                locations.contains_key(first),
                locations.contains_key(second)
            )
        }
    }
    println!();
    println!();
    //
    println!("locations: {locations:?}");
    //
    //     // println!("{needed:?}");
    //     for line in needed {
    //         println!("{line}");
    //     }

    locations
        .get("SHOVEL")
        .map(|s| format!("{},{}", s.0, s.1))
        .unwrap()
}

fn part2(input: &str) -> u64 {
    0
}

fn main() {
    let input = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();
    println!("Part 1: {}", part1(&input));
    println!("Part 2: {}", part2(&input));
}
