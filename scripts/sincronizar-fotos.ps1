# Sincroniza fotos de uploads/ para galerias/

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Project = Split-Path -Parent $Root
$UploadsRoot = Join-Path $Project "uploads"
$GaleriasRoot = Join-Path $Project "galerias"
$MaxPhotos = 15

$extensions = @(".jpg", ".jpeg", ".png", ".webp")
$totalPhotos = 0
$totalAlbums = 0

function Get-ImageFiles($dir) {
    Get-ChildItem -Path $dir -File | Where-Object {
        $extensions -contains $_.Extension.ToLower()
    } | Sort-Object Name
}

foreach ($catDir in Get-ChildItem -Path $UploadsRoot -Directory -ErrorAction SilentlyContinue) {
    if ($catDir.Name -eq "casamentos" -or $catDir.Name -eq "aniversarios" -or $catDir.Name -eq "ensaios") {
        $categoria = $catDir.Name
    } else {
        continue
    }

    foreach ($albumDir in Get-ChildItem -Path $catDir.FullName -Directory -ErrorAction SilentlyContinue) {
        if ($albumDir.Name -notmatch "^album\d{2}$") { continue }

        $destDir = Join-Path $GaleriasRoot "$categoria\$($albumDir.Name)"
        if (-not (Test-Path $destDir)) {
            New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        }

        $images = Get-ImageFiles $albumDir.FullName
        if ($images.Count -eq 0) { continue }

        # Remove fotos antigas do album
        Get-ChildItem -Path $destDir -File | Where-Object {
            $_.Name -match "^\d{2}\.(jpg|jpeg|png|webp)$"
        } | Remove-Item -Force

        $count = 0
        foreach ($img in $images) {
            if ($count -ge $MaxPhotos) { break }
            $num = "{0:D2}" -f ($count + 1)
            $destPath = Join-Path $destDir "$num.jpg"
            Copy-Item -Path $img.FullName -Destination $destPath -Force
            $count++
        }

        $titleFile = Join-Path $albumDir.FullName "titulo.txt"
        if (Test-Path $titleFile) {
            Copy-Item -Path $titleFile -Destination (Join-Path $destDir "titulo.txt") -Force
        }

        Write-Host "OK: $categoria/$($albumDir.Name) — $count foto(s)"
        $totalPhotos += $count
        $totalAlbums++
    }
}

Write-Host ""
if ($totalAlbums -eq 0) {
    Write-Host "Nenhuma foto encontrada em uploads/."
    Write-Host "Coloque fotos em: uploads/casamentos/album01/ (etc.)"
    Write-Host "Veja uploads/LEIA-ME.txt para instrucoes."
} else {
    Write-Host "Concluido: $totalPhotos foto(s) em $totalAlbums album(s)."
    Write-Host "Atualize o site no navegador (F5) para ver as mudancas."
}
