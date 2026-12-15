/* harness.c -- the controls without a window: the real tc2_input.c / ss22_input.c / eng_rawptr.c, a fake gun (a FIFO of Linux
 * input_event records, opened as an explicit evdev device), keys set in SDL's keyboard state. Prints the trigger and pedal bits
 * the game would get for each combination. Build and run: ./build.sh (from this folder, with TC2_DIR = the patched tc2/ folder).
 * Try:  ./harness /tmp/gun.fifo      TC2_BIND="pedal=right,f" ./harness /tmp/gun.fifo      TC2_BIND="reload=right,f" ./harness /tmp/gun.fifo */
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <linux/input.h>
#include <SDL2/SDL.h>
#include "eng/ss22_input.h"
#include "eng/eng_rawptr.h"
extern const ss22_input_game tc2_input_game; extern uint16_t tc2_inputs;
static int w; static uint8_t *keys;
static void btn(int code, int v) { struct input_event e[2]; memset(e, 0, sizeof e); e[0].type = EV_KEY; e[0].code = code; e[0].value = v; e[1].type = EV_SYN; write(w, e, sizeof e); }
static void step(const char *what, int z, int f, int g, int left, int right, int middle)
{
    static int pl, pr, pm;
    keys[SDL_SCANCODE_Z] = z; keys[SDL_SCANCODE_F] = f; keys[SDL_SCANCODE_G] = g;
    if (left != pl) btn(BTN_LEFT, left); if (right != pr) btn(BTN_RIGHT, right); if (middle != pm) btn(BTN_MIDDLE, middle);
    pl = left; pr = right; pm = middle;
    eng_rawptr_poll(); ss22_input_update();
    printf("  %-34s trigger %d  pedal %d\n", what, !!(tc2_inputs & 0x10), !!(tc2_inputs & 0x20));
}
int main(int argc, char **argv)
{
    unlink(argv[1]); mkfifo(argv[1], 0600); w = open(argv[1], O_RDWR);
    setenv("TC2_GUN_DEVICE", argv[1], 1);
    keys = (uint8_t *)SDL_GetKeyboardState(NULL);
    ss22_input_init(&tc2_input_game);
    step("nothing", 0,0,0, 0,0,0);
    step("Z (pedal key)", 1,0,0, 0,0,0);
    step("Z + gun right button", 1,0,0, 0,1,0);
    step("Z + F", 1,0,0, 0,0,0); step("Z + F", 1,1,0, 0,0,0);
    step("Z + G", 1,0,1, 0,0,0);
    step("gun right button alone", 0,0,0, 0,1,0);
    step("gun middle button", 0,0,0, 0,0,1);
    step("gun middle + right", 0,0,0, 0,1,1);
    step("gun left (trigger)", 0,0,0, 1,0,0);
    return 0;
}
