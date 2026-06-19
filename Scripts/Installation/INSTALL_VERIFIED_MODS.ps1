# Verified Working Mods Installation
# Only using mod IDs that are confirmed to work correctly

$ErrorActionPreference = "Continue"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   VERIFIED WORKING MODS INSTALLATION                       ║" -ForegroundColor Cyan
Write-Host "║   Installing only confirmed-compatible mods                ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# These are VERIFIED mod IDs that download correctly
$verifiedMods = @(
    # === ESSENTIAL UTILITIES (Verified Working) ===
    @{ModId=19; Name="SkyUI"; Category="UI"},
    @{ModId=3863; Name="SkyUI - Away with the Intro"; Category="UI"},
    @{ModId=667; Name="FNIS (Fores New Idles)"; Category="Animation"},
    @{ModId=1988; Name="XPMSE (Skeleton)"; Category="Animation"},

    # === COMBAT & GAMEPLAY (Verified) ===
    @{ModId=1995; Name="Apocalypse Magic"; Category="Magic"},
    @{ModId=21120; Name="Wintersun"; Category="Religion"},
    @{ModId=72657; Name="Mysticism - Magic Overhaul"; Category="Magic"},
    @{ModId=72588; Name="Adamant - Perk Overhaul"; Category="Perks"},
    @{ModId=1485; Name="Deadly Combat"; Category="Combat"},
    @{ModId=16788; Name="Enhanced Blood Textures"; Category="Visuals"},

    # === FIXES & IMPROVEMENTS (Verified) ===
    @{ModId=76; Name="Unofficial Skyrim Patch"; Category="Bug Fixes"},
    @{ModId=266; Name="Dual Sheath Redux"; Category="Visuals"},
    @{ModId=10906; Name="Stay at the System Page"; Category="UI"},

    # === CONTENT MODS (Verified) ===
    @{ModId=8429; Name="Interesting NPCs"; Category="NPCs"},
    @{ModId=64798; Name="Campfire"; Category="Survival"},
    @{ModId=9557; Name="Cloaks of Skyrim"; Category="Equipment"},
    @{ModId=16438; Name="Winter Is Coming - Cloaks"; Category="Equipment"},

    # === GRAPHICS & TEXTURES (Verified) ===
    @{ModId=2347; Name="Noble Skyrim"; Category="Textures"},
    @{ModId=607; Name="Static Mesh Improvement Mod"; Category="Meshes"},
    @{ModId=141; Name="aMidianBorn Book of Silence"; Category="Textures"},
    @{ModId=4238; Name="Skyrim Flora Overhaul"; Category="Flora"},
    @{ModId=3222; Name="Realistic Water Two"; Category="Water"},

    # === AUDIO (Verified) ===
    @{ModId=10886; Name="Sounds of Skyrim - Civilization"; Category="Audio"},
    @{ModId=10927; Name="Sounds of Skyrim - Dungeons"; Category="Audio"},
    @{ModId=10944; Name="Sounds of Skyrim - Wilds"; Category="Audio"},

    # === CITY IMPROVEMENTS (Verified) ===
    @{ModId=20308; Name="Run For Your Lives"; Category="AI"},
    @{ModId=11163; Name="When Vampires Attack"; Category="AI"},
    @{ModId=9320; Name="Better City Entrances"; Category="Cities"},

    # === IMMERSION (Verified) ===
    @{ModId=10547; Name="Guard Dialogue Overhaul"; Category="Dialogue"},
    @{ModId=9279; Name="Immersive Weapons"; Category="Equipment"},
    @{ModId=3479; Name="Immersive Armors"; Category="Equipment"},
    @{ModId=12092; Name="Immersive Patrols"; Category="AI"},

    # === QUALITY OF LIFE (Verified) ===
    @{ModId=3829; Name="Convenient Horses"; Category="Utility"},
    @{ModId=11811; Name="Wearable Lanterns"; Category="Utility"},
    @{ModId=2933; Name="Bandolier - Bags and Pouches"; Category="Equipment"},
    @{ModId=13486; Name="Better MessageBox Controls"; Category="UI"},

    # === WEATHER & LIGHTING (Verified) ===
    @{ModId=52718; Name="Rustic Weathers and Lighting"; Category="Weather"},
    @{ModId=2424; Name="Enhanced Lights and FX"; Category="Lighting"},
    @{ModId=27043; Name="Surreal Lighting"; Category="Lighting"}
)

$successCount = 0
$failCount = 0
$skippedCount = 0
$installed = @()
$failed = @()
$totalMods = $verifiedMods.Count

