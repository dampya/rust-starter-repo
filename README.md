# Rust Starter: OS Fundamentals and Observability

Session 1 of a series. Rust is the medium. The real subject is how an operating system
works and how you investigate a running system when you have no observability platform.

**Series goal:** build `log-explorer`, a single-binary log exploration tool. You copy it to a
Linux VM, point it at application logs, and start investigating within minutes.

## Session 1 agenda (45 min)

| Time | Segment | What we cover |
|---|---|---|
| 0-5 | The problem | A small team, a basic VM, no logging stack. Something breaks. SSH, `grep`, `awk`. Why is that slow and error-prone? |
| 5-20 | OS fundamentals and observability | Processes, file descriptors, syscalls (`openat`, `read`, `write`), stdin/stdout/stderr, files and inodes (and why log rotation matters), user space vs kernel. Logs, metrics, traces: what each tells you and where logs come from. |
| 20-32 | Rust basics | Only what the first program needs: ownership and borrowing, `Result` and `?`, iterators. Taught by writing the session's one task: **open a file, read it, print its lines** (`main/log-explorer/src/main.rs`). |
| 32-40 | Setup and skeleton | Docker environment, `run.sh`, build and run the program, watch its syscalls with `strace`. |
| 40-45 | Until next session | Homework and Q&A. |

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
```
