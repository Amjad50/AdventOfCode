"""Advent of Code helper: scaffold, fetch, run, test, submit. Python stdlib only."""
import argparse, html, json, os, pty, re, shlex, shutil, subprocess, sys, tempfile, time, urllib.error, urllib.parse, urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEMPLATES = Path(__file__).resolve().parent / "templates"
STARTUP = ROOT / ".cache" / "startup"  # built templates, timed by `aoc bench` as each language's startup cost
EST = timezone(timedelta(hours=-5))  # puzzles unlock at midnight EST
UA = os.environ.get("AOC_USER_AGENT", "personal advent-of-code helper (python urllib)")

# lang -> (build shell command, run command). Both run in the solution dir; only the run is timed.
# {day} = zero-padded day, {input} = absolute path of the input file.
# Optional 3rd item: folder name, for runtimes sharing one source (bun/node both run ts/).
LANGS = {
    "rust": ("cargo build --release -q", "./target/release/day{day} {input}"),
    # erl + halt() directly: `gleam run` shuts the BEAM down with init:stop(), which alone costs ~1s
    "gleam": ("gleam build --no-print-progress", "env ERL_LIBS=build/dev/erlang erl -noshell -eval day{day}:main(),halt(). -extra {input}"),
    "odin": ("odin build . -o:speed -out:sol.bin", "./sol.bin {input}"),
    "mojo": ("mojo build main.mojo -o sol.bin", "./sol.bin {input}"),
    "python": ("", "python main.py {input}"),
    "c": ("cc -O2 -Wall -o sol.bin main.c", "./sol.bin {input}"),
    "cpp": ("c++ -O2 -Wall -std=c++23 -o sol.bin main.cpp", "./sol.bin {input}"),
    "zig": ("zig build-exe -O ReleaseFast -femit-bin=sol.bin main.zig", "./sol.bin {input}"),
    "go": ("go build -o sol.bin .", "./sol.bin {input}"),
    "java": ("javac -d out Main.java", "java -cp out Main {input}"),
    "kotlin": ("[ sol.jar -nt main.kt ] || kotlinc -nowarn main.kt -include-runtime -d sol.jar", "java -jar sol.jar {input}"),
    "bun": ("", "bun main.ts {input}", "ts"),
    "node": ("", "node main.ts {input}", "ts"),
    "csharp": ("dotnet build -c Release -o out -v q --nologo", "dotnet out/sol.dll {input}"),
    "lua": ("", "luajit main.lua {input}"),
    "ocaml": ("ocamlopt -O3 -o sol.bin main.ml", "./sol.bin {input}"),
    "swift": ("swiftc -O -o sol.bin main.swift", "./sol.bin {input}"),
    "dart": ("dart compile exe --verbosity error -o sol.bin main.dart", "./sol.bin {input}"),
}

def src(lang): return LANGS[lang][2] if len(LANGS[lang]) > 2 else lang
CHOICES = sorted(set(LANGS) | {src(l) for l in LANGS})  # lang names + folder names

tty = sys.stdout.isatty()
def c(code): return f"\033[{code}m" if tty else ""
RED, GREEN, YELLOW, DIM, BOLD, RST = c(31), c(32), c(33), c(2), c(1), c(0)


def die(msg):
    sys.exit(f"{RED}error:{RST} {msg}")

def info(msg): print(f"{GREEN}•{RST} {msg}")
def rel(p): return p.relative_to(ROOT)
def day_dir(a): return ROOT / str(a.year) / f"day{a.day:02}"
def lines(p): return p.read_text().splitlines() if p.exists() else []
def text(h): return html.unescape(re.sub(r"<[^>]+>", "", h))


def session():
    f = ROOT / ".session"
    s = os.environ.get("AOC_SESSION") or (f.read_text().strip() if f.exists() else "")
    if not s:
        die("no session cookie: put it in .session (repo root) or the AOC_SESSION env var")
    return s


def http(path, form=None):
    data = urllib.parse.urlencode(form).encode() if form else None
    req = urllib.request.Request(f"https://adventofcode.com/{path}", data=data,
                                 headers={"Cookie": f"session={session()}", "User-Agent": UA})
    try:
        with urllib.request.urlopen(req) as r:
            return r.read().decode()
    except urllib.error.HTTPError as e:
        die(f"HTTP {e.code} on /{path}: {e.read().decode().strip()[:300]}")


def save_answer(d, part, answer):
    known = lines(d / "answers.txt") + ["", ""]
    known[part - 1] = answer
    (d / "answers.txt").write_text("\n".join(known[:2]).rstrip() + "\n")


