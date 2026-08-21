/*
 * Experiment 3: Orphan maker
 *
 * Behavior:
 *   - fork()
 *   - Parent: exit immediately (exit(0)) — do NOT wait
 *   - Child: sleep(10), printing its PID and PPID every second
 *
 * Observe: after parent exits, child's PPID changes (reparented to launchd/PID 1).
 *
 * Man pages: fork(2), getpid(2), getppid(2)
 *
 * TODO: Implement this program.
 */

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>

int main(void)
{
    /* Your code here */

    return 0;
}
