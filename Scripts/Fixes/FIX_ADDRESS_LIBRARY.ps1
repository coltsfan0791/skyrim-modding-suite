# Address Library Version Fix for Skyrim AE 1.6.1170
# Fixes the "Identifier not found" error with SKSE plugins

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Red
Write-Host "║    ADDRESS LIBRARY VERSION MISMATCH - FIXING NOW           ║" -ForegroundColor Red
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Red
Write-Host ""

Write-Host "🔍 ERROR DETECTED:" -ForegroundColor Yellow
Write-Host "   ScrambledBugs.dll: AddressLibrary.cpp(101,34)" -ForegroundColor White
Write-Host "   Identifier not found: 189309" -ForegroundColor Red
Write-Host ""

Write-Host "📋 WHAT THIS MEANS:" -ForegroundColor Cyan
Write-Host "   • Your Skyrim version: AE 1.6.1170" -ForegroundColor White
Write-Host "   • ScrambledBugs needs Address Library for that version" -ForegroundColor White
Write-Host "   • Current Address Library might be outdated/wrong version" -ForegroundColor White
Write-Host ""

# Check current Skyrim version
$skyrimExe = ".\SkyrimSE.exe"
if (Test-Path $skyrimExe) {
  $version = (Get-Item $skyrimExe).VersionInfo.FileVersion
  Write-Host "✓ Detected Skyrim version: $version" -ForegroundColor Green
}
else {
  Write-Host "⚠️  Could not detect Skyrim version" -ForegroundColor Yellow
}
Write-Host ""

# Check current Address Library
$addressLib = ".\Data\SKSE\Plugins\version-1-6-1170-0.bin"
if (Test-Path $addressLib) {
  $size = (Get-Item $addressLib).Length
  Write-Host "✓ Found Address Library database: version-1-6-1170-0.bin" -ForegroundColor Green
  Write-Host "  Size: $size bytes" -ForegroundColor Gray
}
else {
  Write-Host "❌ Address Library database NOT FOUND!" -ForegroundColor Red
  Write-Host "   Looking for: version-1-6-1170-0.bin" -ForegroundColor Yellow
}
Write-Host ""

# List all .bin files in SKSE\Plugins
Write-Host "📁 Current Address Library files:" -ForegroundColor Cyan
$binFiles = Get-ChildItem ".\Data\SKSE\Plugins" -Filter "*.bin" -ErrorAction SilentlyContinue
if ($binFiles) {
  foreach ($bin in $binFiles) {
    Write-Host "   • $($bin.Name) - $($bin.Length) bytes" -ForegroundColor White
  }
}
else {
  Write-Host "   ⚠️  No .bin files found!" -ForegroundColor Red
}
Write-Host ""

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Yellow
Write-Host "║                    THE FIX                                 ║" -ForegroundColor Yellow
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Yellow
Write-Host ""

Write-Host "🔧 SOLUTION: Download correct Address Library for AE 1.6.1170" -ForegroundColor Green
Write-Host ""

Write-Host "📥 DOWNLOAD THIS:" -ForegroundColor Cyan
Write-Host "   Mod: Address Library for SKSE Plugins" -ForegroundColor White
Write-Host "   Nexus ID: 32444" -ForegroundColor White
Write-Host "   URL: https://www.nexusmods.com/skyrimspecialedition/mods/32444" -ForegroundColor DarkGray
Write-Host ""
Write-Host "   CRITICAL: Download the file for version 1.6.1170" -ForegroundColor Yellow
Write-Host "   File name should contain: 1-6-1170" -ForegroundColor Yellow
Write-Host ""

Write-Host "🎯 ATTEMPTING AUTOMATIC FIX..." -ForegroundColor Cyan
Write-Host ""