def wait_unlock(a):
    unlock = datetime(a.year, 12, a.day, tzinfo=EST) + timedelta(seconds=1)
    while (left := unlock - datetime.now(EST)) > timedelta(0):
        print(f"\r{DIM}day {a.day} unlocks in {str(left).split('.')[0]}{RST} ", end="", flush=True)
        time.sleep(min(1, left.total_seconds()))
    if tty: print("\r\033[K", end="")


def find_example(page):
    """First <pre><code> after 'for example' (falls back to the first one). A guess: some days
    put the example inline or show a diagram first."""
    blocks = r"<pre><code>(.*?)</code></pre>"
    m = re.search(r"for example.*?" + blocks, page, re.S | re.I) or re.search(blocks, page, re.S)
    return text(m[1]) if m else None


def cmd_fetch(a):
    d = day_dir(a)
    d.mkdir(parents=True, exist_ok=True)
    wait_unlock(a)
    inp = d / "input.txt"
    if not inp.exists():
        inp.write_text(http(f"{a.year}/day/{a.day}/input"))
        info(f"input   -> {rel(inp)}")
    page = http(f"{a.year}/day/{a.day}")
    ex = d / "example.txt"
    if not ex.exists() and (m := find_example(page)):
        ex.write_text(m)
        ex.with_suffix(".ans").touch()
        shown = m.splitlines()
        info(f"example -> {rel(ex)} {YELLOW}guessed, check it matches the puzzle:{RST}")
        print("\n".join(f"  {DIM}│{RST} {l}" for l in shown[:8]) + (f"\n  {DIM}│ … {len(shown) - 8} more lines{RST}" if len(shown) > 8 else ""))
        print(f"  {DIM}put expected answers in example.ans, one per line{RST}")
    for part, ans in enumerate(re.findall(r"Your puzzle answer was <code>(.*?)</code>", page), 1):
        save_answer(d, part, html.unescape(ans))
    print(f"  {DIM}https://adventofcode.com/{a.year}/day/{a.day}{RST}")


def instantiate(folder, dst, day):
    shutil.copytree(TEMPLATES / folder, dst)
    for p in sorted(dst.rglob("*"), reverse=True):
        if p.is_file():
            p.write_text(p.read_text().replace("__DAY__", day))
        if "__DAY__" in p.name:
            p.rename(p.with_name(p.name.replace("__DAY__", day)))


def cmd_new(a):
    folder = src(a.lang) if a.lang in LANGS else a.lang
    dst = day_dir(a) / folder
    if dst.exists():
        die(f"{rel(dst)} already exists")
    instantiate(folder, dst, f"{a.day:02}")
    info(f"created {rel(dst)}")
    if not (day_dir(a) / "input.txt").exists():
        if os.environ.get("AOC_SESSION") or (ROOT / ".session").exists():
            cmd_fetch(a)
        else:
            print(f"  {DIM}no .session, skipping input download{RST}")


def commands(a, lang, inp):
    """(solution dir, build shell command or "", run argv)"""
    d = day_dir(a) / src(lang)
    if not d.exists():
        die(f"{rel(d)} doesn't exist, try: aoc new {lang} -d {a.day}")
    build, run = LANGS[lang][:2]
    return d, build, [t.format(day=f"{a.day:02}", input=inp) for t in shlex.split(run)]


def execute(a, lang, inp):
    """Build + run one solution. Returns ({part: answer}, seconds) or None on failure."""
    d, build, run = commands(a, lang, inp)
    if build and subprocess.run(build, shell=True, cwd=d).returncode:
        return None
    t = time.perf_counter()
    # stdout goes to a pty, not a pipe: programs stay line-buffered and debug prints show up live
    master, slave = pty.openpty()
    p = subprocess.Popen(run, cwd=d, stdout=slave)
    os.close(slave)
    answers = {}
    with open(master, errors="replace") as out:
        try:
            for line in out:
                if m := re.fullmatch(r"Part ([12]): ?(.*)", line.strip()):
                    answers[int(m[1])] = m[2].strip()
                else:
                    print(f"{DIM}{line.rstrip()}{RST}", flush=True)
        except OSError:  # EIO: the program exited and closed the pty
            pass
    p.wait()
    dt = time.perf_counter() - t
    if p.returncode:
        print(f"{RED}{lang} exited with {p.returncode}{RST}")
        return None
    return answers, dt


def fmt_time(s):
    return f"{s * 1e6:.0f}µs" if s < 1e-3 else f"{s * 1e3:.1f}ms" if s < 1 else f"{s:.2f}s"


