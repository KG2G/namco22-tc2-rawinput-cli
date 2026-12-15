#!/bin/bash
# Time Crisis II - two players, two guns, one PC (Linux). Put this next to the AppImage (or set GAME to ./launch.sh in tc2/).
# EDIT the two device specs first: ./TimeCrisis2-x86_64.AppImage --list-gun-devices (an id piece, a number or /dev/input/eventN).
# Reading /dev/input needs the 'input' group: sudo usermod -aG input $USER, then log out and in.
# On Linux, keys reach only the window in front: the gun buttons (right click) are each player's own either way.
cd "$(dirname "$(readlink -f "$0")")" || exit 1
GAME=${GAME:-./TimeCrisis2-x86_64.AppImage}
P1=${P1:-"usb-0000:00:14.0-1"}          # player 1's gun: a piece of its id (evdev:<serial or usb path or name>)
P2=${P2:-"usb-0000:00:14.0-2"}          # player 2's gun
export TC2_NET_AUTOSTART=2
"$GAME" --host --gun-device "$P1" --bind pedal=right,f &
sleep 3
"$GAME" --instance 2 --join --gun-device "$P2" --bind pedal=right,g &
wait
