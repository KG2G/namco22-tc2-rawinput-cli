#!/bin/bash
# build-windows-wsl.sh -- build Time Crisis II for Windows with this patch, inside WSL (Ubuntu on Windows), in one go.
#
#   curl -fsSL https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main/scripts/build-windows-wsl.sh | bash
#
# What it does:
#   1. installs the build tools (asks for your Ubuntu password once)
#   2. downloads the namco22-decompile source (the tested version) and applies the patch
#   3. finds timecrs2.zip and namco_tssio.zip in your Windows Downloads folder (or on your Desktop)
#   4. builds TimeCrisis2.exe (10-30 minutes, the first time)
#   5. puts a ready-to-play "TimeCrisis2-2player" folder on your Windows Desktop: the game, your ROMs in roms\, the guide and
#      the example batch files
# Nothing is sent anywhere: your ROM files stay on your PC.
#
# Options (environment variables): ROMS=/path/to/folder  WORK=~/tc2-build  UPSTREAM_REF=42ba591  JOBS=2  SKIP_DEPS=1
set -e
REPO_RAW=${REPO_RAW:-https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main}
UPSTREAM=${UPSTREAM:-https://github.com/spacestate1/namco22-decompile}
UPSTREAM_REF=${UPSTREAM_REF:-42ba591}          # 0.11.1: the version the patch was built and tested on
WORK=${WORK:-$HOME/tc2-build}
step() { printf '\n\033[1m==> %s\033[0m\n\n' "$*"; }
fail() { printf '\n\033[1;31m*** %s\033[0m\n\n' "$*" >&2; exit 1; }

grep -qi microsoft /proc/version 2>/dev/null || fail "This script is for WSL (Ubuntu on Windows). On Linux, use scripts/build-linux.sh."
command -v apt-get >/dev/null || fail "This script needs Ubuntu (or Debian) in WSL: wsl --install -d Ubuntu"

# Windows folders, as WSL sees them
win_folder() { local p; p=$(powershell.exe -NoProfile -Command "[Environment]::GetFolderPath('$1')" 2>/dev/null | tr -d '\r'); [ -n "$p" ] && wslpath "$p"; }
DESKTOP=$(win_folder Desktop) || true
PROFILE=$(win_folder UserProfile) || true
[ -n "$DESKTOP" ] && [ -d "$DESKTOP" ] || fail "Could not find your Windows Desktop folder."

step "Looking for timecrs2.zip and namco_tssio.zip"
find_zip() {
    local name=$1 d
    for d in ${ROMS:+"$ROMS"} "$PROFILE/Downloads" "$DESKTOP" "$PROFILE/Documents"; do
        [ -f "$d/$name" ] && { echo "$d/$name"; return 0; }
    done
    return 1
}
ROM1=$(find_zip timecrs2.zip) || fail "timecrs2.zip not found. Put it in your Windows Downloads folder (or on your Desktop) and run this again."
ROM2=$(find_zip namco_tssio.zip) || fail "namco_tssio.zip not found. Put it in your Windows Downloads folder (or on your Desktop) and run this again."
echo "found: $ROM1"; echo "found: $ROM2"

if [ -z "$SKIP_DEPS" ]; then
    step "Installing the build tools (your Ubuntu password, once)"
    sudo apt-get update
    sudo apt-get install -y build-essential cmake pkg-config python3 git curl \
        libsdl2-dev libgl-dev zlib1g-dev gcc-mingw-w64-x86-64
    # the game uses pthreads: Ubuntu's MinGW compiler must be its "posix" variant (the default "win32" one has no pthread.h)
    if [ -x /usr/bin/x86_64-w64-mingw32-gcc-posix ]; then
        sudo update-alternatives --set x86_64-w64-mingw32-gcc /usr/bin/x86_64-w64-mingw32-gcc-posix >/dev/null || true
    fi
fi

step "Downloading the game's source ($UPSTREAM_REF) and the patch"
mkdir -p "$WORK"; cd "$WORK"
if [ -d namco22-decompile/.git ]; then
    git -C namco22-decompile fetch -q origin
    git -C namco22-decompile reset -q --hard
    git -C namco22-decompile clean -qfd -e extracted -e build -e build-win
else
    git clone -q "$UPSTREAM" namco22-decompile
fi
git -C namco22-decompile checkout -q "$UPSTREAM_REF"
curl -fsSL "$REPO_RAW/patches/tc2-gun-device-cli.patch" -o tc2-gun-device-cli.patch
git -C namco22-decompile apply "$WORK/tc2-gun-device-cli.patch"
echo "patch applied"

# the build needs ~1 GB of memory per parallel compile: WSL gets half the PC's memory by default
MEM_GB=$(awk '/MemTotal/ {printf "%d", $2 / 1048576}' /proc/meminfo)
JOBS=${JOBS:-$(( MEM_GB / 2 > 0 ? MEM_GB / 2 : 1 ))}; [ "$JOBS" -gt "$(nproc)" ] && JOBS=$(nproc)
export JOBS

step "Building (this takes a while: $JOBS at a time)"
cd "$WORK/namco22-decompile/tc2"
./build.sh "$ROM1" "$ROM2"
./build-windows.sh

step "Putting the game on your Desktop"
OUT="$DESKTOP/TimeCrisis2-2player"
mkdir -p "$OUT"
cp -r windows-release/. "$OUT/"
cp "$ROM1" "$ROM2" "$OUT/roms/"
for f in 2player.bat 2player-reload-button.bat 1player-gun.bat list-guns.bat; do
    [ -f "$OUT/$f" ] || curl -fsSL "$REPO_RAW/examples/$f" -o "$OUT/$f" || true    # kept if already there (your edited ids)
done
curl -fsSL "$REPO_RAW/docs/GUIDE.md" -o "$OUT/TWO PLAYER GUIDE.md" || true

step "Done"
echo "The game is in the TimeCrisis2-2player folder on your Desktop."
echo "  - Double-click TimeCrisis2.exe to play."
echo "  - For two players with two guns: double-click list-guns.bat, then edit 2player.bat (see TWO PLAYER GUIDE.md)."
