#pragma once

#ifdef __cplusplus
extern "C" {
#endif

/* One frame of a game movie as RGBA (the core's src/apple/movie_still.cpp): the frame at or after
 * `seconds`, at most max_width wide. Returns 1 with *out (free with ff7_ios_movie_still_free),
 * or 0 (no movie, no decoder, or the launcher alone with no engine). */
int ff7_ios_movie_still(const char *path, double seconds, int max_width,
                        unsigned char **out, int *w, int *h);
void ff7_ios_movie_still_free(unsigned char *pixels);

#ifdef __cplusplus
}
#endif
