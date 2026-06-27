# Baixa fotos de demonstracao do Picsum Photos (requer internet)

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Project = Split-Path -Parent $Root

function Save-Photo($Url, $Path) {
    $dir = Split-Path $Path -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    try {
        Invoke-WebRequest -Uri $Url -OutFile $Path -UseBasicParsing -TimeoutSec 30
        Write-Host "OK: $Path"
    } catch {
        Write-Host "Falha: $Path - $($_.Exception.Message)"
    }
}

Write-Host "Baixando fotos de demonstracao..."
Write-Host ""

Save-Photo "https://picsum.photos/seed/lrf-hero/1920/1080" (Join-Path $Project "banners\hero.jpg")
Save-Photo "https://picsum.photos/seed/lrf-estudio/1200/800" (Join-Path $Project "img\estudio.jpg")
Save-Photo "https://picsum.photos/seed/lrf-leonardo/600/800" (Join-Path $Project "img\equipe\leonardo.jpg")
Save-Photo "https://picsum.photos/seed/lrf-ana/600/800" (Join-Path $Project "img\equipe\ana-carolina.jpg")
Save-Photo "https://picsum.photos/seed/lrf-yasmin/600/800" (Join-Path $Project "img\equipe\yasmin.jpg")

$categories = @("casamentos", "aniversarios", "ensaios")
foreach ($cat in $categories) {
    for ($i = 1; $i -le 12; $i++) {
        $album = "{0:D2}" -f $i
        $base = Join-Path $Project "galerias\$cat\album$album"
        if (-not (Test-Path $base)) { continue }
        for ($p = 1; $p -le 15; $p++) {
            $photo = "{0:D2}" -f $p
            $seed = "lrf-$cat-$album-$photo"
            $path = Join-Path $base "$photo.jpg"
            Save-Photo "https://picsum.photos/seed/$seed/800/600" $path
        }
    }
}

Write-Host ""
Write-Host "Concluido. Reinicie o site se estiver rodando."
