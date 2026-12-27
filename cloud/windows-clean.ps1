# From a fresh clone only. CARZON_HOME may point at an isolated verified download cache.
param([string]$Java=$env:JAVA_HOME,[string]$Sdk=$env:ANDROID_SDK_ROOT)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
if (!$env:CARZON_HOME) { $env:CARZON_HOME=Join-Path (Get-Location) '.tools' }
$env:JAVA_HOME=$Java
$env:ANDROID_SDK_ROOT=$Sdk
$env:ADB_SERVER_SOCKET='disabled:offline-build'
if ((Test-Path argent21/.import) -or (Test-Path build)) { throw 'Use a fresh clone' }
foreach($cmd in 'verify','bootstrap','configure'){
    $arguments = @()
    if ($cmd -eq 'bootstrap'){ $arguments=@('--android','--windows') }
    python "cloud/$cmd.py" @arguments
    if ($LASTEXITCODE) { throw "$cmd failed" }
}
$editor=Join-Path $env:CARZON_HOME 'Godot_v3.6.3-stable_win64.exe'
& $editor --no-window --audio-driver Dummy --path argent21 --editor --quit | Out-Host
if ($LASTEXITCODE){throw 'Import failed'}
foreach($api in 'GLES2','GLES3'){
    pwsh -NoProfile -File tools/build-alpine.ps1 -Portable $env:CARZON_HOME -Java $Java -Sdk $Sdk -Renderer $api -Revision 04
    if ($LASTEXITCODE){throw 'Export failed'}
}
python tools/check_alpine.py 04
if ($LASTEXITCODE){throw 'Payload checks failed'}
git diff --exit-code -- argent21
if ($LASTEXITCODE){throw 'Game tree changed on import'}
