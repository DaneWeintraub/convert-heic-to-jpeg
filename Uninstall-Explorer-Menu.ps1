[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
foreach ($extension in '.heic', '.heif') {
    $verbKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\ConvertToJpeg"
    if (Test-Path -LiteralPath $verbKey) {
        Remove-Item -LiteralPath $verbKey -Recurse -Force
    }
}

Write-Host 'Removed the Convert to JPEG Explorer menu for this Windows user.' -ForegroundColor Green
