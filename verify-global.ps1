$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch {}
$StillHome = Join-Path $HOME ".still\Claude_Codex_Integration"
$Checks = @(
  @{ Name = "Still home"; Path = $StillHome },
  @{ Name = "Claude global skill"; Path = (Join-Path $HOME ".claude\skills\still\SKILL.md") },
  @{ Name = "Codex agents skill"; Path = (Join-Path $HOME ".agents\skills\still\SKILL.md") },
  @{ Name = "Codex skill"; Path = (Join-Path $HOME ".codex\skills\still\SKILL.md") },
  @{ Name = "Project installer PS1"; Path = (Join-Path $StillHome "install-project.ps1") },
  @{ Name = "Project template"; Path = (Join-Path $StillHome "project_template") }
)
$Missing = @()
foreach ($Check in $Checks) {
  if (Test-Path $Check.Path) { Write-Host "OK: $($Check.Name)" }
  else { Write-Host "MISSING: $($Check.Name) -> $($Check.Path)"; $Missing += $Check.Name }
}
$VersionPath = Join-Path $StillHome "VERSION"
$Version = if (Test-Path $VersionPath) { (Get-Content $VersionPath -Raw).Trim() } else { "unknown" }
Write-Host "Installed version: $Version"
Write-Host "Update checks are manual. See UPDATE.md in this folder or on GitHub."
if ($Missing.Count -gt 0) {
  Write-Host "Result: NOT READY"
  exit 1
}
Write-Host "Result: READY"
Write-Host "Next: open a project and say: Still, configura este proyecto para Claude+Codex_Integration."
