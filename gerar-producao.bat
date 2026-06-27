@echo off
setlocal EnableExtensions

cd /d "%~dp0"
set "MAVEN_HOME=%~dp0tools\apache-maven-3.9.6"
set "PATH=%MAVEN_HOME%\bin;%PATH%"

echo Gerando pacote de producao...
cd backend
call "%MAVEN_HOME%\bin\mvn.cmd" -q clean package -DskipTests

if errorlevel 1 (
    echo Falha no build.
    pause
    exit /b 1
)

echo.
echo Build concluido: backend\target\fotografia-1.0.0.jar
echo.
echo Para executar em producao:
echo   cd backend
echo   java -jar target\fotografia-1.0.0.jar
echo.
pause
