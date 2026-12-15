@echo off
rem Time Crisis II - two players, two guns, with real foot pedals (Windows).
rem The pedals work as usual; right click on each player's own gun, or their key (F / G),
rem takes cover while held (= reload). EDIT the two PID_... values first (docs/GUIDE.md, step 2).
cd /d "%~dp0"
set TC2_NET_AUTOSTART=2
start "" TimeCrisis2.exe --host --gun-device PID_0F01 --bind reload=right,f
timeout /t 3 >nul
start "" TimeCrisis2.exe --instance 2 --join --gun-device PID_0F02 --bind reload=right,g
