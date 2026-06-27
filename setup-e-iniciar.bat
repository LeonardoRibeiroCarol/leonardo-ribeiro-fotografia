@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "MAVEN_HOME=%~dp0tools\apache-maven-3.9.6"
set "PATH=%MAVEN_HOME%\bin;%PATH%"

echo ============================================
echo  Leonardo Ribeiro Fotografia
echo ============================================
echo.

where java >nul 2>&1
if errorlevel 1 (
    echo Java nao encontrado. Instalando JDK 17...
    winget install -e --id EclipseAdoptium.Temurin.17.JDK --accept-package-agreements --accept-source-agreements
    echo.
    echo Feche e reabra o terminal, depois execute este script novamente.
    pause
    exit /b 0
)

if not exist "%MAVEN_HOME%\bin\mvn.cmd" (
    echo Maven nao encontrado. Baixando...
    if not exist "tools" mkdir tools
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "$zip='tools\maven.zip'; Invoke-WebRequest -Uri 'https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath tools -Force; Remove-Item $zip"
    if errorlevel 1 (
        echo Falha ao baixar Maven.
        pause
        exit /b 1
    )
)

for /f "tokens=5" %%a in ('netstat -aon ^| findstr :8080 ^| findstr LISTENING') do (
    echo Porta 8080 em uso. Encerrando processo %%a...
    taskkill /F /PID %%a >nul 2>&1
)

echo.
echo Site:  http://localhost:8080
echo Admin: http://localhost:8080/admin/login
echo Login: admin / admin123
echo.
echo Para parar o servidor: parar-servidor.bat
echo.

cd backend
call "%MAVEN_HOME%\bin\mvn.cmd" spring-boot:run
