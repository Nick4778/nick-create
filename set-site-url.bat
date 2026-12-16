@echo off
setlocal
cd /d "%~dp0"
echo.
echo  Set the public site URL for share previews (og:image / og:url / canonical).
echo  Example: https://yourname.github.io/portfolio   (no trailing slash needed)
echo.
set /p SITEURL=Site URL: 
if "%SITEURL%"=="" (echo No URL entered.& pause & exit /b 1)
powershell -NoProfile -Command "$p=Join-Path $PWD 'index.html'; $u='%SITEURL%'.TrimEnd('/'); $t=[IO.File]::ReadAllText($p,[Text.Encoding]::UTF8); if($t.Contains('https://YOUR-DOMAIN')){ $t=$t.Replace('https://YOUR-DOMAIN',$u); [IO.File]::WriteAllText($p,$t,(New-Object Text.UTF8Encoding $false)); Write-Host 'Done. index.html updated.' } else { Write-Host 'Placeholder not found (already set?).' }"
echo.
pause
