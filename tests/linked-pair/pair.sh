#!/bin/bash
# pair.sh OUT FRAMES LEFT_COIN_AT RIGHT_COIN_AT [extra env for the right copy...]
# Two linked headless copies of the game: the left hosts a LAN game, the right joins it. Each puts in 4 coins (4 frames each,
# 40 apart) from its COIN_AT frame, pulls the trigger 200 frames later to start, then from $FIGHT on holds the pedal and sweeps
# shots across the screen. Run from the built tc2/ folder (or set TC2_DIR). $LEFTENV: extra env for the left copy.
# Screenshots every $EVERY frames into OUT/L and OUT/R (PNG, needs ImageMagick's `magick`); the logs are OUT/left.txt, OUT/right.txt.
OUT=$1; FR=$2; LC=$3; RC=$4; FIGHT=${FIGHT:-2800}
cd "${TC2_DIR:-.}" || exit 1
[ -x build/tc2 ] || { echo "run from the built tc2/ folder (build/tc2 not found), or set TC2_DIR"; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT/L" "$OUT/R"
coins() { echo "1@$1+4,1@$(($1+40))+4,1@$(($1+80))+4,1@$(($1+120))+4,10@$(($1+200))+6"; }
fight() { local s="20@$FIGHT+$((FR-FIGHT))" a="" i=0
  for ((f=FIGHT; f<FR; f+=8)); do s="$s,10@$f+3"; x=$(( (i*37)%90 + 5 )); y=$(( (i*53)%70 + 15 )); a="$a,0.$(printf %02d $x):0.$(printf %02d $y)@$f"; i=$((i+1)); done
  echo "$s|${a#,}"; }
FL=$(fight); FS=${FL%|*}; FA=${FL#*|}
N=$((FR*2830000))                                  # instructions: ~2.83 M a frame
env TC2_PRESS="$(coins $LC),$FS" TC2_AIM="$FA" TC2_SHOTS=$OUT/L:${EVERY:-600} TC2_NET_HOST=1 TC2_NET_AUTOSTART=2 TC2_LINKLOG=1 ${LEFTENV} ./build/tc2 reset $N > "$OUT/left.txt" 2>&1 &
sleep 1
env TC2_INSTANCE=2 TC2_PRESS="$(coins $RC),$FS" TC2_AIM="$FA" TC2_SHOTS=$OUT/R:${EVERY:-600} TC2_NET_DISCOVER=1 TC2_NET_AUTOSTART=2 TC2_LINKLOG=1 "${@:5}" ./build/tc2 reset $N > "$OUT/right.txt" 2>&1
wait
if command -v magick >/dev/null; then for s in L R; do for f in "$OUT"/$s/*.ppm; do [ -f "$f" ] && magick "$f" -resize 50% "${f%.ppm}.png" && rm "$f"; done; done; fi
grep -h LINKST "$OUT/left.txt" | grep -v "f1 " | sed 's/^/L /'; grep -h LINKST "$OUT/right.txt" | grep -v "f1 " | sed 's/^/R /'
