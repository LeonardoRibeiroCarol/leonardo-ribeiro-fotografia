@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "NODE=C:\Program Files\nodejs\node.exe"
set "NPM=C:\Program Files\nodejs\npm.cmd"
set "GIT=C:\Program Files\Git\bin\git.exe"

echo ============================================
echo  Configurar Netlify
echo  Leonardo Ribeiro Fotografia
echo ============================================
echo.

if not exist "%NODE%" (
    echo Node.js nao encontrado. Instalando...
    winget install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
    if not exist "%NODE%" (
        echo Instale Node.js e execute este script novamente.
        pause
        exit /b 1
    )
)

echo [OK] Node.js
"%NODE%" --version

echo.
echo Testando build do Netlify...
"%NODE%" scripts\sync-titulos.js
if errorlevel 1 (
    echo Erro no build. Corrija antes de continuar.
    pause
    exit /b 1
)
echo [OK] Build local

echo.
echo ============================================
echo  PASSO 1 — GitHub (obrigatorio para o CMS)
echo ============================================
echo.
"%GIT%" rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo Git nao inicializado. Execute primeiro: enviar-github.bat
    pause
    exit /b 1
)

for /f %%i in ('"%GIT%" rev-list --count HEAD 2^>nul') do set COMMITS=%%i
if "%COMMITS%"=="0" (
    echo Ainda nao ha commit no Git.
    echo Execute: enviar-github.bat
    pause
    exit /b 1
)

"%GIT%" remote get-url origin >nul 2>&1
if errorlevel 1 (
    echo Repositorio GitHub ainda nao configurado.
    echo Execute: enviar-github.bat
    pause
    exit /b 1
)

for /f "delims=" %%u in ('"%GIT%" remote get-url origin 2^>nul') do set REPO=%%u
echo [OK] GitHub: %REPO%

echo.
echo ============================================
echo  PASSO 2 — Criar site no Netlify
echo ============================================
echo.
echo Abrindo o Netlify no navegador...
echo.
echo Na tela do Netlify, faca:
echo   1. Add new site ^> Import an existing project
echo   2. Conecte o GitHub e escolha o repositorio
echo   3. As opcoes abaixo ja estao no netlify.toml:
echo        Build command:  node scripts/sync-titulos.js
echo        Publish dir:    .
echo   4. Clique em Deploy site
echo.
start https://app.netlify.com/start

echo.
echo ============================================
echo  PASSO 3 — Ativar editor de textos (CMS)
echo ============================================
echo.
echo Depois do primeiro deploy, no painel Netlify:
echo   Site configuration ^> Identity ^> Enable Identity
echo   Identity ^> Services ^> Enable Git Gateway
echo   Identity ^> Registration ^> Invite only
echo   Identity ^> Invite users ^> seu e-mail
echo.
echo Editar textos: https://SEU-SITE.netlify.app/cms/
echo.
set /p SITE_URL=Cole aqui a URL do site Netlify (ex: https://algo.netlify.app) ou Enter para pular: 

if not "%SITE_URL%"=="" (
    echo.
    echo Abrindo o CMS...
    start "%SITE_URL%/cms/"
    echo.
    echo Para usar seu dominio depois:
    echo   Site configuration ^> Domain management ^> Add domain
    echo   Dominio: www.leonardoribeirofotografia.com.br
)

echo.
echo ============================================
echo  Configuracao preparada!
echo ============================================
echo.
pause
