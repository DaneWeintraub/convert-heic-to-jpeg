[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    & .\tools\prepare_build.ps1
    & .\.venv\Scripts\python.exe -m PyInstaller --noconfirm --onefile --windowed `
        --name 'HEIC to JPEG' --icon app-icon.ico --add-data "app-icon.svg;." `
        --collect-all pi_heif heic_to_jpeg.py
    if ($LASTEXITCODE) { throw 'Portable build failed.' }
    Write-Host "Built: $PSScriptRoot\dist\HEIC to JPEG.exe"
} finally {
    Pop-Location
}
