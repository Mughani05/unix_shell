/*
 * Experiment 4: Exec demo
 *
 * Behavior:
 *   - Print "Before exec"
 *   - Call execvp("ls", args) where args = {"ls", NULL}
 *   - Print "After exec"  <-- this line should NEVER print if exec succeeds
 *
 * If exec fails (e.g., bad path), the second print WILL appear — that's how you
 * know exec returned an error.
 *
 * Man pages: execvp(3), perror(3)
 *
 * TODO: Implement this program.
 */

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(void)
{
    /* Your code here */

    return 0;
}
