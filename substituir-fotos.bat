@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ============================================
echo  Substituir Fotos — Leonardo Ribeiro
echo ============================================
echo.
echo 1. Coloque suas fotos em:
echo    uploads\casamentos\album01\
echo    uploads\aniversarios\album01\
echo    uploads\ensaios\album01\
echo    (veja uploads\LEIA-ME.txt)
echo.
echo 2. Abrindo pasta uploads...
start "" "%~dp0uploads"
echo.
echo 3. Sincronizando com as galerias...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sincronizar-fotos.ps1"
echo.
pause
