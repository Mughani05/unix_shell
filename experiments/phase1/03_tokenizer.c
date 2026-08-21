/*
 * Experiment 3: Tokenizer — split a string on whitespace.
 *
 * Behavior:
 *   - Hardcode the string: "ls -l /tmp"
 *   - Use strtok to split on " \t\r\n"
 *   - Print each token on its own line:
 *       token: ls
 *       token: -l
 *       token: /tmp
 *
 * Skills: strtok (read man 3 strtok — it MUTATES the input!)
 *
 * IMPORTANT: strtok needs a writable buffer. Use a char array, not a string literal:
 *   char line[] = "ls -l /tmp";  // OK — writable
 *   char *line = "ls -l /tmp";   // WRONG — undefined behavior with strtok
 *
 * Bonus: Compile with -fsanitize=address and deliberately:
 *   - free the same pointer twice
 *   - read one past the end of an array
 * Watch how ASan reports each bug.
 *
 * TODO: Implement this program.
 */

#include <stdio.h>
#include <string.h>

int main(void)
{
    /* Your code here */

    return 0;
}
