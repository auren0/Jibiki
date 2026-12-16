# Builds the Windows release, a portable zip and (if Inno Setup 6 is found) the installer into dist\.
param([switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
Set-Location $root

$version = ([regex]::Match((Get-Content pubspec.yaml -Raw), '(?m)^version:\s*([^+\s]+)')).Groups[1].Value
if (-not $SkipBuild) {
    flutter build windows --release
    if ($LASTEXITCODE) { throw 'flutter build failed' }
}

$stage = "$root\dist\Jibiki"
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item -Recurse build\windows\x64\runner\Release\* $stage
# Visual C++ runtime next to the exe, so neither zip nor installer needs admin rights.
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    Copy-Item "$env:SystemRoot\System32\$dll" $stage
}
Copy-Item THIRD_PARTY.md $stage

$zip = "$root\dist\jibiki-$version-windows-x64.zip"
Compress-Archive -Path $stage -DestinationPath $zip -Force

$iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($iscc) {
    & $iscc /Qp "/DAppVersion=$version" "$root\tool\installer\jibiki.iss"
    if ($LASTEXITCODE) { throw 'ISCC failed' }
} else {
    Write-Warning 'Inno Setup 6 not found: installer skipped.'
}
Get-ChildItem dist -File | ForEach-Object { '{0}  {1:N1} MB' -f $_.Name, ($_.Length / 1MB) }