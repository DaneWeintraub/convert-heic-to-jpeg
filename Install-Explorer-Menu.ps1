[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$executable = Join-Path $projectRoot 'dist\HEIC to JPEG.exe'

if (-not (Test-Path -LiteralPath $executable)) {
    throw "The converter has not been built. Run Build.ps1 first."
}

foreach ($extension in '.heic', '.heif') {
    $verbKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\ConvertToJpeg"
    $commandKey = Join-Path $verbKey 'command'
    New-Item -Path $commandKey -Force | Out-Null
    Set-Item -Path $verbKey -Value 'Convert to JPEG'
    New-ItemProperty -Path $verbKey -Name 'Icon' -Value "`"$executable`",0" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $verbKey -Name 'MultiSelectModel' -Value 'Player' -PropertyType String -Force | Out-Null
    Set-Item -Path $commandKey -Value "`"$executable`" `"%1`""
}

Write-Host 'Installed the Convert to JPEG Explorer menu for this Windows user.' -ForegroundColor Green
Write-Host 'On Windows 11, right-click a HEIC file and look under Show more options.'
