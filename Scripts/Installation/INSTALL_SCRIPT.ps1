# Generic Mod Installation Script - ANNIVERSARY EDITION
# - Extracts archives
# - Installs plugin files (.esp/.esm/.esl/.bsa)
# - Installs SKSE plugin assets (e.g., Address Library .bin, .dll, .ini) preserving folder structure
# - Protects core Skyrim files from being overwritten

param(
  [Parameter(Mandatory = $true)]
  [string]$ModArchivePath
)

Write-Host "=== WILDCAT INSTALLATION SCRIPT ===" -ForegroundColor Green

# Paths
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$ExtractPath = Join-Path $RepoRoot "Extracted\Working"
$DataPath = ".\Data"
$GameRoot = (Resolve-Path ".").Path

# Create extraction directory
New-Item -ItemType Directory -Path $ExtractPath -Force | Out-Null

# Extract the mod archive
Write-Host "Extracting mod archive..." -ForegroundColor Yellow
& "C:\Program Files\7-Zip\7z.exe" x "$ModArchivePath" -o"$ExtractPath" -y

# 1) Protect core files from overwrite
$ProtectedNames = @(
  'Skyrim.esm', 'Update.esm', 'Dawnguard.esm', 'HearthFires.esm', 'Dragonborn.esm',
  'SkyrimSE.exe', 'SkyrimSELauncher.exe', 'Skyrim - Animations.bsa', 'Skyrim - Interface.bsa',
  'Skyrim - Meshes0.bsa', 'Skyrim - Meshes1.bsa', 'Skyrim - Misc.bsa', 'Skyrim - Shaders.bsa',
  'Skyrim - Sounds.bsa', 'Skyrim - Textures0.bsa', 'Skyrim - Textures1.bsa', 'Skyrim - Textures2.bsa',
  'Skyrim - Textures3.bsa', 'Skyrim - Textures4.bsa', 'Skyrim - Textures5.bsa', 'Skyrim - Textures6.bsa',
  'Skyrim - Textures7.bsa', 'Skyrim - Textures8.bsa', 'Skyrim - Voices_en0.bsa', 'd3dx9_42.dll'
)

# Helper: safe copy with protection and relative path support
function Copy-SafeItem {
  param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$DestinationRoot,
    [Parameter(Mandatory = $false)][string]$RelativePath
  )
  $dest = if ($RelativePath) { Join-Path $DestinationRoot $RelativePath } else { Join-Path $DestinationRoot ([IO.Path]::GetFileName($Source)) }
  $name = [IO.Path]::GetFileName($dest)
  if ($ProtectedNames -contains $name) {
    Write-Host "  Skipped protected file: $name" -ForegroundColor Yellow
    return
  }
  $destDir = Split-Path $dest -Parent
  New-Item -ItemType Directory -Force -Path $destDir | Out-Null
  Copy-Item -LiteralPath $Source -Destination $dest -Force
  Write-Host "  Installed: $RelativePath" -ForegroundColor Green
}

# 2) Install plugins to Data root
$PluginFiles = Get-ChildItem -Path $ExtractPath -Recurse -Include "*.esp", "*.esm", "*.esl", "*.bsa" -File
if ($PluginFiles) {
  Write-Host "Installing plugin files (.esp/.esm/.esl/.bsa) to Data..." -ForegroundColor Yellow
  foreach ($f in $PluginFiles) { Copy-SafeItem -Source $f.FullName -DestinationRoot $DataPath }
}

# 3) Install SKSE plugin assets (.bin/.dll/.ini/.toml/.txt/.json) preserving folder structure under Data\SKSE\Plugins
$SkseAssets = Get-ChildItem -Path $ExtractPath -Recurse -Include "*.bin", "*.dll", "*.ini", "*.toml", "*.txt", "*.json" -File | Where-Object {
  $_.FullName -match "(?i)\\Data\\SKSE\\Plugins\\" -or $_.FullName -match "(?i)^.*\\SKSE\\Plugins\\"
}
if ($SkseAssets) {
  Write-Host "Installing SKSE plugin assets to Data\\SKSE\\Plugins..." -ForegroundColor Yellow
  foreach ($f in $SkseAssets) {
    # Compute relative path starting at 'Data' if present, else from first occurrence of 'SKSE\\Plugins'
    $rel = $null
    $full = $f.FullName
    $idxData = $full.ToLower().IndexOf("\\data\\")
    if ($idxData -ge 0) {
      $rel = $full.Substring($idxData + 6) # after '\\data\\'
    }
    else {
      $idxSkse = $full.ToLower().IndexOf("skse\\plugins")
      if ($idxSkse -ge 0) { $rel = Join-Path "SKSE\Plugins" ($full.Substring($idxSkse + 13).TrimStart('\\')) }
    }
    if (-not $rel) { continue }
    Copy-SafeItem -Source $full -DestinationRoot $DataPath -RelativePath $rel
  }
}

# 4) Install Engine Fixes preloader files to game root if present (Part 2)
$PreloaderCandidates = Get-ChildItem -Path $ExtractPath -Recurse -Include "d3dx9_42.dll", "tbb*.dll" -File
if ($PreloaderCandidates) {
  Write-Host "Installing Engine Fixes preloader files to game root..." -ForegroundColor Yellow
  foreach ($f in $PreloaderCandidates) {
    $dest = Join-Path $GameRoot $f.Name
    try {
      Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
      try { Unblock-File -LiteralPath $dest } catch {}
      Write-Host "  Installed to root: $($f.Name)" -ForegroundColor Green
    }
    catch {
      Write-Warning "  Skipped root copy (in use): $($f.Name)"
    }
  }
}

Write-Host "=== INSTALLATION COMPLETE ===" -ForegroundColor Green
Write-Host "Tip: Run LOOT to sort your load order." -ForegroundColor Yellow
