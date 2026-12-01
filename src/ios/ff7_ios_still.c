#include "ff7_ios_still.h"
#include <stdlib.h>

#if defined(FF7_BUNDLE_GAME) && FF7_BUNDLE_GAME
extern int ff7_movie_still(const char *path, double seconds, int max_width,
                           unsigned char **out, int *w, int *h);   /* the engine's FFmpeg */

int ff7_ios_movie_still(const char *path, double seconds, int max_width,
                        unsigned char **out, int *w, int *h) {
  return ff7_movie_still(path, seconds, max_width, out, w, h);
}
#else
/* The launcher alone (FF7Recomp target): no engine, no movies. */
int ff7_ios_movie_still(const char *path, double seconds, int max_width,
                        unsigned char **out, int *w, int *h) {
  (void)path; (void)seconds; (void)max_width; (void)w; (void)h;
  *out = NULL;
  return 0;
}
#endif

void ff7_ios_movie_still_free(unsigned char *pixels) { free(pixels); }
