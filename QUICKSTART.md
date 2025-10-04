# Quick Start Guide

## 🎮 **Getting Started with Skyrim AE Modding Suite**

### Prerequisites
- Skyrim Anniversary Edition 1.6.1170
- PowerShell 5.1+ (Windows 10/11 built-in)
- Nexus Mods account
- 7-Zip installed

### 5-Minute Setup

#### 1. Get Your Nexus API Key
1. Go to https://www.nexusmods.com/users/myaccount?tab=api
2. Click "Generate API Key"
3. Copy the key

#### 2. Configure the Script
1. Copy `Config/.nexus_config.template` to `Config/.nexus_config`
2. Open `.nexus_config` in Notepad
3. Replace `YOUR_NEXUS_API_KEY_HERE` with your actual API key
4. Save and close

#### 3. Install Your First Mod

```powershell
# Example: Install SkyUI
.\Scripts\Utilities\NEXUS_DOWNLOADER.ps1 -ModId 12604 -ModName "SkyUI"
```

That's it! The script will:
- Download the mod
- Extract it
- Install to your Data folder
- Show completion status

### Common Commands

**Install a mod by URL:**
```powershell
.\Scripts\Utilities\NEXUS_DOWNLOADER.ps1 -ModUrl "https://www.nexusmods.com/skyrimspecialedition/mods/12604"
```

**Batch install from queue:**
```powershell
# Edit Config/MOD_QUEUE.json first
.\Scripts\Installation\RUN_QUEUE.ps1
```

**Check SKSE installation:**
```powershell
.\Scripts\Diagnostics\VERIFY_SKSE_SETUP.ps1
```

**Run full diagnostic:**
```powershell
.\Scripts\Diagnostics\MASTER_DIAGNOSTIC.ps1
```

**Auto-fix issues:**
```powershell
.\Scripts\Diagnostics\MASTER_DIAGNOSTIC.ps1 -AutoFix
```

### Troubleshooting

**"Access Denied" errors:**
- Run PowerShell as Administrator
- Or use: `powershell -ExecutionPolicy Bypass -File scriptname.ps1`

**"API Key Invalid":**
- Double-check your `.nexus_config` file
- Make sure there are no extra spaces
- Generate a new API key if needed

**"File not found":**
- Make sure you're in the Skyrim directory
- Use full paths if needed

### Need Help?

- Check `Docs/COMPATIBILITY_REFERENCE.md` for mod compatibility
- See `Docs/README.md` for detailed documentation
- Read `UPLOAD_INSTRUCTIONS.md` for GitHub setup

### Important Notes

⚠️ **Always backup your saves before modding!**

⚠️ **Use LOOT to sort your load order after installing mods**

⚠️ **Launch Skyrim via `skse64_loader.exe`, not SkyrimSE.exe**

---

Happy Modding! 🎮
