#include "ff7_platform.h"

#include "ff7_host.h"

#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>

static pthread_mutex_t g_win_mu = PTHREAD_MUTEX_INITIALIZER;
static pthread_mutex_t g_pad_mu = PTHREAD_MUTEX_INITIALIZER;

static void *g_window;
static int g_width;
static int g_height;
static ff7_pad_state g_pad;
static unsigned short g_inject;        /* buttons the core presses (ff7_platform_pad_inject) */
static int g_inject_read;              /* the game has read them, first at g_inject_since */
static struct timespec g_inject_since;
static int g_engine_drawing;

void ff7_platform_set_window(void *metal_layer, int width, int height) {
  pthread_mutex_lock(&g_win_mu);
  g_window = metal_layer;
  g_width = width > 0 ? width : 0;
  g_height = height > 0 ? height : 0;
  pthread_mutex_unlock(&g_win_mu);
}

void *ff7_platform_window(int *width, int *height) {
  pthread_mutex_lock(&g_win_mu);
  if (width) {
    *width = g_width;
  }
  if (height) {
    *height = g_height;
  }
  void *window = g_window;
  pthread_mutex_unlock(&g_win_mu);
  return window;
}

void *ff7_platform_companion_window(int *width, int *height) {
  if (width) {
    *width = 0;
  }
  if (height) {
    *height = 0;
  }
  return NULL;
}

int ff7_platform_keyboard_state(unsigned char keys[256]) {
  if (keys) {
    memset(keys, 0, 256);
  }
  return 0;
}

/* The game reads the pad once per game frame (30 a second in the field, as few as 15 in
 * battle), so a press and release between two reads would be lost, and two quick taps would
 * merge. What the game sees (g_pad.buttons) therefore follows the live buttons with these
 * rules, at no cost in latency:
 *   - a press shows at once;
 *   - a press stays shown until a game frame has passed (ff7_platform_pad_frame, called by the
 *     engine each game frame), so even the shortest tap is read;
 *   - a press that comes while the button is still shown from the last one waits, and the
 *     next frame shows the button released first, so every tap is a separate press.
 * When no game frames come (the engine not running yet), releases show at once. */
static unsigned short g_live;          /* what the fingers and the controller hold now */
static unsigned short g_seen;          /* shown across a game frame: may be released at once */
static unsigned short g_gap;           /* held released this frame between two taps */
static unsigned char g_pending[16];    /* taps waiting for their own frame */
static struct timespec g_last_frame;

static int frames_running(void) {
  struct timespec now;
  clock_gettime(CLOCK_MONOTONIC, &now);
  double dt = (double)(now.tv_sec - g_last_frame.tv_sec) +
              (double)(now.tv_nsec - g_last_frame.tv_nsec) / 1e9;
  return g_last_frame.tv_sec != 0 && dt < 0.25;
}

void ff7_platform_set_pad(unsigned short buttons, unsigned char left_trigger,
                          unsigned char right_trigger, short lx, short ly,
                          short rx, short ry) {
  pthread_mutex_lock(&g_pad_mu);
  unsigned short rising = buttons & (unsigned short)~g_live;
  unsigned short falling = g_live & (unsigned short)~buttons;
  int running = frames_running();
  g_live = buttons;
  for (int bit = 0; bit < 16; bit++) {
    unsigned short m = (unsigned short)(1u << bit);
    if (rising & m) {
      if (!running || (!(g_pad.buttons & m) && !(g_gap & m))) {
        g_pad.buttons |= m;
        g_seen &= (unsigned short)~m;
      } else if (g_pending[bit] < 8) {
        g_pending[bit]++;
      }
    }
    if ((falling & m) && (!running || ((g_seen & m) && g_pending[bit] == 0))) {
      g_pad.buttons &= (unsigned short)~m;
    }
  }
  g_pad.left_trigger = left_trigger;
  g_pad.right_trigger = right_trigger;
  g_pad.lx = lx;
  g_pad.ly = ly;
  g_pad.rx = rx;
  g_pad.ry = ry;
  pthread_mutex_unlock(&g_pad_mu);
}

