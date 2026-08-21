# Phase 8 — Hardening, Linux, and Mastery

**Time:** 1–2 weeks (open-ended)  
**Goal:** Robust shell, memory-clean, tested on Linux, documented architecture.

## Checklist

### Signals
- [ ] Read [signal(7)](https://man7.org/linux/man-pages/man7/signal.7.html)
- [ ] Implement SIGINT handler with `sigaction(2)` — Ctrl-C kills foreground child, not shell
- [ ] (Stretch) SIGCHLD handler for zombie reaping

### Background jobs (stretch)
- [ ] Trailing `&` skips wait
- [ ] `waitpid(-1, &st, WNOHANG)` before each prompt

### Parser improvements (stretch, in order of difficulty)
- [ ] Quoting: `echo "hello world"` as one token
- [ ] `$VAR` expansion with `getenv`
- [ ] Command history with [linenoise](https://github.com/antirez/linenoise)
- [ ] Prompt showing cwd with `getcwd`

### Memory correctness
- [ ] ASan: full session with zero errors (`make debug`)
- [ ] macOS: `leaks --atExit -- ./mysh` on release build
- [ ] Linux Docker: `valgrind --leak-check=full ./mysh`

### Debugging payoff
- [ ] Docker: `strace -f ./mysh`, run `ls | wc -l`, read your own syscalls

### Automated tests
- [ ] Run `./scripts/run-tests.sh` — all tests pass
- [ ] (Optional) Adapt [OSTEP processes-shell tests](https://github.com/remzi-arpacidusseau/ostep-projects/tree/master/processes-shell)

### Documentation
- [ ] Update README with your architecture explanation
- [ ] `git tag phase-8-mastery`

---

## Signals — make Ctrl-C behave

Right now Ctrl-C sends SIGINT to the entire **process group**, killing your shell.

Real shells:

1. Install a SIGINT handler with `sigaction(2)` (not legacy `signal()`)
2. Track the foreground child's PID
3. On SIGINT, forward the signal to the child only

Read: [sigaction(2)](https://man7.org/linux/man-pages/man2/sigaction.2.html)

## Background jobs (stretch)

Trailing `&` means "don't wait":

```bash
sleep 100 &
# Shell returns prompt immediately
```

Implementation:

- Skip `waitpid` for background commands
- Before each prompt: `waitpid(-1, &st, WNOHANG)` to reap finished background children

## Memory testing

### macOS — AddressSanitizer (primary)

```bash
make debug
./mysh
# Run every feature: builtins, redirect, pipes, exit
# ASan must report zero errors
```

### macOS — leaks tool (release build)

```bash
make clean && make
leaks --atExit -- ./mysh
# Ignore system library false positives on Apple Silicon
```

### Linux — valgrind (in Docker)

```bash
docker run -it --rm -v "$PWD":/work -w /work ubuntu bash
apt update && apt install -y gcc make valgrind
make clean && make
echo -e "ls\nexit" | valgrind --leak-check=full ./mysh
```

## strace — see your syscalls

In Docker:

```bash
apt install -y strace
echo -e "ls | wc -l\nexit" | strace -f ./mysh 2>&1 | less
```

You should see your own `pipe`, `fork`, `dup2`, `execve`, `wait4` calls — strace output reads like your code.

## Automated tests

```bash
chmod +x scripts/run-tests.sh
./scripts/run-tests.sh
```

Tests compare your shell's output against bash. Fix failures one at a time.

For the full OSTEP test suite:

```bash
git clone https://github.com/remzi-arpacidusseau/ostep-projects.git /tmp/ostep-projects
# Read /tmp/ostep-projects/processes-shell/README
# Adapt test harness or rename your binary to 'wish'
```

## Read the masters

| Resource | Why |
|----------|-----|
| [AOSA — Bash chapter](https://aosabook.org/en/v1/bash.html) | How bash's maintainer thinks about shell design |
| [POSIX shell grammar](https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html) | How real shell parsing compares to your strtok parser |
| [TLPI](https://man7.org/tlpi/) ch. 24–27, 44 | The definitive reference on processes and pipes |

## Teach it back

Update `README.md` explaining:

1. The REPL loop architecture
2. Why fork/exec are separate (the I/O rewiring gap)
3. How file descriptors work (fd table, dup2)
4. Pipe fd hygiene (why pipelines hang)
5. Built-ins vs external commands

If a section is hard to write, that's the concept you haven't finished learning.

## You did it

When tests pass, memory is clean, and you can explain every design decision — you understand processes at a level most programmers never reach. Tag it:

```bash
git tag phase-8-mastery
git log --oneline --decorate
```
