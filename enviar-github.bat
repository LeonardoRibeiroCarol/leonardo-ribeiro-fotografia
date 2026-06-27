@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "GIT=C:\Program Files\Git\bin\git.exe"
if not exist "%GIT%" set "GIT=git"

where "%GIT%" >nul 2>&1
if errorlevel 1 (
    echo Git nao encontrado. Instale em: https://git-scm.com/download/win
    pause
    exit /b 1
)

echo ============================================
echo  Enviar projeto para o GitHub
echo ============================================
echo.

if not exist ".git" (
    echo Criando repositorio Git...
    "%GIT%" init -b main
)

echo.
echo Passo 1 — Crie um repositorio vazio no GitHub:
echo   https://github.com/new
echo   Nome sugerido: leonardo-ribeiro-fotografia
echo   NAO marque README, .gitignore ou licenca
echo.
set /p REPO_URL=Passo 2 — Cole a URL do repositorio (ex: https://github.com/SEU_USUARIO/leonardo-ribeiro-fotografia.git): 

if "%REPO_URL%"=="" (
    echo URL vazia. Execute o script novamente.
    pause
    exit /b 1
)

echo.
echo Adicionando arquivos...
"%GIT%" add -A
"%GIT%" status --short

echo.
set /p CONFIRM=Deseja criar o commit inicial? (S/N): 
if /i not "%CONFIRM%"=="S" (
    echo Cancelado. Arquivos ficaram preparados (git add).
    pause
    exit /b 0
)

"%GIT%" commit -m "Site Leonardo Ribeiro Fotografia - versao inicial"

"%GIT%" remote remove origin >nul 2>&1
"%GIT%" remote add origin "%REPO_URL%"

echo.
echo Enviando para o GitHub...
"%GIT%" push -u origin main

if errorlevel 1 (
    echo.
    echo Falha no push. Possiveis causas:
    echo   - Login no GitHub ainda nao feito
    echo   - URL do repositorio incorreta
    echo.
    echo Tente manualmente:
    echo   "%GIT%" push -u origin main
    pause
    exit /b 1
)

echo.
echo ============================================
echo  Projeto enviado com sucesso!
echo ============================================
echo.
echo Proximo passo — Netlify:
echo   1. https://app.netlify.com
echo   2. Add new site ^> Import from Git
echo   3. Build: node scripts/sync-titulos.js
echo   4. Publish: .
echo   5. Ative Identity + Git Gateway
echo   6. Edite textos em: https://seu-site.netlify.app/cms/
echo.
pause
