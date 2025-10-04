# ========================================
# FIX ORPHANED DEPENDENCIES
# ========================================
# Disables plugins that require deleted/disabled master files
# Run this after removing conflicting plugins

Write-Host "=== FIXING ORPHANED DEPENDENCIES ===" -ForegroundColor Cyan
Write-Host ""

$dataPath = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition\Data"

# Plugins that were removed during conflict resolution
$removedMasters = @(
  "ELFXEnhancer.esp",
  "ELFX - Hardcore.esp",
  "ELFX - Weathers.esp",
  "ELFX - NoPlayerHomes.esp",
  "rlo - interiors.esp"
)

# Plugins that depend on removed masters (based on LOOT errors)
$orphanedPlugins = @(
  "Immersive Citizens - ELFX Enhancer patch.esp",  # Requires ELFXEnhancer.esp
  "EWM_SunhelmSurvivalSE.esp"  # Requires Easy Wheelmenu (not installed)
)

Write-Host "Checking for orphaned plugins..." -ForegroundColor Yellow
Write-Host ""

$disabledCount = 0
foreach ($plugin in $orphanedPlugins) {
  $pluginPath = Join-Path $dataPath $plugin

  if (Test-Path $pluginPath) {
    Write-Host "  Found orphaned plugin: $plugin" -ForegroundColor Yellow

    # Disable by renaming to .esp.disabled
    $disabledPath = "$pluginPath.disabled"

    try {
      Move-Item -Path $pluginPath -Destination $disabledPath -Force -ErrorAction Stop
      Write-Host "  ✓ Disabled: $plugin" -ForegroundColor Green
      $disabledCount++
    }
    catch {
      Write-Host "  ⚠ Could not disable: $plugin" -ForegroundColor Red
      Write-Host "    Error: $($_.Exception.Message)" -ForegroundColor Gray
    }
  }
}

Write-Host ""
Write-Host "=== CLEANUP COMPLETE ===" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Summary:" -ForegroundColor Cyan
Write-Host "  • Disabled $disabledCount orphaned plugins" -ForegroundColor White
Write-Host ""

if ($disabledCount -gt 0) {
  Write-Host "✅ Orphaned dependencies resolved!" -ForegroundColor Green
  Write-Host ""
  Write-Host "Next steps:" -ForegroundColor Cyan
  Write-Host "  1. Run LOOT to verify errors are gone" -ForegroundColor White
  Write-Host "  2. Launch Skyrim via skse64_loader.exe" -ForegroundColor White
  Write-Host "  3. Test in-game" -ForegroundColor White
}
else {
  Write-Host "ℹ️  No orphaned plugins found" -ForegroundColor Gray
}

Write-Host ""
Write-Host "💡 Note about Easy Wheelmenu:" -ForegroundColor Yellow
Write-Host "  • SunHelm Survival works without Easy Wheelmenu addon" -ForegroundColor White
Write-Host "  • Core SunHelmSurvival.esp is still active" -ForegroundColor White
Write-Host "  • You can install Easy Wheelmenu later if desired" -ForegroundColor White
Write-Host ""
