# Gera titulo.txt e imagens placeholder para galerias

$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

$Categories = @{
    casamentos = @(
        "Casamento João e Maria", "Casamento Lucas e Fernanda", "Casamento Rafael e Ana",
        "Casamento Pedro e Juliana", "Casamento Marcos e Camila", "Casamento Andre e Beatriz",
        "Casamento Felipe e Larissa", "Casamento Gustavo e Patricia", "Casamento Ricardo e Amanda",
        "Casamento Bruno e Carolina", "Casamento Diego e Renata", "Casamento Thiago e Vanessa"
    )
    aniversarios = @(
        "Aniversario de 1 Ano - Sofia", "Aniversario de 5 Anos - Miguel", "Aniversario de 15 Anos - Isabella",
        "Aniversario de 30 Anos - Roberto", "Aniversario de 40 Anos - Claudia", "Aniversario de 50 Anos - Antonio",
        "Aniversario de 7 Anos - Helena", "Aniversario de 10 Anos - Gabriel", "Aniversario de 18 Anos - Laura",
        "Aniversario de 25 Anos - Fernanda", "Aniversario de 3 Anos - Arthur", "Aniversario de 60 Anos - Maria"
    )
    ensaios = @(
        "Ensaio Gestante - Mariana", "Ensaio Casal - Paulo e Leticia", "Ensaio Individual - Julia",
        "Ensaio Familia - Silva", "Ensaio Newborn - Theo", "Ensaio Corporativo - Tech Corp",
        "Ensaio Externo - Praia", "Ensaio Urbano - Centro", "Ensaio Noiva - Caroline",
        "Ensaio Debutante - Bianca", "Ensaio Pets - Luna e Max", "Ensaio Book - Modelo Ana"
    )
}

Add-Type -AssemblyName System.Drawing

function New-PlaceholderJpeg {
    param([string]$Path, [int]$Width, [int]$Height, [int]$R, [int]$G, [int]$B)
    $dir = Split-Path $Path -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $bmp = New-Object System.Drawing.Bitmap($Width, $Height)
    $graphics = [System.Drawing.Graphics]::FromImage($bmp)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($R, $G, $B))
    $graphics.FillRectangle($brush, 0, 0, $Width, $Height)
    $graphics.Dispose()
    $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $bmp.Dispose()
}

$colors = @(
    @(20,20,20), @(30,28,25), @(25,22,18), @(35,32,28),
    @(18,18,22), @(28,25,30), @(22,20,18), @(32,30,26)
)

foreach ($cat in $Categories.Keys) {
    $titles = $Categories[$cat]
    for ($i = 0; $i -lt $titles.Count; $i++) {
        $albumNum = "{0:D2}" -f ($i + 1)
        $albumDir = Join-Path $Root "galerias\$cat\album$albumNum"
        New-Item -ItemType Directory -Path $albumDir -Force | Out-Null
        Set-Content -Path (Join-Path $albumDir "titulo.txt") -Value $titles[$i] -Encoding utf8NoBOM

        for ($p = 1; $p -le 15; $p++) {
            $photoNum = "{0:D2}" -f $p
            $photoPath = Join-Path $albumDir "$photoNum.jpg"
            $c = $colors[($i + $p) % $colors.Count]
            $r = [Math]::Min(255, $c[0] + $p * 3)
            $g = [Math]::Min(255, $c[1] + $p * 2)
            $b = [Math]::Min(255, $c[2] + $p)
            New-PlaceholderJpeg -Path $photoPath -Width 800 -Height 600 -R $r -G $g -B $b
        }
    }
    New-Item -ItemType Directory -Path (Join-Path $Root "uploads\$cat") -Force | Out-Null
}

$siteImages = @{
    "banners\hero.jpg" = @(1920, 1080, 20, 18, 15)
    "img\estudio.jpg" = @(1200, 800, 28, 25, 22)
    "img\equipe\leonardo.jpg" = @(600, 800, 25, 22, 20)
    "img\equipe\ana-carolina.jpg" = @(600, 800, 30, 28, 25)
    "img\equipe\yasmin.jpg" = @(600, 800, 22, 20, 18)
}

foreach ($rel in $siteImages.Keys) {
    $spec = $siteImages[$rel]
    $path = Join-Path $Root $rel
    New-PlaceholderJpeg -Path $path -Width $spec[0] -Height $spec[1] -R $spec[2] -G $spec[3] -B $spec[4]
}

Write-Host "Galerias criadas com sucesso em $Root"