def check(a, cases):
    """cases: [(label, input path, expected answers)]. Returns True if nothing was wrong."""
    good = True
    for lang in langs_for(a):
        for label, inp, expected in cases:
            res = execute(a, lang, inp)
            if res is None:
                good = False
                continue
            got, dt = res
            cols = []
            for part in (1, 2):
                g, e = got.get(part), (expected + ["", ""])[part - 1].strip()
                mark = ""
                if g is not None and e:
                    mark = f"{GREEN}✓{RST}" if g == e else f"{RED}✗ want {e}{RST}"
                    good &= g == e
                shown = g if g is not None else "-"
                cols.append(f"{DIM}p{part}{RST} {BOLD}{shown}{RST} {mark}" + " " * max(1, 16 - len(shown) - bool(mark)))
            print(f"{YELLOW}{lang:<6}{RST} {label:<10} {' '.join(cols)}{DIM}{fmt_time(dt)}{RST}")
    return good


def langs_for(a):
    if a.lang:
        return [l for l in LANGS if a.lang in (l, src(l))]
    d = day_dir(a)
    found = [l for l in sorted(LANGS) if (d / src(l)).is_dir()]
    if not found:
        die(f"no solutions in {rel(d)} yet, try: aoc new <lang> -d {a.day}")
    return found


def real_input(a):
    inp = day_dir(a) / "input.txt"
    if not inp.exists():
        cmd_fetch(a)
    return inp


def cmd_run(a):
    d = day_dir(a)
    sys.exit(not check(a, [("input", real_input(a), lines(d / "answers.txt"))]))


def cmd_test(a):
    d = day_dir(a)
    cases = [(ex.stem, ex, lines(ex.with_suffix(".ans"))) for ex in sorted(d.glob("example*.txt"))]
    if not cases:
        die(f"no example*.txt in {rel(d)} (aoc fetch grabs the first one)")
    sys.exit(not check(a, cases))


def cmd_submit(a):
    d = day_dir(a)
    lang = langs_for(a)[0]
    res = execute(a, lang, real_input(a))
    if res is None or a.part not in res[0]:
        die(f"{lang} printed no 'Part {a.part}: ...' line")
    answer = res[0][a.part]
    known = (lines(d / "answers.txt") + ["", ""])[a.part - 1]
    if known:
        print(f"already solved, answer is {BOLD}{known}{RST}: "
              + (f"{GREEN}✓ match{RST}" if answer == known else f"{RED}✗ you got {answer}{RST}"))
        return
    if input(f"submit {BOLD}{answer}{RST} for day {a.day} part {a.part} ({lang})? [y/N] ").lower() != "y":
        return
    page = http(f"{a.year}/day/{a.day}/answer", {"level": a.part, "answer": answer})
    m = re.search(r"<article>(.*?)</article>", page, re.S)
    msg = re.sub(r"\s*\[Return to.*", "", text(m[1] if m else page), flags=re.S).strip()
    if "That's the right answer" in msg:
        save_answer(d, a.part, answer)
        print(f"{GREEN}{msg}{RST}")
    else:
        print(f"{RED}{msg}{RST}")


def bench_cmd(lang, d, day, inp, quiet=False):
    """Build in d, return the run command with absolute paths (for hyperfine -N, no cd), or None if the build failed."""
    build, run = LANGS[lang][:2]
    out = subprocess.DEVNULL if quiet else None
    if build and subprocess.run(build, shell=True, cwd=d, stdout=out, stderr=out).returncode:
        return None
    run = [t.format(day=day, input=inp) for t in shlex.split(run)]
    # point relative paths like ./sol.bin, main.py, ERL_LIBS=build/.. at d
    run = [f"{k}{eq}{d / v}" if v and (d / v).exists() else arg
           for arg in run for k, eq, v in [arg.rpartition("=")]]
    return shlex.join(run)


