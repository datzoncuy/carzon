# Invoke in a fresh PowerShell process. No SDK changes, automatic downloads or USB actions.
param(
    [ValidateSet('GLES2','GLES3')][string]$Renderer = 'GLES2',
    [string]$Portable = (Join-Path $env:LOCALAPPDATA 'CARZON\phase0-3.6.3'),
    [string]$Java = (Join-Path $env:USERPROFILE '.jdks\ms-17.0.18'),
    [string]$Sdk = (Join-Path $env:LOCALAPPDATA 'Android\Sdk'),
    [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$Revision = '01'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$editor = Join-Path $Portable 'Godot_v3.6.3-stable_win64.exe'
$tools = Join-Path $Sdk 'build-tools\36.1.0'
$preset = if ($Renderer -eq "GLES3") { "Compare" } else { "Android" }
$package = if ($Renderer -eq "GLES3") { "org.carzon.alpine3" } else { "org.carzon.alpine" }
$target = Join-Path $root "build\CARZON-P21-$Renderer-arm64-debug-$Revision.apk"
if (Test-Path -LiteralPath $target) { throw 'Use another -Revision to preserve prior builds.' }
foreach ($required in @($editor,"$Java\bin\java.exe","$tools\apksigner.bat","$tools\aapt2.exe",
    "$Portable\editor_data\templates\3.6.3.stable\android_debug.apk",
    "$Portable\editor_data\editor_settings-3.tres")) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing prerequisite: $(Split-Path $required -Leaf)" }
}
$env:JAVA_HOME = $Java
$env:ANDROID_SDK_ROOT = $Sdk
$env:PATH = "$Java\bin;$tools;$env:PATH"
# Prevent editor device discovery in the build process. Device testing is separate.
$env:ADB_SERVER_SOCKET = 'disabled:offline-build'
New-Item -ItemType Directory -Force (Join-Path $root 'build/p21') | Out-Null
$version = & $editor --version | Out-String
if ($version.Trim() -ne '3.6.3.stable.official.a3378686f') { throw 'Editor version mismatch.' }
& $editor --no-window --audio-driver Dummy --path "$root\argent21" --script res://main.gd --check-only | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'Entry point parse failed.' }
& $editor --no-window --audio-driver Dummy --path "$root\argent21" --video-driver $Renderer --script res://tests/check.gd | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'Scene or measurement tests failed.' }
& $editor --no-window --audio-driver Dummy --path "$root\argent21" --export-debug $preset $target | Out-Host
if ($LASTEXITCODE -ne 0 -or !(Test-Path $target)) { throw 'Export failed.' }
& "$tools\apksigner.bat" verify --verbose $target
if ($LASTEXITCODE -ne 0) { throw 'Invalid signature.' }
$info = & "$tools\aapt2.exe" dump badging $target
if ($LASTEXITCODE -ne 0) { throw 'Unable to inspect manifest.' }
$info | Select-String '^(package|minSdkVersion|sdkVersion|targetSdkVersion|uses-permission|native-code|uses-gl-es|launchable-activity|application-debuggable)'
foreach ($expected in @("^package: name='$([regex]::Escape($package))'", "^(minSdkVersion|sdkVersion):'21'", "^targetSdkVersion:'36'", "^native-code: 'arm64-v8a'\s*$")) {
    if (!($info -match $expected)) { throw "Unexpected manifest: $expected" }
}
$xml = & "$tools\aapt2.exe" dump xmltree --file AndroidManifest.xml $target
if ($LASTEXITCODE -ne 0 -or !($xml -match 'glEsVersion\([^)]*\)=0x00020000') -or !($xml -match 'screenOrientation\([^)]*\)=0$')) {
    throw 'Expected GLES2 and landscape.'
}
& "$tools\zipalign.exe" -c -P 16 4 $target
if ($LASTEXITCODE -ne 0) { throw 'APK alignment check failed.' }
if ($info -match 'uses-permission.*(INTERNET|EXTERNAL_STORAGE|CAMERA|LOCATION|RECORD_AUDIO|READ_PHONE_STATE)') {
    throw 'Unexpected permission. Stop before installation.'
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($target)
try {
    $paths = $zip.Entries.FullName
    if ($paths -match '^assets/tests/|\.(keystore|jks|p12|pem)$') { throw 'Unexpected content.' }
    if ($paths -notcontains 'assets/licenses/Barlow-OFL.txt') { throw 'OFL license missing.' }
    foreach ($layer in 'elara.raw','vanta.raw') {
        if ($paths -notcontains "assets/art/$layer") { throw "Missing sound $layer" }
    }
    foreach ($asset in 'asphalt_02-Diffuse.jpg','asphalt_02-nor_gl.jpg','sky0.png','sky1.png','rocky_terrain_02-Diffuse.jpg','specular.png','aerial_grass_rock-Diffuse.jpg','brown_mud_leaves_01-Diffuse.jpg','slate.png','timber.png','wave.png','granite.png') {
        if (!($paths -like "assets/.import/$asset-*.etc.stex")) { throw "Missing ETC $asset" }
    }
    foreach ($name in @('assets/licenses/Godot-LICENSE.txt','assets/licenses/Godot-COPYRIGHT.txt','assets/main.tscn','assets/art/motor.raw','assets/art/wind.raw','assets/art/gravel.raw','assets/art/bump.raw')) {
        if ($paths -notcontains $name) { throw "Not packed: $name" }
    }
} finally { $zip.Dispose() }
$sha = (Get-FileHash $target -Algorithm SHA256).Hash.ToLowerInvariant()
"$sha  $(Split-Path $target -Leaf)" | Set-Content -Encoding ascii "$target.sha256"
"SHA-256 $sha"
"APK bytes $((Get-Item $target).Length)"
