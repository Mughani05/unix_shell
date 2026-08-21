# Phase 3 — The REPL: Read and Parse

**Time:** ~1 week  
**Goal:** Shell prints a prompt, reads input with `getline`, tokenizes with `strtok`, prints tokens.

## Checklist

- [ ] Read [Stephen Brennan — Write a Shell in C](https://brennan.io/2015/01/16/write-a-shell-in-c/) (intro + basic loop)
- [ ] Read `man 3 getline` and `man 3 strtok`
- [ ] Implement infinite loop in `src/main.c`
- [ ] Implement read with `getline` (handle EOF / Ctrl-D)
- [ ] Implement parse with `strtok` into NULL-terminated `char **` array
- [ ] Milestone: `ls -l /tmp` prints tokens; empty line doesn't crash
- [ ] `make debug && ./mysh` — ASan reports no leaks on exit
- [ ] `git tag phase-3-repl`
- [ ] Answer knowledge checks in `LEARNING_LOG.md`

## Reference architecture

Read Brennan's tutorial, then **close the tab** and implement from memory.

Reference code (compare after, never copy-paste): [brenns10/lsh](https://github.com/brenns10/lsh/)

## What to build in `src/main.c`

### 1. The loop

```c
while (1) {
    printf("mysh> ");
    // read line
    // parse into tokens
    // execute (stub for now — just print tokens)
    // free line and token array
}
```

### 2. Read — `getline(3)`

```c
char *line = NULL;
size_t len = 0;
ssize_t nread = getline(&line, &len, stdin);
```

| Return value | Meaning | Action |
|--------------|---------|--------|
| `-1` | EOF (Ctrl-D) or error | Free `line`, exit shell cleanly |
| `>= 0` | Bytes read (includes `\n`) | Continue to parse |

**Why not `gets()`?** Unbounded write into a fixed buffer — removed from C11 because it's a security vulnerability.

### 3. Parse — `strtok(3)`

Split on `" \t\r\n"` into a dynamically-grown array:

```c
char **tokens;  // NULL-terminated array of char*
// Use realloc to grow as you find tokens
// Last element must be NULL (required by execvp later)
```

**Critical:** `strtok` writes `'\0'` into your line buffer. Tokens are pointers *into* `line`, not separate allocations. Do not `free` individual tokens.

### 4. Execute stub (Phase 3 only)

For now, just print each token:

```c
for (int i = 0; tokens[i] != NULL; i++)
    printf("  token: %s\n", tokens[i]);
```

You'll replace this with real execution in Phase 4.

## Build and test

```bash
make debug
./mysh
```

Test cases:

| Input | Expected |
|-------|----------|
| `ls -l /tmp` | Prints `ls`, `-l`, `/tmp` as tokens |
| *(empty line)* | Returns to prompt, no crash |
| *(Ctrl-D)* | Exits cleanly |
| `   hello   world   ` | Prints `hello`, `world` (whitespace trimmed) |

Memory check:

```bash
make debug
./mysh
# Type a few commands, then Ctrl-D
# ASan should report: no leaks
```

## Common bugs

| Bug | Symptom | Fix |
|-----|---------|-----|
| Forget to free `line` | ASan leak on every iteration | `free(line); line = NULL;` |
| Free tokens individually | Double-free or invalid free | Only free the `tokens` array itself, not each string |
| Tokenize string literal | Segfault | `strtok` needs writable memory — use `getline` buffer |
| Forget NULL terminator | Undefined behavior later | `tokens[count] = NULL` |

## Knowledge checks

1. **Where do `getline`'s bytes live and who frees them?**
2. **Why do the tokens not need their own `malloc`?**
3. **What's the bug if you `free(line)` before you're done using the tokens?**

## Next phase

When the REPL loop works with no leaks, move to [Phase 4 — Execute](phase-4-exec.md).
