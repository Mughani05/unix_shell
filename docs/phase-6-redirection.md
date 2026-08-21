# Phase 6 — Redirection and File Descriptors

**Time:** ~1 week  
**Goal:** Support `>`, `<`, `>>` by rewiring file descriptors in the child before exec.

## Checklist

- [ ] Read [OSTEP Chapter 39](https://pages.cs.wisc.edu/~remzi/OSTEP/file-intro.pdf) (file descriptors section)
- [ ] Read [Julia Evans fd comics](https://wizardzines.com/comics/)
- [ ] Read `man 2 open`, `man 2 dup2`
- [ ] Upgrade parser to detect `>`, `<`, `>>` and extract filenames
- [ ] Remove redirection tokens from argv before exec
- [ ] Apply redirection in child after fork, before exec
- [ ] Milestone tests pass
- [ ] `git tag phase-6-redirect`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Mental model

Every process starts with three file descriptors:

| FD | Name | Default |
|----|------|---------|
| 0 | stdin | keyboard |
| 1 | stdout | terminal |
| 2 | stderr | terminal |

Redirection = swapping what those slots point to **in the child, before exec**.

This happens in the fork/exec gap that OSTEP §5.4 explained — the whole reason fork and exec are separate.

## Parser upgrade

Scan tokens for redirection operators. When found:

1. Record the operator type (`>`, `<`, `>>`)
2. Record the filename (next token)
3. **Remove both tokens** from the argv array

Example: `ls -l > out.txt` must exec as `["ls", "-l", NULL]`.

Suggested data structure:

```c
typedef struct {
    char *in_file;   // for <
    char *out_file;  // for > or >>
    int append;      // 1 if >>, 0 if >
} redir_t;
```

## Implementation in child (after fork, before exec)

### Output redirection (`>`)

```c
// man 2 open — O_WRONLY | O_CREAT | O_TRUNC, mode 0644
int fd = open(filename, O_WRONLY | O_CREAT | O_TRUNC, 0644);
dup2(fd, STDOUT_FILENO);
close(fd);
```

### Append redirection (`>>`)

Same as `>`, but use `O_APPEND` instead of `O_TRUNC`.

### Input redirection (`<`)

```c
int fd = open(filename, O_RDONLY);
dup2(fd, STDIN_FILENO);
close(fd);
```

### Why `close(fd)` after `dup2`?

`dup2` makes stdout (fd 1) point to the same file as `fd`. Closing `fd` removes the extra reference; the file stays open via fd 1. The exec'd program inherits fd 1.

### Bonus: stderr redirection (`2>`)

```c
dup2(fd, STDERR_FILENO);
```

## Milestone tests

```bash
make debug && ./mysh
```

| Test | Expected |
|------|----------|
| `ls -l > out.txt` | File created with listing |
| `wc -l < out.txt` | Reads from file |
| `echo hi >> log.txt` (twice) | Two lines in log.txt |
| Shell prompt after redirect | Still works normally |
| `ls > /dev/null` | No terminal output |

Verify with real shell tools:

```bash
cat out.txt    # from another terminal, or after exiting mysh
wc -l log.txt
```

## Common bugs

| Bug | Symptom |
|-----|---------|
| Redirect in parent | Shell's own stdout goes to file |
| Forget to remove `>` from argv | `execvp` tries to run `>` as a command |
| Forget `close(fd)` | File descriptor leak |
| Redirect before fork | Shell state corrupted |

## Knowledge checks

1. **Why does redirection happen in the child and not the parent?**
2. **What does `dup2(fd, 1)` do to the fd table, exactly?**
3. **Why does the file stay open for the program even after you `close(fd)`?**
4. **What survives exec — memory or the fd table?**

## Next phase

When redirection works for all three operators, move to [Phase 7 — Pipes](phase-7-pipes.md).
