# Phase 2 Experiments — Process API

Write these four programs yourself. Run each in one terminal and observe with `ps aux` in a second terminal.

## Build any experiment

```bash
cc -Wall -Wextra -g -o 01_fork_demo 01_fork_demo.c
./01_fork_demo
```

## Programs

| File | What to observe |
|------|-----------------|
| `01_fork_demo.c` | Parent/child PIDs; output interleaves randomly |
| `02_zombie.c` | Child shows `Z` state in `ps aux` for 30 seconds |
| `03_orphan.c` | Child reparented when parent exits immediately |
| `04_exec_demo.c` | Code after `execvp` never executes |

## Observing processes

```bash
# Terminal 2 while experiment runs:
ps aux | grep -E "fork|zombie|orphan|exec"
ps -o pid,ppid,stat,command -p <pid>
```

See [docs/phase-2-os-processes.md](../../docs/phase-2-os-processes.md) for full guidance.
