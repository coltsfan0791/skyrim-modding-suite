# Nexus API Health Check and Installation Verification Script
param(
    [switch]$Verbose
)

# Load API configuration
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$ConfigPath = Join-Path $RepoRoot "Config\.nexus_config"
if (-not (Test-Path $ConfigPath)) {
    Write-Error "Nexus API configuration not found at $ConfigPath. Copy Config\.nexus_config.template to Config\.nexus_config and add your API key."
    exit 1
}

$Config = Get-Content $ConfigPath | ConvertFrom-StringData
$ApiKey = $Config.API_KEY
$UserAgent = $Config.NEXUS_USER_AGENT
$BaseUrl = "https://api.nexusmods.com/v1"

$Headers = @{
    "apikey" = $ApiKey
    "User-Agent" = $UserAgent
}

Write-Host "=== NEXUS API & INSTALLATION HEALTH CHECK ===" -ForegroundColor Green

# 1. Test API connectivity and get user info
Write-Host "`n[1/4] Testing Nexus API connectivity..." -ForegroundColor Yellow
try {
    $UserUrl = "$BaseUrl/users/validate.json"
    $UserInfo = Invoke-RestMethod -Uri $UserUrl -Headers $Headers

    Write-Host "✓ API Status: ACTIVE" -ForegroundColor Green
    Write-Host "  User: $($UserInfo.name) (ID: $($UserInfo.user_id))" -ForegroundColor Cyan
    Write-Host "  Membership: $($UserInfo.membership_roles -join ', ')" -ForegroundColor Cyan
    Write-Host "  Daily Limit: $($UserInfo.daily_requests)/$($UserInfo.daily_limit)" -ForegroundColor Cyan
    Write-Host "  Hourly Limit: $($UserInfo.hourly_requests)/$($UserInfo.hourly_limit)" -ForegroundColor Cyan

    # Check if limits are getting high (handle null/zero limits)
    if ($UserInfo.daily_limit -and $UserInfo.daily_limit -gt 0) {
        $dailyPercent = ($UserInfo.daily_requests / $UserInfo.daily_limit) * 100
        if ($dailyPercent -gt 80) {
            Write-Warning "Daily API usage is at $([math]::Round($dailyPercent, 1))% - consider rate limiting"
        }
    }
    if ($UserInfo.hourly_limit -and $UserInfo.hourly_limit -gt 0) {
        $hourlyPercent = ($UserInfo.hourly_requests / $UserInfo.hourly_limit) * 100
        if ($hourlyPercent -gt 80) {
            Write-Warning "Hourly API usage is at $([math]::Round($hourlyPercent, 1))% - slow down requests"
        }
    }

} catch {
    Write-Host "✗ API Status: FAILED" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Message -like "*401*" -or $_.Exception.Message -like "*403*") {
        Write-Warning "API Key may be expired or invalid - check your Nexus account"
    }
    exit 1
}

# 2. Verify expected SKSE plugins are present
Write-Host "`n[2/4] Verifying SKSE plugin installations..." -ForegroundColor Yellow
$SksePluginsPath = ".\Data\SKSE\Plugins"
$ExpectedSksePlugins = @(
    @{Name="EngineFixes.dll"; Required=$true; Description="Engine Fixes"},
    @{Name="po3_Tweaks.dll"; Required=$true; Description="powerofthree's Tweaks"},
    @{Name="SSEDisplayTweaks.dll"; Required=$false; Description="SSE Display Tweaks"},
    @{Name="ScrambledBugs.dll"; Required=$false; Description="Scrambled Bugs"},
    @{Name="MoreHUD.dll"; Required=$false; Description="MoreHUD SE"},
    @{Name="mcmhelper.dll"; Required=$false; Description="MCM Helper"}
)

$SkseResults = @()
foreach ($plugin in $ExpectedSksePlugins) {
    $path = Join-Path $SksePluginsPath $plugin.Name
    $exists = Test-Path $path
    $status = if ($exists) { "✓" } else { if ($plugin.Required) { "✗" } else { "○" } }
    $color = if ($exists) { "Green" } elseif ($plugin.Required) { "Red" } else { "Yellow" }

    Write-Host "  $status $($plugin.Description): " -NoNewline -ForegroundColor $color
    $statusText = if ($exists) { "INSTALLED" } else { "MISSING" }
    Write-Host $statusText -ForegroundColor $color

    $SkseResults += [PSCustomObject]@{
        Name = $plugin.Name
        Description = $plugin.Description
        Required = $plugin.Required
        Installed = $exists
    }
}

