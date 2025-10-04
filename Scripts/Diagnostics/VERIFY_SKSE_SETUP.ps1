# SKSE Setup Verification and Diagnosis Script
# Checks if SKSE is properly installed and configured

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║           SKSE SETUP VERIFICATION & DIAGNOSIS              ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$issues = @()
$warnings = @()
$good = @()

# Check 1: SKSE Loader Executable
Write-Host "1️⃣  CHECKING SKSE LOADER..." -ForegroundColor Yellow
$skseLoader = ".\skse64_loader.exe"
if (Test-Path $skseLoader) {
    $version = (Get-Item $skseLoader).VersionInfo.FileVersion
    $size = (Get-Item $skseLoader).Length
    Write-Host "   ✅ skse64_loader.exe found" -ForegroundColor Green
    Write-Host "      Version: $version" -ForegroundColor Gray
    Write-Host "      Size: $size bytes" -ForegroundColor Gray
    $good += "SKSE Loader exists"
} else {
    Write-Host "   ❌ skse64_loader.exe NOT FOUND!" -ForegroundColor Red
    $issues += "Missing skse64_loader.exe in game root"
}
Write-Host ""

# Check 2: SKSE DLL Files
Write-Host "2️⃣  CHECKING SKSE CORE FILES..." -ForegroundColor Yellow
$skseDlls = @("skse64_1_6_1170.dll", "skse64_steam_loader.dll")
foreach ($dll in $skseDlls) {
    if (Test-Path ".\$dll") {
        $size = (Get-Item ".\$dll").Length
        Write-Host "   ✅ $dll found ($size bytes)" -ForegroundColor Green
        $good += "$dll exists"
    } else {
        Write-Host "   ❌ $dll NOT FOUND!" -ForegroundColor Red
        $issues += "Missing $dll"
    }
}
Write-Host ""

# Check 3: Skyrim Executable
Write-Host "3️⃣  CHECKING SKYRIM EXECUTABLE..." -ForegroundColor Yellow
$skyrimExe = ".\SkyrimSE.exe"
if (Test-Path $skyrimExe) {
    $version = (Get-Item $skyrimExe).VersionInfo.FileVersion
    Write-Host "   ✅ SkyrimSE.exe found" -ForegroundColor Green
    Write-Host "      Version: $version" -ForegroundColor Gray

    if ($version -eq "1.6.1170.0") {
        Write-Host "      ✅ Version matches SKSE requirements!" -ForegroundColor Green
        $good += "Skyrim version correct (1.6.1170.0)"
    } else {
        Write-Host "      ⚠️  Version mismatch! Expected 1.6.1170.0" -ForegroundColor Yellow
        $warnings += "Skyrim version is $version (SKSE expects 1.6.1170.0)"
    }
} else {
    Write-Host "   ❌ SkyrimSE.exe NOT FOUND!" -ForegroundColor Red
    $issues += "Missing SkyrimSE.exe"
}
Write-Host ""

# Check 4: Data Folder Structure
Write-Host "4️⃣  CHECKING DATA FOLDER STRUCTURE..." -ForegroundColor Yellow
$dataFolder = ".\Data"
if (Test-Path $dataFolder) {
    Write-Host "   ✅ Data folder exists" -ForegroundColor Green
    $good += "Data folder present"

    # Check SKSE folder
    $skseFolder = ".\Data\SKSE"
    if (Test-Path $skseFolder) {
        Write-Host "   ✅ Data\SKSE folder exists" -ForegroundColor Green
        $good += "SKSE data folder present"
    } else {
        Write-Host "   ⚠️  Data\SKSE folder missing" -ForegroundColor Yellow
        $warnings += "No Data\SKSE folder (might be okay if no SKSE mods installed)"
    }

    # Check Plugins folder
    $pluginsFolder = ".\Data\SKSE\Plugins"
    if (Test-Path $pluginsFolder) {
        $pluginCount = (Get-ChildItem $pluginsFolder -Filter "*.dll" -ErrorAction SilentlyContinue).Count
        Write-Host "   ✅ Data\SKSE\Plugins folder exists" -ForegroundColor Green
        Write-Host "      Found $pluginCount SKSE .dll plugins" -ForegroundColor Gray
        $good += "$pluginCount SKSE plugins installed"
    } else {
        Write-Host "   ⚠️  Data\SKSE\Plugins folder missing" -ForegroundColor Yellow
        $warnings += "No SKSE\Plugins folder"
    }
} else {
    Write-Host "   ❌ Data folder NOT FOUND!" -ForegroundColor Red
    $issues += "Missing Data folder"
}
Write-Host ""

