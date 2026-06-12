$ErrorActionPreference = "SilentlyContinue"

$ProjectRoot = (Get-Location).Path
$StillDir = Join-Path $ProjectRoot ".still"
$AuditQueue = Join-Path $StillDir "AUDIT_QUEUE.md"
$LastResult = Join-Path $StillDir "LAST_RESULT.md"

if (-not (Test-Path $StillDir)) { exit 0 }
if (-not (Test-Path $AuditQueue)) { exit 0 }

$AuditLines = Get-Content $AuditQueue
$AuditStatusLine = $AuditLines | Where-Object { $_ -match "^Status:" } | Select-Object -First 1
if ($AuditStatusLine -match "^Status:\s*PENDING_CODEX_AUDIT") { exit 0 }

$ExcludedTop = @('.still','.claude','.codex','.agents','.git','node_modules','vendor','dist','build','coverage','docs','prompts','scripts')
$ExcludedFiles = @('CLAUDE.md','AGENTS.md','README.md','QUICKSTART.md','ARCHITECTURE.md')
$ProductExt = @('.html','.css','.js','.jsx','.ts','.tsx','.vue','.svelte','.py','.php','.rb','.go','.rs','.java','.cs','.json','.yml','.yaml','.sql','.mdx')

$ProductFiles = @()
Get-ChildItem -LiteralPath $ProjectRoot -Recurse -File -Force | ForEach-Object {
  $rel = $_.FullName.Substring($ProjectRoot.Length).TrimStart('\','/')
  if ([string]::IsNullOrWhiteSpace($rel)) { return }
  $top = ($rel -split '[\\/]')[0]
  if ($ExcludedTop -contains $top) { return }
  if ($ExcludedFiles -contains $_.Name) { return }
  if ($ProductExt -contains $_.Extension.ToLowerInvariant()) {
    $ProductFiles += $_
  }
}

if ($ProductFiles.Count -eq 0) { exit 0 }

# If Codex already produced a PASS/PASS_WITH_NOTES result after the latest product change,
# allow Claude to finish. This prevents the guard from blocking normal conversation after a completed audit.
if (Test-Path $LastResult) {
  $LastResultLines = Get-Content $LastResult
  $LastStatusLine = $LastResultLines | Where-Object { $_ -match "^Status:" } | Select-Object -First 1
  if ($LastStatusLine -match "^Status:\s*(PASS|PASS_WITH_NOTES)") {
    $LastResultTime = (Get-Item $LastResult).LastWriteTime
    $NewestProductTime = ($ProductFiles | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime
    if ($NewestProductTime -le $LastResultTime.AddSeconds(2)) { exit 0 }
  }
}

$ProductRel = $ProductFiles | ForEach-Object { $_.FullName.Substring($ProjectRoot.Length).TrimStart('\','/') }
$Sample = ($ProductRel | Select-Object -First 8) -join "`n- "
$ProductRelCsv = $ProductRel -join ","
$Reason = "Product files exist, but .still/AUDIT_QUEUE.md is not pending."
if (Test-Path $LastResult) {
  $Reason = "Product files appear newer than the latest passing Codex result, but .still/AUDIT_QUEUE.md is not PENDING_CODEX_AUDIT."
}

Write-Error @"
STILL HANDOFF GUARD BLOCKED COMPLETION

$Reason

Before answering the user, prepare the Codex handoff:
1. Update .still/AUDIT_QUEUE.md with Status: PENDING_CODEX_AUDIT.
2. Include changed/relevant files, risks and validation steps.
3. Update .still/STATUS.md to IMPLEMENTED_PENDING_CODEX_AUDIT.
4. Update .still/NEXT_STEPS.md.
5. End your user response with:

Siguiente paso:
Abre Codex en este mismo proyecto y escribe:
Revisa este proyecto.

Detected product files:
- $Sample

You may run:
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/still-queue-audit.ps1 -Summary "Audit latest Claude implementation" -Files "$ProductRelCsv"
"@

exit 2
