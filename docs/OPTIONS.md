# Options added by the patch

Options go after the program's name: `TimeCrisis2.exe --gun-device 2`, `./TimeCrisis2-x86_64.AppImage --gun-device 2`,
`./launch.sh --gun-device 2`. They hold for that run only; the settings file and Esc > Controls are not changed.
Upstream's own options (`--host`, `--join`, `--instance`, `--pos`, `--set KEY=VALUE`, ...) are in upstream's `docs/CLI.md`.

## Aiming device

| Option | What it does |
|---|---|
| `--list-gun-devices` | Print the devices the game can read directly, with the number, name and id `--gun-device` takes, then quit. On Windows it prints into the Command Prompt it was started from, or shows a message box when double-clicked. |
| `--gun-device SPEC` | Aim with that device instead of the system pointer. SPEC is its number from the list, part of its name (`Sinden`), part of its id (`PID_0F01`), a path (`/dev/input/event7`, Linux), or `none` / `system` for the system pointer. A device that is not plugged in yet is taken as soon as it appears (checked every 3 seconds). |
| `--gun-map MAP` | What the device's full range covers: `desktop` (every monitor, like the system pointer: the default), `monitor` (the window's monitor), `window`. Also `0`, `1`, `2`. |

Same as an environment variable: `TC2_GUN_DEVICE`, `TC2_GUN_MAP` (upstream's; these are saved to the settings file when it
has no gun yet, the option is not).

## Controls

`--bind ACTION=INPUTS`, repeated for more actions.

| ACTION | |
|---|---|
| `trigger` | Fire. |
| `pedal` | The foot pedal: hold to come out of cover. |
| `reload` | Reload = **take cover while held** (the pedal is let go, whatever holds it). Time Crisis II reloads only in cover. |
| `coin` | Insert a coin. |
| `service`, `test`, `op_up`, `op_down`, `op_enter` | The operator's buttons. |

INPUTS, comma-separated:

| Input | |
|---|---|
| `left` (`mouse1`), `right` (`mouse2`), `middle` (`mouse3`), `side1` (`mouse4`, `back`), `side2` (`mouse5`, `forward`) | A button of this copy's gun (with `--gun-device`) or of the mouse. |
| `F`, `G`, `Z`, `Space`, `Return`, `Left Shift`, `F1`, `Keypad 1`, ... | A key (SDL key names). |

- The first `--bind` of an action replaces its inputs (from the defaults and the settings file); a second `--bind` of the
  same action adds to them.
- Each input given is taken away from every action that has no `--bind`: `--bind reload=right` makes the right button
  reload instead of working the pedal.
- On **Windows**, keys given with `--bind` are read whatever window is in front (letters, digits, F1-F12, the keypad digits,
  Space, Return, Tab, Backspace, the arrows, Shift / Ctrl / Alt, Insert, Delete, Home, End, Page Up / Down). Other keys, and
  every key on Linux, reach only the window in front.

Examples:

```
--bind pedal=right,f                 right click or F works the pedal (Z and the middle button no longer do)
--bind pedal=right,f,z               ... and Z too (a foot pedal that sends Z)
--bind reload=side1,r                the side button or R takes cover (the right button still works the pedal)
--bind trigger=left,space            the trigger or Space fires
```

## Joining a linked game

| Option | What it does |
|---|---|
| `--join-wait SECONDS` | On player 2's copy: player 2 can coin in only once player 1's game has run this long. Default `0` (off): see [HOW-IT-WORKS.md](HOW-IT-WORKS.md#3-joining-a-linked-game). `25` is upstream's old behaviour. |

## For testing

| Variable | |
|---|---|
| `TC2_GUNLOG=1` | Log which devices were found and which one is used (`[GUN]` lines in `tc2.log`). |
| `TC2_JOIN_FREE=1` | No join hold at all (the linked-game tests). |
