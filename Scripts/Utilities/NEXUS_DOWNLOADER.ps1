# Automated Nexus Mod Downloader for Skyrim AE
# Uses Nexus API to download and install mods automatically

param(
    [Parameter(Mandatory = $false)]
    [int]$ModId,
    [Parameter(Mandatory = $false)]
    [int]$FileId,
    [Parameter(Mandatory = $false)]
    [string]$ModName = "Unknown Mod",
    [Parameter(Mandatory = $false)]
    [string]$PreferredNamePattern,
    [Parameter(Mandatory = $false)]
    [string]$ModUrl,
    [Parameter(Mandatory = $false)]
    [string]$SearchTerm,
    [Parameter(Mandatory = $false)]
    [string]$GameDomainOverride
)

# Resolve repository root (this script lives in <root>\Scripts\Utilities)
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

# Load API configuration
$ConfigPath = Join-Path $RepoRoot "Config\.nexus_config"
if (-not (Test-Path $ConfigPath)) {
    Write-Error "Nexus API configuration not found at $ConfigPath. Copy Config\.nexus_config.template to Config\.nexus_config and add your API key."
    exit 1
}

$Config = Get-Content $ConfigPath | ConvertFrom-StringData
$ApiKey = $Config.API_KEY
$UserAgent = $Config.NEXUS_USER_AGENT

Write-Host "=== NEXUS MOD DOWNLOADER ===" -ForegroundColor Green
Write-Host "Downloading: $ModName (ID: $ModId)" -ForegroundColor Cyan

# Nexus API endpoints
$BaseUrl = "https://api.nexusmods.com/v1"
$GameDomain = "skyrimspecialedition"

# If a Nexus Mod URL was provided, parse game domain and mod id from it
if ($ModUrl) {
    $m = [regex]::Match($ModUrl, "https?://(www\.)?nexusmods\.com/(?<domain>[^/]+)/mods/(?<id>\d+)")
    if ($m.Success) {
        $GameDomain = $m.Groups['domain'].Value
        $ModId = [int]$m.Groups['id'].Value
        Write-Host "Parsed from URL -> Domain: $GameDomain, ModId: $ModId" -ForegroundColor Yellow
    }
    else {
        Write-Warning "Could not parse ModUrl '$ModUrl'. Falling back to provided ModId and default domain."
    }
}

# Allow override of game domain explicitly
if ($GameDomainOverride) { $GameDomain = $GameDomainOverride }

# Headers for API requests
$Headers = @{
    "apikey"     = $ApiKey
    "User-Agent" = $UserAgent
}

