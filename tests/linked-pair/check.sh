#!/bin/bash
# check.sh NAME LEFT_COIN RIGHT_COIN [extra env for the right copy...]
# One linked run (pair.sh, 4200 frames), then the game's link flag of each copy at frame 3600 (in gameplay): the payload byte
# 0x802F3913 -- 0x80 = started the game, 0x40 = joined the partner's, 0x00 = not linked. LINKED = one 0x80 and one 0x40.
# Output in ${OUT_DIR:-/tmp}/c_NAME. Examples (frames of each copy; the left's game starts ~200 frames after its 4th coin):
#   check.sh right_first      1500 1200     check.sh right_after_left 1500 1700     check.sh simultaneous 1500 1410
HERE=$(cd "$(dirname "$0")" && pwd)
D=${OUT_DIR:-/tmp}/c_$1
LEFTENV="$LEFTENV TC2_LINKLOG=2 TC2_LINKB=3600-3600" FIGHT=2900 EVERY=4200 "$HERE/pair.sh" "$D" 4200 "$2" "$3" TC2_LINKLOG=2 TC2_LINKB=3600-3600 "${@:4}" > "$D.log" 2>&1
fl() { grep "^\[LINKB\] f3600" "$D/$1.txt" | awk '{print substr($12,7,2)}'; }
L=$(fl left); R=$(fl right)
case "$L$R" in 8040|4080) v=LINKED;; *) v=NOT-LINKED;; esac
echo "$1: L coin $2, R coin $3 -> flags L=$L R=$R  $v   holds L=$(grep -c 'start HELD' "$D/left.txt") R=$(grep -c 'start HELD' "$D/right.txt")"
