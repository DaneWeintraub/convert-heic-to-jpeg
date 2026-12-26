[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path $root ('.smoke-test\installer-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
$installDir = Join-Path $testRoot 'Installed App'
$uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{B6A7340C-16D1-476C-8B89-5D5409B9215B}_is1'
if (Test-Path $uninstallKey) { throw 'An installed copy already exists; test in another Windows account.' }
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'HEIC to JPEG.lnk'
if (Test-Path -LiteralPath $shortcut) { throw 'A Start menu shortcut already exists; test in another Windows account.' }
$backups = @{}
foreach ($ext in '.heic','.heif') {
    $key = "HKCU\Software\Classes\SystemFileAssociations\$ext\shell\ConvertToJpeg"
    if (Test-Path ($key.Replace('HKCU\','HKCU:\'))) {
        $backup = Join-Path $testRoot ($ext + '.reg')
        & reg.exe export $key $backup /y | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Registry backup failed.' }
        $backups[$ext] = $backup
    }
}
try {
    $setup = Join-Path $root 'dist\HEIC-to-JPEG-Setup-1.1.1.exe'
    $p = Start-Process $setup -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/SP-',('/DIR="' + $installDir + '"'),('/LOG="' + $testRoot + '\install.log"')) -WindowStyle Hidden -PassThru -Wait
    if ($p.ExitCode -ne 0) { throw "Setup failed: $($p.ExitCode)" }
    if (-not (Test-Path $uninstallKey) -or -not (Test-Path -LiteralPath $shortcut)) { throw 'Missing uninstall registration or shortcut.' }
    foreach ($ext in '.heic','.heif') {
        $key = "HKCU:\Software\Classes\SystemFileAssociations\$ext\shell\ConvertToJpeg"
        $command = (Get-Item ($key + '\command')).GetValue('')
        $expected = '"' + $installDir + '\HEIC to JPEG.exe" --explorer "%1"'
        if ($command -ne $expected) { throw "Incorrect command: $command" }
        if ((Get-Item $key).GetValue('MultiSelectModel') -ne 'Player') { throw 'Missing multi-select registration.' }
    }
    & "$root\.venv\Scripts\python.exe" "$PSScriptRoot\verify_installed.py" $installDir $testRoot
    if ($LASTEXITCODE -ne 0) { throw 'Installed conversion test failed.' }
    $photo = Join-Path $testRoot 'Photos with spaces\First photo.heic'
    $p = Start-Process -FilePath $photo -Verb ConvertToJpeg -PassThru -Wait
    if (-not (Test-Path -LiteralPath (Join-Path $testRoot 'Photos with spaces\First photo (3).jpg'))) {
        throw 'Windows Shell verb did not convert the photo.'
    }
    Write-Output 'PASS: installation, registrations, Start menu, installed conversions, Windows Shell verb.'
} finally {
    $uninstaller = Join-Path $installDir 'unins000.exe'
    if (Test-Path -LiteralPath $uninstaller) {
        $p = Start-Process $uninstaller -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART',('/LOG="' + $testRoot + '\uninstall.log"')) -WindowStyle Hidden -PassThru -Wait
        if ($p.ExitCode -ne 0) { Write-Error "Uninstall failed: $($p.ExitCode)" -ErrorAction Continue }
    }
    $removed = -not (Test-Path $uninstallKey) -and -not (Test-Path -LiteralPath $shortcut) -and -not (Test-Path -LiteralPath (Join-Path $installDir 'HEIC to JPEG.exe'))
    foreach ($ext in '.heic','.heif') {
        $key = "HKCU:\Software\Classes\SystemFileAssociations\$ext\shell\ConvertToJpeg"
        if (Test-Path $key) { $removed = $false }
        if ($backups.ContainsKey($ext)) {
            & reg.exe import $backups[$ext] | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "Could not restore original $ext menu. Backup: $($backups[$ext])" }
        }
    }
    if (-not $removed) { throw 'Uninstall did not remove all application registrations/files.' }
    Write-Output "PASS: uninstall cleanup; original menus restored. Evidence: $testRoot"
}
