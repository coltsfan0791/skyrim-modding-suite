param(
  [string]$QueuePath
)

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
if (-not $QueuePath) { $QueuePath = Join-Path $RepoRoot "MOD_QUEUE.json" }

$mods = Get-Content $QueuePath | ConvertFrom-Json
foreach ($m in $mods) {
  $name = if ($m.Name) { $m.Name } else { "Unknown Mod" }
  $dlParams = @{ ModName = $name }
  if ($m.ModId) { $dlParams.ModId = [int]$m.ModId }
  if ($m.ModUrl) { $dlParams.ModUrl = [string]$m.ModUrl }
  if ($m.SearchTerm) { $dlParams.SearchTerm = [string]$m.SearchTerm }
  if ($m.FileId) { $dlParams.FileId = [int]$m.FileId }
  if ($m.PreferredNamePattern) { $dlParams.PreferredNamePattern = [string]$m.PreferredNamePattern }
  Write-Host "`n>>> Installing: $name (ID $($m.ModId))" -ForegroundColor Cyan
  & (Join-Path $RepoRoot "Scripts\Utilities\NEXUS_DOWNLOADER.ps1") @dlParams
}

Write-Host "`nAll queued mods processed. Run LOOT to sort load order." -ForegroundColor Green
