@echo off
rem Time Crisis II - two players, two guns, one PC (Windows).
rem EDIT the two PID_... values to your own guns' ids first (docs/GUIDE.md, step 2).
rem Right click on each player's own gun, or their key (F / G), works the pedal.
rem Real foot pedals that send a key or button: add it to the list, e.g. pedal=right,f,z
cd /d "%~dp0"
set TC2_NET_AUTOSTART=2
start "" TimeCrisis2.exe --host --gun-device PID_0F01 --bind pedal=right,f
timeout /t 3 >nul
start "" TimeCrisis2.exe --instance 2 --join --gun-device PID_0F02 --bind pedal=right,g
