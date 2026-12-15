#!/bin/bash
# trace.sh OUT LEFT_COIN RIGHT_COIN FROM-TO : the game's link block (0x802F3500.., 0x802F3910..) every frame FROM-TO on both copies
# ([LINKB] lines in OUT/left.txt and OUT/right.txt). Run from the built tc2/ folder (or set TC2_DIR).
OUT=$1; LC=$2; RC=$3; RANGE=$4; FR=${FR:-3000}
cd "${TC2_DIR:-.}" || exit 1
rm -rf "$OUT"; mkdir -p "$OUT"
coins() { echo "1@$1+4,1@$(($1+40))+4,1@$(($1+80))+4,1@$(($1+120))+4,10@$(($1+200))+6"; }
N=$((FR*2830000))
TC2_PRESS="$(coins $LC)" TC2_NET_HOST=1 TC2_NET_AUTOSTART=2 TC2_LINKLOG=2 TC2_LINKB=$RANGE ./build/tc2 reset $N > "$OUT/left.txt" 2>&1 &
sleep 1
TC2_INSTANCE=2 TC2_PRESS="$(coins $RC)" TC2_NET_DISCOVER=1 TC2_NET_AUTOSTART=2 TC2_LINKLOG=2 TC2_LINKB=$RANGE ./build/tc2 reset $N > "$OUT/right.txt" 2>&1
wait
