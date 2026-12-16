# Building the game (no experience needed)

This project only shares the changes, not the game itself, so you build the game once on your own PC. A script does all of
it: you install one Windows feature, put two files in your Downloads folder, and paste one line.

You need your own copies of MAME's **`timecrs2.zip`** and **`namco_tssio.zip`**. They are not provided here, and the script
never uploads them anywhere.

## Windows 10 / 11

### 1. Install Ubuntu (once, about 5 minutes)

The game is built with Linux tools, which Windows can run itself ("WSL").

1. Click **Start**, type **PowerShell**, right-click **Windows PowerShell** and choose **Run as administrator**.
2. Type this and press **Enter**:

   ```
   wsl --install -d Ubuntu
   ```

3. **Restart** your PC when it asks.
4. After the restart, an **Ubuntu** window opens by itself (if not: Start, type **Ubuntu**, open it). It asks you to make a
   **username** and **password**: pick anything simple and remember the password. (Nothing appears while you type a password:
   that is normal.)

### 2. Put the two game files in Downloads

Put **`timecrs2.zip`** and **`namco_tssio.zip`** in your Windows **Downloads** folder (or on your Desktop). Keep the names
exactly like that, and don't unzip them.

### 3. Build

In the **Ubuntu** window, paste this line (right-click pastes) and press **Enter**:

```
curl -fsSL https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main/scripts/build-windows-wsl.sh | bash
```

It asks for your Ubuntu password once, then works by itself: **10 to 30 minutes** the first time. When it says **Done**, a
folder called **`TimeCrisis2-2player`** is on your Desktop.

### 4. Play

Open **`TimeCrisis2-2player`** on your Desktop and double-click **`TimeCrisis2.exe`**. (If Windows says "Windows protected your
PC": click **More info**, then **Run anyway**.)

For two players with two guns, follow **`TWO PLAYER GUIDE.md`** in that folder: double-click `list-guns.bat`, then put your
guns' ids in `2player.bat` with Notepad (right-click, **Edit**).

### If something goes wrong

| Message | What to do |
|---|---|
| `timecrs2.zip not found` / `namco_tssio.zip not found` | Check the file is in Downloads with exactly that name (Windows may hide `.zip`: it then shows as `timecrs2`). |
| `needs its ROM file` or `Still missing: ...` | The ZIP is a different version: you need MAME's `timecrs2` set (Time Crisis II, US TSS3 Ver. B). |
| It stops with `Killed` or runs out of memory | Run it again with fewer jobs: `curl -fsSL https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main/scripts/build-windows-wsl.sh \| JOBS=1 bash` |
| `wsl --install` says WSL is already installed | Open Ubuntu from the Start menu and go on with step 2. |

To update later (a new version of the patch), paste the same line again: it rebuilds and replaces the game on your Desktop.
Your settings and saves in that folder are kept.

## Linux

```
curl -fsSL https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main/scripts/build-linux.sh | bash -s -- ~/Downloads/timecrs2.zip ~/Downloads/namco_tssio.zip
```

It installs the build tools (Debian/Ubuntu, Fedora, Arch, openSUSE, ...: asks for your password once), builds, and tells you
how to start the game (`~/tc2-build/namco22-decompile/tc2/launch.sh`). Reading guns directly needs the `input` group:
`sudo usermod -aG input $USER`, then log out and in.

## By hand

The scripts do exactly this; see the [README](../README.md#applying-the-patch):

```bash
git clone https://github.com/spacestate1/namco22-decompile
cd namco22-decompile && git checkout 42ba591
git apply /path/to/tc2-gun-device-cli.patch
cd tc2 && ./build.sh /path/to/timecrs2.zip /path/to/namco_tssio.zip     # Linux
./build-windows.sh                                                       # the Windows .exe (MinGW-w64, posix threads)
```
