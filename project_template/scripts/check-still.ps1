$ErrorActionPreference = "SilentlyContinue"
$required = @(
  "CLAUDE.md",
  "AGENTS.md",
  ".still",
  ".still/AUDIT_QUEUE.md",
  ".still/CODEX_REPORT.md",
  ".still/NEXT_STEPS.md",
  ".still/CODEX_USER_SUMMARY.md",
  ".still/LAST_RESULT.md",
  ".claude/settings.json",
  "scripts/check-still.ps1",
  "scripts/still-handoff-guard.ps1",
  "scripts/still-queue-audit.ps1"
)
$missing = @()
foreach ($item in $required) {
  if (-not (Test-Path $item)) { $missing += $item }
}
if ($missing.Count -gt 0) {
  Write-Host "Still check: NOT READY"
  Write-Host "Missing:"
  $missing | ForEach-Object { Write-Host "- $_" }
  exit 1
}
$settings = Get-Content ".claude/settings.json" -Raw
if ($settings -notmatch "still-handoff-guard") {
  Write-Host "Still check: NOT READY"
  Write-Host "Missing handoff guard hook in .claude/settings.json"
  exit 1
}
Write-Host "Still check: READY"
# Read installed_version from the marker with a real JSON parser. Any failure (missing,
# unreadable, invalid JSON, missing or empty field) reports "unknown", never a guess.
# Kept in parity with scripts/check-still.sh.
$InstalledVersion = "unknown"
$VersionSource = "not verifiable (missing .still/INSTALLATION.json)"
$InstallationMarker = ".still/INSTALLATION.json"
if (Test-Path $InstallationMarker) {
  $VersionSource = "not verifiable (.still/INSTALLATION.json is invalid JSON or has no installed_version)"
  try {
    $Marker = Get-Content $InstallationMarker -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    $MarkerVersion = $Marker.installed_version
    if ($MarkerVersion -is [string] -and $MarkerVersion.Trim().Length -gt 0) {
      $InstalledVersion = $MarkerVersion.Trim()
      $VersionSource = ".still/INSTALLATION.json (parsed with ConvertFrom-Json)"
    }
  } catch {
    $VersionSource = "not verifiable (.still/INSTALLATION.json is unreadable or invalid JSON)"
  }
}
Write-Host "Version: $InstalledVersion"
Write-Host "Version source: $VersionSource"
Write-Host "Mode: Assisted Handoff + Handoff Guard"
Write-Host "Claude can build. If Claude forgets the audit queue, the Stop hook should block completion."
Write-Host "Codex can audit through .still/AUDIT_QUEUE.md and .still/CODEX_REPORT.md."
