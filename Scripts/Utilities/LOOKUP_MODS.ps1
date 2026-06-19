# Nexus Mod Lookup Script - finds correct mod IDs via search API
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
$GameDomain = "skyrimspecialedition"

$Headers = @{
    "apikey" = $ApiKey
    "User-Agent" = $UserAgent
}

$searches = @(
    "MCM Helper",
    "SSE Display Tweaks",
    "Scrambled Bugs",
    "MoreHUD SE",
    "MoreHUD Inventory SE",
    "Timing Is Everything SE",
    "Embers XD",
    "Odin - Skyrim Magic Overhaul",
    "Apocalypse Odin Compatibility",
    "Wyrmstooth",
    "Helgen Reborn",
    "Alternate Start Helgen Reborn"
)

$results = @()
foreach ($term in $searches) {
    try {
        $encoded = [System.Web.HttpUtility]::UrlEncode($term)
        $SearchUrl = "$BaseUrl/games/$GameDomain/mods/search.json?terms=$encoded"
        Write-Host "Searching: $term" -ForegroundColor Yellow
        $SearchResponse = Invoke-RestMethod -Uri $SearchUrl -Headers $Headers

        if ($SearchResponse -and $SearchResponse.Count -gt 0) {
            # Prefer exact match, else highest downloads
            $match = $SearchResponse | Where-Object { $_.name -ieq $term } | Select-Object -First 1
            if (-not $match) {
                $match = $SearchResponse | Sort-Object downloads -Descending | Select-Object -First 1
            }
            $results += [PSCustomObject]@{
                SearchTerm = $term
                Name = $match.name
                ModId = $match.mod_id
                Url = "https://www.nexusmods.com/$GameDomain/mods/$($match.mod_id)"
                Downloads = $match.downloads
            }
            Write-Host "  Found: $($match.name) (ID: $($match.mod_id))" -ForegroundColor Green
        } else {
            Write-Warning "  No results for: $term"
        }
        Start-Sleep -Milliseconds 500  # Rate limit
    } catch {
        Write-Warning "  Search failed for $term`: $($_.Exception.Message)"
    }
}

Write-Host "`nSearch Results:" -ForegroundColor Cyan
$results | Format-Table SearchTerm, Name, ModId, Downloads -AutoSize

# Export results
$ResultsPath = Join-Path $RepoRoot "LOOKUP_RESULTS.json"
$results | ConvertTo-Json -Depth 2 | Out-File $ResultsPath -Encoding UTF8
Write-Host "Results saved to $ResultsPath" -ForegroundColor Green