# Check 5: Critical SKSE Plugins
Write-Host "5️⃣  CHECKING CRITICAL SKSE PLUGINS..." -ForegroundColor Yellow
$criticalPlugins = @{
    "EngineFixes.dll" = "SSE Engine Fixes"
    "po3_Tweaks.dll" = "powerofthree's Tweaks"
    "ScrambledBugs.dll" = "Scrambled Bugs"
    "SSEDisplayTweaks.dll" = "SSE Display Tweaks"
}

foreach ($plugin in $criticalPlugins.Keys) {
    $path = ".\Data\SKSE\Plugins\$plugin"
    if (Test-Path $path) {
        $size = (Get-Item $path).Length
        Write-Host "   ✅ $($criticalPlugins[$plugin])" -ForegroundColor Green
        Write-Host "      File: $plugin ($([math]::Round($size/1KB, 1)) KB)" -ForegroundColor Gray
        $good += "$($criticalPlugins[$plugin]) installed"
    } else {
        Write-Host "   ⚠️  $($criticalPlugins[$plugin]) not found" -ForegroundColor Yellow
        $warnings += "Missing $($criticalPlugins[$plugin])"
    }
}
Write-Host ""

# Check 6: Address Library
Write-Host "6️⃣  CHECKING ADDRESS LIBRARY..." -ForegroundColor Yellow
$addressLibDll = ".\Data\SKSE\Plugins\versionlibdb.dll"
if (Test-Path $addressLibDll) {
    Write-Host "   ✅ Address Library DLL found" -ForegroundColor Green
    $good += "Address Library DLL present"
} else {
    Write-Host "   ❌ versionlibdb.dll NOT FOUND!" -ForegroundColor Red
    $issues += "Missing versionlibdb.dll (Address Library)"
}

# Check for database files
$binFiles = Get-ChildItem ".\Data\SKSE\Plugins" -Filter "*.bin" -ErrorAction SilentlyContinue
if ($binFiles) {
    Write-Host "   ✅ Found $($binFiles.Count) Address Library databases:" -ForegroundColor Green
    foreach ($bin in $binFiles | Where-Object {$_.Name -like "*1170*"}) {
        Write-Host "      • $($bin.Name)" -ForegroundColor Gray
    }

    # Check for the critical one
    if (Test-Path ".\Data\SKSE\Plugins\version-1-6-1170-0.bin") {
        Write-Host "   ✅ Correct database for AE 1.6.1170 found!" -ForegroundColor Green
        $good += "Address Library database correct"
    } else {
        Write-Host "   ⚠️  version-1-6-1170-0.bin not found" -ForegroundColor Yellow
        $warnings += "Missing version-1-6-1170-0.bin database"
    }
} else {
    Write-Host "   ❌ No Address Library .bin files found!" -ForegroundColor Red
    $issues += "No Address Library databases"
}
Write-Host ""

# Check 7: SKSE.ini Configuration
Write-Host "7️⃣  CHECKING SKSE.INI CONFIGURATION..." -ForegroundColor Yellow
$skseIni = ".\Data\SKSE\SKSE.ini"
if (Test-Path $skseIni) {
    Write-Host "   ✅ SKSE.ini found" -ForegroundColor Green
    $content = Get-Content $skseIni -Raw
    Write-Host "      Contents:" -ForegroundColor Gray
    Write-Host "      ----------------------------------------" -ForegroundColor DarkGray
    Get-Content $skseIni | ForEach-Object { Write-Host "      $_" -ForegroundColor Gray }
    Write-Host "      ----------------------------------------" -ForegroundColor DarkGray
    $good += "SKSE.ini configured"
} else {
    Write-Host "   ⚠️  SKSE.ini not found (this is optional)" -ForegroundColor Yellow
    Write-Host "      SKSE will use default settings" -ForegroundColor Gray
    $warnings += "No SKSE.ini (using defaults)"
}
Write-Host ""

# Check 8: Engine Fixes Configuration
Write-Host "8️⃣  CHECKING ENGINE FIXES CONFIGURATION..." -ForegroundColor Yellow
$engineFixesToml = ".\Data\SKSE\Plugins\EngineFixes.toml"
if (Test-Path $engineFixesToml) {
    Write-Host "   ✅ EngineFixes.toml found" -ForegroundColor Green
    $good += "Engine Fixes configured"
} else {
    Write-Host "   ⚠️  EngineFixes.toml not found" -ForegroundColor Yellow
    $warnings += "No EngineFixes.toml configuration"
}
Write-Host ""

# Check 9: Preloader Files
Write-Host "9️⃣  CHECKING PRELOADER FILES..." -ForegroundColor Yellow
$preloaders = @("d3dx9_42.dll", "d3dcompiler_46e.dll")
foreach ($preloader in $preloaders) {
    if (Test-Path ".\$preloader") {
        $size = (Get-Item ".\$preloader").Length
        Write-Host "   ✅ $preloader found ($([math]::Round($size/1KB, 1)) KB)" -ForegroundColor Green
        $good += "$preloader present"
    } else {
        Write-Host "   ⚠️  $preloader not found" -ForegroundColor Yellow
        $warnings += "Missing $preloader (Engine Fixes preloader)"
    }
}
Write-Host ""

