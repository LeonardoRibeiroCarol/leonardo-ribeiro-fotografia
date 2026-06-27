@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "MAVEN_HOME=%~dp0..\tools\apache-maven-3.9.6"
set "PATH=%MAVEN_HOME%\bin;%PATH%"

echo Iniciando Leonardo Ribeiro Fotografia...
echo Site: http://localhost:8080
echo Admin: http://localhost:8080/admin/login
echo Login: admin / admin123
echo.

where java >nul 2>&1
if errorlevel 1 (
    echo Java nao encontrado. Execute setup-e-iniciar.bat na raiz do projeto.
    pause
    exit /b 1
)

if exist "%MAVEN_HOME%\bin\mvn.cmd" (
    call "%MAVEN_HOME%\bin\mvn.cmd" spring-boot:run
) else (
    mvn spring-boot:run
)