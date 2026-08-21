# Phase 5 — Built-ins: cd, exit, help

**Time:** 2–3 days  
**Goal:** Intercept `cd`, `exit`, and `help` before forking. Split code into modules. Add Makefile.

## Checklist

- [ ] Read Brennan's built-in dispatch section
- [ ] Read `man 2 chdir`
- [ ] Refactor: split `src/main.c` into `main.c`, `parser.c`, `exec.c`, `builtins.c`, `mysh.h`
- [ ] Implement `cd` with `chdir` (no arg → `$HOME`)
- [ ] Implement `exit` (leave shell cleanly)
- [ ] Implement `help` (print available commands)
- [ ] Built-in dispatch via function pointer table
- [ ] `make` and `make debug` both work
- [ ] Milestone tests pass (see below)
- [ ] `git tag phase-5-builtins`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Why built-ins exist

`cd` changes the **current working directory** — per-process state stored in the kernel. If you fork and the child calls `chdir("/tmp")`, only the child's cwd changes. The child exits, and the parent shell's cwd is untouched.

**Rule:** Any command that must mutate the shell's own state cannot be forked.

| Command | Why built-in |
|---------|--------------|
| `cd` | Changes shell's cwd |
| `exit` | Terminates the shell process |
| `export` | Changes shell's environment (stretch) |
| `help` | Runs shell code directly |

## Module layout

Create these files (you write the implementations):

```
src/
├── mysh.h       # shared declarations, constants (PROMPT, etc.)
├── main.c       # entry point, REPL loop
├── parser.c     # read_line(), split_line()
├── exec.c       # launch external commands (fork-exec-wait)
└── builtins.c   # cd, exit, help + dispatch table
```

The Makefile auto-detects multi-file layout when `src/parser.c` exists.

### Suggested `mysh.h` contents

Declare functions each module exports:

- `char *read_line(void)`
- `char **split_line(char *line)` (+ a free function for the token array)
- `int execute(char **args)` — dispatches built-in or launches process
- Built-in handlers: `builtin_cd`, `builtin_exit`, `builtin_help`

### Dispatch table pattern

Study Brennan's design — parallel arrays of names and function pointers:

```c
// Conceptual structure (you implement this):
// char *builtin_names[] = { "cd", "exit", "help", NULL };
// int (*builtin_funcs[])(char **) = { &builtin_cd, &builtin_exit, &builtin_help, NULL };
// Loop: if strcmp(args[0], name) == 0, call func(args)
```

## Implementing `cd`

```c
// man 2 chdir
// No argument → chdir(getenv("HOME"))
// With argument → chdir(args[1])
// On failure → perror("mysh: cd")
// Return 1 to continue shell loop
```

## Milestone tests

```bash
make debug && ./mysh
```

| Test | Expected |
|------|----------|
| `cd /tmp` then `pwd` | `/tmp` |
| `cd` (no arg) | Goes to `$HOME` |
| `cd /nonexistent` | Error message, shell continues |
| `help` | Lists built-in commands |
| `exit` | Shell terminates |
| `ls` | Still works (external command) |

## Knowledge checks

1. **Why is `cd` a built-in but `ls` not?**
2. **What other commands must be built-ins in real shells?** (Think: `export`, `ulimit`, `alias`)
3. **Why does `exit` have to be a built-in?**

## Next phase

When built-ins work and code is split into modules, move to [Phase 6 — Redirection](phase-6-redirection.md).