# Check 10: Steam API
Write-Host "🔟 CHECKING STEAM INTEGRATION..." -ForegroundColor Yellow
$steamApi = ".\steam_api64.dll"
if (Test-Path $steamApi) {
    Write-Host "   ✅ steam_api64.dll found" -ForegroundColor Green
    $good += "Steam API present"
} else {
    Write-Host "   ❌ steam_api64.dll NOT FOUND!" -ForegroundColor Red
    $issues += "Missing steam_api64.dll"
}
Write-Host ""

# Summary
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║                    DIAGNOSIS SUMMARY                       ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

if ($issues.Count -eq 0 -and $warnings.Count -eq 0) {
    Write-Host "✅ PERFECT! NO ISSUES FOUND!" -ForegroundColor Green
    Write-Host "   Your SKSE setup looks complete and correct." -ForegroundColor White
    Write-Host ""
    Write-Host "   If Skyrim isn't loading, the problem is elsewhere:" -ForegroundColor Yellow
    Write-Host "   • Check if you're launching via skse64_loader.exe" -ForegroundColor White
    Write-Host "   • Look for error messages or crash logs" -ForegroundColor White
    Write-Host "   • Check Documents\My Games\Skyrim Special Edition\SKSE\skse64.log" -ForegroundColor White
} else {
    if ($issues.Count -gt 0) {
        Write-Host "❌ CRITICAL ISSUES FOUND ($($issues.Count)):" -ForegroundColor Red
        foreach ($issue in $issues) {
            Write-Host "   • $issue" -ForegroundColor Red
        }
        Write-Host ""
    }

    if ($warnings.Count -gt 0) {
        Write-Host "⚠️  WARNINGS ($($warnings.Count)):" -ForegroundColor Yellow
        foreach ($warning in $warnings) {
            Write-Host "   • $warning" -ForegroundColor Yellow
        }
        Write-Host ""
    }
}

Write-Host "✅ WORKING CORRECTLY ($($good.Count)):" -ForegroundColor Green
foreach ($item in $good | Select-Object -First 5) {
    Write-Host "   • $item" -ForegroundColor White
}
if ($good.Count -gt 5) {
    Write-Host "   ... and $($good.Count - 5) more" -ForegroundColor Gray
}
Write-Host ""

# Provide recommendations
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                    RECOMMENDATIONS                         ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

if ($issues.Count -gt 0) {
    Write-Host "🔧 TO FIX CRITICAL ISSUES:" -ForegroundColor Yellow
    Write-Host ""

    if ($issues -like "*skse64_loader.exe*" -or $issues -like "*skse64_*.dll*") {
        Write-Host "   1. Re-download SKSE from:" -ForegroundColor White
        Write-Host "      https://skse.silverlock.org/" -ForegroundColor DarkGray
        Write-Host "      Get: 'Current AE build 2.2.6'" -ForegroundColor Gray
        Write-Host ""
        Write-Host "   2. Extract these files to game root:" -ForegroundColor White
        Write-Host "      • skse64_loader.exe" -ForegroundColor Gray
        Write-Host "      • skse64_1_6_1170.dll" -ForegroundColor Gray
        Write-Host "      • skse64_steam_loader.dll" -ForegroundColor Gray
        Write-Host ""
    }

    if ($issues -like "*versionlibdb.dll*" -or $issues -like "*Address Library*") {
        Write-Host "   Re-install Address Library:" -ForegroundColor White
        Write-Host "   • Mod ID: 32444" -ForegroundColor Gray
        Write-Host "   • Get 'All in One (Anniversary Edition)' file" -ForegroundColor Gray
        Write-Host ""
    }
}

Write-Host "🎯 NEXT STEPS:" -ForegroundColor Cyan
Write-Host ""
Write-Host "   1. Fix any critical issues listed above" -ForegroundColor White
Write-Host "   2. Launch Skyrim via skse64_loader.exe (NOT Steam!)" -ForegroundColor White
Write-Host "   3. Check for SKSE log file:" -ForegroundColor White
Write-Host "      Documents\My Games\Skyrim Special Edition\SKSE\skse64.log" -ForegroundColor Gray
Write-Host "   4. If it crashes, check crash logs in:" -ForegroundColor White
Write-Host "      Documents\My Games\Skyrim Special Edition\SKSE\Crash\" -ForegroundColor Gray
Write-Host ""

Write-Host "💡 QUICK TEST:" -ForegroundColor Yellow
Write-Host "   Open console in-game (~ key) and type: getskseversion" -ForegroundColor White
Write-Host "   Should show: SKSE version 2.2.6" -ForegroundColor Gray
Write-Host ""
