---
title: "Why Everyone Wants to Rewrite It in Rust"
author: Session 1
---

Why Everyone Wants to Rewrite It in Rust
========================================

A look at memory safety

<!-- end_slide -->

"Rewrite it in Rust"
====================

If you have spent any time on tech Twitter or Reddit:

* "Just write it in Rust."
* "Blazingly fast. Memory safe. Fearless."
* Every second post is a tool that was "rewritten in Rust".

<!-- pause -->

It has become a **cult-like** meme.

<!-- pause -->

Today's question: **is there anything real underneath the hype?**

<!-- end_slide -->

2026: writing software got cheap
================================

* AI made **writing** code cheap.
* So it also made **rewriting** code cheap.
* A rewrite used to be the classic "never do this" project: a year of a team's time.

<!-- pause -->

> Rewrites are now an experiment you can run in a week.

<!-- end_slide -->

Case study: Bun, Zig to Rust
============================

Bun is a JavaScript runtime. It was written in **Zig**. In 2026 it was ported to **Rust**.

| | |
|---|---|
| Size | ~535,000 lines of Zig |
| Merged | May 2026 (PR with 2,188 files changed) |
| First stable Rust release | Bun 1.4 |
| How | An AI model did a mechanical, file-by-file port |
| Safety net | Bun's existing test suite, written in TypeScript |

<!-- speaker_note: Sources are bun.com/blog/bun-in-rust and github.com/oven-sh/bun/pull/30412. The test suite being language independent is what made the port verifiable. -->

<!-- end_slide -->

Why did they bother?
====================

From the Bun team's own write-up:

* Many of their bugs were **use-after-free, double-free, and "forgot to free"** in error paths.
* They had tried to fix this with code style and home-made smart pointers.
* Their conclusion: in safe Rust, these become **compiler errors**, and cleanup is automatic.

<!-- pause -->

> "Compiler errors are a better feedback loop than a style guide."

<!-- speaker_note: Direct quote from the Bun blog post Rewriting Bun in Rust, 8 July 2026. -->

<!-- end_slide -->

What happened (honest version)
==============================

<!-- column_layout: [1, 1] -->

<!-- column: 0 -->

**Wins**

* 128 bugs fixed vs v1.3.14
* Memory leaks fixed
* Binary 3-8 MB smaller
* Performance neutral to faster

<!-- column: 1 -->

**Costs**

* 19 regressions from the port (all fixed)
* Still lots of `unsafe`, because it talks to C and C++ (JavaScriptCore)
* "Neutral to faster" came from Bun's claims plus one third-party benchmark on one laptop

<!-- reset_layout -->

<!-- speaker_note: Be upfront that benchmarks are one machine. The point is not that Rust is magic, it is that a whole class of bugs became compile-time errors. -->

<!-- end_slide -->

People say it is good.
======================

**Let's actually see why.**

<!-- pause -->

To understand Rust, first understand the problem it was built for:

**memory.**

<!-- end_slide -->

The scale of the problem
========================

| Who | What they found |
|---|---|
| Microsoft (2019) | ~70% of CVEs are memory safety |
| Chromium | ~70% of serious bugs, half use-after-free |
| Android (2019 to 2024) | **76% to 24%** after moving new code to memory-safe languages |

<!-- pause -->

Not beginners. **The best teams in the world.**

<!-- speaker_note: Sources are the MSRC blog from July 2019, chromium.org/Home/chromium-security/memory-safety, and the Google Security Blog post of 25 Sep 2024 Eliminating Memory Safety Vulnerabilities at the Source. If asked, these are percentages and not absolute counts. -->

<!-- end_slide -->

Why C and C++ struggle
======================

C was designed in the 1970s: small, fast, trust the programmer.

* **Arrays have no length.** An array turns into a bare pointer. Nothing remembers its size.
* **No bounds checks.** Reading or writing past the end is allowed (it is "undefined behavior").
* **You free memory by hand.** Free too early, too late, twice, or never.
* **Nobody tracks who owns what.** Many pointers to the same memory is normal.
* **The compiler assumes you are right.** It will not stop you.

<!-- end_slide -->

Quick OS refresher: where memory lives
======================================

```
 higher addresses
 +--------------------+
 | return address     |  <- where this function goes back to
 | saved frame ptr    |
 | buf[8]             |  <- your local array
 +--------------------+
 lower addresses           stack: fast, automatic, per call

 heap: malloc / free     you ask for it, you give it back
```

The CPU treats all of it as plain bytes. It does not know what is "supposed" to be where.

<!-- end_slide -->

Attack 1: buffer overflow
=========================

```c
char buf[8];
strcpy(buf, user_input);   // no length check
```

