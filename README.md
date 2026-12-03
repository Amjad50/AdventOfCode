# Advent of Code

My solutions for https://adventofcode.com, written by hand without AI.

- `2020/`: Rust (imported from `AdventOfCode2020`)
- `2022/`: Rust (imported from `AdventOfCode2022`)
- `2026/`: Rust, Gleam, Odin, Mojo

## `aoc` helper

```sh
uv sync && direnv allow                # once: plain `aoc` (and mojo) on PATH inside the repo
echo '<session cookie>' > .session     # once (browser devtools → cookie "session")
                                       # no direnv? use `uv run aoc ...` from anywhere in the repo

aoc new gleam          # scaffold 2026/dayNN/gleam for today, fetch input + example
aoc test               # run every language on example*.txt, compare with example*.ans
aoc run                # run on input.txt, compare with answers.txt, show timing
aoc submit 1           # submit part 1 (asks first), records it in answers.txt
aoc bench              # build once, warm up, then hyperfine every language (aoc bench rust -- --runs 50)
aoc fetch -d 5         # input, first example, and answers you already solved (waits for unlock)
```

The year, day and language default to the folder you're in (`cd 2026/day03/odin && aoc run`),
or to today if you're elsewhere. Override them with `-y`, `-d` or a language argument. With no
language, it runs every language in that day.

Layout per day:

```
2026/day03/
  input.txt                       (gitignored, AoC asks not to share inputs)
  example.txt  example.ans        (expected answers, one line per part; add example2.txt etc. as needed)
  answers.txt                     (verified answers, so other languages get checked against them)
  rust/ gleam/ odin/ mojo/
```

Contract for a solution: it gets the input path as `argv[1]` and prints `Part 1: X` / `Part 2: Y`.
Any other stdout is shown dimmed (debug output).

To add a language, create `aoc/templates/<lang>/` (`__DAY__` is replaced in file names and contents)
and add one build/run line to `LANGS` in `aoc/__init__.py`.
