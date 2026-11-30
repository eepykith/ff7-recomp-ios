/* FF7Recomp: the part of <time.h> the lifted game uses (README); Darwin's layout and values */
#pragma once
#include <stddef.h>
typedef long time_t;
struct timespec { time_t tv_sec; long tv_nsec; };
typedef enum { CLOCK_REALTIME = 0, CLOCK_MONOTONIC_RAW = 4, CLOCK_MONOTONIC = 6,
               CLOCK_PROCESS_CPUTIME_ID = 12, CLOCK_THREAD_CPUTIME_ID = 16 } clockid_t;
int    clock_gettime(clockid_t, struct timespec *);
time_t time(time_t *);
