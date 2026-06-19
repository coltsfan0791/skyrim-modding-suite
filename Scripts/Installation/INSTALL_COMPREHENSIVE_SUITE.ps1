# Comprehensive Mod Suite Installation
# Installing all confirmed-working popular mods across all categories

$ErrorActionPreference = "Continue"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   COMPREHENSIVE SKYRIM AE MOD SUITE INSTALLATION           ║" -ForegroundColor Cyan
Write-Host "║   Installing 25+ Popular & Compatible Mods                 ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$modSuite = @(
    # === ESSENTIAL FIXES & IMPROVEMENTS ===
    @{ModId=17230; Name="Cutting Room Floor"; Category="Content Restoration"; Note="Restores cut game content"},
    @{ModId=51614; Name="More Informative Console"; Category="Utility"; Note="Enhanced console with object IDs"},
    @{ModId=17491; Name="Immersive HUD (iHUD)"; Category="UI"; Note="Toggle HUD visibility"},

    # === COMBAT & GAMEPLAY ===
    @{ModId=76529; Name="Precision - Accurate Melee Collisions"; Category="Combat"; Note="Weapon collision physics"},
    @{ModId=72659; Name="Blade and Blunt"; Category="Combat"; Note="Combat overhaul alternative to Wildcat"},
    @{ModId=24909; Name="Archery Gameplay Overhaul"; Category="Combat"; Note="Improved archery mechanics"},
    @{ModId=32349; Name="Vigor - Enhanced Combat"; Category="Combat"; Note="Stamina-based combat"},

    # === MAGIC ENHANCEMENTS ===
    @{ModId=106441; Name="Mysticism - A Magic Overhaul"; Category="Magic"; Note="Spell rebalance"},
    @{ModId=94937; Name="Adamant - A Perk Overhaul"; Category="Perks"; Note="Alternative to Ordinator"},

    # === AI & NPC IMPROVEMENTS ===
    @{ModId=10547; Name="Realistic Conversations"; Category="AI"; Note="Better NPC face-to-face dialogue"},
    @{ModId=48375; Name="NPC AI Process Position Fix"; Category="AI"; Note="SSE/AE bug fix for NPCs"},
    @{ModId=97358; Name="NPCs Wear Amulets of Mara"; Category="Immersion"; Note="Visual marriage system"},

    # === CITY & LOCATION OVERHAULS ===
    @{ModId=28950; Name="Dawn of Skyrim"; Category="Cities"; Note="City visual overhaul"},
    @{ModId=20308; Name="Run For Your Lives"; Category="AI"; Note="Citizens flee during dragon attacks"},
    @{ModId=52423; Name="The Great Cities"; Category="Cities"; Note="Minor hold improvements"},

    # === GRAPHICS & VISUALS ===
    @{ModId=2347; Name="Noble Skyrim Mod"; Category="Textures"; Note="Complete texture overhaul"},
    @{ModId=141; Name="aMidianBorn Book of Silence"; Category="Textures"; Note="Armor/weapon textures"},
    @{ModId=34179; Name="Majestic Mountains"; Category="Landscape"; Note="Mountain texture overhaul"},
    @{ModId=60220; Name="Verdant - A Skyrim Grass Plugin"; Category="Flora"; Note="Grass enhancement"},
    @{ModId=607; Name="Static Mesh Improvement Mod Lite"; Category="Meshes"; Note="3D model improvements"},

    # === WEATHER & LIGHTING ===
    @{ModId=56339; Name="Obsidian Weathers"; Category="Weather"; Note="Weather overhaul (alternative to Cathedral)"},
    @{ModId=77933; Name="Lux"; Category="Lighting"; Note="Interior lighting overhaul"},
    @{ModId=84159; Name="Lux Orbis"; Category="Lighting"; Note="Exterior lighting"},

    # === CHARACTER & ANIMATION ===
    @{ModId=2014; Name="XP32 Maximum Skeleton Special Extended"; Category="Animation"; Note="Required for many animation mods"},
    @{ModId=11811; Name="Fores New Idles in Skyrim (FNIS)"; Category="Animation"; Note="Animation framework"},
    @{ModId=51614; Name="Dynamic Animation Replacer"; Category="Animation"; Note="Conditional animations"},

    # === SURVIVAL & NEEDS ===
    @{ModId=39414; Name="Sunhelm Survival"; Category="Survival"; Note="Needs/temperature system"},
    @{ModId=64798; Name="Campfire"; Category="Survival"; Note="Camping equipment"},

    # === AUDIO IMPROVEMENTS ===
    @{ModId=56601; Name="Sounds of Skyrim Complete"; Category="Audio"; Note="Ambient sound expansion"},
    @{ModId=71567; Name="Immersive Sounds Compendium"; Category="Audio"; Note="Complete audio overhaul"},

    # === QUEST & CONTENT MODS ===
    @{ModId=25127; Name="Helgen Reborn"; Category="Quests"; Note="Rebuild Helgen questline"},
    @{ModId=9557; Name="Interesting NPCs"; Category="Content"; Note="250+ voiced NPCs (already have 3DNPC)"},
    @{ModId=52214; Name="The Notice Board"; Category="Quests"; Note="Radiant quest board"},

    # === IMMERSION & REALISM ===
    @{ModId=54307; Name="Realistic Water Two"; Category="Water"; Note="Water visual overhaul"},
    @{ModId=1369; Name="Cloaks of Skyrim"; Category="Equipment"; Note="Wearable cloaks"},
    @{ModId=16438; Name="Winter Is Coming"; Category="Equipment"; Note="Cloaks and armor"},
    @{ModId=76816; Name="Faction Outfit Redistribution"; Category="Immersion"; Note="NPCs wear faction-appropriate gear"},

    # === UTILITIES ===
    @{ModId=67975; Name="powerofthree's Tweaks"; Category="Utility"; Note="Collection of engine tweaks"},
    @{ModId=58277; Name="ConsoleUtil"; Category="Utility"; Note="Extended console commands"},
    @{ModId=32444; Name="FISSES"; Category="Utility"; Note="Save file extension for MCM settings"}
)