# 3. Verify expected ESP/ESL plugins are present
Write-Host "`n[3/4] Verifying ESP/ESL plugin installations..." -ForegroundColor Yellow
$DataPath = ".\Data"
$ExpectedPlugins = @(
    @{Pattern="MCMHelper.esp"; Description="MCM Helper"},
    @{Pattern="Odin*.esp"; Description="Odin - Skyrim Magic Overhaul"},
    @{Pattern="Apocalypse*.esp"; Description="Apocalypse - Magic of Skyrim"},
    @{Pattern="Wintersun*.esp"; Description="Wintersun - Faiths of Skyrim"},
    @{Pattern="SkyUI_SE.esp"; Description="SkyUI SE"},
    @{Pattern="RealisticWaterTwo.esp"; Description="Realistic Water Two"},
    @{Pattern="3DNPC*.esp"; Description="Interesting NPCs"},
    @{Pattern="*moreHUD*.esp"; Description="MoreHUD SE"},
    @{Pattern="*TimingIs*.esp"; Description="Timing Is Everything SE"},
    @{Pattern="*EmberHD*.esp"; Description="Embers XD"}
)

$EspResults = @()
foreach ($plugin in $ExpectedPlugins) {
    $found = Get-ChildItem $DataPath -Filter $plugin.Pattern -File -ErrorAction SilentlyContinue
    $exists = $found.Count -gt 0
    $status = if ($exists) { "✓" } else { "○" }
    $color = if ($exists) { "Green" } else { "Yellow" }

    Write-Host "  $status $($plugin.Description): " -NoNewline -ForegroundColor $color
    if ($exists) {
        Write-Host "$($found[0].Name)" -ForegroundColor Green
    } else {
        Write-Host "NOT FOUND" -ForegroundColor Yellow
    }

    $EspResults += [PSCustomObject]@{
        Pattern = $plugin.Pattern
        Description = $plugin.Description
        Found = $exists
        FileName = if ($exists) { $found[0].Name } else { $null }
    }
}

# 4. Check for conflicting/disabled plugins
Write-Host "`n[4/4] Checking for conflicts and disabled plugins..." -ForegroundColor Yellow
$DisabledPlugins = Get-ChildItem $DataPath -Filter "*.disabled" -File -ErrorAction SilentlyContinue
$ConflictingWater = Get-ChildItem $DataPath -Filter "*cathedral*water*.esp" -File -ErrorAction SilentlyContinue | Where-Object { -not $_.Name.EndsWith('.disabled') }

if ($DisabledPlugins.Count -gt 0) {
    Write-Host "  Disabled plugins found:" -ForegroundColor Cyan
    foreach ($disabled in $DisabledPlugins) {
        Write-Host "    - $($disabled.Name)" -ForegroundColor Gray
    }
}

if ($ConflictingWater.Count -gt 0) {
    Write-Host "  ⚠ Water mod conflict detected:" -ForegroundColor Yellow
    foreach ($water in $ConflictingWater) {
        Write-Host "    - $($water.Name) (should be disabled)" -ForegroundColor Yellow
    }
}

# Summary
Write-Host "`n=== SUMMARY ===" -ForegroundColor Green
$RequiredSkseOk = ($SkseResults | Where-Object { $_.Required -and -not $_.Installed }).Count -eq 0
$OptionalSkseCount = ($SkseResults | Where-Object { -not $_.Required -and $_.Installed }).Count
$EspCount = ($EspResults | Where-Object { $_.Found }).Count

Write-Host "API Status: ACTIVE" -ForegroundColor Green
Write-Host "Required SKSE Plugins: " -NoNewline
$passText = if ($RequiredSkseOk) { "PASS" } else { "FAIL" }
$passColor = if ($RequiredSkseOk) { "Green" } else { "Red" }
Write-Host $passText -ForegroundColor $passColor
Write-Host "Optional SKSE Plugins: $OptionalSkseCount installed" -ForegroundColor Cyan
Write-Host "ESP/ESL Plugins: $EspCount found" -ForegroundColor Cyan
Write-Host "Conflicts: " -NoNewline
$conflictText = if ($ConflictingWater.Count -eq 0) { "NONE" } else { "$($ConflictingWater.Count) detected" }
$conflictColor = if ($ConflictingWater.Count -eq 0) { "Green" } else { "Yellow" }
Write-Host $conflictText -ForegroundColor $conflictColor

if ($Verbose) {
    Write-Host "`n=== DETAILED RESULTS ===" -ForegroundColor Cyan
    Write-Host "SKSE Plugins:" -ForegroundColor Yellow
    $SkseResults | Format-Table Name, Description, Required, Installed -AutoSize

    Write-Host "ESP/ESL Plugins:" -ForegroundColor Yellow
    $EspResults | Format-Table Description, Found, FileName -AutoSize
}

# Export results for future reference
$Results = @{
    Timestamp = Get-Date
    ApiStatus = "ACTIVE"
    UserInfo = $UserInfo
    SksePlugins = $SkseResults
    EspPlugins = $EspResults
    DisabledPlugins = $DisabledPlugins.Name
    Conflicts = $ConflictingWater.Name
}

$ResultsPath = Join-Path $RepoRoot "HEALTH_CHECK_RESULTS.json"
$Results | ConvertTo-Json -Depth 3 | Out-File $ResultsPath -Encoding UTF8
Write-Host "`nResults saved to $ResultsPath" -ForegroundColor Green
