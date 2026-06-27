@echo off

setlocal EnableExtensions

cd /d "%~dp0"



echo ============================================

echo  Subir Fotos — Painel Admin (Java)

echo ============================================

echo.



netstat -aon | findstr :8080 | findstr LISTENING >nul 2>&1

if errorlevel 1 (

    echo O servidor ainda nao esta rodando.

    echo.

    echo 1. Execute primeiro: setup-e-iniciar.bat

    echo 2. Depois rode este script novamente.

    echo.

    pause

    exit /b 1

)



echo Servidor ativo em http://localhost:8080

echo.

echo PASSO A PASSO:

echo.

echo  1. Faca login no painel admin

echo     Usuario: admin

echo     Senha:   admin123

echo.

echo  2. Escolha a categoria (Casamentos, Aniversarios ou Ensaios)

echo.

echo  3. Clique em um album ou crie um novo (+ Novo album)

echo.

echo  4. Na pagina do album:

echo     - Clique em "+ Adicionar foto" OU

echo     - Arraste as fotos para a area tracejada

echo.

echo  5. Para trocar uma foto: clique no icone ^↻^ sobre ela

echo.

echo  Formatos: JPG, PNG ou WEBP

echo  Limite: 15 fotos por album (ate 20 MB cada)

echo.

echo  Alterar senha: http://localhost:8080/admin/senha

echo.

echo Abrindo o painel admin...

start "" "http://localhost:8080/admin/login"

echo.

pause

