# Builds assets/db and assets/db_parts on a fresh clone.
# Run: powershell -ExecutionPolicy Bypass -File tool/setup.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

function Invoke-Python {
    & python @args
    if ($LASTEXITCODE -ne 0) { throw "python $args failed ($LASTEXITCODE)" }
}

if (Select-String -Path tool/requirements.txt -Pattern '^\s*[^#\s]' -Quiet) {
    Invoke-Python -m pip install -r tool/requirements.txt
}
Invoke-Python tool/build_db.py
Invoke-Python tool/split_db.py
