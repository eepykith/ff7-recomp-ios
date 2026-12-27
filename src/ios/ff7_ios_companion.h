#pragma once

#ifdef __cplusplus
extern "C" {
#endif

/* The game's live state for the status panel (the core's companion screen,
 * src/ffnx_port/companion.cpp): a JSON snapshot refreshed ten times a second on the game
 * thread. Copies it into out; returns its length, or 0 when no game is linked. */
int ff7_ios_companion_json(char *out, int cap);

/* Panel commands, run on the game thread: 1 speed 1x/2x/3x, 2 save state, 3 load state,
 * 4 random battles on/off, 5 battle enhancement on/off, 6 slow motion off/0.5x/0.25x,
 * 7 auto battle on/off, 10-14 its stance: attack only, aggressive, balanced, defensive, auto,
 * 20-22 when it uses items: never, bosses and mini-bosses, any fight, 200-299 how many of each it
 * keeps, 100-171 a character's own stance: 100 + 8 * who + stance, 7 back to the party's. */
void ff7_ios_companion_command(int cmd);

/* The touch battle menu (the core's src/ffnx_port/battle_menu.cpp, the snapshot's "bm"): a tap
 * the game thread turns into pad presses. kind 1 command (a column, b row), 2 Change,
 * 3 Defend, 4 list entry (a index, b the window it was tapped in), 5 target (a actor:
 * 0-2 party, 4-9 enemies), 6 Back. */
void ff7_ios_battle_tap(int kind, int a, int b);

/* 1: the app draws the battle menu and the party's status itself, so the game's own battle
 * windows are left off the picture (from the next frame; slot reels and the like still show).
 * 0: they are drawn as usual. */
void ff7_ios_hide_battle_windows(int on);

/* Settings > Display > Screen filter, applied at once while the game runs (FFNx.toml's
 * screen_filter is what it starts with): 0 off, 1 CRT, 2 scanlines, 3 LCD grid. */
void ff7_ios_set_screen_filter(int filter);

/* Settings > Display > Sharpen, applied at once while the game runs (FFNx.toml's sharpen is
 * what it starts with): 0 off .. 10. */
void ff7_ios_set_sharpen(int level);

/* The live area map's geometry (the core's src/ffnx_port/areamap.cpp): JSON for the field the
 * game has loaded, fetched when the snapshot's map.rev changes. Copies it into out; returns its
 * length, minus the length needed when out is too small, or 0 when there is none. */
int ff7_ios_areamap_geometry(char *out, int cap);

/* Pick up where you left off: a save state in the slot "resume" (savestates/resume.ff7s, no
 * on-screen notes), taken at the game's next frame. Status: 2 waiting for that frame, 1 being
 * written, 0 done (or none asked for; an older engine without the status never saves). */
void ff7_ios_resume_save(void);
int ff7_ios_savestate_status(void);
/* The engine's build as a state records it ("" without one): a state from another build can
 * stop the game when it loads, so the app offers only its own. */
const char *ff7_ios_savestate_build(void);

#ifdef __cplusplus
}
#endif
