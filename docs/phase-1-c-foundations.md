# Phase 1 — C Foundations

**Time:** 2–5 weeks (from zero)  
**Goal:** Master pointers, dynamic memory, and strings — the primitives your shell is built on.

## Checklist

- [ ] Complete CS50x Weeks 1–5 **or** Beej's Guide (pointers, malloc, strings chapters)
- [ ] Read [Stanford Pointers and Memory (PDF)](http://cslibrary.stanford.edu/102/)
- [ ] Watch [Binky pointer video](http://cslibrary.stanford.edu/104/)
- [ ] Complete all 4 warm-up programs in `experiments/phase1/`
- [ ] Run tokenizer with `-fsanitize=address`; trigger a deliberate bug
- [ ] Learn 5 lldb commands: `lldb`, `b main`, `run`, `next`, `print`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Learning tracks

### Track A — CS50x (recommended for true zero)

[CS50x](https://cs50.harvard.edu/x/) Weeks 1–5:

| Week | Topics |
|------|--------|
| 1 | C basics, variables, functions, loops |
| 2 | Arrays, strings, command-line args |
| 3 | Algorithms, recursion |
| 4 | Memory, pointers, malloc/free |
| 5 | Data structures, hash tables |

### Track B — Beej's Guide (faster if you've programmed before)

[Beej's Guide to C](https://beej.us/guide/bgc/html/) — focus on:

- Variables, functions, control flow
- Pointers and arrays
- Strings
- `malloc`, `free`, `realloc`
- File I/O (preview for Phase 6)

## Concepts you must master

### Pointers

```c
char *p;        // p holds an address; *p is the char at that address
char s[] = "hi"; // s is an array on the stack
char *t = "hi";  // t points to a string literal (read-only!)
char **argv;     // pointer to pointer — your shell's token array type
```

### Dynamic memory

```c
char *buf = malloc(64);   // allocate
buf = realloc(buf, 128);  // grow (may move)
free(buf);                // release
buf = NULL;               // good habit after free
```

### Strings

There is no string type in C — only `char` arrays ending in `'\0'`.

| Function | Purpose | Man page |
|----------|---------|----------|
| `strlen(s)` | Length of string | `man 3 strlen` |
| `strcmp(a, b)` | Compare (0 = equal) | `man 3 strcmp` |
| `strtok(s, delim)` | Split string (mutates!) | `man 3 strtok` |
| `strdup(s)` | Duplicate string | `man 3 strdup` |

### The argv model

```c
int main(int argc, char **argv) {
    // argv[0] = program name
    // argv[1..argc-1] = arguments
    // argv[argc] == NULL  (implicit)
}
```

Your shell's parser builds exactly this structure for `execvp`.

## Warm-up programs

Write these yourself in [`experiments/phase1/`](../experiments/phase1/). Each has a README with requirements — **no solutions provided**.

| # | Program | File | Skills |
|---|---------|------|--------|
| 1 | Args in reverse | `01_args_reverse.c` | `argc`, `argv`, loops |
| 2 | Dynamic int array | `02_dynamic_array.c` | `malloc`, `realloc`, `free` |
| 3 | Tokenizer | `03_tokenizer.c` | `strtok`, printing tokens |
| 4 | Own strlen/strcmp | `04_my_string.c` | pointer arithmetic |

Build any experiment:

```bash
cd experiments/phase1
cc -Wall -Wextra -g -o 03_tokenizer 03_tokenizer.c
./03_tokenizer
```

Build with ASan (experiment #3):

```bash
cc -Wall -Wextra -g -fsanitize=address -o 03_tokenizer 03_tokenizer.c
./03_tokenizer
# Then deliberately double-free or read past array end — watch ASan report it
```

## Debugger quick start

```bash
lldb ./03_tokenizer
(lldb) b main
(lldb) run
(lldb) next          # step over
(lldb) print argv[0] # inspect variable
(lldb) quit
```

Reference: [LLDB command map](https://lldb.llvm.org/use/map.html)

## Knowledge checks

1. **Why does `strtok` return different results on repeated calls with `NULL`?**
2. **What happens if you `free` a pointer twice?**
3. **Why must the array you pass to `execvp` end with `NULL`?**

## Next phase

When all 4 warm-up programs work and you can explain pointers without hesitation, move to [Phase 2 — OS Processes](phase-2-os-processes.md).