/* Pause: the app left the screen or a call took the audio. The game thread waits at its next
 * frame (so it never draws while the app is in the background, which iOS forbids) and both
 * sound outputs stop: the game's mixer (CoreAudio) and FFNx's music and voices (miniaudio,
 * which a call stops and never starts again by itself). */
/* Defaults for the launcher alone (no game linked); the core's own (ff7_dsound_coreaudio.c,
 * soloud_miniaudio.cpp) take their place in the full app. */
__attribute__((weak)) void ff7_apple_audio_pause(int paused) { (void)paused; }
__attribute__((weak)) void ff7_soloud_pause(int paused) { (void)paused; }
static pthread_mutex_t g_pause_mu = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t g_pause_cv = PTHREAD_COND_INITIALIZER;
static int g_paused;

void ff7_platform_set_paused(int paused) {
  pthread_mutex_lock(&g_pause_mu);
  int changed = (paused != 0) != (g_paused != 0);
  g_paused = paused != 0;
  if (changed) {
    ff7_apple_audio_pause(g_paused);
    ff7_soloud_pause(g_paused);
  }
  pthread_cond_broadcast(&g_pause_cv);
  pthread_mutex_unlock(&g_pause_mu);
}

int ff7_platform_paused(void) {
  pthread_mutex_lock(&g_pause_mu);
  int paused = g_paused;
  pthread_mutex_unlock(&g_pause_mu);
  return paused;
}

static int g_parked;   /* the game thread is waiting at a frame boundary */

static void wait_while_paused(void) {
  pthread_mutex_lock(&g_pause_mu);
  while (g_paused) {
    g_parked = 1;
    pthread_cond_broadcast(&g_pause_cv);
    pthread_cond_wait(&g_pause_cv, &g_pause_mu);
  }
  g_parked = 0;
  pthread_mutex_unlock(&g_pause_mu);
}

int ff7_platform_wait_parked(int timeout_ms) {
  struct timespec until;
  clock_gettime(CLOCK_REALTIME, &until);
  until.tv_sec += timeout_ms / 1000;
  until.tv_nsec += (long)(timeout_ms % 1000) * 1000000L;
  if (until.tv_nsec >= 1000000000L) { until.tv_sec++; until.tv_nsec -= 1000000000L; }
  pthread_mutex_lock(&g_pause_mu);
  while (g_paused && !g_parked)
    if (pthread_cond_timedwait(&g_pause_cv, &g_pause_mu, &until) != 0) break;
  int parked = g_parked;
  pthread_mutex_unlock(&g_pause_mu);
  return parked;
}

/* Once per game frame, on the game thread (FF7_IOS_PAD_FRAME in companion.cpp). */
/* FF7_FPS_STATS=1 (Settings › Help › Performance stats): every 5 s, game frames per second
 * and the game thread's own CPU time per frame, which leaves out the frame limiter's wait;
 * then where a frame's time goes: FFNx's frame limiter (ff7_limit_fps: the game's work, the
 * wait, the sleeps asked for and got) and the present (Renderer::show: bgfx::frame and the
 * time between presents). All on the game thread. */
int ff7_platform_stats_on(void) {
  static int on = -1;
  if (on < 0) on = getenv("FF7_FPS_STATS") != NULL;
  return on;
}

static double now_ms(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return (double)t.tv_sec * 1000.0 + (double)t.tv_nsec / 1e6;
}

static struct {
  unsigned n, over, sleeps;
  double target, work, wait, sleep_req, sleep_got, sleep_late_max;
} g_lim;

void ff7_platform_stat_limiter(double target_ms, double work_ms, double wait_ms,
                               double sleep_req_ms, double sleep_got_ms, int sleeps,
                               double sleep_late_max_ms) {
  g_lim.n++;
  g_lim.target += target_ms;
  g_lim.work += work_ms;
  g_lim.wait += wait_ms;
  if (work_ms > target_ms) g_lim.over++;
  g_lim.sleeps += (unsigned)sleeps;
  g_lim.sleep_req += sleep_req_ms;
  g_lim.sleep_got += sleep_got_ms;
  if (sleep_late_max_ms > g_lim.sleep_late_max) g_lim.sleep_late_max = sleep_late_max_ms;
}

