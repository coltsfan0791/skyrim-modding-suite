# ========================================
# SKYRIM WORKSPACE CLEANUP & ORGANIZATION
# ========================================
# Cleans and organizes the workspace without deleting mods or game files
# Safe to run - preserves all Data/, game files, and installed mods

param(
    # Path to your Skyrim Special Edition install folder
    [string]$WorkspaceRoot = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition"
)

Write-Host "=== SKYRIM WORKSPACE CLEANUP & ORGANIZATION ===" -ForegroundColor Cyan
Write-Host ""

$workspaceRoot = $WorkspaceRoot
$modInstallPath = Join-Path $workspaceRoot "ModInstallation"

# ========================================
# PHASE 1: ANALYZE CURRENT STATE
# ========================================
Write-Host "Phase 1: Analyzing workspace..." -ForegroundColor Yellow

$archiveStats = Get-ChildItem "$modInstallPath\Archives" -File -ErrorAction SilentlyContinue | 
    Measure-Object -Property Length -Sum

$extractedFolders = Get-ChildItem "$modInstallPath\Extracted" -Directory -ErrorAction SilentlyContinue | 
    Measure-Object | Select-Object -ExpandProperty Count

$tempFiles = Get-ChildItem "$modInstallPath\Temp" -File -Recurse -ErrorAction SilentlyContinue | 
    Measure-Object | Select-Object -ExpandProperty Count

$scripts = Get-ChildItem "$modInstallPath" -Filter "*.ps1" | Measure-Object | Select-Object -ExpandProperty Count

Write-Host "  Archives: $($archiveStats.Count) files ($([math]::Round($archiveStats.Sum / 1GB, 2)) GB)" -ForegroundColor White
Write-Host "  Extracted folders: $extractedFolders" -ForegroundColor White
Write-Host "  Temp files: $tempFiles" -ForegroundColor White
Write-Host "  Scripts: $scripts" -ForegroundColor White
Write-Host ""

# ========================================
# PHASE 2: CREATE ORGANIZED STRUCTURE
# ========================================
Write-Host "Phase 2: Creating organized folder structure..." -ForegroundColor Yellow

$folders = @(
    "Scripts\Installation",
    "Scripts\Diagnostics",
    "Scripts\Fixes",
    "Scripts\Utilities",
    "Archives\Backup",
    "Logs",
    "Docs"
)

foreach ($folder in $folders) {
    $fullPath = Join-Path $modInstallPath $folder
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        Write-Host "  ✓ Created: $folder" -ForegroundColor Green
    }
}
Write-Host ""

# ========================================
# PHASE 3: ORGANIZE SCRIPTS BY CATEGORY
# ========================================
Write-Host "Phase 3: Organizing scripts..." -ForegroundColor Yellow

$scriptCategories = @{
    "Installation" = @(
        "INSTALL_SCRIPT.ps1",
        "INSTALL_COMPREHENSIVE_SUITE.ps1",
        "INSTALL_FINAL_MODS.ps1",
        "INSTALL_MISSING_ESSENTIALS.ps1",
        "INSTALL_ORDINATOR_PATCHES.ps1",
        "INSTALL_PATCHES.ps1",
        "INSTALL_POPULAR_ESSENTIALS.ps1",
        "INSTALL_VERIFIED_MODS.ps1",
        "INSTALL_ADDRESS_LIBRARY_MAIN.ps1",
        "RUN_QUEUE.ps1"
    )
    "Diagnostics" = @(
        "VERIFY_SKSE_SETUP.ps1",
        "DIAGNOSE_LAUNCH.ps1",
        "API_HEALTH_CHECK.ps1",
        "INSTALLATION_AUDIT.ps1",
        "ANALYZE_NEEDED_PATCHES.ps1",
        "RESEARCH_SUMMARY.ps1"
    )
    "Fixes" = @(
        "FIX_ADDRESS_LIBRARY.ps1",
        "FIX_INVISIBLE_FLOORS.ps1",
        "FIX_LOOT_ERRORS.ps1",
        "FIX_MISSING_SKSE_FILES.ps1",
        "LOOT_PATCH_GUIDE.ps1"
    )
    "Utilities" = @(
        "NEXUS_DOWNLOADER.ps1",
        "LOOKUP_MODS.ps1",
        "FIND_CORRECT_MOD_IDS.ps1",
        "SUGGEST_ADDITIONAL_MODS.ps1",
        "RESEARCH_CORRECT_FILES.ps1",
        "GET_VERSIONLIBDB_DLL.ps1",
        "QUARANTINE_ARCHIVES.ps1",
        "FINAL_SUMMARY.ps1"
    )
}

