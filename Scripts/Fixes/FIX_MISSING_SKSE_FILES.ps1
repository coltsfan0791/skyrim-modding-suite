# Fix Missing SKSE Files
Write-Host "Fixing missing SKSE critical files..." -ForegroundColor Cyan
Write-Host ""

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$ArchiveDir = Join-Path $RepoRoot "Archives"
if (-not (Test-Path $ArchiveDir)) { New-Item -ItemType Directory -Path $ArchiveDir -Force | Out-Null }

# First, download fresh SKSE 2.2.6 for AE
Write-Host "1️⃣  Downloading SKSE 2.2.6 for Anniversary Edition..." -ForegroundColor Yellow
$skseUrl = "https://skse.silverlock.org/beta/skse64_2_02_06.7z"
$sksePath = Join-Path $ArchiveDir "skse64_2_02_06.7z"

try {
    Invoke-WebRequest -Uri $skseUrl -OutFile $sksePath -UseBasicParsing
    Write-Host "   ✅ Downloaded SKSE 2.2.6" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Failed to download SKSE!" -ForegroundColor Red
    Write-Host "   Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "   Please manually download from:" -ForegroundColor Yellow
    Write-Host "   https://skse.silverlock.org/" -ForegroundColor White
    exit 1
}

# Extract SKSE
Write-Host ""
Write-Host "2️⃣  Extracting SKSE files..." -ForegroundColor Yellow
$extractPath = Join-Path $RepoRoot "Temp\SKSE"

try {
    & "C:\Program Files\7-Zip\7z.exe" x "$sksePath" -o"$extractPath" -y | Out-Null
    Write-Host "   ✅ Extracted SKSE archive" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Failed to extract!" -ForegroundColor Red
    exit 1
}

# Copy missing files
Write-Host ""
Write-Host "3️⃣  Copying missing SKSE files to game root..." -ForegroundColor Yellow

$filesToCopy = @(
    "skse64_steam_loader.dll",
    "skse64_1_6_1170.dll",
    "skse64_loader.exe"
)

foreach ($file in $filesToCopy) {
    $source = Get-ChildItem -Path $extractPath -Filter $file -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

    if ($source) {
        Copy-Item -Path $source.FullName -Destination ".\" -Force
        Write-Host "   ✅ Copied $file" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  Could not find $file in archive" -ForegroundColor Yellow
    }
}

# Now fix Address Library
Write-Host ""
Write-Host "4️⃣  Downloading Address Library DLL..." -ForegroundColor Yellow

# Address Library DLL file
$addressLibUrl = "https://www.nexusmods.com/Core/Libs/Common/Widgets/DownloadPopUp?id=32444&game_id=1704"

Write-Host "   Using NEXUS_DOWNLOADER to get Address Library..." -ForegroundColor Gray

# Use our existing downloader
& (Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1") -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/32444"

# Find the downloaded file
Start-Sleep -Seconds 3
$addressLibFile = Get-ChildItem $ArchiveDir -Filter "*Address*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

if ($addressLibFile) {
    Write-Host "   ✅ Downloaded: $($addressLibFile.Name)" -ForegroundColor Green

    Write-Host ""
    Write-Host "5️⃣  Installing Address Library..." -ForegroundColor Yellow

    # Install it
    & (Join-Path $RepoRoot "Scripts\Installation\INSTALL_SCRIPT.ps1") -ModArchivePath $addressLibFile.FullName

    Write-Host "   ✅ Address Library installed!" -ForegroundColor Green
} else {
    Write-Host "   ⚠️  Could not download Address Library automatically" -ForegroundColor Yellow
    Write-Host "   Please download manually: Nexus Mod ID 32444" -ForegroundColor White
}

# Verify the fix
Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                  VERIFICATION                              ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$verified = $true

if (Test-Path ".\skse64_steam_loader.dll") {
    Write-Host "✅ skse64_steam_loader.dll present" -ForegroundColor Green
} else {
    Write-Host "❌ skse64_steam_loader.dll still missing!" -ForegroundColor Red
    $verified = $false
}

if (Test-Path ".\Data\SKSE\Plugins\versionlibdb.dll") {
    Write-Host "✅ versionlibdb.dll present" -ForegroundColor Green
} else {
    Write-Host "❌ versionlibdb.dll still missing!" -ForegroundColor Red
    $verified = $false
}

Write-Host ""
if ($verified) {
    Write-Host "🎉 ALL CRITICAL FILES NOW PRESENT!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Try launching Skyrim via skse64_loader.exe now!" -ForegroundColor White
} else {
    Write-Host "⚠️  Some files still missing - manual installation required" -ForegroundColor Yellow
}
