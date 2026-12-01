param([string]$Device = '127.0.0.1:5555', [switch]$SkipBuild)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$sdk = if ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
$adb = Join-Path $sdk 'platform-tools/adb.exe'
$package = 'app.moocare.moocare'
$port = $null

Push-Location $root
try {
    if (-not $SkipBuild) {
        flutter build apk --debug --target tool/capture.dart --target-platform android-x64
        if ($LASTEXITCODE -ne 0) { throw 'Unable to build the capture app.' }
    }
    $apk = @('build', 'build_temp') | ForEach-Object { Join-Path $root "$_/app/outputs/flutter-apk/app-debug.apk" } |
        Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $apk) { throw 'Capture APK not found.' }
    & $adb -s $Device install -r $apk
    if ($LASTEXITCODE -ne 0) { throw 'Unable to install the capture app.' }
    & $adb -s $Device shell am force-stop $package
    & $adb -s $Device shell am start -n "$package/.MainActivity"
    $port = & $adb -s $Device forward tcp:0 tcp:9876
    if ($LASTEXITCODE -ne 0 -or $port -notmatch '^\d+$') { throw 'Unable to forward the capture port.' }
    python (Join-Path $PSScriptRoot 'pull_captures.py') "http://127.0.0.1:$port"
    if ($LASTEXITCODE -ne 0) { throw 'Could not retrieve the Flutter screenshots.' }
} finally {
    if ($port -match '^\d+$') { & $adb -s $Device forward --remove "tcp:$port" }
    Pop-Location
}
