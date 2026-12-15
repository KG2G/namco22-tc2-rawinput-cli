@echo off
rem Time Crisis II - one player with one gun read directly (Windows), the pedal on right click or F.
rem EDIT the PID_... value first (docs/GUIDE.md, step 2), or use the gun's number: --gun-device 2
cd /d "%~dp0"
start "" TimeCrisis2.exe --gun-device PID_0F01 --bind pedal=right,f
