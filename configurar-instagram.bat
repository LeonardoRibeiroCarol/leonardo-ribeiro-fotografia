@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ============================================
echo  Configurar Instagram
echo ============================================
echo.
echo Digite seu perfil do Instagram.
echo Exemplos:
echo   leonardoribeirofotografia
echo   https://www.instagram.com/leonardoribeirofotografia/
echo.
set /p INSTA="Instagram: "

if "%INSTA%"=="" (
    echo Nenhuma alteracao feita.
    pause
    exit /b 0
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$u = '%INSTA%'.Trim();" ^
  "if ($u -notmatch '^https?://') { $u = 'https://www.instagram.com/' + $u.TrimStart('@').TrimEnd('/') + '/' };" ^
  "$cfg = Get-Content 'js\config.js' -Raw -Encoding UTF8;" ^
  "$cfg = $cfg -replace \"instagram: '[^']*'\", \"instagram: '$u'\";" ^
  "[System.IO.File]::WriteAllText('js\config.js', $cfg, (New-Object System.Text.UTF8Encoding $false));" ^
  "$html = Get-Content 'index.html' -Raw -Encoding UTF8;" ^
  "$html = $html -replace 'href=\"https://www\\.instagram\\.com/[^\"]*\"', \"href=`\"$u`\"\";" ^
  "[System.IO.File]::WriteAllText('index.html', $html, (New-Object System.Text.UTF8Encoding $false));"

echo.
echo Instagram configurado.
echo Recarregue o site (Ctrl+F5).
echo.
pause
