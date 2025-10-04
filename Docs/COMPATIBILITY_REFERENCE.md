# SKYRIM AE 1.6.1170 - MOD COMPATIBILITY REFERENCE

**Generated:** October 3, 2025
**Total Mods:** 260+
**Active Plugins:** ~266 (.esm + .esp + .esl)

---

## 🔧 INSTALLED COMPATIBILITY PATCHES

### ELFX (Enhanced Lights and FX)

- ✅ **ELFX Fixes** - Bug fixes for ELFX
  - <https://www.nexusmods.com/skyrimspecialedition/mods/25498/>
- ✅ **ELFX - Exteriors Fixes** - Fixes for ELFX Exteriors
  - <https://www.nexusmods.com/skyrimspecialedition/mods/26327/>
- ⚠️ **ELFX - Hardcore.esp** - DISABLED (causes void/invisible floors with Alternate Start)
  - Fix available: <https://www.nexusmods.com/skyrimspecialedition/mods/34941>

### Monster Mod SE

- ❌ **Monster Mod SE.esp** - DISABLED (incomplete installation - missing mesh/texture files)
  - **Issue:** Downloaded ESP-only variant instead of full mod with BSA archives
  - **Symptoms:** Scamps, Xivilai, and other modded creatures appear invisible
  - **Fix:** Reinstall full version from Nexus with complete asset files (50-200 MB)
  - **Status:** Disabled to prevent crashes/issues until properly installed

### SkyUI

- ✅ **SkyUI SE - Flashing Savegames Fix**
  - <https://www.nexusmods.com/skyrimspecialedition/mods/20406/>

### Realistic Water Two

- ⚠️ **RW2 SE - ELFX Patch** - Needed for compatibility
  - <https://www.nexusmods.com/skyrimspecialedition/mods/33659/>
  - Note: Auto-download may select wrong file - manual download recommended

---

## 📚 CRITICAL COMPATIBILITY GUIDES

### Ordinator - Perks of Skyrim

**Compatibility Guide:** <https://www.nexusmods.com/skyrimspecialedition/articles/21/>

**Key Compatibility Notes:**

- ✅ Compatible with Apocalypse - Magic of Skyrim
- ✅ Compatible with Wildcat - Combat of Skyrim
- ✅ Compatible with Odin - Skyrim Magic Overhaul
- ✅ Patches installed for common conflicts
- ⚠️ Apocalypse requires compatibility patch (installed)

### Wildcat - Combat of Skyrim

**Compatibility Guide:** <https://www.nexusmods.com/skyrimspecialedition/articles/136/>

**Key Compatibility Notes:**

- ✅ Compatible with Ordinator
- ✅ Compatible with True Directional Movement
- ✅ Compatible with Immersive Movement patch (needs patch)
- ⚠️ Disable "Injuries" in Wildcat MCM if using SunHelm Survival

### SunHelm Survival

**Comprehensive Compatibility:** <https://sites.google.com/view/colinswrathmods/sunhelm-survival/compatibility/>

**Key Requirements:**

- ✅ **Papyrus Extender** (INSTALLED - required)
- ✅ **SkyUI** (INSTALLED - required)
- ⚠️ **Easy Wheelmenu** (OPTIONAL - not installed)
  - EWM_SunhelmSurvivalSE.esp DISABLED (requires Easy Wheelmenu)
  - Core SunHelmSurvival.esp works fine without it

**SunHelm Conflict Resolutions:**

- Wildcat injuries: Disable in Wildcat MCM
- iNeed/Frostfall: Uninstall (use SunHelm instead)
- Campfire: Compatible (recommended)
- Hunterborn: Compatible with patches

---

## ⚠️ KNOWN CONFLICTS - RESOLVED

### ELFX Conflicts (ALL RESOLVED)

**Problem:** Multiple ELFX variants cannot coexist
**Solution:** Disabled all except:

- ✅ ELFX - Exteriors.esp (active)
- ✅ ELFX Fixes.esp (active)

**Disabled ELFX variants:**

- ❌ ELFX - Hardcore.esp (causes void floors)
- ❌ ELFXEnhancer.esp (conflicts)
- ❌ ELFX - Weathers.esp (conflicts with Obsidian Weathers)
- ❌ ELFX - NoPlayerHomes.esp (conflicts)

### Orphaned Dependencies (ALL RESOLVED)

- ❌ Immersive Citizens - ELFXEnhancer patch (disabled - master missing)
- ❌ Immersive Citizens - ELFXHardcore patch (disabled - master missing)
- ❌ EWM_SunhelmSurvivalSE.esp (disabled - Easy Wheelmenu not installed)

---

## 📋 LOAD ORDER CRITICAL NOTES

### Master Files (.esm) - Load First

1. Skyrim.esm
2. Update.esm
3. Dawnguard.esm
4. HearthFires.esm
5. Dragonborn.esm
6. ccBGSSSE001-Fish.esm (Creation Club)
7. Unofficial Skyrim Special Edition Patch.esm
8. (Other .esm files)

### Light Plugins (.esl) - Load Order Flexible

- .esl files don't count toward 255 plugin limit
- Can be ESP-flagged as ESL (.esp files with ESL flag)
- Currently have 76 .esl files

### Heavy Plugins (.esp) - Order Matters

- **Current count:** 184 .esp files
- **Limit:** 255 total (.esm + .esp)
- **Status:** Safe (205/255 = 80% capacity)

### Patches Load Last

