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
`powershell
.\Scripts\Installation\INSTALL_SCRIPT.ps1 -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/XXXXX"
`

#### Check SKSE setup:
`powershell
.\Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1
`

#### Fix conflicts:
`powershell
.\Scripts\Fixes\FIX_LOOT_ERRORS.ps1
`

## 🔧 Troubleshooting

### Game won't start
1. Run Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1
2. Check SKSE log at: Documents\My Games\Skyrim Special Edition\SKSE\skse64.log
3. Launch via skse64_loader.exe (NOT SkyrimSE.exe)

### Invisible floors/meshes
1. Run Scripts\Fixes\FIX_INVISIBLE_FLOORS.ps1
2. Run LOOT to sort load order
3. Check for conflicting lighting mods (ELFX variants)

### Mod conflicts
1. Run LOOT
2. Run Scripts\Fixes\FIX_LOOT_ERRORS.ps1 to auto-resolve common conflicts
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
`powershell
Remove-Item ".\Archives\Backup\*" -Force
`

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