def cmd_bench(a):
    if not shutil.which("hyperfine"):
        die("hyperfine not found (sudo dnf install hyperfine)")
    inp = real_input(a)
    cmds = []
    for lang in langs_for(a):
        d = commands(a, lang, inp)[0]
        cmd = bench_cmd(lang, d, f"{a.day:02}", inp)
        if cmd is None:
            print(f"{RED}{lang} failed to build, skipped{RST}")
            continue
        cmds += ["-n", lang, cmd]
        if not a.no_startup:
            # the empty template reads the same input and prints 0: runtime boot + file read + print, no puzzle work
            base = STARTUP / src(lang)
            if not base.exists():
                instantiate(src(lang), base, "00")
            if base_cmd := bench_cmd(lang, base, "00", inp, quiet=True):
                cmds += ["-n", f"{lang} startup", base_cmd]
    if not cmds:
        sys.exit(1)
    with tempfile.NamedTemporaryFile(suffix=".json") as out:
        code = subprocess.run(["hyperfine", "-N", "--warmup", "3", "--export-json", out.name,
                               *a.extra, *cmds]).returncode
        results = {r["command"]: r for r in json.loads(Path(out.name).read_text() or "{}").get("results", [])}
    rows = [r for name, r in results.items() if not name.endswith(" startup")]
    if not rows:
        sys.exit(code)
    if a.no_startup:
        rows.sort(key=lambda r: r["mean"])
        best = rows[0]["mean"]
        print(f"\n{BOLD}{'lang':<8} {'mean':>9}   {'± σ':<9} {'min':>9}   vs fastest{RST}")
        for r in rows:
            rel_ = f"{GREEN}fastest{RST}" if r is rows[0] else f"{r['mean'] / best:.2f}x slower"
            print(f"{YELLOW}{r['command']:<8}{RST} {BOLD}{fmt_time(r['mean']):>9}{RST} {DIM}± {fmt_time(r['stddev'] or 0):<8}{RST}"
                  f"{fmt_time(r['min']):>9}   {rel_}")
        sys.exit(code)
    # compute = total - startup; its noise is both measurements' noise combined
    for r in rows:
        b = results.get(f"{r['command']} startup")
        r["startup"] = b["mean"] if b else 0
        r["compute"] = r["mean"] - r["startup"]
        r["compute_sd"] = ((r["stddev"] or 0) ** 2 + ((b and b["stddev"]) or 0) ** 2) ** 0.5
    rows.sort(key=lambda r: r["compute"])
    print(f"\n{BOLD}{'lang':<8} {'total':>9} {'startup':>9}   {'compute':>9} {'± σ':<9}{RST}")
    for r in rows:
        print(f"{YELLOW}{r['command']:<8}{RST} {fmt_time(r['mean']):>9} {DIM}{fmt_time(r['startup']):>9}{RST}   "
              f"{BOLD}{fmt_time(max(r['compute'], 0)):>9}{RST} {DIM}± {fmt_time(r['compute_sd'])}{RST}")
    sys.exit(code)


def main():
    now = datetime.now(EST)
    year = now.year if now.month == 12 else now.year - 1
    day = now.day if now.month == 12 and now.day <= 25 else None
    lang = None
    # inside YEAR/dayNN[/lang]? use that as the default
    try:
        parts = Path.cwd().resolve().relative_to(ROOT).parts
        if len(parts) >= 2 and re.fullmatch(r"\d{4}", parts[0]) and re.fullmatch(r"day\d+", parts[1]):
            year, day = int(parts[0]), int(parts[1][3:])
            lang = parts[2] if len(parts) > 2 and parts[2] in CHOICES else None
    except ValueError:
        pass

    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("-y", "--year", type=int, default=year)
    common.add_argument("-d", "--day", type=int, default=day, help="default: today / current dir")
    lang_arg = dict(nargs="?", choices=CHOICES, default=lang)

    ap = argparse.ArgumentParser(prog="aoc", description="Advent of Code helper")
    sub = ap.add_subparsers(required=True, metavar="command")
    p = sub.add_parser("new", parents=[common], help="scaffold a solution from templates/<lang> (+ fetch input)")
    p.add_argument("lang", choices=CHOICES)
    p.set_defaults(fn=cmd_new)
    p = sub.add_parser("fetch", parents=[common], help="download input, first example, known answers (waits for unlock)")
    p.set_defaults(fn=cmd_fetch)
    p = sub.add_parser("run", parents=[common], help="run on the real input, check against answers.txt")
    p.add_argument("lang", **lang_arg)
    p.set_defaults(fn=cmd_run)
    p = sub.add_parser("test", parents=[common], help="run on example*.txt, check against example*.ans")
    p.add_argument("lang", **lang_arg)
    p.set_defaults(fn=cmd_test)
    p = sub.add_parser("submit", parents=[common], help="run on the real input and submit a part")
    p.add_argument("part", type=int, choices=(1, 2))
    p.add_argument("lang", **lang_arg)
    p.set_defaults(fn=cmd_submit)
    p = sub.add_parser("bench", parents=[common], usage="aoc bench [lang] [--no-startup] [-- hyperfine args]",
                       help="build once, then compare languages with hyperfine on the real input")
    p.add_argument("lang", **lang_arg)
    p.add_argument("--no-startup", action="store_true", help="skip timing each language's empty template")
    p.set_defaults(fn=cmd_bench)

    argv = sys.argv[1:]
    split = argv.index("--") if "--" in argv else len(argv)
    a = ap.parse_args(argv[:split])
    a.extra = argv[split + 1:]
    if a.day is None:
        ap.error("no day given and it's not December, use -d DAY")
    a.fn(a)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