- ELFX Fixes.esp (after ELFX - Exteriors.esp)
- Ordinator patches (after Ordinator.esp)
- Apocalypse - Ordinator Compatibility Patch.esp
- Other compatibility patches

---

## 🔍 LOOT WARNINGS - ADDRESSED

### Yellow Warnings (Informational)

1. **SSEEdit ITM records** - Enhanced Lights and FX, unique region names
   - Can be cleaned with xEdit (optional)
   - Not game-breaking

2. **Compatibility patch recommendations**
   - ✅ ELFX Fixes (installed)
   - ✅ ELFX - Exteriors Fixes (installed)
   - ✅ SkyUI Flashing Savegames Fix (installed)
   - ✅ Ordinator - Apocalypse Patch (installed)

3. **Mod page compatibility notes**
   - Apocalypse - Magic of Skyrim (check compatibility notes)
   - Ordinator compatibility patch needed (installed)

### Red Errors (RESOLVED)

- ✅ All ELFX missing master errors (disabled orphaned patches)
- ✅ Easy Wheelmenu dependency (disabled EWM addon)
- ✅ Duplicate active plugins (removed duplicates)

---

## 🎯 FINAL SETUP CHECKLIST

### SKSE

- ✅ skse64_loader.exe (launch via this)
- ✅ skse64_1_6_1170.dll (AE runtime)
- ✅ Address Library (12 databases installed)
- ✅ Engine Fixes, Display Tweaks, po3 Tweaks

### Essential Frameworks

- ✅ SkyUI 5.2
- ✅ Papyrus Extender (for SunHelm)
- ✅ MCM Helper (for mod configuration)
- ✅ SKSE Plugin Preloader (if needed)

### Lighting & Visuals

- ✅ ELFX - Exteriors.esp ONLY
- ✅ ELFX Fixes.esp
- ✅ Obsidian Weathers (compatible)
- ✅ Realistic Water Two SE
- ⚠️ RW2-ELFX patch (may need manual install)

### Gameplay Overhauls

- ✅ Ordinator - Perks of Skyrim
- ✅ Apocalypse - Magic of Skyrim
- ✅ Odin - Skyrim Magic Overhaul
- ✅ Wildcat - Combat of Skyrim
- ✅ SunHelm Survival (core)

---

## 🚀 LAUNCH PROCEDURE

### Pre-Launch

1. ✅ Run LOOT (verify no red errors)
2. ✅ Check plugin count (should be ~266)
3. ✅ Verify SKSE files present

### Launch

```powershell
.\skse64_loader.exe
```

### First Launch Testing

1. Load/start new game
2. Check MCM for mod configuration menus
3. Verify SkyUI interface works
4. Test for:
   - ✅ Visible floors/meshes
   - ✅ Proper lighting
   - ✅ No crashes
   - ✅ Mods loading correctly

### In-Game Configuration

1. **Wildcat MCM:**
   - Disable "Injuries" if using SunHelm
   - Configure combat difficulty

2. **SunHelm MCM:**
   - Configure survival settings
   - Set hunger/thirst/fatigue rates

3. **Other MCMs:**
   - Configure as desired

---

## 📝 TROUBLESHOOTING QUICK REFERENCE

### Invisible Floors/Void

- **Cause:** ELFX - Hardcore.esp active
- **Fix:** Disable ELFX - Hardcore.esp
- **Patch:** <https://www.nexusmods.com/skyrimspecialedition/mods/34941>

### LOOT Red Errors

- **Orphaned patches:** Disable patches for missing masters
- **Duplicate plugins:** Remove active, keep .disabled versions
- **Run:** `.\ModInstallation\Scripts\Diagnostics\MASTER_DIAGNOSTIC.ps1 -AutoFix`

### Crashes at Startup

1. Check SKSE log: `Documents\My Games\Skyrim Special Edition\SKSE\skse64.log`
2. Verify Address Library installed
3. Check for missing masters in LOOT

### Performance Issues

- Disable ENB if using ELFX Exteriors Fixes ENB version
- Lower texture resolution mods
- Check VRAM usage

---

## 🔗 USEFUL RESOURCES

### Official Guides

- **Ordinator Compatibility:** <https://www.nexusmods.com/skyrimspecialedition/articles/21/>
- **Wildcat Compatibility:** <https://www.nexusmods.com/skyrimspecialedition/articles/136/>
- **SunHelm Compatibility:** <https://sites.google.com/view/colinswrathmods/sunhelm-survival/compatibility/>

### Tools

- **LOOT:** <https://loot.github.io/>
- **SSEEdit/xEdit:** <https://www.nexusmods.com/skyrimspecialedition/mods/164>
- **Mod Organizer 2:** <https://www.nexusmods.com/skyrimspecialedition/mods/6194>

### Documentation (Local)

- `.\ModInstallation\Docs\README.md`
- `.\ModInstallation\Docs\CLEANUP_SUMMARY.md`
- `.\ModInstallation\Docs\WORKSPACE_STATUS.txt`

---

## ✅ STATUS: READY TO PLAY

**Last Updated:** October 3, 2025
**Void Issue:** ✅ FIXED (ELFX - Hardcore disabled)
**LOOT Errors:** ✅ RESOLVED (no red errors)
**Plugin Count:** ✅ SAFE (205/255)
**Patches:** ✅ INSTALLED (all critical patches)

**ENJOY YOUR MODDED SKYRIM! 🎮**
