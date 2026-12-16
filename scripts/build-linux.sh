#!/bin/bash
# build-linux.sh -- build Time Crisis II for Linux with this patch, in one go.
#
#   curl -fsSL https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main/scripts/build-linux.sh | bash -s -- /path/to/timecrs2.zip /path/to/namco_tssio.zip
#
# With no paths, it looks for the two ZIPs in ~/Downloads, ~/Desktop and the current folder. It installs the build tools (with
# upstream's install-deps.sh: Debian/Ubuntu, Fedora, Arch, openSUSE, ...; asks for your password once), downloads the
# namco22-decompile source (the tested version), applies the patch and builds. Then: ~/tc2-build/namco22-decompile/tc2/launch.sh
# Options (environment variables): WORK=~/tc2-build  UPSTREAM_REF=42ba591  JOBS=n  SKIP_DEPS=1
set -e
REPO_RAW=${REPO_RAW:-https://raw.githubusercontent.com/KG2G/namco22-tc2-rawinput-cli/main}
UPSTREAM=${UPSTREAM:-https://github.com/spacestate1/namco22-decompile}
UPSTREAM_REF=${UPSTREAM_REF:-42ba591}          # 0.11.1: the version the patch was built and tested on
WORK=${WORK:-$HOME/tc2-build}
step() { printf '\n\033[1m==> %s\033[0m\n\n' "$*"; }
fail() { printf '\n\033[1;31m*** %s\033[0m\n\n' "$*" >&2; exit 1; }

find_zip() {
    local name=$1 d
    for d in "$HOME/Downloads" "$HOME/Desktop" "$PWD"; do [ -f "$d/$name" ] && { echo "$d/$name"; return 0; }; done
    return 1
}
ROM1=${1:-$(find_zip timecrs2.zip)} || true
ROM2=${2:-$(find_zip namco_tssio.zip)} || true
[ -f "$ROM1" ] || fail "timecrs2.zip not found: give its path, or put it in ~/Downloads."
[ -f "$ROM2" ] || fail "namco_tssio.zip not found: give its path, or put it in ~/Downloads."
ROM1=$(realpath "$ROM1"); ROM2=$(realpath "$ROM2")

step "Downloading the game's source ($UPSTREAM_REF) and the patch"
command -v git >/dev/null || fail "git is not installed (Debian/Ubuntu: sudo apt install git)"
mkdir -p "$WORK"; cd "$WORK"
if [ -d namco22-decompile/.git ]; then
    git -C namco22-decompile fetch -q origin
    git -C namco22-decompile reset -q --hard
    git -C namco22-decompile clean -qfd -e extracted -e build
else
    git clone -q "$UPSTREAM" namco22-decompile
fi
git -C namco22-decompile checkout -q "$UPSTREAM_REF"
curl -fsSL "$REPO_RAW/patches/tc2-gun-device-cli.patch" -o tc2-gun-device-cli.patch
git -C namco22-decompile apply "$WORK/tc2-gun-device-cli.patch"
echo "patch applied"

if [ -z "$SKIP_DEPS" ]; then step "Installing the build tools"; (cd namco22-decompile && ./install-deps.sh); fi

step "Building"
cd "$WORK/namco22-decompile/tc2"
./build.sh "$ROM1" "$ROM2"

step "Done"
echo "Play:  $WORK/namco22-decompile/tc2/launch.sh"
echo "List your guns:  $WORK/namco22-decompile/tc2/launch.sh --list-gun-devices"
echo "Two players: see examples/2player.sh and docs/GUIDE.md (set GAME=$WORK/namco22-decompile/tc2/launch.sh)"
