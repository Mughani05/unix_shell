# unix_shell

Build a UNIX shell from scratch in C — fork, exec, wait, pipes, redirection, and built-ins.

**This repo is a learning project.** You write every line of shell code yourself. The roadmap, phase guides, and experiment scaffolding are here to teach you; they are not a finished implementation.

## Start here

1. Read **[ROADMAP.md](ROADMAP.md)** — the full mastery roadmap with phase checklist
2. Run **`./scripts/check-env.sh`** — verify your compiler and tools (Phase 0)
3. Keep a session log in **[LEARNING_LOG.md](LEARNING_LOG.md)**
4. Follow the phase guides in **[docs/](docs/)** in order

## Project structure

```
unix_shell/
├── ROADMAP.md              # Full learning roadmap + checklist
├── LEARNING_LOG.md         # Your session notes
├── Makefile                # make / make debug / make clean
├── src/                    # Your shell code (you write this)
├── experiments/            # Throwaway learning programs (Phases 1–2)
├── docs/                   # Per-phase guides with milestones
├── scripts/
│   ├── check-env.sh        # Phase 0 environment check
│   └── run-tests.sh        # Phase 8 test harness
└── tests/                  # Test cases (Phase 8)
```

## Build (once you have code in src/)

```bash
make          # release build → ./mysh
make debug    # ASan build for memory checking
make clean    # remove artifacts
```

## Phases at a glance

| Phase | Goal | Your code location |
|-------|------|--------------------|
| 0 | Environment setup | `scripts/check-env.sh` |
| 1 | C foundations | `experiments/phase1/` |
| 2 | Process API theory | `experiments/phase2/` |
| 3 | REPL (read + parse) | `src/main.c` |
| 4 | fork-exec-wait | `src/main.c` |
| 5 | Built-ins (cd, exit) | split into `src/*.c` |
| 6 | Redirection (`>`, `<`) | `src/exec.c` |
| 7 | Pipes (`\|`) | `src/exec.c` |
| 8 | Hardening + tests | `scripts/run-tests.sh` |

Tag each completed phase: `git tag phase-3-repl`, etc.

## Core resources

- [Stephen Brennan — Write a Shell in C](https://brennan.io/2015/01/16/write-a-shell-in-c/)
- [OSTEP Chapter 5 — Process API](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-api.pdf)
- [man7.org Linux man pages](https://man7.org/linux/man-pages/)

See [ROADMAP.md](ROADMAP.md) for the complete bookmark list.
