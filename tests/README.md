# Test Suite (Phase 8)

Automated tests live in [`scripts/run-tests.sh`](../scripts/run-tests.sh).

## Run tests

```bash
make
chmod +x scripts/run-tests.sh
./scripts/run-tests.sh
```

Tests pipe commands into `./mysh` and compare output against `bash`.

## Manual test checklist

Use this when automated tests aren't enough:

### Phase 3 — REPL
- [ ] Prompt displays
- [ ] Empty line doesn't crash
- [ ] Ctrl-D exits cleanly
- [ ] Tokens printed for `ls -l /tmp`

### Phase 4 — Execution
- [ ] `ls`, `date`, `cat` work
- [ ] Bogus command prints error
- [ ] No zombies after 20 commands

### Phase 5 — Built-ins
- [ ] `cd /tmp` + `pwd` → `/tmp`
- [ ] `cd` alone → `$HOME`
- [ ] `exit` terminates shell

### Phase 6 — Redirection
- [ ] `ls > out.txt` creates file
- [ ] `wc -l < out.txt` works
- [ ] `echo hi >> log.txt` appends

### Phase 7 — Pipes
- [ ] `ls | wc -l` matches bash
- [ ] `yes | head -1` terminates
- [ ] Multi-stage pipeline works

## OSTEP full test suite (optional)

```bash
git clone https://github.com/remzi-arpacidusseau/ostep-projects.git /tmp/ostep-projects
# See /tmp/ostep-projects/processes-shell/README
```