/* frame intervals (ms between presents), around 120 (8.33), 60 (16.67) and 30 (33.33) FPS */
static const double k_edges[] = {9.0, 12.0, 17.5, 20.0, 26.0, 36.0};
#define N_BUCKETS 7
static const char *const k_labels[N_BUCKETS] = {"<=9", "9-12", "12-17.5", "17.5-20", "20-26", "26-36", ">36"};
static struct {
  unsigned n, bucket[N_BUCKETS], slow_frame;
  double frame, frame_max, last, interval, interval_max;
} g_pres;

void ff7_platform_stat_present(double frame_call_ms) {
  double t = now_ms();
  g_pres.frame += frame_call_ms;
  if (frame_call_ms > g_pres.frame_max) g_pres.frame_max = frame_call_ms;
  if (frame_call_ms > 2.0) g_pres.slow_frame++;
  if (g_pres.last > 0) {
    double iv = t - g_pres.last;
    g_pres.n++;
    g_pres.interval += iv;
    if (iv > g_pres.interval_max) g_pres.interval_max = iv;
    int b = 0;
    while (b < N_BUCKETS - 1 && iv > k_edges[b]) b++;
    g_pres.bucket[b]++;
  }
  g_pres.last = t;
}

static void print_timing(void) {
  if (g_lim.n) {
    double n = g_lim.n;
    fprintf(stderr, "[ff7]   limiter: target %.2f ms, work %.2f ms, wait %.2f ms, over target %u of %u;"
            " sleeps %u: asked %.2f ms, got %.2f ms on average, worst %.2f ms late\n",
            g_lim.target / n, g_lim.work / n, g_lim.wait / n, g_lim.over, g_lim.n, g_lim.sleeps,
            g_lim.sleeps ? g_lim.sleep_req / g_lim.sleeps : 0.0,
            g_lim.sleeps ? g_lim.sleep_got / g_lim.sleeps : 0.0, g_lim.sleep_late_max);
  } else {
    fprintf(stderr, "[ff7]   limiter: not used (frame rate Original: the game paces itself)\n");
  }
  if (g_pres.n) {
    double n = g_pres.n;
    char groups[256];
    int at = 0;
    for (int b = 0; b < N_BUCKETS && at < (int)sizeof groups; b++)
      at += snprintf(groups + at, sizeof groups - (size_t)at, "%s%s: %u", b ? ", " : "", k_labels[b],
                     g_pres.bucket[b]);
    fprintf(stderr, "[ff7]   present: %u frames, every %.2f ms (worst %.2f); bgfx::frame %.2f ms"
            " (worst %.2f, over 2 ms in %u); intervals (ms) %s\n",
            g_pres.n, g_pres.interval / n, g_pres.interval_max, g_pres.frame / (n + 1),
            g_pres.frame_max, g_pres.slow_frame, groups);
  }
  double last = g_pres.last;
  memset(&g_lim, 0, sizeof g_lim);
  memset(&g_pres, 0, sizeof g_pres);
  g_pres.last = last;
}

/* iOS's thermal state (src/ios/ff7_ios_thermal.m; absent on the Mac runner) */
__attribute__((weak)) int ff7_platform_thermal_state(void);