* Input longer than 8 bytes keeps writing **upward**.
* It runs over the saved **return address**.
* The attacker picks where the function "returns" to.

<!-- pause -->

First famous case: the **Morris worm, 1988**, via `gets()` in `fingerd`.

<!-- end_slide -->

Attack 2: reading too much
==========================

**Heartbleed (2014, OpenSSL)**

* Client sends a "heartbeat": a small message plus a claimed length.
* The server trusted the claimed length and copied back that many bytes.
* Claim 64 KB, send 1 byte: the server returns **64 KB of its own memory**. Keys, passwords, sessions.

<!-- pause -->

No crash. No log line. Just quietly leaking memory.

<!-- end_slide -->

Attack 3: use after free
========================

```c
char *p = malloc(16);
free(p);
// ... later, same pointer still "works" ...
strcpy(p, attacker_data);   // writes into memory someone else now owns
```

* The memory was handed to something else after `free`.
* The stale pointer now reads or writes **that other thing's data**.

<!-- pause -->

This is the **largest single category** in Chromium's bugs.

<!-- end_slide -->

Now add AI
==========

These bugs follow **patterns**. Finding patterns in code is what AI agents are good at.

A pipeline of agents:

1. **Discover:** pick security-relevant code, scan it for known bug patterns.
2. **Validate:** reproduce each candidate in a sandbox, with a crashing proof.
3. **Exploit:** other agents try to turn the bug into a working exploit.
4. **Patch:** propose a fix. A human researcher reviews it.

<!-- pause -->

The same pipeline works for **defenders and attackers**.

<!-- end_slide -->

OpenAI vs the Linux kernel
==========================

A single run on the kernel, October 2026:

| Stage | Result |
|---|---|
| Candidate findings | 2,308 |
| Vulnerabilities reproduced | 1,724 |
| Working root exploits (local privilege escalation) | **948** |
| Cost | ~$1.2M in API credits, about $1,279 per exploit |
| Critical findings disclosed with patches | 304 |

<!-- pause -->

The Linux kernel is mostly **C**.

<!-- speaker_note: Source is the OpenAI post A thousand fewer paths to root, 4 November 2026. Press headlines said about 1000 CVEs but the exact figure is 948 exploits, not CVEs. OpenAI notes that maintainers had already patched 61 by the time the run finished, and that human researchers reviewed the results. -->

<!-- end_slide -->

What this changes
=================

* The cost of **finding** a bug is falling fast.
* OpenAI itself says **prioritising and validating** are now the bottlenecks, not discovery.
* Every unfixed memory bug in a C codebase is now **cheaper to find and exploit** than it was.

<!-- pause -->

Hand-checking every pointer does not keep up with machines that never get tired.

<!-- pause -->

Better: remove the **whole class of bug**, so there is nothing for the pipeline to find.

<!-- end_slide -->

Defences bolted on
==================

| Defence | What it does |
|---|---|
| Stack canaries | A secret value placed before the return address, checked on return |
| ASLR | Randomise where code and data live in memory |
| NX / DEP | Mark data memory as not executable |
| Sanitizers (ASan) | Detect bad accesses at runtime, mostly while testing |

<!-- pause -->

They make exploitation **harder**. They do not remove the bug.

Rust's approach: **don't allow the bug to compile.**

<!-- end_slide -->

Rust's philosophy
=================

Languages used to make you choose:

| | Fast | Safe |
|---|---|---|
| C / C++ | yes | no |
| Python / Java / Go | partly | yes (garbage collector) |
| **Rust** | **yes** | **yes** |

<!-- pause -->

How: **the compiler checks, before the program ever runs.**

No garbage collector. No runtime cost. Bugs rejected at your desk, not found in production.

<!-- end_slide -->

Ownership and borrowing
=======================

Think of a **house key**.

**Ownership**

* Every value has **one owner**, who holds the key.
* When the owner is done, the value is **freed automatically**.
* Hand the key over and it is **theirs**, not yours.

<!-- pause -->

**Borrowing**

* Instead of giving, you can **lend**: others may look, but the owner keeps it.
* Many can **read**, or one can **write**. Never both at once.

<!-- pause -->

That last rule is what removes **data races**.

<!-- end_slide -->

The borrow checker
==================

The part of the compiler that tracks **who owns what** and **who is borrowing it**.

* Checked **before the program runs**.
* **No cost** in the final binary.
* Strict, so it sometimes says no to code that was fine.

<!-- pause -->

It stops you using something **after its owner is gone**.

<!-- end_slide -->

Borrow checker in action
========================

```rust
fn main() {
    let borrower;                  // 1. a reference is created outside

    {
        let book = String::from("Rust Guide");  // 2. book lives inside this block
        borrower = &book;                       // 3. borrower borrows book
    }                                           // 4. book goes out of scope: destroyed

    println!("{}", borrower);      // ERROR: borrower reads destroyed data
}
```

