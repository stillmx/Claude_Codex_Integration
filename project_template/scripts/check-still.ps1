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
Write-Host "Version: 2.9.0"
Write-Host "Mode: Assisted Handoff + Handoff Guard"
Write-Host "Claude can build. If Claude forgets the audit queue, the Stop hook should block completion."
Write-Host "Codex can audit through .still/AUDIT_QUEUE.md and .still/CODEX_REPORT.md."
