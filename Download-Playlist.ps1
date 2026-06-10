# Download-Playlist.ps1
# Stiahne YouTube playlist ako MP3 subory do priecinka Hudba\YouTube
# Pouzitie: klikni pravym -> Run with PowerShell, alebo:
#   powershell -ExecutionPolicy Bypass -File .\Download-Playlist.ps1
#   powershell -ExecutionPolicy Bypass -File .\Download-Playlist.ps1 "https://youtube.com/playlist?list=..."

param(
    [string]$PlaylistUrl
)

$ErrorActionPreference = "Stop"

# Priecinok na nastroje a vystup
$toolsDir = Join-Path $env:LOCALAPPDATA "yt-dlp"
$outDir   = Join-Path ([Environment]::GetFolderPath("MyMusic")) "YouTube"
New-Item -ItemType Directory -Force -Path $toolsDir, $outDir | Out-Null

$ytdlp  = Join-Path $toolsDir "yt-dlp.exe"
$ffmpeg = Join-Path $toolsDir "ffmpeg.exe"

# --- 1. Stiahni yt-dlp ak chyba ---
if (-not (Test-Path $ytdlp)) {
    Write-Host "Stahujem yt-dlp..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" -OutFile $ytdlp
}

# --- 2. Stiahni ffmpeg ak chyba (potrebny na konverziu do MP3) ---
if (-not (Test-Path $ffmpeg)) {
    Write-Host "Stahujem ffmpeg (jednorazovo, ~30 MB)..." -ForegroundColor Cyan
    $zip = Join-Path $env:TEMP "ffmpeg.zip"
    Invoke-WebRequest -Uri "https://github.com/yt-dlp/FFmpeg-Builds/releases/latest/download/ffmpeg-master-latest-win64-gpl.zip" -OutFile $zip
    $extractDir = Join-Path $env:TEMP "ffmpeg_extract"
    Expand-Archive -Path $zip -DestinationPath $extractDir -Force
    $exe = Get-ChildItem -Path $extractDir -Recurse -Filter "ffmpeg.exe" | Select-Object -First 1
    Copy-Item $exe.FullName $ffmpeg
    Remove-Item $zip, $extractDir -Recurse -Force
}

# --- 3. Ziskaj URL playlistu ---
if (-not $PlaylistUrl) {
    $PlaylistUrl = Read-Host "Vloz URL YouTube playlistu"
}
if (-not $PlaylistUrl) {
    Write-Host "Nezadana URL, koncim." -ForegroundColor Red
    exit 1
}

# --- 4. Stiahni playlist ako MP3 ---
Write-Host "`nStahujem playlist do: $outDir`n" -ForegroundColor Green
& $ytdlp `
    -x --audio-format mp3 --audio-quality 0 `
    --ffmpeg-location $toolsDir `
    --yes-playlist --ignore-errors `
    --embed-thumbnail --embed-metadata `
    -o "$outDir\%(playlist_index)02d - %(title)s.%(ext)s" `
    $PlaylistUrl

Write-Host "`nHotovo! Subory najdes v: $outDir" -ForegroundColor Green
Start-Process explorer.exe $outDir
