/* FF7Recomp: the part of <stdlib.h> the lifted game uses (README) */
#pragma once
#include <stddef.h>
void *malloc(size_t);
void *calloc(size_t, size_t);
void *realloc(void *, size_t);
void  free(void *);
_Noreturn void abort(void);
_Noreturn void exit(int);
char *getenv(const char *);
int   atoi(const char *);
long  strtol(const char *, char **, int);
unsigned long strtoul(const char *, char **, int);
int   abs(int);
long  labs(long);
void  qsort(void *, size_t, size_t, int (*)(const void *, const void *));
