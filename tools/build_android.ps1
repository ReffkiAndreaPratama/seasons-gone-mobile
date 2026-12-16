param(
    [string]$Godot = $env:GODOT_BIN,
    [string]$JavaHome = $env:JAVA_HOME,
    [string]$AndroidSdk = $env:ANDROID_HOME,
    [string]$Out = "build/seasons-gone.apk"
)

# Build APK Android (release, ditandatangani).
# Contoh:
#   .\tools\build_android.ps1 -Godot "E:\godot\Godot_v4.6.3-stable_win64_console.exe"
# Kedaluwarsa: JDK 17 dan Android SDK (platform-tools, build-tools, platforms)
# harus terpasang, dan path-nya diatur di Editor Settings Godot.

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot)

if ($JavaHome) { $env:JAVA_HOME = $JavaHome }
if ($AndroidSdk) {
    $env:ANDROID_HOME = $AndroidSdk
    $env:ANDROID_SDK_ROOT = $AndroidSdk
}
if (-not $Godot) { $Godot = "godot" }

$outDir = Split-Path $Out
if ($outDir) { New-Item -ItemType Directory -Force $outDir | Out-Null }

& $Godot --headless --path . --export-release "Android" $Out
exit $LASTEXITCODE
