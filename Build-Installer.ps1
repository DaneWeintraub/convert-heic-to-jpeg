[CmdletBinding()]
param([string]$CompilerPath)

$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
if (-not $CompilerPath) {
    $candidates = @(
        (Join-Path $projectRoot 'build\installer-tools\Inno Setup 6\ISCC.exe'),
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    )
    $CompilerPath = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $CompilerPath -or -not (Test-Path -LiteralPath $CompilerPath)) {
    throw 'Install Inno Setup 6, or pass -CompilerPath pointing to ISCC.exe.'
}
Push-Location $projectRoot
try {
    & .\tools\prepare_build.ps1
    & $python -m PyInstaller --noconfirm --onedir --windowed --name 'HEIC to JPEG' `
        --distpath dist\installer-app --workpath build\installer-app --specpath build `
        --icon "$projectRoot\app-icon.ico" --add-data "$projectRoot\app-icon.svg;." `
        --collect-all pi_heif heic_to_jpeg.py
    if ($LASTEXITCODE -ne 0) { throw 'Converter build failed.' }
    & $python tools\collect_licenses.py
    if ($LASTEXITCODE -ne 0) { throw 'Dependency notice collection failed.' }
    & $CompilerPath installer.iss
    if ($LASTEXITCODE -ne 0) { throw 'Installer compilation failed.' }
    $setup = Get-Item 'dist\HEIC-to-JPEG-Setup-1.1.1.exe'
    $hash = (Get-FileHash -LiteralPath $setup.FullName -Algorithm SHA256).Hash
    "$hash  $($setup.Name)" | Set-Content -Encoding Ascii ($setup.FullName -replace '\.exe$', '.sha256.txt')
    Write-Host "Built $($setup.Name) with SHA-256 $hash"
} finally {
    Pop-Location
}
