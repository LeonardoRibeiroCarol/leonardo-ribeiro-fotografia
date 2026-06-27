# Copia fotos de uploads/equipe/ para img/equipe/

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Project = Split-Path -Parent $Root
$EquipeDir = Join-Path $Project "uploads\equipe"
$DestDir = Join-Path $Project "img\equipe"
$extensions = @(".jpg", ".jpeg", ".png", ".webp")

$members = @(
    @{ Name = "leonardo"; Label = "Leonardo Ribeiro" },
    @{ Name = "ana-carolina"; Label = "Ana Carolina Ribeiro" },
    @{ Name = "yasmin"; Label = "Yasmin Ribeiro" }
)

function Find-Image($dir, $baseName) {
    foreach ($ext in $extensions) {
        $path = Join-Path $dir ($baseName + $ext)
        if (Test-Path $path) { return $path }
    }
    return $null
}

if (-not (Test-Path $EquipeDir)) {
    New-Item -ItemType Directory -Path $EquipeDir -Force | Out-Null
    Write-Host "Pasta criada: uploads\equipe\"
    Write-Host "Coloque leonardo, ana-carolina e yasmin (JPG ou PNG) e execute novamente."
    exit 0
}

if (-not (Test-Path $DestDir)) {
    New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
}

$count = 0

foreach ($member in $members) {
    $source = Find-Image $EquipeDir $member.Name
    if (-not $source) { continue }

    $ext = [System.IO.Path]::GetExtension($source).ToLower()
    if ($ext -eq ".jpeg") { $ext = ".jpg" }
    $dest = Join-Path $DestDir ($member.Name + $ext)

    Copy-Item -Path $source -Destination $dest -Force
    Write-Host "OK: $($member.Label) -> img\equipe\$($member.Name)$ext"
    $count++
}

Write-Host ""
if ($count -eq 0) {
    Write-Host "Nenhuma foto encontrada em uploads\equipe\."
    Write-Host "Use estes nomes:"
    Write-Host "  leonardo.jpg ou leonardo.png"
    Write-Host "  ana-carolina.jpg ou ana-carolina.png"
    Write-Host "  yasmin.jpg ou yasmin.png"
    Write-Host ""
    Write-Host "Recomendado: 600 x 800 px (vertical)"
} else {
    Write-Host "Concluido: $count foto(s) atualizada(s)."
    Write-Host "Recarregue http://localhost:8080/equipe.html (Ctrl+F5)"
}
