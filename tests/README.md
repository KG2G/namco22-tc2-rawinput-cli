# Tests

Both sets need the game built from upstream with the patch applied, on Linux, and your own ROMs (none are included).

## linked-pair: two linked copies, headless

`pair.sh` runs two copies of the game without windows, linked over this PC's network: the left hosts, the right joins. Each
puts in coins, starts, and plays (holds the pedal, sweeps shots) from scripted inputs (`TC2_PRESS`, `TC2_AIM`). `check.sh`
then reads each copy's link flag in gameplay and says whether the two are really linked; `trace.sh` dumps the game's link
block every frame. Run them from the built `tc2/` folder (or set `TC2_DIR`):

```bash
cd namco22-decompile/tc2
/path/to/tests/linked-pair/check.sh right_first           1500 1200   # player 2 starts first
/path/to/tests/linked-pair/check.sh right_during_select   1500 1560   # player 2 coins in while player 1 chooses a mode
/path/to/tests/linked-pair/check.sh left_during_select    1600 1410   # player 1 coins in while player 2 chooses
/path/to/tests/linked-pair/check.sh right_after_left      1500 1700   # player 2 joins after player 1's game started
/path/to/tests/linked-pair/check.sh simultaneous          1500 1410   # credited together: the known race
```

Each run takes about a minute. Run one pair at a time: both use the LAN game's UDP port. The numbers are the frames (of
each copy) of the first coin; the copies boot at slightly different times, so the race case needs the exact numbers.

Results with the patch (0.11.1): the first four LINKED, `simultaneous` NOT-LINKED (2 of 2 runs). `TC2_JOIN_FREE=1` (both
copies: `LEFTENV=TC2_JOIN_FREE=1 check.sh NAME L R TC2_JOIN_FREE=1`) runs without any hold, for comparison.

## input-binding: the controls without a window

`harness.c` links the real input code with a fake gun (a FIFO of evdev events) and prints the trigger and pedal bits for each
combination of keys and gun buttons.

```bash
TC2_DIR=/path/to/namco22-decompile/tc2 ./input-binding/build.sh
./input-binding/harness /tmp/gun.fifo                              # defaults
TC2_BIND="pedal=right,f" ./input-binding/harness /tmp/gun.fifo     # right click or F = the pedal
TC2_BIND="reload=right,f" ./input-binding/harness /tmp/gun.fifo    # right click or F = take cover
```
