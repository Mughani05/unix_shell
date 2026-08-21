# Phase 2 — How the OS Runs Programs

**Time:** ~1 week  
**Goal:** Understand fork, exec, wait — *why* the shell works before you build it.

## Checklist

- [ ] Read [OSTEP Chapter 4 — The Process](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-intro.pdf)
- [ ] Read [OSTEP Chapter 5 — Process API](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-api.pdf) (especially §5.4)
- [ ] Read man pages: [fork(2)](https://man7.org/linux/man-pages/man2/fork.2.html), [exec(3)](https://man7.org/linux/man-pages/man3/exec.3.html), [wait(2)](https://man7.org/linux/man-pages/man2/wait.2.html)
- [ ] Complete OSTEP `cpu-api` homework (optional but valuable)
- [ ] Write all 4 experiments in `experiments/phase2/`
- [ ] Observe zombie state with `ps aux | grep Z`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Required reading

### OSTEP Chapter 4 — The Abstraction: The Process

Key concepts:

- A **process** is a running program (code + data + heap + stack + registers)
- Process states: Running, Ready, Blocked
- Process Control Block (PCB) — kernel's bookkeeping for each process

### OSTEP Chapter 5 — Interlude: Process API

This is the most important chapter for your shell.

| System call | Who calls it | What it does |
|-------------|--------------|--------------|
| `fork()` | Shell (parent) | Duplicates the process; returns 0 in child, child PID in parent |
| `execvp()` | Child | Replaces child's memory with a new program |
| `waitpid()` | Shell (parent) | Blocks until child exits; reaps zombie |

**Section 5.4 — "Why? Motivating The API"** explains that fork and exec are *separate* so the shell can rewire I/O (redirection, pipes) in the gap between them. This is the architectural key to Phases 6 and 7.

## The fork-exec-wait pattern

```mermaid
sequenceDiagram
    participant Shell as Shell_Parent
    participant Child as Child_Process
    participant Kernel as OS_Kernel

    Shell->>Kernel: fork()
    Kernel-->>Shell: returns child_pid
    Kernel-->>Child: returns 0
    Child->>Kernel: execvp("ls", argv)
    Note over Child: memory replaced by ls binary
    Child->>Kernel: ls runs, then exits
    Shell->>Kernel: waitpid(child_pid)
    Kernel-->>Shell: child exited, zombie reaped
    Shell->>Shell: print next prompt
```

## Experiments

Write these in [`experiments/phase2/`](../experiments/phase2/). Each README describes what to observe.

| # | Experiment | File | What you'll see |
|---|------------|------|-----------------|
| 1 | Fork demo | `01_fork_demo.c` | Parent and child print PIDs; output interleaves randomly |
| 2 | Zombie maker | `02_zombie.c` | Child becomes `<defunct>` in `ps aux` for 30 seconds |
| 3 | Orphan maker | `03_orphan.c` | Child reparented to PID 1 (launchd on macOS) |
| 4 | Exec demo | `04_exec_demo.c` | Code after `execvp` never runs |

### How to observe processes

Open a **second terminal** while experiments run:

```bash
ps aux | grep Z          # find zombies (state column shows Z)
ps -o pid,ppid,stat,command -p <pid>   # inspect one process
```

For the zombie experiment, run `02_zombie` in terminal 1, then quickly in terminal 2:

```bash
ps aux | grep 02_zombie
# Look for state 'Z' or '<defunct>'
```

## OSTEP homework (optional)

Clone and work through:

```bash
git clone https://github.com/remzi-arpacidusseau/ostep-homework.git
cd ostep-homework/cpu-api
# Read README, complete the puzzles
```

## Knowledge checks

1. **Why does `fork` return twice?** (Hint: there's one process before fork, two after.)
2. **What exactly is a zombie and why does the kernel keep it around?**
3. **If `exec` succeeds, why can no code after it run?**
4. **Why are `fork` and `exec` separate calls instead of one `spawn` call?**

## Next phase

When you can draw the fork-exec-wait sequence from memory and explain why zombies exist, move to [Phase 3 — The REPL](phase-3-repl.md).
