@echo off
chcp 65001 >nul
title CyberMath Tube
cd /d "%~dp0"
echo جاري تشغيل CyberMath Tube على http://127.0.0.1:8765 ...
where python >nul 2>nul
if %errorlevel%==0 (
  start "" "http://127.0.0.1:8765"
  python -m http.server 8765 --bind 127.0.0.1
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1" -Port 8765
)
