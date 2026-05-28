# Altere somente esta variavel com o caminho que voce quer analisar.
$Caminho = "C:\"

function Format-Size {
    param([long]$Bytes)

    if ($Bytes -ge 1TB) { return "{0:N2} TB" -f ($Bytes / 1TB) }
    if ($Bytes -ge 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return "{0:N2} MB" -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return "{0:N2} KB" -f ($Bytes / 1KB) }
    return "$Bytes B"
}

$root = Resolve-Path -LiteralPath $Caminho -ErrorAction Stop
$folders = @(Get-ChildItem -LiteralPath $root -Directory -Force -ErrorAction SilentlyContinue)
$totalFolders = $folders.Count
$currentFolder = 0

if ($totalFolders -eq 0) {
    Write-Host "Nenhuma pasta encontrada em: $root"
    return
}

$results = foreach ($folder in $folders) {
    $currentFolder++

    Write-Progress `
        -Activity "Calculando tamanho das pastas" `
        -Status $folder.FullName `
        -PercentComplete (($currentFolder / $totalFolders) * 100)

    $measure = Get-ChildItem -LiteralPath $folder.FullName -File -Recurse -Force -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum

    $size = $measure.Sum

    if ($null -eq $size) {
        $size = 0
    }

    [PSCustomObject]@{
        Pasta    = $folder.Name
        Tamanho  = Format-Size -Bytes $size
        Arquivos = $measure.Count
        Bytes    = [long]$size
    }
}

$results |
    Sort-Object Bytes -Descending |
    Select-Object Pasta, Tamanho, Arquivos

Write-Progress -Activity "Calculando tamanho das pastas" -Completed