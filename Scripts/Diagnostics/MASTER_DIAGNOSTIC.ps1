# ========================================
# SKYRIM MODDING TOOLKIT - MASTER DIAGNOSTIC & REPAIR
# ========================================
# Consolidated script for diagnosing and fixing common Skyrim modding issues
# Replaces: FIX_LOOT_ERRORS, FIX_INVISIBLE_FLOORS, FIX_ORPHANED_DEPENDENCIES, FIX_ADDRESS_LIBRARY, VERIFY_SKSE_SETUP

param(
    [Parameter(Mandatory = $false)]
    [switch]$AutoFix = $false,

    [Parameter(Mandatory = $false)]
    [switch]$SkipSKSE = $false,

    [Parameter(Mandatory = $false)]
    [switch]$QuickScan = $false
)

$ErrorActionPreference = "Continue"
$skyrimRoot = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition"
$dataPath = Join-Path $skyrimRoot "Data"

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   SKYRIM MODDING TOOLKIT - DIAGNOSTIC & REPAIR v2.0   ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$issues = @()
$fixes = @()

# ========================================
# SECTION 1: SKSE VERIFICATION
# ========================================
if (-not $SkipSKSE) {
    Write-Host "━━━ 1. SKSE VERIFICATION ━━━" -ForegroundColor Yellow
    Write-Host ""

    $skseFiles = @{
        "skse64_loader.exe" = "SKSE Loader"
        "skse64_1_6_1170.dll" = "SKSE Runtime (AE 1.6.1170)"
        "Data\SKSE\Plugins\EngineFixes.dll" = "Engine Fixes"
        "Data\SKSE\Plugins\SSEDisplayTweaks.dll" = "Display Tweaks"
    }

    foreach ($file in $skseFiles.Keys) {
        $fullPath = Join-Path $skyrimRoot $file
        if (Test-Path $fullPath) {
            Write-Host "  ✓ $($skseFiles[$file])" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Missing: $($skseFiles[$file])" -ForegroundColor Red
            $issues += "Missing SKSE component: $($skseFiles[$file])"
        }
    }

    # Check Address Library
    $addressLib = Get-ChildItem "$dataPath\SKSE\Plugins" -Filter "*versionlib*.bin" -ErrorAction SilentlyContinue
    if ($addressLib) {
        Write-Host "  ✓ Address Library: $($addressLib.Count) database(s)" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Address Library databases missing" -ForegroundColor Red
        $issues += "Address Library not installed"
    }

    Write-Host ""
}

# ========================================
# SECTION 2: ELFX CONFLICT DETECTION
# ========================================
Write-Host "━━━ 2. ELFX CONFLICT DETECTION ━━━" -ForegroundColor Yellow
Write-Host ""

$problematicELFX = @(
    "ELFX - Hardcore.esp",          # Causes void/invisible floors with Alternate Start
    "ELFXEnhancer.esp",             # Conflicts with other lighting mods
    "ELFX - Weathers.esp",          # Conflicts with standalone weather mods
    "ELFX - NoPlayerHomes.esp"      # Causes conflicts with other ELFX variants
)

$elfxIssues = @()
foreach ($plugin in $problematicELFX) {
    $pluginPath = Join-Path $dataPath $plugin
    if (Test-Path $pluginPath) {
        Write-Host "  ⚠️  ACTIVE: $plugin (causes conflicts)" -ForegroundColor Red
        $elfxIssues += $plugin
        $issues += "Conflicting ELFX plugin: $plugin"
    }
}

if ($elfxIssues.Count -eq 0) {
    Write-Host "  ✓ No problematic ELFX plugins active" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "  Recommendation: Disable these ELFX variants" -ForegroundColor Yellow
    Write-Host "  Keep only: ELFX - Exteriors.esp + ELFX Fixes.esp" -ForegroundColor Gray
}

Write-Host ""

# ========================================
# SECTION 3: ORPHANED DEPENDENCIES
# ========================================
Write-Host "━━━ 3. ORPHANED DEPENDENCY SCAN ━━━" -ForegroundColor Yellow
Write-Host ""

$orphanedPlugins = @()

# Check for patches requiring disabled masters
$icElfxPatches = Get-ChildItem $dataPath -Filter "Immersive Citizens - ELFX*.esp" -ErrorAction SilentlyContinue
foreach ($patch in $icElfxPatches) {
    $requiredMaster = ""
    if ($patch.Name -like "*Enhancer*") { $requiredMaster = "ELFXEnhancer.esp" }
    if ($patch.Name -like "*Hardcore*") { $requiredMaster = "ELFX - Hardcore.esp" }

    if ($requiredMaster) {
        $masterPath = Join-Path $dataPath $requiredMaster
        if (-not (Test-Path $masterPath)) {
            Write-Host "  ⚠️  Orphaned: $($patch.Name)" -ForegroundColor Yellow
            Write-Host "     Missing master: $requiredMaster" -ForegroundColor Gray
            $orphanedPlugins += $patch.Name
            $issues += "Orphaned plugin: $($patch.Name)"
        }
    }
}

# Check for Easy Wheelmenu dependency
if (Test-Path "$dataPath\EWM_SunhelmSurvivalSE.esp") {
    if (-not (Test-Path "$dataPath\EasyWheelMenu.esp")) {
        Write-Host "  ⚠️  Orphaned: EWM_SunhelmSurvivalSE.esp" -ForegroundColor Yellow
        Write-Host "     Missing master: Easy Wheelmenu" -ForegroundColor Gray
        $orphanedPlugins += "EWM_SunhelmSurvivalSE.esp"
        $issues += "Orphaned plugin: EWM_SunhelmSurvivalSE.esp"
    }
}