try {
  # Try to download the correct Address Library
  Write-Host "Downloading Address Library for AE 1.6.1170..." -ForegroundColor Yellow

  & (Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1") -ModId 32444

  Write-Host "✅ Download complete!" -ForegroundColor Green
  Write-Host "   Installing Address Library..." -ForegroundColor Yellow

  # Find the downloaded file
  $downloaded = Get-ChildItem (Join-Path $RepoRoot "Archives") -Filter "*32444*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

  if ($downloaded) {
    Write-Host "   Found: $($downloaded.Name)" -ForegroundColor Cyan

    # Install it
    & (Join-Path $RepoRoot "Scripts\Installation\INSTALL_SCRIPT.ps1") -ModArchivePath $downloaded.FullName

    Write-Host "✅ Address Library reinstalled!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🔍 Verifying installation..." -ForegroundColor Cyan

    # Check if the correct .bin file now exists
    $newBin = Get-ChildItem ".\Data\SKSE\Plugins" -Filter "version-1-6-1170-0.bin" -ErrorAction SilentlyContinue
    if ($newBin) {
      Write-Host "✅ SUCCESS! Correct database file found:" -ForegroundColor Green
      Write-Host "   $($newBin.Name) - $($newBin.Length) bytes" -ForegroundColor White
      Write-Host ""
      Write-Host "🎮 The error should be FIXED! Try launching Skyrim now." -ForegroundColor Green
    }
    else {
      Write-Host "⚠️  Database file not detected automatically" -ForegroundColor Yellow
      Write-Host "   Check Data\SKSE\Plugins\ for .bin files" -ForegroundColor Gray
    }
  }

}
catch {
  Write-Host "❌ Automatic download failed: $($_.Exception.Message)" -ForegroundColor Red
  Write-Host ""
  Write-Host "📝 MANUAL FIX REQUIRED:" -ForegroundColor Yellow
  Write-Host ""
}

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              MANUAL FIX INSTRUCTIONS                       ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

Write-Host "If automatic fix didn't work, do this manually:" -ForegroundColor White
Write-Host ""

Write-Host "1️⃣  Go to Nexus Mods:" -ForegroundColor Yellow
Write-Host "   https://www.nexusmods.com/skyrimspecialedition/mods/32444" -ForegroundColor White
Write-Host ""

Write-Host "2️⃣  Click 'FILES' tab" -ForegroundColor Yellow
Write-Host ""

Write-Host "3️⃣  Download the CORRECT version:" -ForegroundColor Yellow
Write-Host "   Look for: 'All in One (Anniversary Edition)'" -ForegroundColor White
Write-Host "   OR: 'Part 1 - 1.6.1170.0'" -ForegroundColor White
Write-Host "   File must say '1-6-1170' in the name!" -ForegroundColor Red
Write-Host ""

Write-Host "4️⃣  Extract the archive" -ForegroundColor Yellow
Write-Host "   You need the .bin file from inside" -ForegroundColor White
Write-Host ""

Write-Host "5️⃣  Copy the .bin file to:" -ForegroundColor Yellow
Write-Host "   Data\SKSE\Plugins\" -ForegroundColor White
Write-Host "   Replace any existing .bin files" -ForegroundColor Gray
Write-Host ""

Write-Host "6️⃣  Launch Skyrim via skse64_loader.exe" -ForegroundColor Yellow
Write-Host "   Error should be gone!" -ForegroundColor Green
Write-Host ""

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║                  IMPORTANT NOTES                           ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

Write-Host "⚠️  WHY THIS HAPPENS:" -ForegroundColor Yellow
Write-Host "   • Skyrim updates change memory addresses" -ForegroundColor White
Write-Host "   • SKSE plugins use Address Library to find functions" -ForegroundColor White
Write-Host "   • Each Skyrim version needs its own .bin database" -ForegroundColor White
Write-Host "   • Using wrong .bin = 'Identifier not found' errors" -ForegroundColor White
Write-Host ""

Write-Host "🔍 AFFECTED PLUGINS:" -ForegroundColor Cyan
Write-Host "   • ScrambledBugs.dll (shown in your error)" -ForegroundColor White
Write-Host "   • SSE Engine Fixes" -ForegroundColor White
Write-Host "   • powerofthree's Tweaks" -ForegroundColor White
Write-Host "   • Most modern SKSE plugins" -ForegroundColor White
Write-Host ""

Write-Host "✅ ONCE FIXED:" -ForegroundColor Green
Write-Host "   All SKSE plugins will work correctly" -ForegroundColor White
Write-Host "   No more 'Identifier not found' errors" -ForegroundColor White
Write-Host "   ScrambledBugs will load properly" -ForegroundColor White
Write-Host ""

Write-Host "💡 TIP: Keep Address Library updated!" -ForegroundColor Cyan
Write-Host "   When Skyrim updates, you'll need new Address Library" -ForegroundColor Gray
Write-Host ""
