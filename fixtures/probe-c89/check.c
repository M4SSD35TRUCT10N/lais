#include <limits.h>
#include <stdio.h>
#include <stdlib.h>

int range_valid(unsigned long size, unsigned long offset, unsigned long count);

struct test_case {
    unsigned long size, offset, count;
    int expected;
};

static const struct test_case cases[] = {
    {0UL, 0UL, 0UL, 1},
    {0UL, 0UL, 1UL, 0},
    {10UL, 2UL, 3UL, 1},
    {10UL, 2UL, 8UL, 1},
    {10UL, 2UL, 9UL, 0},
    {10UL, 10UL, 0UL, 1},
    {10UL, 11UL, 0UL, 0},
    {10UL, 10UL, 1UL, 0},
    {10UL, ULONG_MAX, 2UL, 0},
    {10UL, 2UL, ULONG_MAX, 0},
    {ULONG_MAX, 0UL, ULONG_MAX, 1},
    {ULONG_MAX, ULONG_MAX, 0UL, 1},
    {ULONG_MAX, ULONG_MAX, 1UL, 0},
    {ULONG_MAX, ULONG_MAX - 2UL, 2UL, 1},
    {ULONG_MAX, ULONG_MAX - 2UL, 3UL, 0}
};

int main(void)
{
    size_t i;
    size_t total = sizeof cases / sizeof cases[0];
    unsigned long failures = 0UL;
    for (i = 0; i < total; ++i) {
        const struct test_case *t = &cases[i];
        int actual = range_valid(t->size, t->offset, t->count);
        if (actual != t->expected) {
            printf("FAIL size=%lu offset=%lu count=%lu got=%d want=%d\n",
                   t->size, t->offset, t->count, actual, t->expected);
            ++failures;
        }
    }
    printf("%lu/%lu passed\n", (unsigned long)total - failures, (unsigned long)total);
    return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