if ($orphanedPlugins.Count -eq 0) {
    Write-Host "  ✓ No orphaned dependencies found" -ForegroundColor Green
}

Write-Host ""

# ========================================
# SECTION 4: PLUGIN COUNT & LIMITS
# ========================================
if (-not $QuickScan) {
    Write-Host "━━━ 4. PLUGIN COUNT & LIMITS ━━━" -ForegroundColor Yellow
    Write-Host ""

    $espCount = (Get-ChildItem $dataPath -Filter "*.esp" -ErrorAction SilentlyContinue | Measure-Object).Count
    $esmCount = (Get-ChildItem $dataPath -Filter "*.esm" -ErrorAction SilentlyContinue | Measure-Object).Count
    $eslCount = (Get-ChildItem $dataPath -Filter "*.esl" -ErrorAction SilentlyContinue | Measure-Object).Count

    $espEsmTotal = $espCount + $esmCount
    $espEsmLimit = 255

    Write-Host "  ESM + ESP: $espEsmTotal / $espEsmLimit" -ForegroundColor $(if ($espEsmTotal -gt 250) { "Red" } elseif ($espEsmTotal -gt 200) { "Yellow" } else { "Green" })
    Write-Host "  ESL:       $eslCount (no limit)" -ForegroundColor Green
    Write-Host "  Total:     $($espEsmTotal + $eslCount)" -ForegroundColor Cyan

    if ($espEsmTotal -gt 250) {
        $issues += "Plugin limit warning: $espEsmTotal/255 (very close to limit)"
    }

    Write-Host ""
}

# ========================================
# SECTION 5: DUPLICATE/GHOST FILES
# ========================================
Write-Host "━━━ 5. DUPLICATE & GHOST FILES ━━━" -ForegroundColor Yellow
Write-Host ""

$duplicates = @()
Get-ChildItem $dataPath -Filter "*.esp" | ForEach-Object {
    $disabledVersion = "$($_.FullName).disabled"
    if (Test-Path $disabledVersion) {
        Write-Host "  ⚠️  Duplicate: $($_.Name) (active + disabled)" -ForegroundColor Yellow
        $duplicates += $_.Name
        $issues += "Duplicate plugin: $($_.Name)"
    }
}

if ($duplicates.Count -eq 0) {
    Write-Host "  ✓ No duplicate plugins found" -ForegroundColor Green
}

Write-Host ""

# ========================================
# SECTION 6: SUMMARY & AUTO-FIX
# ========================================
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor $(if ($issues.Count -eq 0) { "Green" } else { "Yellow" })
Write-Host "║                     DIAGNOSTIC SUMMARY                     ║" -ForegroundColor $(if ($issues.Count -eq 0) { "Green" } else { "Yellow" })
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor $(if ($issues.Count -eq 0) { "Green" } else { "Yellow" })
Write-Host ""

if ($issues.Count -eq 0) {
    Write-Host "✅ NO ISSUES DETECTED!" -ForegroundColor Green
    Write-Host "Your Skyrim installation appears healthy." -ForegroundColor White
} else {
    Write-Host "⚠️  FOUND $($issues.Count) ISSUE(S):" -ForegroundColor Yellow
    Write-Host ""
    $issues | ForEach-Object { Write-Host "  • $_" -ForegroundColor Red }
}

Write-Host ""

# Auto-fix option
if ($AutoFix -and ($elfxIssues.Count -gt 0 -or $orphanedPlugins.Count -gt 0)) {
    Write-Host "━━━ AUTO-FIX MODE ENABLED ━━━" -ForegroundColor Cyan
    Write-Host ""

    # Fix ELFX conflicts
    foreach ($plugin in $elfxIssues) {
        $pluginPath = Join-Path $dataPath $plugin
        if (Test-Path $pluginPath) {
            try {
                Rename-Item -Path $pluginPath -NewName "$plugin.disabled" -Force -ErrorAction Stop
                Write-Host "  ✓ Disabled: $plugin" -ForegroundColor Green
                $fixes += "Disabled conflicting ELFX: $plugin"
            } catch {
                Write-Host "  ✗ Could not disable: $plugin" -ForegroundColor Red
            }
        }
    }

    # Fix orphaned dependencies
    foreach ($plugin in $orphanedPlugins) {
        $pluginPath = Join-Path $dataPath $plugin
        if (Test-Path $pluginPath) {
            try {
                Rename-Item -Path $pluginPath -NewName "$plugin.disabled" -Force -ErrorAction Stop
                Write-Host "  ✓ Disabled orphaned: $plugin" -ForegroundColor Green
                $fixes += "Disabled orphaned plugin: $plugin"
            } catch {
                Write-Host "  ✗ Could not disable: $plugin" -ForegroundColor Red
            }
        }
    }

    Write-Host ""
    Write-Host "✅ AUTO-FIX COMPLETE!" -ForegroundColor Green
    Write-Host "Applied $($fixes.Count) fix(es)" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "━━━ RECOMMENDATIONS ━━━" -ForegroundColor Cyan
Write-Host ""

if ($elfxIssues.Count -gt 0 -or $orphanedPlugins.Count -gt 0) {
    if (-not $AutoFix) {
        Write-Host "Run with -AutoFix to automatically resolve issues:" -ForegroundColor Yellow
        Write-Host "  .\MASTER_DIAGNOSTIC.ps1 -AutoFix" -ForegroundColor White
        Write-Host ""
    }
}

Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Run LOOT to sort load order" -ForegroundColor Gray
Write-Host "  2. Launch Skyrim: .\skse64_loader.exe" -ForegroundColor Gray
Write-Host "  3. Test in-game for stability" -ForegroundColor Gray
Write-Host ""
