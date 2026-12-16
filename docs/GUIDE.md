# Two players, two guns, one PC

Each copy of the game reads its own gun directly (Windows Raw Input, Linux evdev), so two guns no longer fight over the one
mouse pointer. The two copies play the arcade's LINK PLAY: player 1 is the left/red cabinet (Richard), player 2 the
right/blue one (Keith).

## 1. Build or install

Build the game with this patch applied: [BUILD.md](BUILD.md) does it in one step and puts a ready-to-play
`TimeCrisis2-2player` folder (with your ROMs already in its `roms` folder) on your Desktop. If you built it by hand:

1. Put your `timecrs2.zip` and `namco_tssio.zip` into the build's `roms` folder.
2. Run `TimeCrisis2.exe` once. It unpacks the ROMs on first start.

## 2. Find each gun's id (once)

1. Start the game, press **Esc**, go to **Controls > Gun device**.
2. Fire player 1's gun and press Left/Right until the row shows **"<- moving"**. Note the number, for example "2 of 4".
3. Do the same with player 2's gun.
4. Close the game. In a Command Prompt in the game folder, run:

   ```
   TimeCrisis2.exe --list-gun-devices
   ```

   ```
   Pointing devices (--gun-device N, a name fragment or the id; --gun-device none = the system pointer):
      1  Sinden Lightgun                    mouse or gun
         id \\?\HID#VID_16C0&PID_0F01&MI_00#8&2a1b3c4d&0&0000#{378de44c-56ef-11d1-bc8c-00a0c91e6bf6}
      2  Sinden Lightgun                    mouse or gun
         id \\?\HID#VID_16C0&PID_0F02&MI_00#8&5e6f7a8b&0&0000#{378de44c-56ef-11d1-bc8c-00a0c91e6bf6}
   ```

   (An illustration: your devices, ids and numbers will differ.)

5. Find the two numbers you noted. For each, copy a piece of the `id` that only that gun has, such as `PID_0F01`. If both
   guns have the same PID, use the code after the second `#`, like `8&2a1b3c4d`.

The id stays the same when a gun is replugged or the PC restarts; the numbers can change. Two guns of the same model often
show the same name, so a name (`--gun-device Sinden`) would always pick the first one.

## 3. Start both players

Edit [examples/2player.bat](../examples/2player.bat) with your two ids and put it in the game folder:

```bat
@echo off
cd /d "%~dp0"
set TC2_NET_AUTOSTART=2
start "" TimeCrisis2.exe --host --gun-device PID_0F01 --bind pedal=right,f
timeout /t 3 >nul
start "" TimeCrisis2.exe --instance 2 --join --gun-device PID_0F02 --bind pedal=right,g
```

| Part | What it does |
|---|---|
| `--host` / `--join` | Player 1's copy hosts, player 2's copy joins it (over this PC's network, no internet needed) |
| `--instance 2` | Player 2 gets its own settings and saves (`tc2_2.cfg`, ...) |
| `TC2_NET_AUTOSTART=2` | Skips the Ready/Start step in Esc > Online |
| `--gun-device ...` | Which gun this copy reads |
| `--bind pedal=right,f` | Right click on **this copy's gun**, or F, works the pedal: hold = out of cover, let go = take cover (and reload) |

### Pedal rules

- `--bind pedal=...` replaces the pedal's default inputs (Z, X and the middle button). If you have real foot pedals that send
  a key or button, add it to the list: `--bind pedal=right,f,z`.
- Inputs: `left`, `right`, `middle`, `side1`, `side2` (the gun's buttons) and key names (`F`, `G`, `Z`, `Space`, `F1`, ...).
- On Windows, keys given with `--bind` work even when the other player's window is in front. They are read system-wide, so
  they also reach the game while you type in another program. On Linux a key only reaches the window in front.
- `--bind` is for that run only: Esc > Controls and the saved settings are not changed.

The one-click alternative: start the game, Esc > Online > **Second player on this computer**. A second copy opens and joins
by itself; pick each copy's gun in Controls > Gun device (it is remembered).

## 4. Play

Put in coins with **5** in each window (4 coins = 1 credit by default) and pull the trigger to start. Either player can start
first, and the other can join at any time. If your partner is on the **SELECT GAME MODE** screen, your coins wait a second or
two until they have chosen, then go in by themselves.

Sinden guns need the white border: **F8** in each window, or Controls > Gun border.

## Linux

The same options work with the AppImage or `./launch.sh`; reading `/dev/input` needs the `input` group
(`sudo usermod -aG input $USER`, then log out and in). See [examples/2player.sh](../examples/2player.sh).