try {
    # Resolve ModId via URL or SearchTerm if necessary
    if (-not $ModId -or $ModId -eq 0) {
        if ($ModUrl) {
            # Already parsed earlier
            if (-not $ModId -or $ModId -eq 0) { throw "ModUrl provided but could not parse ModId." }
        } elseif ($SearchTerm) {
            $encoded = [System.Web.HttpUtility]::UrlEncode($SearchTerm)
            $SearchUrl = "$BaseUrl/games/$GameDomain/mods/search.json?terms=$encoded"
            Write-Host "Searching Nexus for: $SearchTerm" -ForegroundColor Yellow
            $SearchResponse = Invoke-RestMethod -Uri $SearchUrl -Headers $Headers
            if (-not $SearchResponse -or $SearchResponse.Count -eq 0) { throw "No search results for '$SearchTerm' on $GameDomain" }
            # Prefer exact (case-insensitive) name match, else highest downloads
            $exact = $SearchResponse | Where-Object { $_.name -ieq $SearchTerm } | Select-Object -First 1
            if ($exact) { $ModId = [int]$exact.mod_id; $resolvedName = $exact.name }
            else {
                # Sort by downloads if available; else take first
                $sorted = $SearchResponse
                if ($SearchResponse[0].downloads) { $sorted = $SearchResponse | Sort-Object downloads -Descending }
                $choice = $sorted | Select-Object -First 1
                $ModId = [int]$choice.mod_id; $resolvedName = $choice.name
            }
            Write-Host "Search matched: $resolvedName (ID: $ModId)" -ForegroundColor Cyan
        } else {
            throw "No ModId, ModUrl, or SearchTerm provided."
        }
    }

    # Get mod files if FileId not specified
    if (-not $FileId) {
        Write-Host "Getting mod files..." -ForegroundColor Yellow
        $FilesUrl = "$BaseUrl/games/$GameDomain/mods/$ModId/files.json"
        $FilesResponse = Invoke-RestMethod -Uri $FilesUrl -Headers $Headers

        $Candidates = $FilesResponse.files
        $Selected = $null
        if ($PreferredNamePattern) {
            try {
                $regex = New-Object System.Text.RegularExpressions.Regex($PreferredNamePattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Selected = $Candidates | Where-Object { $regex.IsMatch($_.name) } | Sort-Object uploaded_timestamp -Descending | Select-Object -First 1
                if (-not $Selected) {
                    throw "No file matched PreferredNamePattern '$PreferredNamePattern'"
                }
            }
            catch {
                Write-Warning "PreferredNamePattern selection failed: $($_.Exception.Message). Falling back to default selection."
            }
        }
        if (-not $Selected) {
            # Prefer primary; otherwise latest by upload time
            $Selected = $Candidates | Where-Object { $_.is_primary -eq $true } | Select-Object -First 1
            if (-not $Selected) {
                $Selected = $Candidates | Sort-Object uploaded_timestamp -Descending | Select-Object -First 1
            }
        }
        $FileId = $Selected.file_id
        Write-Host "Selected file: $($Selected.name) (ID: $FileId)" -ForegroundColor Cyan
    }

    # Get download links
    Write-Host "Getting download links..." -ForegroundColor Yellow
    $DownloadUrl = "$BaseUrl/games/$GameDomain/mods/$ModId/files/$FileId/download_link.json"
    $DownloadResponse = Invoke-RestMethod -Uri $DownloadUrl -Headers $Headers

    $DownloadLink = $DownloadResponse[0].URI
    Write-Host "Download link obtained: $DownloadLink" -ForegroundColor Green

    # Download the file - preserve extension from URL if possible
    $uriPath = [System.Uri]$DownloadLink
    $rawName = [IO.Path]::GetFileName($uriPath.AbsolutePath)
    $ext = [IO.Path]::GetExtension($rawName)
    if ([string]::IsNullOrWhiteSpace($ext)) { $ext = ".zip" }
    $safeName = $ModName -replace "[\\\/]", "_" -replace "[:*?]", "_" -replace '["|<>|]', "_" -replace " ", "_"
    $FileName = "$safeName-$ModId-$FileId$ext"
    $ArchiveDir = Join-Path $RepoRoot "Archives"
    if (-not (Test-Path $ArchiveDir)) { New-Item -ItemType Directory -Path $ArchiveDir -Force | Out-Null }
    $DownloadPath = Join-Path $ArchiveDir $FileName

    Write-Host "Downloading mod to: $DownloadPath" -ForegroundColor Yellow
    Invoke-WebRequest -Uri $DownloadLink -OutFile $DownloadPath -Headers $Headers

    Write-Host "Download completed!" -ForegroundColor Green
    Write-Host "File saved: $DownloadPath" -ForegroundColor Cyan

    # Auto-extract and install (updated path after workspace reorganization)
    Write-Host "Extracting and installing..." -ForegroundColor Yellow
    & (Join-Path $RepoRoot "Scripts\Installation\INSTALL_SCRIPT.ps1") -ModArchivePath $DownloadPath

} catch {
    Write-Error "Failed to download mod: $($_.Exception.Message)"
    exit 1
}

Write-Host "=== MOD INSTALLATION COMPLETE ===" -ForegroundColor Green
