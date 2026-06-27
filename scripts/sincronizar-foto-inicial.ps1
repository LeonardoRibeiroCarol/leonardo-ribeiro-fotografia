# Copia fotos de uploads/inicio/ para banners/ e img/

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Project = Split-Path -Parent $Root
$InicioDir = Join-Path $Project "uploads\inicio"
$extensions = @(".jpg", ".jpeg", ".png", ".webp")

function Find-Image($dir, $baseName) {
    foreach ($ext in $extensions) {
        $path = Join-Path $dir ($baseName + $ext)
        if (Test-Path $path) { return $path }
    }
    return $null
}

function Copy-AsJpg($source, $dest) {
    $destDir = Split-Path -Parent $dest
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }
    Copy-Item -Path $source -Destination $dest -Force
}

if (-not (Test-Path $InicioDir)) {
    New-Item -ItemType Directory -Path $InicioDir -Force | Out-Null
    Write-Host "Pasta criada: uploads\inicio\"
    Write-Host "Coloque hero.jpg (banner) e/ou estudio.jpg (secao sobre) e execute novamente."
    exit 0
}

$count = 0

$hero = Find-Image $InicioDir "hero"
if ($hero) {
    Copy-AsJpg $hero (Join-Path $Project "banners\hero.jpg")
    Write-Host "OK: banner principal -> banners\hero.jpg"
    $count++
}

$estudio = Find-Image $InicioDir "estudio"
if ($estudio) {
    Copy-AsJpg $estudio (Join-Path $Project "img\estudio.jpg")
    Write-Host "OK: foto sobre -> img\estudio.jpg"
    $count++
}

Write-Host ""
if ($count -eq 0) {
    Write-Host "Nenhuma foto encontrada em uploads\inicio\."
    Write-Host "Coloque arquivos com estes nomes:"
    Write-Host "  hero.jpg     — banner grande no topo (recomendado 1920x1080)"
    Write-Host "  estudio.jpg  — foto da secao 'Arte em cada clique' (1200x800)"
} else {
    Write-Host "Concluido: $count foto(s) atualizada(s). Recarregue o site (Ctrl+F5)."
}