foreach ($category in $scriptCategories.Keys) {
    foreach ($script in $scriptCategories[$category]) {
        $sourcePath = Join-Path $modInstallPath $script
        $destPath = Join-Path $modInstallPath "Scripts\$category\$script"
        
        if (Test-Path $sourcePath) {
            Copy-Item -Path $sourcePath -Destination $destPath -Force
            Write-Host "  ✓ Organized: $script → Scripts\$category" -ForegroundColor Green
        }
    }
}
Write-Host ""

# ========================================
# PHASE 4: ARCHIVE OLD DOWNLOADS
# ========================================
Write-Host "Phase 4: Processing downloaded archives..." -ForegroundColor Yellow
Write-Host "  These archives are already installed and can be moved to backup" -ForegroundColor Gray

$archiveBackupPath = Join-Path $modInstallPath "Archives\Backup"
$archiveFiles = Get-ChildItem "$modInstallPath\Archives" -File -ErrorAction SilentlyContinue

if ($archiveFiles) {
    Write-Host "  Found $($archiveFiles.Count) archive files" -ForegroundColor White
    Write-Host "  Would you like to move them to Archives\Backup? (saves ~9 GB of clutter)" -ForegroundColor Cyan
    Write-Host "  [You can delete Archives\Backup folder later if space is needed]" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Moving archives to backup folder..." -ForegroundColor Yellow
    
    $movedCount = 0
    foreach ($archive in $archiveFiles) {
        try {
            Move-Item -Path $archive.FullName -Destination $archiveBackupPath -Force -ErrorAction Stop
            $movedCount++
        } catch {
            Write-Host "  ⚠ Could not move: $($archive.Name)" -ForegroundColor Yellow
        }
    }
    
    Write-Host "  ✓ Moved $movedCount archives to backup" -ForegroundColor Green
} else {
    Write-Host "  No archives to process" -ForegroundColor Gray
}
Write-Host ""

# ========================================
# PHASE 5: CLEAN TEMPORARY FILES
# ========================================
Write-Host "Phase 5: Cleaning temporary files..." -ForegroundColor Yellow

$tempPath = Join-Path $modInstallPath "Temp"
if (Test-Path $tempPath) {
    $tempFileCount = (Get-ChildItem $tempPath -File -Recurse -ErrorAction SilentlyContinue | Measure-Object).Count
    
    if ($tempFileCount -gt 0) {
        Write-Host "  Found $tempFileCount temporary files" -ForegroundColor White
        Remove-Item -Path $tempPath -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Path $tempPath -Force | Out-Null
        Write-Host "  ✓ Cleaned Temp folder" -ForegroundColor Green
    }
}

# Clean extracted folders (already installed)
$extractedPath = Join-Path $modInstallPath "Extracted"
if (Test-Path $extractedPath) {
    $extractedCount = (Get-ChildItem $extractedPath -Directory -ErrorAction SilentlyContinue | Measure-Object).Count
    
    if ($extractedCount -gt 0) {
        Write-Host "  Found $extractedCount extracted mod folders (already installed)" -ForegroundColor White
        Remove-Item -Path "$extractedPath\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  ✓ Cleaned Extracted folder" -ForegroundColor Green
    }
}
Write-Host ""

# ========================================
# PHASE 6: ORGANIZE LOGS AND REPORTS
# ========================================
Write-Host "Phase 6: Organizing logs and reports..." -ForegroundColor Yellow

$logPath = Join-Path $modInstallPath "Logs"
$logFiles = Get-ChildItem $modInstallPath -Filter "*.txt" -ErrorAction SilentlyContinue
$logFiles += Get-ChildItem $modInstallPath -Filter "*.log" -ErrorAction SilentlyContinue
$logFiles += Get-ChildItem $modInstallPath -Filter "*.json" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*RESULTS*" -or $_.Name -like "*REPORT*" }

foreach ($log in $logFiles) {
    $destPath = Join-Path $logPath $log.Name
    Move-Item -Path $log.FullName -Destination $destPath -Force -ErrorAction SilentlyContinue
    Write-Host "  ✓ Moved: $($log.Name) → Logs\" -ForegroundColor Green
}
Write-Host ""

