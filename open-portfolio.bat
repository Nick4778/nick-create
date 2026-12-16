@echo off
setlocal
cd /d "%~dp0"
title Nick Portfolio - local server
set "PORT=8000"
rem To always use Brave, remove "rem " from the next line and fix the path if needed:
rem set "BROWSER=C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe"
set "URL=http://localhost:%PORT%/"
if not exist index.html (
  echo Cannot find index.html in this folder: %CD%
  pause
  exit /b 1
)
set "IP="
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch 'vEthernet|WSL|Loopback|VMware|VirtualBox|Bluetooth' -and ($_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*') } | Select-Object -First 1 -ExpandProperty IPAddress"`) do set "IP=%%I"
echo.
echo  On this PC     : %URL%
if defined IP echo  On your phone  : http://%IP%:%PORT%/  (same Wi-Fi)
echo.
netstat -ano | findstr /C:":%PORT% " | findstr /C:"LISTENING" >nul
if not errorlevel 1 (
  echo Server is already running on port %PORT%. Opening the browser only.
  if defined BROWSER (start "" "%BROWSER%" "%URL%") else (start "" "%URL%")
  timeout /t 3 >nul
  exit /b 0
)
if defined BROWSER (
  start "" /b powershell -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Seconds 2; Start-Process '%BROWSER%' -ArgumentList '%URL%'"
) else (
  start "" /b powershell -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Seconds 2; Start-Process '%URL%'"
)
echo Server is running. Keep this window open while you preview.
echo Close this window (or press Ctrl+C) to stop the server.
echo Browser shows an old version? Press Ctrl+F5.
echo.
where python >nul 2>nul
if not errorlevel 1 (
  python -m http.server %PORT%
) else (
  py -m http.server %PORT%
)
echo.
echo Server stopped.
pause
