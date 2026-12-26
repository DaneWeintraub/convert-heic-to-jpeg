# Shared by the portable build and the per-user installer.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$python = Join-Path $root '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python)) {
    python -m venv (Join-Path $root '.venv')
    if ($LASTEXITCODE) { throw 'Could not create the Python build environment.' }
}
& $python -c "import sys, struct; sys.exit(0 if sys.version_info[:2] == (3, 11) and struct.calcsize('P') == 8 else 1)"
if ($LASTEXITCODE) { throw 'Use 64-bit Python 3.11 for this build.' }
& $python -m pip install --disable-pip-version-check --only-binary=:all: -r (Join-Path $root 'requirements.txt')
if ($LASTEXITCODE) { throw 'Could not install the build dependencies.' }
& $python (Join-Path $root 'tools\make_icon.py')
if ($LASTEXITCODE) { throw 'Icon generation failed.' }
