/* ff7_ios_mods.c: the mod layer's report for the launcher, in builds with or without the game. */
#include "ff7_unzip.h"
#include <stddef.h>

/* The core's (src/mods/mods.cpp) replaces this default in the full app; the launcher alone
 * has no mod layer. */
__attribute__((weak)) char *ff7_mods_conflicts_json(const char *profile_path) {
  (void)profile_path;
  return NULL;
}

char *ff7_ios_mods_conflicts_json(const char *profile_path) {
  return ff7_mods_conflicts_json(profile_path);
}

/* ff7_ios_modinfo.cpp (full app only) replaces this. */
__attribute__((weak)) char *ff7_ios_mod_info_json(const char *path) {
  (void)path;
  return NULL;
}

/* The Mod Trimmer lives in the engine core (src/mods/mod_trim.cpp): the launcher alone has none. */
__attribute__((weak)) char *ff7_mod_trim(const char *path, const char *const *ids, const int *values, int n,
                                         const char *mods_dir, int run) {
  (void)path; (void)ids; (void)values; (void)n; (void)mods_dir; (void)run;
  return NULL;
}
__attribute__((weak)) void ff7_mod_trim_progress(unsigned long long *done, unsigned long long *total) {
  if (done) *done = 0;
  if (total) *total = 0;
}
__attribute__((weak)) void ff7_mod_trim_cancel(void) {}