static double process_cpu_ms(void) {
  struct rusage u;
  if (getrusage(RUSAGE_SELF, &u) != 0) return 0;
  return (double)(u.ru_utime.tv_sec + u.ru_stime.tv_sec) * 1000.0 +
         (double)(u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1000.0;
}

static void count_frame(void) {
  static struct timespec start, cpu_start;
  static double app_cpu_start;
  static unsigned frames;
  if (!ff7_platform_stats_on()) return;
  struct timespec now, cpu;
  clock_gettime(CLOCK_MONOTONIC, &now);
  clock_gettime(CLOCK_THREAD_CPUTIME_ID, &cpu);
  if (start.tv_sec == 0) { start = now; cpu_start = cpu; app_cpu_start = process_cpu_ms(); }
  frames++;
  double dt = (double)(now.tv_sec - start.tv_sec) + (double)(now.tv_nsec - start.tv_nsec) / 1e9;
  if (dt >= 5.0) {
    double busy = (double)(cpu.tv_sec - cpu_start.tv_sec) + (double)(cpu.tv_nsec - cpu_start.tv_nsec) / 1e9;
    fprintf(stderr, "[ff7] %.1f game frames/s, %.2f ms game thread CPU per frame\n", frames / dt,
            1000.0 * busy / frames);
    {   /* the whole app (every thread) as a share of one core, and how warm iOS says it is */
      static const char *const heat[] = {"nominal", "fair", "serious", "critical"};
      const double app = process_cpu_ms();
      const int th = ff7_platform_thermal_state ? ff7_platform_thermal_state() : -1;
      fprintf(stderr, "[ff7]   app CPU %.0f%% of a core; heat %s\n", (app - app_cpu_start) / (dt * 10.0),
              th >= 0 && th <= 3 ? heat[th] : "unknown");
      app_cpu_start = app;
    }
    print_timing();
    frames = 0;
    start = now;
    cpu_start = cpu;
  }
}

void ff7_platform_pad_frame(void) {
  wait_while_paused();
  count_frame();
  pthread_mutex_lock(&g_pad_mu);
  clock_gettime(CLOCK_MONOTONIC, &g_last_frame);
  unsigned short prev = g_pad.buttons, next = 0;
  g_gap = 0;
  for (int bit = 0; bit < 16; bit++) {
    unsigned short m = (unsigned short)(1u << bit);
    if (g_pending[bit] > 0) {
      if (prev & m) {
        g_gap |= m;                     /* a released frame, then the next tap */
      } else {
        next |= m;
        g_pending[bit]--;
      }
    } else if (g_live & m) {
      next |= m;
    }
  }
  g_seen = prev & next;
  g_pad.buttons = next;
  pthread_mutex_unlock(&g_pad_mu);
}

/* The core's own presses last some 0.1 s: one held this long was forgotten, and would run the
 * hand through every menu. Counted from the game's first read of it, so a press made just before
 * a pause or a long load still reaches the game. */
enum { INJECT_MAX_MS = 1500 };

static void drop_forgotten_press(void) {
  struct timespec now;
  if (!g_inject) return;
  clock_gettime(CLOCK_MONOTONIC, &now);
  if (!g_inject_read) {
    g_inject_read = 1;
    g_inject_since = now;
    return;
  }
  const long ms = (long)(now.tv_sec - g_inject_since.tv_sec) * 1000 + (now.tv_nsec - g_inject_since.tv_nsec) / 1000000;
  if (ms > INJECT_MAX_MS) {
    fprintf(stderr, "[pad] press %04X held too long: let go\n", g_inject);
    g_inject = 0;
  }
}

/* Auto battle (the core's battle_menu.cpp) waits while the player presses something: the buttons,
 * the triggers or the left stick, from a controller or the screen. The right stick only turns the
 * camera. The definition here is for a build without the core. */
__attribute__((weak)) void ff7_bm_player_input(void) {}
enum { STICK_USED = 12000, TRIGGER_USED = 64 };

static int player_presses(const ff7_pad_state *p) {
  return p->buttons || p->left_trigger > TRIGGER_USED || p->right_trigger > TRIGGER_USED ||
         p->lx > STICK_USED || p->lx < -STICK_USED || p->ly > STICK_USED || p->ly < -STICK_USED;
}

/* Battle boosters > hold confirm to repeat (the core's boosters.cpp, autofire=on): while it is
 * on (in battle) and OK is held, the game sees OK pressed for 100 ms, released for 100 ms, and
 * so on, about five presses a second. OK is Circle here (0x2000): a Config > Customize that
 * moved it is not followed yet. */
static volatile int g_autofire;
static int g_fire_held;
static struct timespec g_fire_since;
enum { FIRE_BIT = 0x2000, FIRE_MS = 100 };

void ff7_platform_pad_autofire(int on) { g_autofire = on != 0; }

int ff7_platform_pad_state(unsigned index, ff7_pad_state *out) {
  if (index != 0 || !out) {
    return 0;
  }
  pthread_mutex_lock(&g_pad_mu);
  *out = g_pad;
  if (player_presses(out)) ff7_bm_player_input();
  if (g_autofire && (out->buttons & FIRE_BIT)) {
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    if (!g_fire_held) { g_fire_held = 1; g_fire_since = now; }
    const long ms = (long)(now.tv_sec - g_fire_since.tv_sec) * 1000 + (now.tv_nsec - g_fire_since.tv_nsec) / 1000000;
    if ((ms / FIRE_MS) & 1) out->buttons &= (unsigned short)~FIRE_BIT;
  } else {
    g_fire_held = 0;
  }
  drop_forgotten_press();
  out->buttons |= g_inject;
  pthread_mutex_unlock(&g_pad_mu);
  return 1;
}

/* Rumble (the core's rumble.cpp: field quakes, hits in battle; boosters.txt rumble=1|2): the
 * app plays it (FF7RumbleHandler, haptics). amplitude 0..255, 0 stops; ms how long. */
static void (*volatile g_rumble_handler)(int amplitude, int ms);

void ff7_platform_set_rumble_handler(void (*handler)(int amplitude, int ms)) { g_rumble_handler = handler; }

void ff7_platform_rumble(int amplitude, int ms) {
  void (*h)(int, int) = g_rumble_handler;
  if (h) h(amplitude, ms);
}

/* The core's contract: the injected mask (quickboot's presses) replaces the
 * previous one and is merged only into what the game reads, so ff7_platform_pad_buttons()
 * keeps reporting the player's own buttons. */
void ff7_platform_pad_inject(unsigned short buttons) {
  pthread_mutex_lock(&g_pad_mu);
  if (buttons != g_inject) g_inject_read = 0;
  g_inject = buttons;
  pthread_mutex_unlock(&g_pad_mu);
}

int ff7_platform_pad_buttons(void) {
  pthread_mutex_lock(&g_pad_mu);
  int buttons = g_pad.buttons;
  pthread_mutex_unlock(&g_pad_mu);
  return buttons;
}

void ff7_platform_pad_rumble(unsigned index, unsigned short left,
                             unsigned short right) {
  (void)index;
  (void)left;
  (void)right;
}

void ff7_platform_note_present(void) {
  ff7_host_note_present();
}

void ff7_platform_clear_color(float *r, float *g, float *b, float *a) {
  float cr = 0.02f, cg = 0.02f, cb = 0.025f, ca = 1.f;
  ff7_host_state state = ff7_host_get_state();
  if (state.booted) {
    cr = cg = cb = 0.f;
  } else if (state.status == FF7_HOST_ERR_NO_GAME) {
    /* Warm dark — no package imported. */
    cr = 0.22f;
    cg = 0.08f;
    cb = 0.05f;
  } else if (state.status == FF7_HOST_ERR_UNSUPPORTED ||
             state.status == FF7_HOST_OK) {
    /* Blue — Metal is live, FFNx is not drawing yet. */
    cr = 0.04f;
    cg = 0.10f;
    cb = 0.22f;
  }
  if (r) {
    *r = cr;
  }
  if (g) {
    *g = cg;
  }
  if (b) {
    *b = cb;
  }
  if (a) {
    *a = ca;
  }
}

void ff7_engine_set_drawing(int drawing) {
  g_engine_drawing = drawing ? 1 : 0;
}

int ff7_engine_owns_present(void) {
  return g_engine_drawing;
}
