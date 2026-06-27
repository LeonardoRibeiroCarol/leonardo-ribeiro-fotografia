@echo off

setlocal EnableExtensions

cd /d "%~dp0"



echo ============================================

echo  Fotos da Equipe

echo ============================================

echo.

echo 1. Coloque suas fotos em:

echo    uploads\equipe\leonardo.jpg

echo    uploads\equipe\ana-carolina.jpg

echo    uploads\equipe\yasmin.jpg

echo    (JPG ou PNG — veja uploads\equipe\LEIA-ME.txt)

echo.

echo 2. Abrindo pasta uploads\equipe...

if not exist "uploads\equipe" mkdir "uploads\equipe"

start "" "%~dp0uploads\equipe"

echo.

echo 3. Sincronizando...

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sincronizar-fotos-equipe.ps1"

echo.

pause

