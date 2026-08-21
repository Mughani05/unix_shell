# Your Shell Source Code

**You write all code in this directory.** Nothing here is a finished implementation.

## Phase progression

| Phase | Files | What to implement |
|-------|-------|-------------------|
| 3–4 | `main.c` only | REPL loop, getline, strtok, fork-exec-wait |
| 5+ | Split into modules | See file list below |

## Phase 3–4: start here

Edit [`main.c`](main.c) following [docs/phase-3-repl.md](../docs/phase-3-repl.md).

Keep everything in one file until Phase 5.

## Phase 5+: module layout

When you split your shell, create:

| File | Responsibility |
|------|----------------|
| `mysh.h` | Shared declarations, constants (`PROMPT`, etc.) |
| `main.c` | Entry point, REPL loop |
| `parser.c` | `read_line()`, `split_line()`, free helpers |
| `exec.c` | External command launch, redirection, pipes |
| `builtins.c` | `cd`, `exit`, `help` + dispatch table |

The Makefile auto-switches to multi-file build when `parser.c` exists.

## Build

```bash
make          # from repo root
make debug    # with AddressSanitizer
./mysh
```

## Reference (read, don't copy)

- [Stephen Brennan — Write a Shell in C](https://brennan.io/2015/01/16/write-a-shell-in-c/)
- [brenns10/lsh reference code](https://github.com/brenns10/lsh/)
