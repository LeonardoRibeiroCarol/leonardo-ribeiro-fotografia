@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo Reiniciando servidor...
call parar-servidor.bat
ping 127.0.0.1 -n 3 >nul
call setup-e-iniciar.bat
