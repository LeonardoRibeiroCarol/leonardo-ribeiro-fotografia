@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo Baixando fotos de demonstracao (Picsum Photos)...
echo Isso substitui as imagens placeholder por fotos reais de exemplo.
echo Requer conexao com a internet.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\baixar-fotos-demo.ps1"
pause
