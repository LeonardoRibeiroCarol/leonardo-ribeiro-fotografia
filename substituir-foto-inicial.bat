@echo off

setlocal EnableExtensions

cd /d "%~dp0"



echo ============================================

echo  Foto da Pagina Inicial

echo ============================================

echo.

echo 1. Coloque suas fotos em:

echo    uploads\inicio\hero.jpg      — banner do topo

echo    uploads\inicio\estudio.jpg  — secao "Arte em cada clique" (opcional)

echo.

echo    Veja uploads\inicio\LEIA-ME.txt

echo.

echo 2. Abrindo pasta uploads\inicio...

if not exist "uploads\inicio" mkdir "uploads\inicio"

start "" "%~dp0uploads\inicio"

echo.

echo 3. Sincronizando...

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sincronizar-foto-inicial.ps1"

echo.

pause

