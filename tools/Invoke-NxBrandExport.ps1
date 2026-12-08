# SPDX-License-Identifier: MIT
#Requires -Version 5.1
<#
    Invoke-NxBrandExport.ps1 - render the NEXTRIX SVG brand sources to PNG.

    Why this exists:
      The repository is PowerShell 5.1 only. No Node.js, no npm, no image
      libraries. Windows ships with a Chromium browser (Chrome is present on the
      authoring host), and Chrome's headless screenshot mode renders SVG filters,
      gradients and text faithfully. This script drives that existing browser; it
      installs nothing and downloads nothing.

    Inputs:  branding/source/*.svg (authoritative, editable)
    Outputs: branding/exports/logo/*.png
             branding/exports/wallpaper/*.png

    The script writes only under branding/exports and a temporary render folder.
    It never touches the playbook, the registry, or the journal.
#>
[CmdletBinding()]
param(
    [string]$ChromePath,
    [switch]$KeepRenderTemp
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$sourceDir = Join-Path $repoRoot 'branding\source'
$logoDir = Join-Path $repoRoot 'branding\exports\logo'
$wallDir = Join-Path $repoRoot 'branding\exports\wallpaper'
$tempRoot = Join-Path $env:TEMP 'nx-brand-render'

if ([string]::IsNullOrWhiteSpace($ChromePath)) {
    $candidates = @(
        'C:\Program Files\Google\Chrome\Application\chrome.exe',
        'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
        (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe'),
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe'),
        'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
        'C:\Program Files\Microsoft\Edge\Application\msedge.exe'
    )
    foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { $ChromePath = $c; break } }
}
if ([string]::IsNullOrWhiteSpace($ChromePath) -or -not (Test-Path -LiteralPath $ChromePath)) {
    throw 'No Chromium browser found. Install Chrome/Edge or pass -ChromePath. No download is attempted.'
}

foreach ($d in @($logoDir, $wallDir, $tempRoot)) {
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

Add-Type -AssemblyName System.Drawing

function Get-NxFileUri([string]$Path) {
    return ([System.Uri]([System.IO.Path]::GetFullPath($Path))).AbsoluteUri
}

function Invoke-NxChromeShot([string]$SvgPath, [string]$OutPath, [int]$Width, [int]$Height, [switch]$Opaque) {
    if (-not (Test-Path -LiteralPath $SvgPath)) { throw "Missing SVG source: $SvgPath" }
    $htmlPath = Join-Path $tempRoot 'render.html'
    $bg = if ($Opaque) { '#080D1A' } else { 'transparent' }
    $html = @"
<!doctype html>
<html><head><meta charset="utf-8"><style>
html,body{margin:0;padding:0;background:$bg;overflow:hidden}
img{display:block;width:100vw;height:100vh;object-fit:fill}
</style></head><body><img src="$(Get-NxFileUri $SvgPath)"></body></html>
"@
    [System.IO.File]::WriteAllText($htmlPath, $html, (New-Object System.Text.UTF8Encoding($false)))
    if (Test-Path -LiteralPath $OutPath) { Remove-Item -LiteralPath $OutPath -Force }
    $profileDir = Join-Path $tempRoot 'profile'
    if (-not (Test-Path -LiteralPath $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }

    $args = @(
        '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
        '--no-default-browser-check', '--disable-extensions', '--allow-file-access-from-files',
        '--force-device-scale-factor=1',
        "--user-data-dir=$profileDir",
        "--window-size=$Width,$Height",
        '--virtual-time-budget=3000',
        '--default-background-color=00000000',
        "--screenshot=$OutPath",
        (Get-NxFileUri $htmlPath)
    )
    $stdout = Join-Path $tempRoot 'chrome.out.txt'
    $stderr = Join-Path $tempRoot 'chrome.err.txt'
    $p = Start-Process -FilePath $ChromePath -ArgumentList $args -Wait -PassThru -NoNewWindow -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $deadline = (Get-Date).AddSeconds(15)
    while (-not (Test-Path -LiteralPath $OutPath) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 150 }
    if (-not (Test-Path -LiteralPath $OutPath)) {
        $err = if (Test-Path -LiteralPath $stderr) { Get-Content -LiteralPath $stderr -Raw } else { '' }
        throw "Chrome produced no screenshot for '$SvgPath' (exit $($p.ExitCode)). $err"
    }
    $bmp = [System.Drawing.Bitmap]::FromFile($OutPath)
    try {
        if ($bmp.Width -ne $Width -or $bmp.Height -ne $Height) {
            throw "Screenshot size mismatch for '$OutPath': expected ${Width}x${Height}, got $($bmp.Width)x$($bmp.Height)"
        }
    } finally { $bmp.Dispose() }
}

function Resize-NxPng([string]$Src, [string]$Dst, [int]$Width, [int]$Height) {
    $srcBmp = [System.Drawing.Bitmap]::FromFile($Src)
    try {
        $dstBmp = New-Object System.Drawing.Bitmap($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        try {
            $g = [System.Drawing.Graphics]::FromImage($dstBmp)
            try {
                $g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
                $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $g.DrawImage($srcBmp, 0, 0, $Width, $Height)
            } finally { $g.Dispose() }
            $dstBmp.Save($Dst, [System.Drawing.Imaging.ImageFormat]::Png)
        } finally { $dstBmp.Dispose() }
    } finally { $srcBmp.Dispose() }
}

function Test-NxPng([string]$Path, [int]$Width, [int]$Height, [switch]$RequireAlphaCorner) {
    $bmp = [System.Drawing.Bitmap]::FromFile($Path)
    try {
        if ($bmp.Width -ne $Width -or $bmp.Height -ne $Height) {
            throw "PNG size mismatch '$Path': $($bmp.Width)x$($bmp.Height), expected ${Width}x${Height}"
        }
        if ($RequireAlphaCorner -and $bmp.GetPixel(0, 0).A -ne 0) {
            throw "PNG '$Path' is not transparent at the top-left corner (alpha $($bmp.GetPixel(0,0).A))"
        }
    } finally { $bmp.Dispose() }
}

Write-Output '==> rendering NEXTRIX brand sources with Chromium'
$mark512 = Join-Path $logoDir 'nextrix-mark-512.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-mark.svg') $mark512 512 512
Test-NxPng $mark512 512 512 -RequireAlphaCorner

foreach ($size in @(128, 64, 32)) {
    $p = Join-Path $logoDir "nextrix-mark-$size.png"
    Resize-NxPng $mark512 $p $size $size
    Test-NxPng $p $size $size -RequireAlphaCorner
}

$icon512 = Join-Path $logoDir 'nextrix-icon.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-icon.svg') $icon512 512 512 -Opaque
Test-NxPng $icon512 512 512

$icon256 = Join-Path $logoDir 'nextrix-icon-256.png'
Resize-NxPng $icon512 $icon256 256 256
Test-NxPng $icon256 256 256

$wordmark = Join-Path $logoDir 'nextrix-wordmark.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-wordmark.svg') $wordmark 864 256
Test-NxPng $wordmark 864 256 -RequireAlphaCorner

$logoDark = Join-Path $logoDir 'nextrix-logo-dark.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-lockup.svg') $logoDark 1104 344
Test-NxPng $logoDark 1104 344 -RequireAlphaCorner

$logoLight = Join-Path $logoDir 'nextrix-logo-light.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-lockup-light.svg') $logoLight 1104 344
Test-NxPng $logoLight 1104 344 -RequireAlphaCorner

$logoMono = Join-Path $logoDir 'nextrix-logo-mono.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-monochrome-white.svg') $logoMono 1104 344
Test-NxPng $logoMono 1104 344 -RequireAlphaCorner

$logoMonoBlack = Join-Path $logoDir 'nextrix-logo-mono-black.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-monochrome-black.svg') $logoMonoBlack 1104 344
Test-NxPng $logoMonoBlack 1104 344 -RequireAlphaCorner

$wall4k = Join-Path $wallDir 'nextrix-wallpaper-4k.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-wallpaper.svg') $wall4k 3840 2160 -Opaque
Test-NxPng $wall4k 3840 2160

$wall1080 = Join-Path $wallDir 'nextrix-wallpaper-1080p.png'
Resize-NxPng $wall4k $wall1080 1920 1080
Test-NxPng $wall1080 1920 1080

$banner = Join-Path $wallDir 'nextrix-banner-1600x400.png'
Invoke-NxChromeShot (Join-Path $sourceDir 'nextrix-banner.svg') $banner 1600 400 -Opaque
Test-NxPng $banner 1600 400

if (-not $KeepRenderTemp) { Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue }

Write-Output ''
Write-Output 'Exported assets:'
foreach ($f in @(Get-ChildItem -LiteralPath $logoDir, $wallDir -File -Filter '*.png' | Sort-Object -Property FullName)) {
    $bmp = [System.Drawing.Bitmap]::FromFile($f.FullName)
    try { Write-Output ("  {0,-38} {1,5}x{2,-5} {3,8:N0} bytes" -f $f.Name, $bmp.Width, $bmp.Height, $f.Length) }
    finally { $bmp.Dispose() }
}
Write-Output ''
Write-Output 'RESULT: OK - brand assets rendered and dimension-checked.'
exit 0