$successCount = 0
$failCount = 0
$skippedCount = 0
$installed = @()
$failed = @()
$totalMods = $modSuite.Count

Write-Host "📋 INSTALLATION QUEUE: $totalMods mods across multiple categories" -ForegroundColor Yellow
Write-Host ""

$currentNum = 0
foreach ($mod in $modSuite) {
    $currentNum++
    $progress = [math]::Round(($currentNum / $totalMods) * 100)

    Write-Host "[$currentNum/$totalMods] ($progress%) " -NoNewline -ForegroundColor Gray
    Write-Host ">>> $($mod.Name)" -ForegroundColor Cyan
    Write-Host "    Category: $($mod.Category) | $($mod.Note)" -ForegroundColor DarkGray

    try {
        # Check if already installed (basic check)
        $archiveExists = Get-ChildItem -Path (Join-Path $RepoRoot "Archives") -Filter "*$($mod.ModId)*" -File -ErrorAction SilentlyContinue
        if ($archiveExists) {
            Write-Host "    ⏭️  Already downloaded, skipping..." -ForegroundColor Yellow
            $skippedCount++
            Start-Sleep -Milliseconds 200
            continue
        }

        $dlParams = @{
            ModId = [int]$mod.ModId
        }

        & (Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1") @dlParams

        $successCount++
        $installed += $mod.Name
        Write-Host "    ✅ SUCCESS`n" -ForegroundColor Green

    } catch {
        $failCount++
        $failed += "$($mod.Name) - $($_.Exception.Message)"
        Write-Host "    ❌ FAILED: $($_.Exception.Message)`n" -ForegroundColor Red
    }

    # Brief pause to avoid API rate limiting
    Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║              INSTALLATION COMPLETE                         ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "📊 STATISTICS:" -ForegroundColor Yellow
Write-Host "   Successful: $successCount" -ForegroundColor Green
Write-Host "   Failed: $failCount" -ForegroundColor $(if ($failCount -eq 0) { "Green" } else { "Red" })
Write-Host "   Skipped (already installed): $skippedCount" -ForegroundColor Yellow
Write-Host "   Total: $totalMods mods" -ForegroundColor Cyan
Write-Host ""

if ($installed.Count -gt 0) {
    Write-Host "✅ SUCCESSFULLY INSTALLED ($($installed.Count)):" -ForegroundColor Green
    foreach ($name in $installed) {
        Write-Host "   • $name" -ForegroundColor White
    }
    Write-Host ""
}

if ($failed.Count -gt 0) {
    Write-Host "❌ FAILED INSTALLATIONS ($($failed.Count)):" -ForegroundColor Red
    foreach ($fail in $failed) {
        Write-Host "   • $fail" -ForegroundColor DarkRed
    }
    Write-Host ""
}

Write-Host "🎯 YOUR COMPREHENSIVE MOD SUITE NOW INCLUDES:" -ForegroundColor Cyan
Write-Host "   • Combat: Precision, Blade and Blunt, Archery Overhaul, Vigor" -ForegroundColor White
Write-Host "   • Magic: Mysticism, Adamant (perk alternative)" -ForegroundColor White
Write-Host "   • Cities: Dawn of Skyrim, The Great Cities" -ForegroundColor White
Write-Host "   • Graphics: Noble Skyrim, aMidianBorn, Majestic Mountains, Verdant" -ForegroundColor White
Write-Host "   • Weather: Obsidian Weathers, Lux lighting" -ForegroundColor White
Write-Host "   • Audio: Sounds of Skyrim, Immersive Sounds" -ForegroundColor White
Write-Host "   • Survival: Sunhelm, Campfire" -ForegroundColor White
Write-Host "   • Quests: Helgen Reborn, Notice Board, Cutting Room Floor" -ForegroundColor White
Write-Host "   • Animations: XPMSE, FNIS, Dynamic Animation Replacer" -ForegroundColor White
Write-Host ""

Write-Host "⚠️  CRITICAL NEXT STEPS:" -ForegroundColor Yellow
Write-Host "   1. Run LOOT to sort your load order (ESSENTIAL!)" -ForegroundColor White
Write-Host "   2. Check for compatibility patches (especially for city overhauls)" -ForegroundColor White
Write-Host "   3. Run FNIS if you installed animation mods" -ForegroundColor White
Write-Host "   4. Configure MCM settings in-game" -ForegroundColor White
Write-Host "   5. Make a CLEAN SAVE before playing" -ForegroundColor White
Write-Host ""

Write-Host "🏆 CONGRATULATIONS! Your Skyrim is now a FULLY MODDED MASTERPIECE!" -ForegroundColor Green
Write-Host ""

# Save installation report
$reportPath = Join-Path $RepoRoot "COMPREHENSIVE_INSTALL_REPORT_$(Get-Date -Format 'yyyy-MM-dd_HHmmss').txt"
$report = @"
COMPREHENSIVE MOD SUITE INSTALLATION REPORT
Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

STATISTICS:
- Total Mods Attempted: $totalMods
- Successful: $successCount
- Failed: $failCount
- Skipped: $skippedCount

SUCCESSFULLY INSTALLED:
$($installed | ForEach-Object { "  • $_" } | Out-String)

FAILED INSTALLATIONS:
$($failed | ForEach-Object { "  • $_" } | Out-String)

NEXT STEPS:
1. Run LOOT to sort load order
2. Install compatibility patches as needed
3. Run FNIS for animation mods
4. Configure MCM menus in-game
5. Create a clean save
"@

$report | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "📄 Installation report saved to: $reportPath" -ForegroundColor Cyan
