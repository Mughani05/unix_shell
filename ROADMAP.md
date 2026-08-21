# UNIX Shell from Zero: A Mastery Roadmap

You will build a working shell in C — read a command, fork a process, exec a program, wait for it to die — and understand every line because you wrote every line. This document gives you the resources, the order to consume them, the experiments to run, and the checkpoints that prove mastery. It contains no shell code.

**Total time from absolute zero: roughly 10–14 weeks at ~10 hrs/week.** If you already know some C, Phase 1 compresses and it's more like 6–8 weeks.

## Phase Checklist

Track your progress here. Check each box when you've hit the milestone and can answer the knowledge checks.

- [ ] **Phase 0** — Environment setup (compiler, man pages, terminal fluency)
- [ ] **Phase 1** — C foundations (pointers, malloc, strings, warm-up programs)
- [ ] **Phase 2** — OS theory (OSTEP ch. 4–5, fork/zombie/orphan/exec experiments)
- [ ] **Phase 3** — REPL: getline read loop + strtok tokenizer
- [ ] **Phase 4** — fork-exec-wait: run real commands, no zombies
- [ ] **Phase 5** — Built-ins: cd, exit, help via chdir and dispatch table
- [ ] **Phase 6** — Redirection: open/dup2 for `>`, `<`, `>>`
- [ ] **Phase 7** — Pipes: single pipe, then N-stage pipelines
- [ ] **Phase 8** — Hardening: signals, tests, valgrind/strace, README write-up

**Git tags to create as you finish each phase:**

```bash
git tag phase-3-repl
git tag phase-4-exec
git tag phase-5-builtins
git tag phase-6-redirect
git tag phase-7-pipes
git tag phase-8-mastery
```

---

## How to use this roadmap

- **The learning loop for every phase:** read the theory → run tiny throwaway experiments → build the milestone into your shell → verify against a real shell → explain it out loud (Feynman technique). If you can't explain `fork()` to a rubber duck, you don't know it yet.
- **Using tutorials without cheating yourself:** for Stephen Brennan's guide, read a section, *close the tab*, implement from memory, then reopen and compare. Never copy-paste. The struggle is the learning.
- **Man pages are your primary documentation.** Before using any function, run `man 2 <name>` (system calls) or `man 3 <name>` (library functions). Read DESCRIPTION and RETURN VALUE at minimum, every time.
- **Keep a [`LEARNING_LOG.md`](LEARNING_LOG.md)** — one entry per session: what you learned, what confused you, what bug ate an hour. This is how understanding compounds.
- **Git discipline:** commit at every milestone, tag every phase. Your history becomes proof of the journey.
- **Phase guides:** each phase has a dedicated guide in [`docs/`](docs/) with experiments, milestones, and knowledge checks.

---

## Phase 0 — Environment setup (1 day)

Your Mac **is** a UNIX (macOS is POSIX-certified). Every system call in this project — `fork`, `execvp`, `waitpid`, `pipe`, `dup2`, `open`, `chdir` — works natively. Develop locally; add a Linux sandbox later for Linux-only tools.

