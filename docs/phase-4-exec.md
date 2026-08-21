# Phase 4 — Execute: fork, exec, wait

**Time:** ~1 week  
**Goal:** Run real external commands (`ls`, `date`, `cat`) via fork-exec-wait. No zombies.

## Checklist

- [ ] Read Brennan's "How shells start processes" section
- [ ] Read `man 2 fork`, `man 3 execvp`, `man 2 waitpid`, `man 3 perror`
- [ ] Implement fork in child/parent branches
- [ ] Child calls `execvp`; exits immediately if exec fails
- [ ] Parent calls `waitpid` before next prompt
- [ ] Error handling: bogus command prints `perror` message
- [ ] Verify: 20 commands, `ps aux | grep Z` shows no zombies
- [ ] `git tag phase-4-exec`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## The pattern

Replace your Phase 3 execute stub with:

```mermaid
flowchart TD
    A[tokens ready] --> B{tokens[0] NULL?}
    B -->|yes| Done[return to prompt]
    B -->|no| C[fork]
    C -->|pid == 0| D[child: execvp]
    C -->|pid > 0| E[parent: waitpid]
    C -->|pid == -1| F[perror fork, return]
    D -->|exec fails| G[perror + exit 1]
    D -->|exec succeeds| H[never returns]
    E --> Done
```

## Implementation guide

### Fork

```c
pid_t pid = fork();
if (pid == 0) {
    // --- CHILD ---
} else if (pid > 0) {
    // --- PARENT ---
} else {
    perror("mysh: fork");
}
```

### Exec (child only)

```c
if (execvp(tokens[0], tokens) == -1) {
    perror(tokens[0]);
    exit(EXIT_FAILURE);  // CRITICAL: child must exit, not return to shell loop
}
// If execvp succeeds, this line never runs
```

**Classic bug:** If exec fails and the child *returns* to the shell loop instead of exiting, you get a shell inside your shell. Type `exit` twice to reproduce, then fix.

### Wait (parent only)

```c
int status;
if (waitpid(pid, &status, 0) == -1) {
    perror("mysh: waitpid");
}
// Optional: inspect status with WIFEXITED(status) / WEXITSTATUS(status)
```

Without `waitpid`: every command leaves a zombie, and the prompt may print before command output finishes.

## Build and test

```bash
make debug
./mysh
```

| Test | Expected |
|------|----------|
| `ls -l /tmp` | Directory listing |
| `date` | Current date/time |
| `cat README.md` | File contents |
| `wrongcmd` | Error message, return to prompt |
| Run 20 commands | `ps aux \| grep Z` — no zombies |
| Prompt timing | Prompt never appears before command output |

## Zombie verification

In a second terminal while your shell runs commands:

```bash
watch -n 1 'ps aux | grep -E "Z|<defunct>" | grep -v grep'
# Or on macOS without watch:
while true; do ps aux | grep Z | grep -v grep; sleep 1; done
```

## Knowledge checks

1. **In which process does `execvp` run and what happens to that process's memory?**
2. **Why must the child `exit` if exec fails?**
3. **What would happen with `wait()` omitted — where does the zombie's accounting live?**

## Next phase

When external commands work reliably with no zombies, move to [Phase 5 — Built-ins](phase-5-builtins.md).
