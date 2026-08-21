# Phase 7 — Pipes: The Boss Level

**Time:** 1–2 weeks  
**Goal:** Chain commands with `|` — `ls | wc -l`, multi-stage pipelines, no hangs.

## Checklist

- [ ] Read [pipe(2)](https://man7.org/linux/man-pages/man2/pipe.2.html) and [pipe(7)](https://man7.org/linux/man-pages/man7/pipe.7.html)
- [ ] Step 1: Implement exactly one pipe (two commands)
- [ ] Step 2: Generalize to N-stage pipelines
- [ ] Strict fd hygiene — close every unused pipe fd in every process
- [ ] Milestone tests pass (including `yes | head -1`)
- [ ] `git tag phase-7-pipes`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## What a pipe is

`ls | wc -l` means:

1. Two children run **concurrently**
2. Child 1's stdout → kernel pipe buffer → Child 2's stdin
3. Parent waits for both

```mermaid
flowchart LR
    subgraph child1 [Child1_ls]
        lsOut["stdout fd 1"]
    end
    subgraph pipeBuf [Kernel_pipe]
        wEnd["write fd[1]"] --> rEnd["read fd[0]"]
    end
    subgraph child2 [Child2_wc]
        wcIn["stdin fd 0"]
    end
    lsOut -->|"dup2 fd[1] 1"| wEnd
    rEnd -->|"dup2 fd[0] 0"| wcIn
```

## Step 1 — One pipe, two commands

Parser must split on `|` into command segments. Each segment gets its own token array.

```c
// "ls -l | wc -l" → two command arrays:
// cmd1 = ["ls", "-l", NULL]
// cmd2 = ["wc", "-l", NULL]
```

Execution sequence:

1. `pipe(fd)` in parent **before** any fork
2. Fork child 1 → `dup2(fd[1], STDOUT_FILENO)` → close both pipe fds → exec
3. Fork child 2 → `dup2(fd[0], STDIN_FILENO)` → close both pipe fds → exec
4. Parent closes both pipe fds
5. Parent `waitpid` for both children

## Step 2 — N-stage pipelines

For `a | b | c | d` (3 pipes, 4 commands):

- Create a fresh pipe for each boundary
- Loop: fork each command, wire stdin from previous pipe's read end, stdout to next pipe's write end
- First command: stdin stays default (terminal)
- Last command: stdout stays default (terminal)
- Parent closes ALL pipe fds after all forks

## The golden rule of fd hygiene

**Every pipe fd must be closed in every process that isn't actively using it — parent included.**

Why pipelines hang:

- Fork duplicates all open fds
- Reader gets EOF only when **all** copies of the write end are closed
- A forgotten copy in the parent (or a sibling) → `wc` waits forever

Debug fd leaks inside your shell:

```bash
ls -l /dev/fd/
```

## Milestone tests

```bash
make debug && ./mysh
```

| Test | Expected |
|------|----------|
| `ls \| wc -l` | Matches bash output |
| `echo hello \| wc -c` | `6` (includes newline) |
| `cat file \| grep x \| sort \| uniq -c` | Multi-stage works |
| `yes \| head -1` | Terminates (SIGPIPE kills `yes`) |
| Nothing hangs | All pipelines complete |
| No zombies | `ps aux \| grep Z` clean after |

Compare with bash:

```bash
bash -c 'ls | wc -l'
# Run same in mysh — numbers should match
```

## SIGPIPE note

When `head -1` closes its stdin after reading one line, `yes`'s next write to the pipe gets **SIGPIPE** and dies. This is correct behavior — it proves your fd hygiene works.

## Knowledge checks

1. **Why must the pipe exist before the fork?**
2. **Trace every copy of `fd[1]` after two forks — how many, who closes each?**
3. **Why does the parent close its pipe ends before waiting?**
4. **What kills `yes` in `yes | head -1`?**

## Next phase

When all pipeline tests pass, move to [Phase 8 — Hardening and Mastery](phase-8-mastery.md).