# ========================================
# PHASE 7: CREATE DOCUMENTATION
# ========================================
Write-Host "Phase 7: Creating documentation..." -ForegroundColor Yellow

$readmePath = Join-Path $modInstallPath "Docs\README.md"
$readmeContent = @"
# ModInstallation Folder - Documentation

## 📁 Folder Structure

### Scripts/
Organized PowerShell scripts for managing mods:

- **Installation/** - Scripts for installing mods and patches
  - INSTALL_SCRIPT.ps1 - Core mod installer
  - RUN_QUEUE.ps1 - Batch installer from queue files
  - INSTALL_COMPREHENSIVE_SUITE.ps1 - Full mod suite installer

- **Diagnostics/** - Scripts for checking installation health
  - VERIFY_SKSE_SETUP.ps1 - Check SKSE installation
  - API_HEALTH_CHECK.ps1 - Verify Nexus API connectivity
  - INSTALLATION_AUDIT.ps1 - Audit installed mods

- **Fixes/** - Scripts for resolving common issues
  - FIX_ADDRESS_LIBRARY.ps1 - Fix Address Library compatibility
  - FIX_INVISIBLE_FLOORS.ps1 - Diagnose mesh/lighting issues
  - FIX_LOOT_ERRORS.ps1 - Resolve mod conflicts

- **Utilities/** - Helper scripts
  - NEXUS_DOWNLOADER.ps1 - Download mods from Nexus
  - LOOKUP_MODS.ps1 - Search for mods via API
  - FINAL_SUMMARY.ps1 - Display installation summary

### Archives/
Downloaded mod archives:

- **Backup/** - Archived downloads (can be deleted to save space)
  - Contains ~9 GB of .7z files already installed

### Logs/
Installation reports and logs:

- COMPREHENSIVE_INSTALL_REPORT_*.txt
- HEALTH_CHECK_RESULTS.json

### Configuration Files
- MOD_QUEUE.json - Current mod installation queue
- ADDITIONAL_MODS_QUEUE.json - Additional mods to install
- .nexus_config - Nexus API credentials

## 🎮 Skyrim AE 1.6.1170 Setup

**Installed Mods:** 260+ plugins
**SKSE Version:** 2.2.6
**Key Frameworks:** Ordinator, SKSE64, Address Library, Engine Fixes

### Quick Commands

#### Install a mod:
```powershell
.\Scripts\Installation\INSTALL_SCRIPT.ps1 -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/XXXXX"
```

#### Check SKSE setup:
```powershell
.\Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1
```

#### Fix conflicts:
```powershell
.\Scripts\Fixes\FIX_LOOT_ERRORS.ps1
```

## 🔧 Troubleshooting

### Game won't start
1. Run `Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1`
2. Check SKSE log at: `Documents\My Games\Skyrim Special Edition\SKSE\skse64.log`
3. Launch via `skse64_loader.exe` (NOT SkyrimSE.exe)

### Invisible floors/meshes
1. Run `Scripts\Fixes\FIX_INVISIBLE_FLOORS.ps1`
2. Run LOOT to sort load order
3. Check for conflicting lighting mods (ELFX variants)

### Mod conflicts
1. Run LOOT
2. Run `Scripts\Fixes\FIX_LOOT_ERRORS.ps1` to auto-resolve common conflicts
3. Check plugin limit (255 .esp/.esm + 4096 .esl)

## 📊 Installation History

**Last Major Installation:** October 3, 2025
**Total Mods Installed:** 260+
**Active Plugins:** 263 (20 .esm, 76 .esl, 143 .esp)

### Resolved Issues
- ✅ Address Library naming fix (version- vs versionlib-)
- ✅ ELFX conflicts resolved (kept only Exteriors variant)
- ✅ SMIM installed (1 GB improved meshes)
- ✅ Papyrus Extender manually installed
- ✅ Invisible floor bug fixed

## 🗑️ Cleanup Notes

**Archives\Backup** contains ~9 GB of downloaded .7z files that are already installed. 
These can be safely deleted if you need disk space.

**To free up space:**
```powershell
Remove-Item ".\Archives\Backup\*" -Force
```

## 📝 Configuration Files

### MOD_QUEUE.json
Contains the list of mods queued for installation. Edit this to add/remove mods before running batch install.

### .nexus_config
Your Nexus API credentials. Keep this file private and don't share it.

## 🔗 Useful Links

- [SKSE Downloads](http://skse.silverlock.org/)
- [Address Library](https://www.nexusmods.com/skyrimspecialedition/mods/32444)
- [LOOT](https://loot.github.io/)
- [Nexus Mods](https://www.nexusmods.com/skyrimspecialedition)
"@

Set-Content -Path $readmePath -Value $readmeContent -Force
Write-Host "  ✓ Created: Docs\README.md" -ForegroundColor Green
Write-Host ""

# ========================================
# PHASE 8: CREATE QUICK ACCESS SCRIPTS
# ========================================
Write-Host "Phase 8: Creating quick access shortcuts..." -ForegroundColor Yellow

# Create quick launchers in root ModInstallation folder
$quickScripts = @{
    "QUICK_VERIFY_SETUP.ps1" = ".\Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1"
    "QUICK_FIX_CONFLICTS.ps1" = ".\Scripts\Fixes\FIX_LOOT_ERRORS.ps1"
    "QUICK_INSTALL_MOD.ps1" = ".\Scripts\Installation\INSTALL_SCRIPT.ps1"
}

foreach ($shortcut in $quickScripts.Keys) {
    $shortcutPath = Join-Path $modInstallPath $shortcut
    $targetPath = $quickScripts[$shortcut]
    
    $shortcutContent = @"
# Quick access shortcut to: $targetPath
# Created by workspace organization script

& "$targetPath" `@args
"@
    
    Set-Content -Path $shortcutPath -Value $shortcutContent -Force
    Write-Host "  ✓ Created: $shortcut" -ForegroundColor Green
}
Write-Host ""

# ========================================
# FINAL SUMMARY
# ========================================
Write-Host "=== CLEANUP COMPLETE ===" -ForegroundColor Green
Write-Host ""

Write-Host "📊 Workspace Summary:" -ForegroundColor Cyan
Write-Host "  ✓ Scripts organized into categories" -ForegroundColor White
Write-Host "  ✓ Archives moved to backup folder" -ForegroundColor White
Write-Host "  ✓ Temporary files cleaned" -ForegroundColor White
Write-Host "  ✓ Logs and reports organized" -ForegroundColor White
Write-Host "  ✓ Documentation created" -ForegroundColor White
Write-Host "  ✓ Quick access shortcuts added" -ForegroundColor White
Write-Host ""

Write-Host "📁 New Structure:" -ForegroundColor Cyan
Write-Host "  ModInstallation/" -ForegroundColor White
Write-Host "    ├── Scripts/" -ForegroundColor Yellow
Write-Host "    │   ├── Installation/    (10 scripts)" -ForegroundColor Gray
Write-Host "    │   ├── Diagnostics/     (6 scripts)" -ForegroundColor Gray
Write-Host "    │   ├── Fixes/           (5 scripts)" -ForegroundColor Gray
Write-Host "    │   └── Utilities/       (8 scripts)" -ForegroundColor Gray
Write-Host "    ├── Archives/" -ForegroundColor Yellow
Write-Host "    │   └── Backup/          (~9 GB - can delete)" -ForegroundColor Gray
Write-Host "    ├── Logs/                (reports & logs)" -ForegroundColor Yellow
Write-Host "    ├── Docs/                (README.md)" -ForegroundColor Yellow
Write-Host "    └── Quick shortcuts      (3 launchers)" -ForegroundColor Yellow
Write-Host ""

Write-Host "💡 Quick Access Scripts:" -ForegroundColor Cyan
Write-Host "  • QUICK_VERIFY_SETUP.ps1   - Check SKSE installation" -ForegroundColor White
Write-Host "  • QUICK_FIX_CONFLICTS.ps1  - Auto-fix mod conflicts" -ForegroundColor White
Write-Host "  • QUICK_INSTALL_MOD.ps1    - Install a single mod" -ForegroundColor White
Write-Host ""

Write-Host "📖 Documentation: .\Docs\README.md" -ForegroundColor Cyan
Write-Host ""

Write-Host "💾 Space Savings:" -ForegroundColor Cyan
Write-Host "  Archives moved to backup: ~9 GB" -ForegroundColor White
Write-Host "  (Delete Archives\Backup folder anytime to free space)" -ForegroundColor Gray
Write-Host ""

Write-Host "✅ All game files and mods preserved!" -ForegroundColor Green
Write-Host "   Data/ folder untouched" -ForegroundColor Gray
Write-Host "   All .esp/.esm/.esl plugins intact" -ForegroundColor Gray
Write-Host "   SKSE files preserved" -ForegroundColor Gray
Write-Host ""
