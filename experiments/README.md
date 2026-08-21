# Experiments

Throwaway C programs for learning — not part of the final shell.

| Directory | Phase | Purpose |
|-----------|-------|---------|
| [`phase1/`](phase1/) | 1 | C foundations: pointers, malloc, strings, strtok |
| [`phase2/`](phase2/) | 2 | Process API: fork, zombie, orphan, exec demos |

Each experiment has a `.c` stub with requirements in comments. **You write the implementations.**

Build any experiment:

```bash
cd experiments/phase1
cc -Wall -Wextra -g -o 01_args_reverse 01_args_reverse.c
./01_args_reverse hello world
```

See the phase guides in [`docs/`](../docs/) for full instructions.
