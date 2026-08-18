param(
  [string]$Summary = "Audit latest Claude implementation",
  [string]$Files = ""
)
$ErrorActionPreference = "Stop"
$ProjectRoot = (Get-Location).Path
$StillDir = Join-Path $ProjectRoot ".still"
if (-not (Test-Path $StillDir)) { New-Item -ItemType Directory -Path $StillDir | Out-Null }
$Now = Get-Date -Format "yyyy-MM-dd HH:mm"
# Installed version for STATUS.md, read with a real JSON parser. Never hardcoded, never
# guessed. Kept in parity with scripts/still-queue-audit.sh.
$StillVersion = "unknown"
$InstallationMarker = Join-Path $StillDir "INSTALLATION.json"
if (Test-Path $InstallationMarker) {
  try {
    $Marker = Get-Content $InstallationMarker -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    $MarkerVersion = $Marker.installed_version
    if ($MarkerVersion -is [string] -and $MarkerVersion.Trim().Length -gt 0) {
      $StillVersion = $MarkerVersion.Trim()
    }
  } catch {
    $StillVersion = "unknown"
  }
}
$fileList = @()
if ($Files.Trim().Length -gt 0) {
  $fileList = $Files -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }
} else {
  $fileList = Get-ChildItem -LiteralPath $ProjectRoot -Recurse -File -Force |
    Where-Object { $_.FullName -notmatch '\\.still|\\.claude|\\.codex|\\.agents|\\.git|node_modules|vendor|dist|build|coverage|docs|prompts|scripts' } |
    Select-Object -ExpandProperty FullName |
    ForEach-Object { $_.Substring($ProjectRoot.Length).TrimStart('\','/') } |
    Select-Object -First 20
}
if ($fileList.Count -eq 0) { $fileList = @("Review latest product files changed by Claude") }
$filesMd = ($fileList | ForEach-Object { "- $_" }) -join "`n"
$audit = @"
# AUDIT_QUEUE

Status: PENDING_CODEX_AUDIT
Mode: Assisted Handoff
Patch permission: READ_ONLY_AUDIT
Prepared by: Claude
Date: $Now

## Task for Codex
$Summary

## Files changed by Claude
$filesMd

## Files Codex should review
$filesMd

## Risks to inspect
- responsive/layout issues
- broken interactions
- accessibility issues
- missing empty/error states
- security-sensitive patterns
- dependency/build/test issues
- edge cases

## Validation commands
- Manual review of the changed files.
- Run available build/test commands if the project defines them.

## Expected Codex output
Write audit findings to `.still/CODEX_REPORT.md`.

## Codex restrictions
- Read-only audit by default.
- Do not modify product files unless the user explicitly authorizes patch mode.
"@
$audit | Set-Content -Path (Join-Path $StillDir "AUDIT_QUEUE.md") -Encoding UTF8
$status = @"
# STATUS

Project status: IMPLEMENTED_PENDING_CODEX_AUDIT
Still version: $StillVersion
Last builder: Claude
Last changed files:
$filesMd
Next step: Open Codex and write: Revisa este proyecto.
"@
$status | Set-Content -Path (Join-Path $StillDir "STATUS.md") -Encoding UTF8
$next = @"
# NEXT_STEPS

## For the user
Abre Codex en este mismo proyecto y escribe:

Revisa este proyecto.

## After Codex finishes
If Codex returns NEEDS_FIX, vuelve a Claude y escribe:

Revisa .still/CODEX_REPORT.md, corrige solo lo necesario y deja preparada una nueva auditoría para Codex.

If Codex returns PASS, the task is complete.
"@
$next | Set-Content -Path (Join-Path $StillDir "NEXT_STEPS.md") -Encoding UTF8
$last = @"
# LAST_RESULT

Status: PENDING_CODEX_AUDIT
Auditor: Pending Codex
Timestamp: $Now
Report: .still/CODEX_REPORT.md
Summary: .still/CODEX_USER_SUMMARY.md
Next action: Open Codex and say: Revisa este proyecto.
"@
$last | Set-Content -Path (Join-Path $StillDir "LAST_RESULT.md") -Encoding UTF8
Write-Host "Still audit queue prepared: .still/AUDIT_QUEUE.md"
