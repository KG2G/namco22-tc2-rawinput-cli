# How the patch works

The patch is a set of source changes (a `git diff`) to upstream's `tc2/` folder and docs. Applied and compiled, the changes
are part of the game program; the patch file itself is only needed to build.

| File (upstream) | What changes |
|---|---|
| `tc2/src/tc2_main.c` | The new command-line options |
| `tc2/src/eng/eng_rawptr.c`, `.h` | Reading a gun directly: fixes, names, hot-plug, the device list, keys in any window |
| `tc2/src/eng/ss22_input.c`, `.h` | `--bind`, the "take cover" control, `--gun-device` for one run |
| `tc2/src/tc2_input.c` | The Reload (take cover) control |
| `tc2/src/tc2_link.c` | Joining a linked game |
| `docs/CLI.md`, `tc2/packaging/*/HOW TO PLAY`, `tc2/launch.sh` | Documentation |

## 1. Choosing the aiming device

Upstream could already read one gun directly (Linux evdev, Windows Raw Input) instead of the system pointer, which merges every
mouse and gun into one: Esc > Controls > Gun device, or the `TC2_GUN_DEVICE` environment variable.

- **The options** (`tc2_main.c`) are read before anything else starts and set the variables the game already reads
  (`TC2_GUN_DEVICE`, `TC2_GUN_MAP`). `--gun-device` also sets `TC2_GUN_ONCE`, so the choice is not written to the settings
  file, and `none` selects the system pointer.
- **Second copy.** Esc > Online > "Second player on this computer" starts a second copy with this copy's environment; the
  patch clears `TC2_GUN_ONCE` and `TC2_BIND` first, so the second copy keeps its own gun and controls (`tc2_link.c`).
- **The device list** (`--list-gun-devices`) scans and prints. A Windows build has no console of its own, so it attaches to
  the Command Prompt it was started from, or shows a message box.

## 2. Reading a gun directly: fixes

- **A saved gun on Windows was never selected again.** A Windows device id is its HID path, `\\?\HID#...`. Upstream treated a
  name starting with `\` as a file path, and on Windows that lookup always failed: a gun picked in Controls was lost at every
  start, and the second copy's gun was never found. It now matches the id.
- **Names on Windows.** Upstream named each device `Mouse VID_xxxx PID_xxxx`. The patch asks the device for its own HID
  product and maker strings (`HidD_GetProductString` from `hid.dll`, loaded at run time), e.g. "Sinden Lightgun".
- **Plugged in later.** If the chosen gun is not connected (or is unplugged), the game looks for it again every 3 seconds
  (Linux) or takes it the moment it sends input (Windows).
- **A copy onto itself.** The rescan passed the chosen id back into the select function, which then copied it onto itself
  when the device was missing (undefined behaviour); it now works on a copy.

## 3. Joining a linked game

Upstream held player 2's coin, trigger and pedal until player 1's game had run for 25 seconds, because an early join could
leave player 2 "COM": their kills stopped counting. Two linked copies were run headless with scripted coins and shots, and the
game's own link block was read each frame. Its outgoing payload has a flag at `0x802F3913`:

| Flag | Meaning |
|---|---|
| `0x80` | This cabinet started the game |
| `0x40` | This cabinet joined its partner's game |
| `0x00` | Neither: not linked (player 2's score stays 0) |

Linked = one `0x80` and one `0x40`. Results:

| Case | Result |
|---|---|
| Player 2 starts first | linked |
| Player 2 joins after player 1's game started (0.5 s after was tested) | linked |
| Player 1 coins in while player 2 is on SELECT GAME MODE | linked (with the new rule) |
| Player 2 coins in while player 1 is on SELECT GAME MODE | linked (with the new rule) |
| Both credited in the same moment, both on SELECT GAME MODE | **not linked** |

When both cabinets are on the mode screen together, both are offered LINK PLAY and the game's start-together handshake mostly
fails over this link, which is a few frames slower than the real cabinet cable (no link frames were lost: it is the timing).

**The new rule** (`tc2_link.c`): a cabinet that has no credit yet keeps its coins (and trigger) while its partner is on the
mode screen; the coins are counted and paid in once the partner has chosen. A cabinet that already has a credit is never held:
holding its choice makes the partner wait until the 15-second timer, and it still ends unlinked. What is left is a race when
both are credited within the link's latency, about 0.1 s. `--join-wait SECONDS` brings back upstream's wait.

## 4. Reload and `--bind`

**Reload in Time Crisis II is taking cover.** Tested headless: an empty gun pointed off-screen, with or without a shot, stays
empty; the pedal let go for 40 frames refills it. Upstream's R key / side button "reload" (inherited from Time Crisis 1)
points the gun off-screen, which does not reload in this game.

- **The Reload (take cover) control** (`tc2_input.c`) is a new action that, while held, releases the pedal whatever else holds
  it (a new action kind, `SS22_AX_COVER`, in `ss22_input`). It has no default key; Esc > Controls or `--bind reload=...`
  gives it one. Upstream's R / side-button off-screen behaviour is unchanged.
- **`--bind`** (`ss22_input.c`, `cli_binds_load`) keeps, for each action, a list of keys and a mask of mouse buttons for this
  run. The first `--bind` of an action replaces what it had; each input named is taken away from the actions without a
  `--bind`, so one button never does two things.
- **Mouse buttons are per gun.** With a gun device chosen, the buttons come from that device (`eng_rawptr`), not from the
  system mouse, so player 1's right click never reaches player 2's copy.
- **Keys in any window** (`eng_rawptr_key_down`). A window normally gets the keyboard only while it is in front, so with two
  copies only one would see F or G. On Windows the keys named in `--bind` are read with `GetAsyncKeyState`, whatever window is
  in front. On Linux they still need the window in front.
