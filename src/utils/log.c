#include <stdarg.h>
#include <stdio.h>

#include "utils/log.h"
#include "utils/text.h"

#define base_print(f)                                                          \
    va_list args;                                                              \
    va_start(args, fmt);                                                       \
    f(fmt, args);                                                              \
    va_end(args);

#define base_fprint(file, f)                                                   \
    va_list args;                                                              \
    va_start(args, fmt);                                                       \
    f(file, fmt, args);                                                        \
    va_end(args);

void vfprint(FILE *file, char const *fmt, va_list args)
{
    vfprintf(file, fmt, args);
}

void fprint(FILE *file, char const *fmt, ...) { base_fprint(file, vfprint); }

void vfprintln(FILE *file, char const *fmt, va_list args)
{
    vfprint(file, fmt, args);
    fprint(file, "\n");
}

void fprintln(FILE *file, char const *fmt, ...)
{
    base_fprint(file, vfprintln);
}

void vprint(char const *fmt, va_list args) { vfprintf(stdout, fmt, args); }

void print(char const *fmt, ...) { base_print(vprint) }

void vprintln(char const *fmt, va_list args)
{
    vprint(fmt, args);
    fprintf(stdout, "\n");
}

void println(char const *fmt, ...) { base_print(vprintln) }

void veprint(char const *fmt, va_list args) { vfprintf(stderr, fmt, args); }

void eprint(char const *fmt, ...) { base_print(veprint) }

void veprintln(char const *fmt, va_list args)
{
    veprint(fmt, args);
    fprintf(stderr, "\n");
}

void eprintln(char const *fmt, ...) { base_print(veprintln) }
