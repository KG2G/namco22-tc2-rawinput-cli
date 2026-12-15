@echo off
rem Lists the guns and mice Time Crisis II can read directly, with the number, name and id --gun-device takes.
cd /d "%~dp0"
TimeCrisis2.exe --list-gun-devices
pause
