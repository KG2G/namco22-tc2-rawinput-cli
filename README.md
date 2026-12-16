# Time Crisis II: two guns on one PC, a patch

A patch for the Time Crisis II port in [namco22-decompile](https://github.com/spacestate1/namco22-decompile)
(Namco System 23, `tc2/`). It makes two-player play with two light guns on one PC easier, from the command line,
and fixes a few problems with joining a linked game.

**No game files are included.** This repository has no ROMs, no ZIPs, and no built game program (the game program is
translated from the ROM, so it is never shared here). You need your own MAME `timecrs2.zip` and `namco_tssio.zip`, and you
build the game yourself from the upstream source with this patch applied.

## What it adds

| | |
|---|---|
| `--list-gun-devices` | Lists the guns and mice the game can read directly (number, name, id), then quits. |
| `--gun-device SPEC` | Aim with one device, read directly (Windows Raw Input, Linux evdev): its number, part of its name, part of its id (e.g. `PID_0F01`), a path, or `none`. |
| `--gun-map MAP` | What a gun's full range covers: `desktop` (default), `monitor`, `window`. |
| `--bind ACTION=INPUTS` | What presses `trigger`, `pedal`, `reload` or `coin`: this copy's gun buttons (`left`, `right`, `middle`, `side1`, `side2`) and keys. On Windows, bound keys work even when the other player's window is in front. |
| `--join-wait SECONDS` | Optional: bring back upstream's old 25-second wait before player 2 can join. |
| **Reload (take cover)** | A new control (also on Esc > Controls): take cover while held. Time Crisis II reloads only in cover. |
| **Joining** | Player 2 can join at once instead of waiting 25 seconds (details in [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md)). |
| **Fixes** | A gun chosen on Windows is remembered again; Windows shows gun names ("Sinden Lightgun"); a gun plugged in late is picked up. |

All command-line settings last for that run only; the game's saved settings are not changed.

## Quick start (two players, two guns, Windows)

1. **Build the game: [docs/BUILD.md](docs/BUILD.md).** No experience needed: install Ubuntu with one command
   (`wsl --install -d Ubuntu`), put `timecrs2.zip` and `namco_tssio.zip` in Downloads, paste one line. A ready-to-play
   folder appears on your Desktop.
2. Find each gun's id once: [docs/GUIDE.md](docs/GUIDE.md), step 2.
3. Edit [examples/2player.bat](examples/2player.bat) with your two ids and double-click it:

```bat
start "" TimeCrisis2.exe --host --gun-device PID_0F01 --bind pedal=right,f
timeout /t 3 >nul
start "" TimeCrisis2.exe --instance 2 --join --gun-device PID_0F02 --bind pedal=right,g
```

Each player's right click (on their own gun) or their own key works the pedal.

## Applying the patch

Made against upstream release **0.11.1** (commit `42ba591`), where it was built and tested; it also applies cleanly to
**0.12.0** (`18e6b97`), which did not change the files it touches.

```bash
git clone https://github.com/spacestate1/namco22-decompile
cd namco22-decompile
git checkout 42ba591                     # or a later release
git apply /path/to/patches/tc2-gun-device-cli.patch
cd tc2
./build.sh /path/to/timecrs2.zip /path/to/namco_tssio.zip     # Linux build
./build-windows.sh                                             # Windows .exe (needs a MinGW-w64 cross compiler)
```

The Windows build ends up in `tc2/windows-release/`: put your two ZIPs in its `roms` folder.

## Documentation

- [docs/BUILD.md](docs/BUILD.md): building the game, step by step (Windows and Linux), with one-line scripts in [scripts/](scripts/)
- [docs/GUIDE.md](docs/GUIDE.md): step by step, two players with two guns on one PC
- [docs/OPTIONS.md](docs/OPTIONS.md): every option this patch adds
- [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md): what the patch changes in the code, and why
- [docs/TESTING.md](docs/TESTING.md): what was tested, how, and what is still open
- [examples/](examples/): batch files and shell scripts to start from
- [tests/](tests/): the scripts used to test the linked game and the controls

## Known limits

- If both players finish putting in their credit within about 0.1 s of each other, player 2 can still end up outside
  the linked game (their kills don't count). Start a new game if that happens.
- The Windows-specific parts (Raw Input names, keys read in either window) compile and build, but were not tested on
  real Windows hardware with two guns.

## License

MIT, like the upstream project: see [LICENSE](LICENSE). Time Crisis II is a trademark of Bandai Namco; this project is
not affiliated with or endorsed by them.
