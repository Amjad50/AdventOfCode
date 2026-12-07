use std::{
    collections::HashMap,
    env,
    fmt::Display,
    fs,
    ops::{Index, IndexMut},
};

#[derive(Debug)]
struct Light {
    id: u64,
    connections: Vec<u64>,
}

struct Board {
    data: Box<[u64]>,
    width: u64,
}

impl Board {
    fn new(width: u64) -> Self {
        Self {
            width,
            data: vec![0; (width * width) as usize].into_boxed_slice(),
        }
    }

    fn position(&self, inp: u64) -> Option<(i64, i64)> {
        let value = self.data.iter().position(|f| *f == inp)? as i64;
        Some((value / self.width as i64, value % self.width as i64))
    }
}

impl IndexMut<(u64, u64)> for Board {
    fn index_mut(&mut self, index: (u64, u64)) -> &mut Self::Output {
        &mut self.data[(index.1 * self.width + index.0) as usize]
    }
}

impl Index<(u64, u64)> for Board {
    type Output = u64;

    fn index(&self, index: (u64, u64)) -> &Self::Output {
        &self.data[(index.1 * self.width + index.0) as usize]
    }
}

impl Display for Board {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        for chunk in self.data.chunks(self.width as usize) {
            for v in chunk {
                write!(f, "{v} ")?;
            }
            writeln!(f)?;
        }
        Ok(())
    }
}

fn generate_board(input: &str) -> Board {
    let mut map = HashMap::<u64, Light>::new();
    for line in input.lines() {
        let (source, dests) = line.split_once('-').unwrap();
        let source = source.parse().unwrap();
        for dest in dests.split(',').map(|f| f.parse().unwrap()) {
            map.entry(source)
                .or_insert(Light {
                    id: source,
                    connections: vec![],
                })
                .connections
                .push(dest);
            map.entry(dest)
                .or_insert(Light {
                    id: source,
                    connections: vec![],
                })
                .connections
                .push(source)
        }
    }

    map.iter_mut().for_each(|f| f.1.connections.sort());

    let mut rendered = Board::new(map.len().isqrt() as u64);
    let width = rendered.width;

    let mut corners = map
        .iter()
        .filter(|f| f.1.connections.len() == 2)
        .map(|f| f.0)
        .cloned()
        .collect::<Vec<_>>();
    corners.sort();
    assert!(corners.len() == 4);

    rendered[(0, 0)] = corners.pop().unwrap();

    for y in 1..width - 1 {
        rendered[(y, 0)] = *map[&rendered[(y - 1, 0)]]
            .connections
            .iter()
            .find(|f| !rendered.data.contains(f) && map[f].connections.len() == 3)
            .unwrap();
    }
    rendered[(width - 1, 0)] = *map[&rendered[(width - 2, 0)]]
        .connections
        .iter()
        .find(|f| corners.contains(f))
        .unwrap();

    for x in 1..width - 1 {
        rendered[(0, x)] = *map[&rendered[(0, x - 1)]]
            .connections
            .iter()
            .find(|f| !rendered.data.contains(f) && map[f].connections.len() == 3)
            .unwrap();
    }
    rendered[(0, width - 1)] = *map[&rendered[(0, width - 2)]]
        .connections
        .iter()
        .find(|f| !rendered.data.contains(f) && corners.contains(f))
        .unwrap();

    for y in 1..width {
        for x in 1..width {
            let top = rendered[(y - 1, x)];
            let left = rendered[(y, x - 1)];
            rendered[(y, x)] = *map
                .iter()
                .find(|f| {
                    f.1.connections.contains(&top)
                        && f.1.connections.contains(&left)
                        && !rendered.data.contains(f.0)
                })
                .unwrap()
                .0;
        }
    }

    rendered
}

fn part1(board: &Board) -> u64 {
    board[(board.width / 2, board.width / 2)]
}

fn distance(p1: (i64, i64), p2: (i64, i64)) -> (i64, i64) {
    ((p1.0 - p2.0).abs(), (p1.1 - p2.1).abs())
}

fn part2(board: &Board) -> String {
    println!(
        "1={:?} 2={:?} 3={:?} 2026={:?}",
        board.position(1),
        board.position(2),
        board.position(3),
        board.position(2026)
    );
    let point1 = board.position(1).unwrap();
    let point2 = board.position(2).unwrap();
    let point3 = board.position(3).unwrap();
    let Some(star_point) = board.position(2026) else {
        return "N/A".to_owned();
    };

    let needed1 = (30, 47);
    let needed2 = (59, 29);
    let needed3 = (35, 56);

    let (d1, d2, d3) = (
        distance(point1, star_point),
        distance(point2, star_point),
        distance(point3, star_point),
    );
    for ttry in [(1, 1), (1, -1), (-1, 1), (-1, -1)] {
        let needed_star = (needed1.0 + d1.0 * ttry.0, needed1.1 + d1.1 * ttry.1);
        if distance(needed1, needed_star) == d1
            && distance(needed2, needed_star) == d2
            && distance(needed3, needed_star) == d3
        {
            return format!("{},{}", needed_star.1, needed_star.0);
        }
    }

    "N/A".to_owned()
}

fn main() {
    let input = fs::read_to_string(env::args().nth(1).expect("usage: <input file>")).unwrap();
    let board = generate_board(&input);

    let mut map = HashMap::<String, u64>::new();
    map.insert("welcome".to_owned(), 1);
    let ss = "welcome".to_string();
    map.get(&ss);

    println!("{board}");

    println!("Part 1: {}", part1(&board));
    println!("Part 2: {}", part2(&board));
}