<!-- pause -->

`error[E0597]: book does not live long enough`

In C this compiles, and reads **freed memory**. In Rust it **never builds**.

<!-- end_slide -->

Rust vs the attacks
===================

**Overflow and over-read**: indexing is bounds-checked.

```rust
let v = vec![1, 2, 3];
let x = v[10];      // panics: index out of bounds. No silent corruption.
```

<!-- pause -->

**Use after free**: the compiler refuses.

```rust
let s = String::from("hi");
let t = s;           // ownership moves to t
println!("{s}");     // error[E0382]: borrow of moved value: `s`
```

<!-- pause -->

**Forgetting to free**: automatic when the owner goes out of scope.

<!-- end_slide -->

Three attacks, one answer each
==============================

| Attack | What Rust does |
|---|---|
| Buffer overflow | Bounds-checked: panic, not corruption |
| Over-read (Heartbleed) | Slices know their length |
| Use after free | Compiler rejects it |

<!-- pause -->

Still possible: **logic bugs**.

<!-- end_slide -->

Main features: explicit, not hidden
===================================

* **No null.** A maybe-missing value is `Option<T>`, and you must handle it.
* **No exceptions.** Failure is a value: `Result<T, E>`, and `?` passes it up.
* **Immutable by default.** You write `mut` when something changes.
* **`enum` + `match`.** The compiler checks you handled every case.

```rust
match level {
    Level::Error => alert(),
    Level::Warn  => note(),
    Level::Info  => {}        // forget one and it will not compile
}
```

<!-- end_slide -->

Main features: speed and tooling
================================

* **Zero-cost abstractions.** Iterators compile down to what you would write by hand.
* **Fearless concurrency.** The ownership rules also stop data races between threads.
* **One tool for everything.** `cargo` builds, tests, formats, lints, manages dependencies.
* **Single static binary.** No runtime to install. Copy it to a Linux VM and run it.

<!-- end_slide -->

Where Rust is used
==================

| Area | Examples |
|---|---|
| Command-line tools | ripgrep, many modern replacements for grep, find, cat |
| Runtimes | Bun (2026 port) |
| Infrastructure | Firecracker (AWS), Cloudflare Pingora |
| Operating systems | Android, Linux kernel (Rust support for drivers) |
| Also | WebAssembly, embedded, databases |

<!-- speaker_note: Only claim what you are comfortable defending. These are widely documented, but verify the specifics you want to quote. -->

<!-- end_slide -->

Honest limits
=============

* `unsafe` exists. Rust fences it in, but it is there, especially when talking to C.
* Rust does not prevent **logic bugs** or bad design.
* The learning curve is real: the compiler is strict.
* Compile times can be slow.

<!-- pause -->

Hype aside: a language that turns a whole class of production bugs into compile errors.

<!-- end_slide -->

What we will build
==================

**`log-explorer`**: a single-binary tool to explore logs on a bare Linux VM.

No SSH, grep and awk archaeology. Copy a binary, point it at logs, investigate.

<!-- pause -->

**Today's first step:** open a file, read it, print the lines.

You have the code. **You set up Rust. You compile it. You run it.**

<!-- end_slide -->

Hands-on: set up Rust
=====================

Pick one:

**A. Docker** (same for everyone, has `strace`)

```sh
./run.sh          # macOS / Linux
run.bat           # Windows
```

**B. Native install**

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

(Windows: `rustup-init.exe` from rustup.rs plus the C++ Build Tools. macOS: `xcode-select --install` first.)

<!-- pause -->

Check it works:

```sh
rustc --version
cargo --version
```

<!-- end_slide -->

Hands-on: compile and run
=========================

```sh
cd main/log-explorer         # Docker: just  cd log-explorer
cargo build                  # compile
cargo run -- sample-logs/app.log
```

* `--` separates cargo's arguments from our program's.
* `sample-logs/app.log` is the **path** the program opens.

<!-- pause -->

You should see 20 numbered lines:

```
    1  2026-12-03T03:10:01Z INFO  api: server started on port 8080
    ...
   20  2026-12-03T03:14:30Z INFO  api: server shutting down (SIGTERM)
```

<!-- end_slide -->

Hands-on: break it on purpose
=============================

```sh
cargo run -- nope.log
```

* What does the error say? Where in `main.rs` does it come from?

<!-- pause -->

Docker or Linux only: watch the real system calls.

```sh
strace -e trace=openat,read,write ./target/debug/log-explorer sample-logs/app.log
```

* Find the `openat` that opens `app.log`. What number does it return?
* That number is the **file descriptor**.

<!-- end_slide -->
