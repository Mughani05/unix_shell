/*
 * Experiment 2: Zombie maker
 *
 * Behavior:
 *   - fork()
 *   - Child: exit immediately (exit(0))
 *   - Parent: sleep(30) WITHOUT calling wait/waitpid
 *   - Print parent's PID so you can find it in ps
 *
 * Observe in another terminal:
 *   ps aux | grep 02_zombie
 *   Look for state 'Z' or '<defunct>' next to the child
 *
 * Then modify: add wait(NULL) before sleep and re-run — zombie disappears instantly.
 *
 * Man pages: fork(2), wait(2)
 *
 * TODO: Implement this program.
 */

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>

int main(void)
{
    /* Your code here */

    return 0;
}
