# Why Everyone Wants to Rewrite It in Rust

Session 1 of a series. A look at memory safety: why "rewrite it in Rust" became a meme, what
memory bugs actually are, and how Rust prevents them. Then you set up Rust yourself, compile
a small program, and run it.

**Series goal:** build `log-explorer`, a single-binary log exploration tool. You copy it to a
Linux VM, point it at application logs, and start investigating within minutes.

## Session 1 agenda (45 min)

The deck is in `slides/slides.md` (27 slides).

| Time | Segment | Slides | What we cover |
|---|---|---|---|
| 0-7 | The hype, and why now | 1-7 | The "rewrite it in Rust" meme. In 2026 AI made writing, and rewriting, code cheap. Case study: Bun ported from Zig to Rust, with the wins and the costs. "People say it is good. Let's see why." |
| 7-19 | The memory problem | 8-17 | How common memory bugs are (Microsoft, Chromium, Android). Why C and C++ struggle. A quick stack and heap refresher. Three attacks: buffer overflow, over-read (Heartbleed), use after free. AI agents finding and exploiting such bugs (OpenAI vs the Linux kernel). Defences that make attacks harder but do not remove the bug. |
| 19-29 | Rust's answer | 18-23 | The philosophy: safe and fast, checked at compile time. Ownership and borrowing. The borrow checker, with a dangling-reference example. Main features and honest limits. |
| 29-45 | Hands-on | 24-27 | What we are building. Set up Rust yourself, compile the program, run it on `sample-logs/app.log`. Break it on purpose, and watch the system calls with `strace`. |

## Present the deck

The deck uses [presenterm](https://github.com/mfontanini/presenterm) (`brew install presenterm`
on macOS, or `cargo install presenterm`).

```sh
cd slides
presenterm slides.md
```

## Hands-on today

You are given the code (this folder). Your job in the session:

1. Set up Rust yourself (pick **A** or **B** below).
2. Compile the program.
3. Run it with `sample-logs/app.log` as the path.

### A. Docker (recommended: same setup for everyone, and has `strace`)

Requirements: [Docker](https://docs.docker.com/get-docker/) (Docker Desktop on macOS and Windows).
Do this **before** the session, because the first image build downloads a few hundred MB.

| OS | Open a shell in the Rust container |
|---|---|
| macOS / Linux | `./run.sh` |
| Windows (cmd.exe or PowerShell) | `run.bat` (in PowerShell: `.\run.bat`) |

You can also run one command and exit, for example `./run.sh rustc --version`.

The `main/` folder on your machine is mounted at `/main` in the container. Edit files with your
usual editor on your machine, and build and run inside the container.

### B. Install Rust natively

| OS | Steps |
|---|---|
| macOS | `xcode-select --install`, then the rustup command below |
| Linux | install a C compiler and linker (Debian/Ubuntu: `sudo apt install build-essential`), then the rustup command below |
| Windows | install [rustup-init.exe](https://rustup.rs) and accept the prompt to install the Visual Studio C++ Build Tools |

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

Open a new terminal and check:

```sh
rustc --version
cargo --version
```

Note: `strace` only exists on Linux. On macOS and Windows use option A for that part.

## Compile and run

Option A starts with `./run.sh` (or `run.bat`) and then `cd log-explorer`.
Option B starts with `cd main/log-explorer`.

```sh
cargo build                          # compile (creates target/debug/log-explorer)
cargo run -- sample-logs/app.log     # compile if needed, then run with the log path
```

Everything after `--` is passed to our program. You should see the log printed with line numbers:

```
    1  2026-12-03T03:10:01Z INFO  api: server started on port 8080
    2  2026-12-03T03:10:02Z INFO  db: connected to postgres (pool=10)
    ...
   20  2026-12-03T03:14:30Z INFO  api: server shutting down (SIGTERM)
```

Try a path that does not exist and see how the error is reported:

```sh
cargo run -- nope.log
```

Watch what the program asks the kernel to do (Docker or Linux):

```sh
strace -e trace=openat,read,write ./target/debug/log-explorer sample-logs/app.log
```

## Until next session

Open `main/log-explorer/src/main.rs`. The homework is listed at the bottom of the file:

1. Add a `Level` enum and parse the level out of each line.
2. Print a summary of how many lines there are per level.
3. Add an optional second argument to filter by level, for example `log-explorer app.log ERROR`.
4. Use `strace` to count `read` syscalls, with and without `BufReader`.

Stuck? Write down where and bring the question.

## Next session (preview)

Follow mode (`tail -f` semantics and log rotation), time-range filters, and JSON log lines.

## Repo layout

```
Dockerfile            Alpine + Rust toolchain + gdb/strace
run.sh                macOS/Linux launcher
run.bat               Windows launcher
main/log-explorer/    the Cargo project we build on
  sample-logs/        logs to practice on
slides/slides.md      the session deck (presenterm)
```
