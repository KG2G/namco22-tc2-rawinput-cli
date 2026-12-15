/* stubs.c -- what the input code calls in the rest of the game (display, force feedback, menu, host), as no-ops for harness.c */
#include <stdint.h>
#include <stdbool.h>
#include <SDL2/SDL.h>
#include "tc2_game.h"
#include "eng/eng_display.h"
#include "eng/eng_rawptr.h"
const tc2_game_t tc2_game;
eng_display_t g_eng_disp;
uint32_t rr_frame;
uint16_t tc2_analog_in[8];
void eng_disp_cycle_gun_border(void) {}
bool eng_ffb_capable(SDL_Joystick *js) { (void)js; return false; }
void eng_ffb_close(void) {}
int  eng_ffb_decode(uint8_t b) { (void)b; return 0; }
bool eng_ffb_device_from(SDL_Joystick *const *js, int n) { (void)js; (void)n; return false; }
void eng_ffb_force_f(double f, int s, bool r) { (void)f; (void)s; (void)r; }
void eng_ffb_forget(SDL_JoystickID id) { (void)id; }
bool eng_ui_capture_input(void) { return false; }
void eng_ui_set_hint(const char *t, int f) { (void)t; (void)f; }
void eng_ui_set_open(bool o) { (void)o; }
void ss22_gl_set_gun_flash(int p) { (void)p; }
bool ss22_host_pointer(float *x, float *y, bool *in) { *x = *y = 0.5f; *in = true; return true; }
bool ss22_host_rawptr(float *nx, float *ny, bool *inside, uint32_t *buttons, unsigned *events)
{ float x, y; int dx, dy; if (!eng_rawptr_state(&x, &y, &dx, &dy, buttons, events)) return false; *nx = x; *ny = y; *inside = true; return true; }
void ss22_host_set_gun_map(int m) { (void)m; }
void tc2_depth_set(int on) { (void)on; }
void tc2_out_load(void) {}
void tc2_picture_load(void) {}
void tc2_reel_wind(int c) { (void)c; }
