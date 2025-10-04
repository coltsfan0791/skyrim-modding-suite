# Verify Skyrim Game Files Integrity
# Critical folders/files that MUST exist for Skyrim to function

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Red
Write-Host "║          SKYRIM GAME FILES - INTEGRITY CHECK               ║" -ForegroundColor Red
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Red
Write-Host ""

$criticalFolders = @(
    "Data\meshes",
    "Data\textures",
    "Data\sound",
    "Data\scripts",
    "Data\interface",
    "Data\strings",
    "Data\shadersfx"
)

$criticalFiles = @(
    "Data\Skyrim.esm",
    "Data\Update.esm",
    "Data\Dawnguard.esm",
    "Data\HearthFires.esm",
    "Data\Dragonborn.esm",
    "SkyrimSE.exe",
    "Data\Skyrim - Meshes0.bsa",
    "Data\Skyrim - Meshes1.bsa",
    "Data\Skyrim - Textures0.bsa",
    "Data\Skyrim - Textures1.bsa"
)

Write-Host "1️⃣  Checking critical game folders..." -ForegroundColor Cyan
Write-Host ""

$missingFolders = @()
foreach ($folder in $criticalFolders) {
    if (Test-Path ".\$folder") {
        Write-Host "   ✅ $folder" -ForegroundColor Green
    } else {
        Write-Host "   ❌ MISSING: $folder" -ForegroundColor Red
        $missingFolders += $folder
    }
}

Write-Host ""
Write-Host "2️⃣  Checking critical game files..." -ForegroundColor Cyan
Write-Host ""

$missingFiles = @()
foreach ($file in $criticalFiles) {
    if (Test-Path ".\$file") {
        $size = (Get-Item ".\$file").Length / 1MB
        Write-Host "   ✅ $file ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
    } else {
        Write-Host "   ❌ MISSING: $file" -ForegroundColor Red
        $missingFiles += $file
    }
}

Write-Host ""
Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host ""

if ($missingFolders.Count -eq 0 -and $missingFiles.Count -eq 0) {
    Write-Host "✅ ALL CRITICAL GAME FILES PRESENT" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your Skyrim installation is intact!" -ForegroundColor White
} else {
    Write-Host "⚠️  CRITICAL FILES MISSING!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Missing Folders: $($missingFolders.Count)" -ForegroundColor Yellow
    Write-Host "Missing Files: $($missingFiles.Count)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║                     URGENT ACTION REQUIRED                 ║" -ForegroundColor Red
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
    Write-Host "Your Skyrim installation is CORRUPTED or INCOMPLETE!" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔧 FIX: Verify game files via Steam" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   1. Open Steam" -ForegroundColor White
    Write-Host "   2. Right-click 'The Elder Scrolls V: Skyrim Special Edition'" -ForegroundColor White
    Write-Host "   3. Select 'Properties'" -ForegroundColor White
    Write-Host "   4. Go to 'Installed Files' tab" -ForegroundColor White
    Write-Host "   5. Click 'Verify integrity of game files'" -ForegroundColor White
    Write-Host ""
    Write-Host "This will download missing game files from Steam." -ForegroundColor Gray
    Write-Host ""
    Write-Host "⚠️  WARNING: Your mods will remain intact, but this may" -ForegroundColor Yellow
    Write-Host "    take several minutes depending on missing file count." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "══════════════════════════════════════════════════════════" -ForegroundColor Yellow
