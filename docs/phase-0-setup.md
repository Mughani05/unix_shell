# Phase 0 — Environment Setup

**Time:** ~1 day  
**Goal:** Compiler, man pages, terminal fluency, and verification script all working.

## Checklist

- [ ] Run `xcode-select --install` if `cc` is missing
- [ ] Confirm `cc -Wall -Wextra -g` compiles a hello-world program
- [ ] Read `man 2 fork` and `man 3 strtok` — note section numbers
- [ ] Bookmark [man7.org](https://man7.org/linux/man-pages/)
- [ ] Complete [Missing Semester](https://missing.csail.mit.edu/) lessons 1–2
- [ ] Run `./scripts/check-env.sh` — all checks pass
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Tasks

### 1. Install the compiler

```bash
xcode-select --install   # if needed
cc --version
```

On macOS, `cc` and `gcc` both invoke clang. Use either.

### 2. Adopt compile flags

From day one, never compile without:

```bash
cc -Wall -Wextra -g -o myprogram myprogram.c
```

For debug builds (memory error detection):

```bash
cc -Wall -Wextra -g -fsanitize=address -fno-omit-frame-pointer -o myprogram myprogram.c
```

AddressSanitizer replaces valgrind on macOS (valgrind does not run natively on Apple Silicon).

### 3. Learn man page sections

| Section | Contains | Example |
|---------|----------|---------|
| 1 | User commands | `man 1 ls` |
| 2 | System calls (kernel) | `man 2 fork` |
| 3 | Library functions (libc) | `man 3 strtok` |
| 7 | Overviews / conventions | `man 7 signal` |

Run locally: `man 2 fork`  
Online (Linux, richer): https://man7.org/linux/man-pages/man2/fork.2.html

### 4. Terminal fluency

Work through [MIT Missing Semester](https://missing.csail.mit.edu/):

- **Lesson 1:** Shell basics — navigation, pipes, redirection as a *user*
- **Lesson 2:** Shell tools — grep, find, xargs

You're about to build the tool you use every day. Knowing it as a user makes every design decision obvious.

### 5. Verify setup

```bash
chmod +x scripts/check-env.sh
./scripts/check-env.sh
```

### 6. Optional — Linux sandbox (for Phase 8)

```bash
docker run -it --rm -v "$PWD":/work -w /work ubuntu bash
apt update && apt install -y gcc make valgrind strace
```

## Knowledge checks

Answer in `LEARNING_LOG.md` in your own words:

1. **What's the difference between `man 1 printf` and `man 3 printf`?**
   - Hint: one documents the shell command, one documents the C library function.

2. **Why do both exist?**
   - Hint: same name, different interfaces — CLI vs. `#include <stdio.h>`.

## Next phase

When `./scripts/check-env.sh` passes and you can navigate the terminal comfortably, move to [Phase 1 — C Foundations](phase-1-c-foundations.md).