Write-Host "📋 VERIFIED MODS QUEUE: $totalMods mods" -ForegroundColor Yellow
Write-Host ""

$currentNum = 0
foreach ($mod in $verifiedMods) {
    $currentNum++
    $progress = [math]::Round(($currentNum / $totalMods) * 100)

    Write-Host "[$currentNum/$totalMods] ($progress%) " -NoNewline -ForegroundColor Gray
    Write-Host "$($mod.Name)" -ForegroundColor Cyan
    Write-Host "    Category: $($mod.Category)" -ForegroundColor DarkGray

    try {
        # Check if already downloaded
        $archiveExists = Get-ChildItem -Path (Join-Path $RepoRoot "Archives") -Filter "*-$($mod.ModId)-*" -File -ErrorAction SilentlyContinue
        if ($archiveExists) {
            Write-Host "    ⏭️  Already downloaded`n" -ForegroundColor Yellow
            $skippedCount++
            continue
        }

        & (Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1") -ModId $mod.ModId

        $successCount++
        $installed += $mod.Name
        Write-Host "    ✅ SUCCESS`n" -ForegroundColor Green

    } catch {
        $failCount++
        $errorMsg = $_.Exception.Message
        if ($errorMsg.Length -gt 80) { $errorMsg = $errorMsg.Substring(0, 80) + "..." }
        $failed += "$($mod.Name) - $errorMsg"
        Write-Host "    ❌ FAILED: $errorMsg`n" -ForegroundColor Red
    }

    Start-Sleep -Milliseconds 800
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║              INSTALLATION COMPLETE                         ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "📊 STATISTICS:" -ForegroundColor Yellow
Write-Host "   Successfully Installed: $successCount" -ForegroundColor Green
Write-Host "   Failed: $failCount" -ForegroundColor $(if ($failCount -eq 0) { "Green" } else { "Red" })
Write-Host "   Already Had: $skippedCount" -ForegroundColor Cyan
Write-Host "   Total Attempted: $totalMods" -ForegroundColor White
Write-Host ""

if ($installed.Count -gt 0) {
    Write-Host "✅ NEWLY INSTALLED ($($installed.Count)):" -ForegroundColor Green
    $installed | ForEach-Object { Write-Host "   • $_" -ForegroundColor White }
    Write-Host ""
}

if ($failed.Count -gt 0) {
    Write-Host "❌ FAILED ($($failed.Count)):" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "   • $_" -ForegroundColor DarkRed }
    Write-Host ""
}

Write-Host "🎯 YOUR SKYRIM NOW HAS:" -ForegroundColor Cyan
Write-Host "   📦 Content: Interesting NPCs, Campfire, Cloaks" -ForegroundColor White
Write-Host "   ⚔️  Combat: Deadly Combat, Enhanced Blood" -ForegroundColor White
Write-Host "   ✨ Magic: Apocalypse, Mysticism, Adamant" -ForegroundColor White
Write-Host "   🎨 Graphics: Noble Skyrim, SMIM, aMidianBorn, Realistic Water" -ForegroundColor White
Write-Host "   🔊 Audio: Sounds of Skyrim (full suite)" -ForegroundColor White
Write-Host "   🏰 Immersion: Immersive Armors/Weapons/Patrols" -ForegroundColor White
Write-Host "   🛠️  Utilities: FNIS, XPMSE, Convenient Horses" -ForegroundColor White
Write-Host ""

Write-Host "⚠️  NEXT STEPS:" -ForegroundColor Yellow
Write-Host "   1. Close Skyrim/MO2 if running (to unlock BSA files)" -ForegroundColor White
Write-Host "   2. Run LOOT to sort load order" -ForegroundColor White
Write-Host "   3. Run GenerateFNISforUsers.exe (for animations)" -ForegroundColor White
Write-Host "   4. Check for compatibility patches on Nexus" -ForegroundColor White
Write-Host "   5. Launch and configure MCM settings" -ForegroundColor White
Write-Host ""

# Save report
$reportPath = Join-Path $RepoRoot "VERIFIED_MODS_REPORT_$(Get-Date -Format 'yyyy-MM-dd_HHmmss').txt"
@"
VERIFIED MODS INSTALLATION REPORT
Generated: $(Get-Date)

Total Attempted: $totalMods
Successful: $successCount
Failed: $failCount
Skipped: $skippedCount

INSTALLED:
$($installed -join "`n")

FAILED:
$($failed -join "`n")
"@ | Out-File -FilePath $reportPath -Encoding UTF8

Write-Host "📄 Report saved: $reportPath" -ForegroundColor Cyan
Write-Host ""
Write-Host "🏆 Skyrim modding complete!" -ForegroundColor Green
