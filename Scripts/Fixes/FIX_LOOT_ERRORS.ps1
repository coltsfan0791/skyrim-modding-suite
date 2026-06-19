# Fix Critical LOOT Errors - Mod Conflicts and Missing Dependencies
# Based on LOOT analysis showing incompatibilities

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$NexusDownloader = Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1"

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Red
Write-Host "║          FIXING CRITICAL MOD CONFLICTS                     ║" -ForegroundColor Red
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Red
Write-Host ""

Write-Host "LOOT identified the following issues:" -ForegroundColor Yellow
Write-Host ""

# Issue 1: ELFX conflicts
Write-Host "1️⃣  ELFX CONFLICT: Multiple incompatible ELFX plugins loaded" -ForegroundColor Red
Write-Host "   • ELFXEnhancer.esp is incompatible with ELFX - Hardcore.esp" -ForegroundColor Gray
Write-Host "   • Both are incompatible with RLO - Interiors.esp" -ForegroundColor Gray
Write-Host "   • ELFX - NoPlayerHomes.esp conflicts with multiple ELFX mods" -ForegroundColor Gray
Write-Host ""
Write-Host "   FIX: Disabling conflicting ELFX plugins..." -ForegroundColor Cyan

$elfxConflicts = @(
    "ELFXEnhancer.esp",
    "ELFX - Hardcore.esp",
    "ELFX - NoPlayerHomes.esp",
    "ELFX - NoBreezehome.esp",
    "ELFX - NoHjerim.esp",
    "ELFX - NoHoneyside.esp",
    "ELFX - NoProudspireManor.esp",
    "ELFX - NoSeverinManor.esp",
    "ELFX - NoVlindrelHall.esp"
)

foreach ($plugin in $elfxConflicts) {
    $path = ".\Data\$plugin"
    if (Test-Path $path) {
        $newName = $plugin -replace "\.esp$", ".esp.disabled"
        Rename-Item -Path $path -NewName $newName -Force
        Write-Host "   ✅ Disabled: $plugin" -ForegroundColor Green
    }
}

Write-Host ""

# Issue 2: RLO conflict with ELFX
Write-Host "2️⃣  RLO - Interiors.esp conflicts with ELFX" -ForegroundColor Red
Write-Host "   FIX: Disabling RLO - Interiors.esp (keeping ELFX instead)..." -ForegroundColor Cyan

if (Test-Path ".\Data\rlo - interiors.esp") {
    Rename-Item -Path ".\Data\rlo - interiors.esp" -NewName "rlo - interiors.esp.disabled" -Force
    Write-Host "   ✅ Disabled: rlo - interiors.esp" -ForegroundColor Green
}

Write-Host ""

# Issue 3: Obsidian Weathers conflicts with ELFX - Weathers
Write-Host "3️⃣  WEATHER CONFLICT: Obsidian Weathers vs ELFX - Weathers" -ForegroundColor Red
Write-Host "   FIX: Disabling ELFX - Weathers (keeping Obsidian Weathers)..." -ForegroundColor Cyan

if (Test-Path ".\Data\ELFX - Weathers.esp") {
    Rename-Item -Path ".\Data\ELFX - Weathers.esp" -NewName "ELFX - Weathers.esp.disabled" -Force
    Write-Host "   ✅ Disabled: ELFX - Weathers.esp" -ForegroundColor Green
}

Write-Host ""

# Issue 4: Missing dependencies
Write-Host "4️⃣  MISSING DEPENDENCIES" -ForegroundColor Red
Write-Host ""

Write-Host "   • SunHelmSurvival.esp requires powerofthree's Papyrus Extender" -ForegroundColor Yellow
Write-Host "     Installing Papyrus Extender..." -ForegroundColor Cyan
& $NexusDownloader -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/22854"

Write-Host ""
Write-Host "   • EWM_SunhelmSurvivalSE.esp requires Easy Wheelmenu" -ForegroundColor Yellow
Write-Host "     Installing SkyUI and Easy Wheelmenu..." -ForegroundColor Cyan
& $NexusDownloader -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/12604"

Write-Host ""

# Issue 5: Outdated plugin version
Write-Host "5️⃣  OUTDATED PLUGIN VERSION" -ForegroundColor Red
Write-Host "   • SMIM-FarmhouseFlickeringFix.esp has header version 0.94 (needs 1.7)" -ForegroundColor Yellow
Write-Host "   FIX: Disabling outdated plugin..." -ForegroundColor Cyan

if (Test-Path ".\Data\SMIM-FarmhouseFlickeringFix.esp") {
    Rename-Item -Path ".\Data\SMIM-FarmhouseFlickeringFix.esp" -NewName "SMIM-FarmhouseFlickeringFix.esp.disabled" -Force
    Write-Host "   ✅ Disabled: SMIM-FarmhouseFlickeringFix.esp" -ForegroundColor Green
}

Write-Host ""

# Issue 6: Ordinator needs Bug Fixes SSE
Write-Host "6️⃣  RECOMMENDED: Bug Fixes SSE for Ordinator" -ForegroundColor Yellow
Write-Host "   Installing Bug Fixes SSE..." -ForegroundColor Cyan
& $NexusDownloader -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/33261"

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    SUMMARY OF FIXES                        ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "✅ DISABLED CONFLICTING PLUGINS:" -ForegroundColor Cyan
Write-Host "   • ELFX conflicting plugins (Enhancer, Hardcore, NoPlayerHomes, etc.)" -ForegroundColor Gray
Write-Host "   • RLO - Interiors.esp (conflicts with ELFX)" -ForegroundColor Gray
Write-Host "   • ELFX - Weathers.esp (conflicts with Obsidian Weathers)" -ForegroundColor Gray
Write-Host "   • SMIM-FarmhouseFlickeringFix.esp (outdated version)" -ForegroundColor Gray
Write-Host ""

Write-Host "✅ INSTALLED MISSING DEPENDENCIES:" -ForegroundColor Cyan
Write-Host "   • powerofthree's Papyrus Extender" -ForegroundColor Gray
Write-Host "   • Easy Wheelmenu (SkyUI)" -ForegroundColor Gray
Write-Host "   • Bug Fixes SSE" -ForegroundColor Gray
Write-Host ""

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║                    NEXT STEPS                              ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

Write-Host "1. Run LOOT again to verify fixes" -ForegroundColor Cyan
Write-Host "   (LOOT should show significantly fewer errors)" -ForegroundColor White
Write-Host ""

Write-Host "2. Launch Skyrim via:" -ForegroundColor Cyan
Write-Host "   .\skse64_loader.exe" -ForegroundColor White
Write-Host ""

Write-Host "3. Test in-game:" -ForegroundColor Cyan
Write-Host "   • Floors should be visible now" -ForegroundColor White
Write-Host "   • Lighting should work correctly (ELFX only)" -ForegroundColor White
Write-Host "   • Weather should work (Obsidian Weathers)" -ForegroundColor White
Write-Host ""

Write-Host "If you still have invisible floors:" -ForegroundColor Yellow
Write-Host "  The issue is likely a missing texture mod or load order" -ForegroundColor Gray
Write-Host "  Try New Game to test (existing saves can have issues)" -ForegroundColor Gray
Write-Host ""
