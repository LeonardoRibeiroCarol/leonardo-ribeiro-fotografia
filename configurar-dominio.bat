@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ============================================
echo  Configurar Dominio
echo ============================================
echo.
echo Digite seu dominio (ex: https://www.leonardoribeirofotografia.com.br)
echo Deixe vazio para manter o atual.
echo.
set /p DOMINIO="Dominio: "

if "%DOMINIO%"=="" (
    echo Nenhuma alteracao feita.
    pause
    exit /b 0
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$d = '%DOMINIO%'.TrimEnd('/');" ^
  "$cfg = Get-Content 'js\config.js' -Raw -Encoding UTF8;" ^
  "$cfg = $cfg -replace \"dominio: '[^']*'\", \"dominio: '$d'\";" ^
  "[System.IO.File]::WriteAllText('js\config.js', $cfg, (New-Object System.Text.UTF8Encoding $false));" ^
  "$props = Get-Content 'backend\src\main\resources\application.properties' -Raw -Encoding UTF8;" ^
  "$props = $props -replace 'app\.site\.domain=.*', \"app.site.domain=$d\";" ^
  "[System.IO.File]::WriteAllText('backend\src\main\resources\application.properties', $props, (New-Object System.Text.UTF8Encoding $false));" ^
  "$prod = Get-Content 'backend\src\main\resources\application-prod.properties' -Raw -Encoding UTF8;" ^
  "$prod = $prod -replace 'app\.site\.domain=.*', \"app.site.domain=$d\";" ^
  "[System.IO.File]::WriteAllText('backend\src\main\resources\application-prod.properties', $prod, (New-Object System.Text.UTF8Encoding $false));" ^
  "Set-Content 'robots.txt' (\"User-agent: *`nAllow: /`nDisallow: /admin/`nDisallow: /api/admin/`n`nSitemap: $d/sitemap.xml`n\") -Encoding UTF8;" ^
  "$pages = @('/', '/index.html', '/casamentos.html', '/aniversarios.html', '/ensaios.html', '/equipe.html', '/quem-somos.html');" ^
  "$xml = '<?xml version=\"1.0\" encoding=\"UTF-8\"?>`n<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">`n';" ^
  "foreach ($p in $pages) { $xml += \"  <url><loc>$d$p</loc></url>`n\" };" ^
  "$xml += '</urlset>';" ^
  "Set-Content 'sitemap.xml' $xml -Encoding UTF8;"

echo.
echo Dominio configurado: %DOMINIO%
echo Arquivos atualizados: js/config.js, application.properties, robots.txt, sitemap.xml
echo Reinicie o servidor para aplicar.
echo.
pause
