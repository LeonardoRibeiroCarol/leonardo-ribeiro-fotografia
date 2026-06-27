@echo off

setlocal EnableExtensions

cd /d "%~dp0"



echo ============================================

echo  Titulos — Albuns de Casamento

echo ============================================

echo.

echo 1. Edite os nomes em:

echo    scripts\titulos.json   (secao "casamentos")

echo.

echo    Exemplo:

echo    "Casamento Joao e Maria",

echo    "Casamento Lucas e Fernanda",

echo    ... (12 titulos, um por album)

echo.

echo 2. Abrindo titulos.json...

start "" notepad "%~dp0scripts\titulos.json"

echo.

echo 3. Aplicando titulos nos albuns...

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\fix-titulos.ps1"

echo.

echo Pronto. Recarregue http://localhost:8080/casamentos.html

echo.

pause