- Install the compiler: `xcode-select --install` gives you `clang` (invoke it as `cc` or `gcc`; both are clang on macOS).
- Adopt these flags from day one and never compile without them: `-Wall -Wextra -g`. Add `-fsanitize=address` for debug builds (catches memory bugs at runtime — this replaces valgrind on macOS, where valgrind doesn't run).
- Man pages: local `man 2 fork` shows the BSD/macOS version. Bookmark [man7.org Linux man pages](https://man7.org/linux/man-pages/) for the Linux versions — richer, with examples. Learn the section convention: Section 2 = system calls (kernel), Section 3 = library functions (libc).
- Terminal fluency: work through [MIT's The Missing Semester](https://missing.csail.mit.edu/), lessons 1–2 (shell basics, shell tools). You're about to build the tool you'll be using — knowing it as a user first makes every design decision obvious.
- Optional Linux sandbox (used in Phase 8): `docker run -it --rm -v "$PWD":/work -w /work ubuntu bash`, then `apt update && apt install -y gcc make valgrind strace`. One command, real Linux.

**Verify your setup:** run `./scripts/check-env.sh`

**Knowledge check:** What's the difference between `man 1 printf`, `man 3 printf`? Why do both exist?

→ Full guide: [`docs/phase-0-setup.md`](docs/phase-0-setup.md)

---

## Phase 1 — C foundations (2–5 weeks from true zero)

You need a specific slice of C mastered cold: pointers, dynamic memory, and strings. This is where most shell bugs are born.

Pick one main track:

- **Track A — structured course (true zero, recommended):** [CS50x](https://cs50.harvard.edu/x/) Weeks 1–5 (C, arrays, algorithms, memory, data structures). World-class teaching, free, with problem sets. ~4–5 weeks.
- **Track B — book-driven (faster if you've programmed before):** [Beej's Guide to C Programming](https://beej.us/guide/bgc/html/) — free, funny, modern. Focus on: variables/functions/control flow, pointers, arrays, strings, structs, and the chapters on `malloc` and file I/O. ~2 weeks.
- Either way, finish with the classic pointer deep-dive: Stanford CS Ed Library's [Pointers and Memory (PDF)](http://cslibrary.stanford.edu/102/) and the [Binky pointer video](http://cslibrary.stanford.edu/104/). Optional reference to own: K&R, *The C Programming Language*.

What you must master, specifically (test yourself against this list):

- Pointers: what `char *p` really is, pointer arithmetic, the difference between `char *s` and `char s[]`, and what `char **argv` means (a pointer to pointers — your shell's core data structure).
- Dynamic memory: `malloc`, `free`, `realloc` (you'll use `realloc` to grow token arrays), what a leak is, what use-after-free is.
- Strings: there is no string type — only `char` arrays ending in `'\0'`. Master `strcmp` (why `== 0` means equal), `strtok` (read `man 3 strtok` — it *mutates* the input and keeps hidden state), `strdup`, `strlen`.
- The `argv` model: how `main(int argc, char **argv)` receives a NULL-terminated array of strings. Your parser's entire job is to build exactly this structure.

Warm-up programs to write yourself in [`experiments/phase1/`](experiments/phase1/):

1. Print all command-line args in reverse.
2. A dynamic array of ints that grows with `realloc` as you append.
3. Your own tokenizer: split a hardcoded string on spaces using `strtok`, print each token — this is literally your shell's parser in miniature.
4. Re-implement `strlen` and `strcmp` from scratch.

Tooling to learn now: compile experiment #3 with `-fsanitize=address` and deliberately introduce a bug (free twice, read past an array) to see how ASan reports it. Learn 5 lldb commands: `lldb ./a.out`, `b main`, `run`, `next`, `print var` ([GDB-to-LLDB command map](https://lldb.llvm.org/use/map.html); concepts in [Beej's Guide to GDB](https://beej.us/guide/bggdb/) transfer directly).

**Knowledge check:** Why does `strtok` return different results on repeated calls with `NULL`? What happens if you `free` a pointer twice? Why must the array you pass to `execvp` end with `NULL`?

→ Full guide: [`docs/phase-1-c-foundations.md`](docs/phase-1-c-foundations.md)

---

## Phase 2 — How the OS runs programs (1 week)

Theory before code. This phase is *why the shell works*.

- Read [OSTEP Chapter 4 — The Abstraction: The Process](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-intro.pdf): what a process is, process states, PCBs.
- Read [OSTEP Chapter 5 — Interlude: Process API](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-api.pdf): `fork`, `wait`, `exec`, and — critically — Section 5.4, "Why? Motivating The API," which explains that the fork/exec split exists *precisely so shells can rewire I/O between the two calls*. This one insight is the architectural key to Phases 6–7.
- Do the coding homework from the [OSTEP homework repo](https://github.com/remzi-arpacidusseau/ostep-homework/) (`cpu-api` folder) — small fork/exec puzzles that build intuition.
- Man pages to read now: [fork(2)](https://man7.org/linux/man-pages/man2/fork.2.html), [exec(3)](https://man7.org/linux/man-pages/man3/exec.3.html), [wait(2)](https://man7.org/linux/man-pages/man2/wait.2.html).

Experiments to write in [`experiments/phase2/`](experiments/phase2/) (observe with `ps aux` in a second terminal):

1. **Fork demo:** fork once, have parent and child each print their PID and `getpid()`/`getppid()`. Run it several times — notice the interleaving is nondeterministic.
2. **Zombie maker:** fork, child exits immediately, parent sleeps 30s *without* calling wait. Run `ps aux | grep Z` in another terminal and see the `Z` (zombie) state with your own eyes. Then add `wait()` and watch the zombie disappear.
3. **Orphan maker:** fork, *parent* exits immediately, child sleeps. Check the child's new parent PID — who adopted it?
4. **Exec demo:** print something, call `execvp("ls", ...)`, then print again. Observe the second print never happens — and understand why.

Optional deeper dive: CMU's 15-213 "Exceptional Control Flow" lectures (search YouTube for "15-213 Exceptional Control Flow") — the best lecture treatment of processes and signals anywhere.

**Knowledge check:** Why does `fork` return twice? What exactly is a zombie and why does the kernel keep it around? If `exec` succeeds, why can no code after it run? Why are `fork` and `exec` separate calls instead of one `spawn` call?

→ Full guide: [`docs/phase-2-os-processes.md`](docs/phase-2-os-processes.md)

---

## Phase 3 — The REPL: read and parse (1 week)

Now open your primary architectural reference: [Stephen Brennan — Write a Shell in C](https://brennan.io/2015/01/16/write-a-shell-in-c/) (reference code: [brenns10/lsh](https://github.com/brenns10/lsh/)). Read the intro and "Basic loop" sections. Remember the protocol: read, close, implement from memory.

Build in [`src/main.c`](src/main.c):

- The infinite loop: print a prompt (e.g. `mysh> `), read, parse, execute (stub), free, repeat.
- **Read** with [getline(3)](https://man7.org/linux/man-pages/man3/getline.3.html) — it allocates and resizes for you, handling arbitrary-length input safely (understand why `gets()` was so dangerous it was removed from C: unbounded write into a fixed buffer). Handle EOF: `getline` returns -1 when you press Ctrl-D — exit cleanly. Know the ergonomics: pass pointers to a `char *` and a `size_t`, and free the buffer.
- **Parse** with [strtok(3)](https://man7.org/linux/man-pages/man3/strtok.3.html): split on `" \t\r\n"` into a dynamically-grown (`realloc`) array of `char *`, terminated by `NULL` — the exact shape `execvp` will demand. Understand deeply: `strtok` writes `'\0'` bytes *into your line buffer* and returns pointers into it, so the tokens are only valid while the line lives, and you must not tokenize a string literal.

**Milestone:** shell prints a prompt, and for input `ls -l /tmp` prints tokens one per line (`ls`, `-l`, `/tmp`), loops forever, exits cleanly on Ctrl-D. Empty input doesn't crash it. ASan build reports no leaks on exit.

**Knowledge check:** Where do `getline`'s bytes live and who frees them? Why do the tokens not need their own `malloc`? What's the bug if you `free(line)` before you're done using the tokens?

→ Full guide: [`docs/phase-3-repl.md`](docs/phase-3-repl.md)

---

## Phase 4 — Execute: fork, exec, wait (1 week)

The heart of the shell — the fork-exec-wait pattern from OSTEP Chapter 5, now for real. Brennan's "How shells start processes" section is your reference.

- **Fork:** call `fork()`; branch on the return value (0 → you're the child; positive → you're the parent holding the child's PID; -1 → error, check `errno`).
- **Exec (child branch):** call [execvp(3)](https://man7.org/linux/man-pages/man3/exec.3.html) with `tokens[0]` and the token array. The `p` means it searches `$PATH` for you; the `v` means it takes a vector (your NULL-terminated array). If `execvp` *returns at all*, it failed — print an error with `perror` and `exit(EXIT_FAILURE)` immediately. **Classic bug:** forget that exit and a failed command leaves a second shell running inside your shell — type `exit` twice to feel it, then fix it.
- **Wait (parent branch):** call [waitpid(2)](https://man7.org/linux/man-pages/man2/waitpid.2.html) on the child's PID before printing the next prompt. Use the status macros `WIFEXITED`/`WEXITSTATUS` to know how the child died. Without this: prompt collides with command output, and every command leaves a zombie (run your Phase 2 `ps` check to prove it).
- Learn the error-reporting idiom: `errno` + [perror(3)](https://man7.org/linux/man-pages/man3/perror.3.html) so `wrongcmd` prints something like `mysh: No such file or directory` instead of silently failing.

**Milestone:** `ls -l /tmp`, `date`, `cat somefile` all work; a bogus command prints an error and returns to the prompt; `ps aux | grep Z` shows no zombies after 20 commands; prompt never prints before command output finishes.

**Knowledge check:** In which process does `execvp` run and what happens to that process's memory? Why must the child `exit` if exec fails? What would happen with `wait()` omitted — where does the zombie's accounting live?

→ Full guide: [`docs/phase-4-exec.md`](docs/phase-4-exec.md)

---

## Phase 5 — Built-ins: cd and exit (2–3 days)

The "why": `cd` changes the *current working directory*, which is per-process state. If you fork and the child calls `chdir`, the child's cwd changes — then it dies, and the parent shell is untouched. Any command that must mutate the shell itself cannot be forked. This is one of the deepest lessons in the project: state lives in processes.

- Before forking, compare `tokens[0]` (`strcmp`) against your built-in names and dispatch directly in the parent.
- `cd`: call [chdir(2)](https://man7.org/linux/man-pages/man2/chdir.2.html); with no argument, go to `getenv("HOME")`. Report errors with `perror` (try `cd /nonexistent`).
- `exit`: just exit the loop / call `exit(0)`.
- Study Brennan's built-in dispatch design — parallel arrays of names and function pointers. Implementing it teaches function pointers, a major C skill. Add a `help` built-in while you're there.
- Split into `main.c`, `parser.c`, `exec.c`, `builtins.c` with a header, and use the [`Makefile`](Makefile).

**Milestone:** `cd /tmp` then `pwd` (the real `/bin/pwd`) shows `/tmp`; `cd` alone goes home; `cd /nope` prints an error without crashing; `exit` leaves the shell cleanly.

**Knowledge check:** Why is `cd` a built-in but `ls` not? What other commands *must* be built-ins in real shells (think: what else is per-process state — `export`? `ulimit`?)? Why does `exit` have to be one?

→ Full guide: [`docs/phase-5-builtins.md`](docs/phase-5-builtins.md)

---

## Phase 6 — Redirection and file descriptors (1 week)

New mental model: a **file descriptor** is just an index into a per-process table of open files, and every process starts with 0 = stdin, 1 = stdout, 2 = stderr. Redirection is nothing more than swapping what those slots point to *in the child, before exec*. (This is exactly the fork/exec gap OSTEP 5.4 told you about.)

- Read [OSTEP Chapter 39 — Files and Directories](https://pages.cs.wisc.edu/~remzi/OSTEP/file-intro.pdf), the sections on open/read/write and file descriptors. Julia Evans' [free comics](https://wizardzines.com/comics/) on file descriptors/pipes are superb quick intuition.
- Man pages: [open(2)](https://man7.org/linux/man-pages/man2/open.2.html) — flags `O_WRONLY | O_CREAT | O_TRUNC` for `>`, `O_APPEND` instead of `O_TRUNC` for `>>`, `O_RDONLY` for `<`, and the mode argument (use `0644`; understand why open needs it when creating). Then [dup2(2)](https://man7.org/linux/man-pages/man2/dup2.2.html): `dup2(fd, STDOUT_FILENO)` makes slot 1 point at your file; then `close(fd)` the original.
- Parser upgrade: scan tokens for `>`, `<`, `>>`; record the filename; *remove both tokens from the argv array* (`ls > out.txt` must exec as just `ls`).
- Do all of it in the **child**, after fork, before exec — so the shell's own stdin/stdout are never disturbed.

**Milestone:** `ls -l > out.txt` creates the file with the listing (verify with the real `cat`); `wc -l < out.txt` reads it; `echo hi >> log.txt` twice yields two lines; the shell's own prompt still works afterward. Bonus: support `2>` for stderr.

**Knowledge check:** Why does redirection happen in the child and not the parent? What does `dup2(fd, 1)` do to the fd table, exactly? Why does the *file* stay open for the program even after you `close(fd)`? What survives exec — memory or the fd table?

→ Full guide: [`docs/phase-6-redirection.md`](docs/phase-6-redirection.md)

---

## Phase 7 — Pipes: the boss level (1–2 weeks)

`ls | wc -l` means: two children running *concurrently*, with child 1's stdout wired to child 2's stdin through a kernel buffer.

- Read [pipe(2)](https://man7.org/linux/man-pages/man2/pipe.2.html) and the overview [pipe(7)](https://man7.org/linux/man-pages/man7/pipe.7.html) — especially the paragraph on what happens when write ends are closed (reader sees EOF) and when read ends are closed (writer gets SIGPIPE).
- Build in two steps. **Step 1 — exactly one pipe:** `pipe(fd)` in the parent *before* forking; fork child 1, `dup2(fd[1], STDOUT_FILENO)`; fork child 2, `dup2(fd[0], STDIN_FILENO)`; every process closes both original pipe fds; parent waits for both. **Step 2 — generalize to N stages** with a loop, creating a fresh pipe per boundary.
- **The one rule that will save you hours:** every pipe fd must be closed in every process that isn't actively using it — parent included. A reader gets EOF only when *all* copies of the write end are closed; fork duplicates fds, so a forgotten copy in the parent (or a sibling) makes `wc` hang forever waiting for an EOF that never comes. When your pipeline hangs, this is why. Debug fd leaks by running `ls -l /dev/fd/` inside your own shell.

**Milestone:** `ls | wc -l` matches the real shell's answer; `cat file | grep x | sort | uniq -c` (3 pipes, 4 children) works; `yes | head -1` terminates (proves your fd hygiene *and* shows SIGPIPE doing its job); nothing hangs; no zombies after.

**Knowledge check:** Why must the pipe exist before the fork? Trace every copy of `fd[1]` after two forks — how many are there and who closes each? Why does the parent close its pipe ends *before* waiting? What kills `yes` in `yes | head -1`?

→ Full guide: [`docs/phase-7-pipes.md`](docs/phase-7-pipes.md)

---

## Phase 8 — Hardening, Linux, and mastery (1–2 weeks, open-ended)

Make it robust, run it on real Linux, and go beyond the spec.

- **Signals — make Ctrl-C behave:** right now Ctrl-C kills your whole shell. Real shells catch SIGINT so only the foreground child dies. Read [signal(7)](https://man7.org/linux/man-pages/man7/signal.7.html) for concepts and use [sigaction(2)](https://man7.org/linux/man-pages/man2/sigaction.2.html) (not the legacy `signal()`). This is the gateway to understanding zombie reaping via SIGCHLD.
- **Background jobs (stretch):** trailing `&` skips the wait; reap finished children with `waitpid(-1, &st, WNOHANG)` before each prompt — you are now writing a tiny job-control system and truly mastering zombies.
- **More stretches, in rough order of difficulty:** quoting in the parser (`echo "hello world"` as one token — strtok can't do this; write a character-by-character tokenizer, a genuine step up), `$VAR` expansion with `getenv`, command history and arrow keys by linking [linenoise](https://github.com/antirez/linenoise), a prompt showing the cwd (`getcwd`).
- **Memory correctness:** ASan build must run a full session (every feature) with zero errors. On macOS also try Apple's `leaks --atExit -- ./mysh` (on a non-ASan build). Then, in your Docker Ubuntu container, do it the classic Linux way: [valgrind](https://valgrind.org/docs/manual/quick-start.html) `--leak-check=full ./mysh`.
- **Watch your syscalls (the payoff moment):** in Docker, run `strace -f ./mysh`, type `ls | wc -l`, and read the trace — you will see your own `fork`/`execve`/`dup2`/`pipe`/`wait4` calls exactly as you designed them, and you'll realize `strace` output now reads like *your own code*.
- **Automated tests:** the OSTEP course project [processes-shell](https://github.com/remzi-arpacidusseau/ostep-projects/tree/master/processes-shell) ships a full automated test suite for a shell nearly identical to yours ("wish") — adapt your shell to its spec or crib its test-harness pattern. Also use [`scripts/run-tests.sh`](scripts/run-tests.sh).
- **Read the masters:** [The Architecture of Open Source Applications — chapter on Bash](https://aosabook.org/en/v1/bash.html) by bash's own maintainer, and skim the [POSIX Shell Command Language spec](https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html) to see how your naive whitespace parser compares to the real grammar. Reference book for everything process-related, forever: Kerrisk's [The Linux Programming Interface](https://man7.org/tlpi/) (ch. 24–27 processes, 44 pipes) — or Stevens' APUE.
- **Teach it back:** write a README explaining your architecture — the REPL, the fork/exec gap, fd tables, pipe hygiene — as if teaching someone at your Phase-0 level. If a section is hard to write, that's the concept you haven't finished learning.

→ Full guide: [`docs/phase-8-mastery.md`](docs/phase-8-mastery.md)

---

## Architecture you're building toward

```mermaid
flowchart TD
    Prompt[Print prompt] --> ReadLine["Read line with getline()"]
    ReadLine -->|"EOF (Ctrl-D)"| Done([Exit shell])
    ReadLine --> Parse["Tokenize with strtok into NULL-terminated argv"]
    Parse --> IsBuiltin{Built-in?}
    IsBuiltin -->|"yes: cd, exit, help"| RunBuiltin["Run inside shell process (chdir / exit)"]
    RunBuiltin --> Prompt
    IsBuiltin -->|no| ForkCall["fork()"]
    ForkCall -->|"child (returns 0)"| Rewire["Rewire I/O: open()/pipe() + dup2()"]
    Rewire --> Exec["execvp() — process image replaced"]
    ForkCall -->|"parent (returns child pid)"| WaitCall["waitpid() for child"]
    WaitCall --> Prompt
```

---

## Repo layout and milestones

| Phase | Location | Notes |
|-------|----------|-------|
| 0 | `scripts/check-env.sh` | Verify compiler, man pages, flags |
| 1 | `experiments/phase1/` | Warm-up C programs (you write these) |
| 2 | `experiments/phase2/` | fork/zombie/orphan/exec demos |
| 3–4 | `src/main.c` | Single file — resist premature structure |
| 5+ | `src/main.c`, `parser.c`, `exec.c`, `builtins.c`, `mysh.h` | Split + Makefile |
| 8 | `scripts/run-tests.sh`, `tests/` | Automated verification |

Build commands:

```bash
make          # release build → ./mysh
make debug    # ASan build for memory checking
make clean    # remove artifacts
```

---

## Bookmark list (everything above, in one place)

- **Core path:** [CS50x](https://cs50.harvard.edu/x/) · [Beej's Guide to C](https://beej.us/guide/bgc/html/) · [Stanford Pointers & Memory](http://cslibrary.stanford.edu/102/) · [OSTEP ch. 4](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-intro.pdf) / [ch. 5](https://pages.cs.wisc.edu/~remzi/OSTEP/cpu-api.pdf) / [ch. 39](https://pages.cs.wisc.edu/~remzi/OSTEP/file-intro.pdf) · [Brennan's Write a Shell in C](https://brennan.io/2015/01/16/write-a-shell-in-c/)
- **References:** [man7.org](https://man7.org/linux/man-pages/) · [TLPI](https://man7.org/tlpi/) · [POSIX shell grammar](https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html) · [AOSA bash chapter](https://aosabook.org/en/v1/bash.html)
- **Practice & tests:** [OSTEP homework](https://github.com/remzi-arpacidusseau/ostep-homework/) · [ostep-projects shell tests](https://github.com/remzi-arpacidusseau/ostep-projects/tree/master/processes-shell) · [lsh reference code](https://github.com/brenns10/lsh/)
- **Tools:** [Missing Semester](https://missing.csail.mit.edu/) · [Makefile tutorial](https://makefiletutorial.com/) · [LLDB command map](https://lldb.llvm.org/use/map.html) · [Beej's GDB guide](https://beej.us/guide/bggdb/) · [Valgrind quick start](https://valgrind.org/docs/manual/quick-start.html) · [Julia Evans comics](https://wizardzines.com/comics/) · [linenoise](https://github.com/antirez/linenoise)
