# Phase 1 Experiments — C Foundations

Write these four programs yourself. Each file contains a stub with requirements in comments — **implement the logic yourself**.

## Build any experiment

```bash
cc -Wall -Wextra -g -o 01_args_reverse 01_args_reverse.c
./01_args_reverse hello world
```

With AddressSanitizer:

```bash
cc -Wall -Wextra -g -fsanitize=address -o 03_tokenizer 03_tokenizer.c
./03_tokenizer
```

## Programs

| File | Requirement |
|------|-------------|
| `01_args_reverse.c` | Print `argv` arguments in reverse order |
| `02_dynamic_array.c` | Grow an int array with `realloc`, print all values |
| `03_tokenizer.c` | Split a hardcoded string on spaces with `strtok` |
| `04_my_string.c` | Implement `my_strlen` and `my_strcmp` from scratch |

See [docs/phase-1-c-foundations.md](../../docs/phase-1-c-foundations.md) for full guidance.
