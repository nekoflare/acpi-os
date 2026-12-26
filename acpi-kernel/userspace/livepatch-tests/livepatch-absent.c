// LIVEPATCH.md §2: a LIVEPATCH=0 kernel has neither /proc/kallsyms nor
// /proc/livepatch.
#include <errno.h>
#include <stdio.h>
#include <sys/stat.h>

int main(void)
{
    struct stat st;
    int ok = 1;
    const char *paths[] = {"/proc/kallsyms", "/proc/livepatch"};
    for (int i = 0; i < 2; ++i) {
        int missing = stat(paths[i], &st) < 0 && errno == ENOENT;
        printf("%s %s\n", paths[i], missing ? "absent" : "PRESENT");
        ok &= missing;
    }
    struct stat proc;
    ok &= stat("/proc/version", &proc) == 0;
    if (ok)
        printf("PASS\n");
    return !ok;
}
