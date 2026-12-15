# Testing

## What was tested

Built on Linux from upstream 0.11.1 with the patch, with a MAME `timecrs2` ROM set. The Windows `.exe` was cross-built
(MinGW-w64) from the same source; the changed files compile there with no errors or warnings, and the `.exe` needs only DLLs
that come with Windows. The patch also applies to 0.12.0, where the changed files compile and the input test gives the same
results.

| What | How | Result |
|---|---|---|
| Reading a gun directly (Linux) | A fake gun: a FIFO of evdev events opened with `--gun-device /path` | Position and buttons read correctly; select by number, name, `none`; a gun that appears later is picked up |
| `--list-gun-devices` | Run on Linux | Lists devices; says why when none can be read |
| `--bind` | [tests/input-binding](../tests/input-binding): the real input code, a fake gun, keys in SDL's state | Defaults unchanged; `pedal=right,f`: right click and F hold the pedal, Z and middle no longer; `reload=right,f`: right click and F take cover even with the pedal held |
| Reload in Time Crisis II | Headless game, the gun forced off-screen (a temporary test hook, not in the patch) vs. the pedal let go | Off-screen, with or without a shot: the gun stays empty. Pedal let go 40 frames: full again |
| Joining a linked game | [tests/linked-pair](../tests/linked-pair): two headless copies linked over LAN, scripted coins and shots, the link flag read in gameplay | See below |

Joining (with the patch):

| Case | Result |
|---|---|
| Player 2 starts first | linked |
| Player 2 coins in while player 1 chooses a mode | linked |
| Player 1 coins in while player 2 chooses a mode | linked |
| Player 2 joins after player 1's game started | linked |
| Both credited in the same moment | not linked (2 of 2) |

Before the patch's rule (no hold at all), the same "credited together" case was linked in 1 of 4 runs; upstream's 25-second
hold avoided it by never letting player 2 coin in during player 1's first 25 seconds.

## Not tested

- On real Windows hardware: the Raw Input device names, `--list-gun-devices` in a Command Prompt, keys read in either window.
- With real light guns (Sinden or others) on either system.
- Crisis Zone, which shares the input code: it gets the Reload (take cover) row too; whether it reloads only in cover was not
  checked.

## Reporting a problem

Start the game with `TC2_GUNLOG=1` set (Windows: `set TC2_GUNLOG=1` in the Command Prompt first) and include `tc2.log` (and
`tc2_2.log` for player 2). Check the logs before you share them: they can contain your device names and ids.
