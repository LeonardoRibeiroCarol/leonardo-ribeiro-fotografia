@echo off
setlocal EnableExtensions
cd /d "%~dp0\backend"

if not exist "target\fotografia-1.0.0.jar" (
    echo JAR nao encontrado. Execute gerar-producao.bat primeiro.
    pause
    exit /b 1
)

echo Executando em modo producao...
echo Site:  http://localhost:8080
echo Admin: http://localhost:8080/admin/login
echo.

java -jar target\fotografia-1.0.0.jar
