# Fix Missing Meshes/Textures Causing Invisible Floors
# This usually happens when texture/mesh mods conflict or are missing requirements

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     FIXING INVISIBLE FLOORS - MESH/TEXTURE CONFLICTS       ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

Write-Host "Common causes of invisible floors:" -ForegroundColor Yellow
Write-Host "  1. Missing SMIM (Static Mesh Improvement Mod)" -ForegroundColor Gray
Write-Host "  2. Texture mod conflicts" -ForegroundColor Gray
Write-Host "  3. Missing mesh files from visual mods" -ForegroundColor Gray
Write-Host "  4. Load order issues with terrain/architecture mods" -ForegroundColor Gray
Write-Host ""

# Check for critical visual mods
Write-Host "1️⃣  Checking installed visual mods..." -ForegroundColor Cyan
Write-Host ""

$visualMods = @{
    "StaticMeshImprovementMod.esp" = "SMIM - Critical for meshes"
    "SMIM-SE-Merged-All.esp" = "SMIM Merged"
    "Noble Skyrim Mod HD-2K.esp" = "Noble Skyrim"
    "Skyrim Realistic Overhaul.esp" = "Skyrim Realistic Overhaul"
    "Enhanced Vanilla Trees.esp" = "Enhanced Vanilla Trees"
    "Terrain LOD redone.esp" = "Terrain LOD"
    "Majestic Mountains.esp" = "Majestic Mountains"
}

$foundMods = @()
$missingMods = @()

foreach ($mod in $visualMods.Keys) {
    if (Test-Path ".\Data\$mod") {
        Write-Host "  ✅ $($visualMods[$mod])" -ForegroundColor Green
        $foundMods += $mod
    } else {
        Write-Host "  ⚠️  $($visualMods[$mod]) - Not installed" -ForegroundColor Yellow
        $missingMods += $mod
    }
}

Write-Host ""
Write-Host "2️⃣  Checking BSA archives..." -ForegroundColor Cyan
Write-Host ""

# Check for texture BSAs that might be missing
$textureBSAs = Get-ChildItem ".\Data" -Filter "*.bsa" | Where-Object {
    $_.Name -like "*texture*" -or
    $_.Name -like "*Noble*" -or
    $_.Name -like "*SMIM*" -or
    $_.Name -like "*mesh*"
}

if ($textureBSAs) {
    Write-Host "  Found texture/mesh BSAs:" -ForegroundColor Green
    foreach ($bsa in $textureBSAs | Select-Object -First 10) {
        Write-Host "    • $($bsa.Name)" -ForegroundColor Gray
    }
    if ($textureBSAs.Count -gt 10) {
        Write-Host "    ... and $($textureBSAs.Count - 10) more" -ForegroundColor Gray
    }
} else {
    Write-Host "  ⚠️  No texture BSA files found!" -ForegroundColor Red
}

Write-Host ""
Write-Host "3️⃣  IMMEDIATE FIX: Run LOOT to sort load order..." -ForegroundColor Cyan
Write-Host ""

