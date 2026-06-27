$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$JsonPath = Join-Path $Root "..\content\titulos.json"
$Data = Get-Content $JsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
$utf8 = New-Object System.Text.UTF8Encoding $false

foreach ($cat in $Data.PSObject.Properties.Name) {
    $titles = $Data.$cat
    for ($i = 0; $i -lt $titles.Count; $i++) {
        $albumNum = "{0:D2}" -f ($i + 1)
        $path = Join-Path (Split-Path -Parent $Root) "galerias\$cat\album$albumNum\titulo.txt"
        if (Test-Path (Split-Path $path -Parent)) {
            if ($titles[$i] -is [string]) {
                $title = $titles[$i]
            } else {
                $title = $titles[$i].titulo
            }
            [System.IO.File]::WriteAllText($path, $title, $utf8)
        }
    }
}

Write-Host "Titulos atualizados."