# Check if LOOT is available
$lootPath = "C:\Program Files\LOOT\LOOT.exe"
if (Test-Path $lootPath) {
    Write-Host "  Starting LOOT..." -ForegroundColor Yellow
    Start-Process -FilePath $lootPath -ArgumentList "--game=`"Skyrim Special Edition`"" -Wait
    Write-Host "  ✅ LOOT completed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "  After LOOT sorts your plugins, try launching again." -ForegroundColor White
} else {
    Write-Host "  ⚠️  LOOT not found at standard location" -ForegroundColor Yellow
    Write-Host "  Please manually run LOOT to sort your load order" -ForegroundColor White
}

Write-Host ""
Write-Host "4️⃣  Checking for conflicting mods..." -ForegroundColor Cyan
Write-Host ""

# Common conflict patterns
$conflicts = @{
    "Better Dynamic Snow" = "Can conflict with terrain mods"
    "Realistic Water Two" = "Needs patches with some mods"
    "Enhanced Landscapes" = "Can cause mesh conflicts"
    "Skyrim Flora Overhaul" = "Needs proper load order"
}

$plugins = Get-ChildItem ".\Data" -Filter "*.esp" | Select-Object -ExpandProperty Name

foreach ($conflict in $conflicts.Keys) {
    $found = $plugins | Where-Object { $_ -like "*$conflict*" }
    if ($found) {
        Write-Host "  ⚠️  $conflict detected: $($conflicts[$conflict])" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║                    QUICK FIXES                             ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

Write-Host "FIX 1: Install SMIM (Static Mesh Improvement Mod)" -ForegroundColor Yellow
Write-Host "  This is CRITICAL for preventing invisible meshes" -ForegroundColor White
Write-Host "  Mod ID: 659" -ForegroundColor Gray
Write-Host ""

Write-Host "FIX 2: Verify Archive Invalidation" -ForegroundColor Yellow
Write-Host "  Check Skyrim.ini has:" -ForegroundColor White
Write-Host "  [Archive]" -ForegroundColor Gray
Write-Host "  bInvalidateOlderFiles=1" -ForegroundColor Gray
Write-Host ""

Write-Host "FIX 3: Disable problematic mods temporarily" -ForegroundColor Yellow
Write-Host "  Try disabling visual overhauls one by one to find the culprit" -ForegroundColor White
Write-Host ""

Write-Host "FIX 4: Regenerate LODs" -ForegroundColor Yellow
Write-Host "  Terrain LODs might need regeneration with DynDOLOD/xLODGen" -ForegroundColor White
Write-Host ""

# Check Skyrim.ini
Write-Host "5️⃣  Checking Skyrim.ini settings..." -ForegroundColor Cyan
Write-Host ""

$iniPath = "$env:USERPROFILE\Documents\My Games\Skyrim Special Edition\Skyrim.ini"
if (Test-Path $iniPath) {
    $iniContent = Get-Content $iniPath -Raw

    if ($iniContent -match "bInvalidateOlderFiles\s*=\s*1") {
        Write-Host "  ✅ Archive invalidation is enabled" -ForegroundColor Green
    } else {
        Write-Host "  ⚠️  Archive invalidation might be disabled!" -ForegroundColor Red
        Write-Host ""
        Write-Host "  Adding bInvalidateOlderFiles=1 to Skyrim.ini..." -ForegroundColor Yellow

        # Add it to [Archive] section
        if ($iniContent -match "\[Archive\]") {
            $iniContent = $iniContent -replace "\[Archive\]", "[Archive]`r`nbInvalidateOlderFiles=1"
        } else {
            $iniContent += "`r`n[Archive]`r`nbInvalidateOlderFiles=1`r`n"
        }

        Set-Content -Path $iniPath -Value $iniContent
        Write-Host "  ✅ Fixed Skyrim.ini" -ForegroundColor Green
    }
} else {
    Write-Host "  ⚠️  Skyrim.ini not found!" -ForegroundColor Red
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    NEXT STEPS                              ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "STEP 1: Close Skyrim completely" -ForegroundColor Cyan
Write-Host ""

Write-Host "STEP 2: Run LOOT to sort load order" -ForegroundColor Cyan
Write-Host "  This fixes 90% of mesh/texture conflicts" -ForegroundColor White
Write-Host ""

Write-Host "STEP 3: Install SMIM if not already installed" -ForegroundColor Cyan
Write-Host "  Command: " -ForegroundColor White
Write-Host '  & ".\Scripts\Utilities\NEXUS_DOWNLOADER.ps1" -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/659"' -ForegroundColor Gray
Write-Host ""

Write-Host "STEP 4: Launch Skyrim again" -ForegroundColor Cyan
Write-Host "  .\skse64_loader.exe" -ForegroundColor Gray
Write-Host ""

Write-Host "If floors are still invisible after LOOT:" -ForegroundColor Yellow
Write-Host "  1. Take a screenshot of where it happens" -ForegroundColor White
Write-Host "  2. Note which location (Whiterun? Dragonsreach? Everywhere?)" -ForegroundColor White
Write-Host "  3. We'll disable specific conflicting mods" -ForegroundColor White
Write-Host ""

# Offer to run LOOT now
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor DarkGray
Write-Host ""
$response = Read-Host "Run LOOT now to fix load order? (y/n)"
if ($response -eq "y" -or $response -eq "Y") {
    if (Test-Path $lootPath) {
        Write-Host "Starting LOOT..." -ForegroundColor Cyan
        Start-Process -FilePath $lootPath -ArgumentList "--game=`"Skyrim Special Edition`""
    } else {
        Write-Host "LOOT not found. Please run it manually." -ForegroundColor Red
    }
}
