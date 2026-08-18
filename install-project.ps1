param(
  [string]$Target = ".",
  [switch]$Force
)

$ErrorActionPreference = "Stop"
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$FallbackRoot = Join-Path $HOME ".still\Claude_Codex_Integration"
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

if (Test-Path (Join-Path $ScriptRoot "project_template")) {
  $PackageRoot = $ScriptRoot
} elseif (Test-Path (Join-Path $FallbackRoot "project_template")) {
  $PackageRoot = $FallbackRoot
} else {
  throw "Cannot find project_template. Run install-global first or run this script from the package root."
}

$TemplateRoot = Join-Path $PackageRoot "project_template"
$TargetPath = (Resolve-Path -LiteralPath $Target).Path
$PackageResolved = (Resolve-Path -LiteralPath $PackageRoot).Path

if (-not $Force -and $TargetPath -eq $PackageResolved) {
  throw "Refusing to install Still into the package source folder. Open your real project folder or pass -Force."
}

function Append-Or-Create($TargetFile, $SourceFile, $Marker) {
  $Block = Get-Content $SourceFile -Raw
  if (Test-Path $TargetFile) {
    $Content = Get-Content $TargetFile -Raw
    $Backup = "$TargetFile.backup.$Timestamp"
    Copy-Item $TargetFile $Backup -Force
    Write-Host "Backup created: $Backup"
    if ($Content -like "*$Marker*") {
      $Pattern = "(?s)<!-- STILL_PROJECT_INSTRUCTIONS_START -->.*?<!-- STILL_PROJECT_INSTRUCTIONS_END -->"
      $NewContent = [regex]::Replace($Content, $Pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $Block })
      Set-Content -Path $TargetFile -Value $NewContent -Encoding UTF8
      Write-Host "Updated Still block in: $TargetFile"
      return
    }
    Add-Content -Path $TargetFile -Value "`n`n$Block" -Encoding UTF8
    Write-Host "Appended Still block to: $TargetFile"
  } else {
    Copy-Item $SourceFile $TargetFile -Force
    Write-Host "Created: $TargetFile"
  }
}

function Copy-TemplateItem($Source, $Destination) {
  if (Test-Path $Destination) {
    $Backup = "$Destination.backup.$Timestamp"
    if ((Get-Item $Destination).PSIsContainer) {
      Copy-Item $Destination $Backup -Recurse -Force
    } else {
      Copy-Item $Destination $Backup -Force
    }
  }
  Copy-Item $Source $Destination -Recurse -Force
}

$VersionFile = Join-Path $PackageRoot "VERSION"
$PackageVersion = if (Test-Path $VersionFile) { (Get-Content $VersionFile -Raw).Trim() } else { "unknown" }
$ManifestFile = Join-Path $PackageRoot "manifest.json"
$SourceRepo = "unknown"
if (Test-Path $ManifestFile) {
  try {
    $Manifest = Get-Content $ManifestFile -Raw | ConvertFrom-Json
    if ($Manifest.repository) { $SourceRepo = $Manifest.repository }
    if ($Manifest.version -and $Manifest.version -ne $PackageVersion) {
      Write-Host "WARNING: VERSION ($PackageVersion) and manifest.json version ($($Manifest.version)) do not match. See UPDATE.md."
    }
  } catch {
    Write-Host "WARNING: manifest.json could not be read. Source repository will be recorded as unknown."
  }
}

Write-Host "Activating Still in project..."
Write-Host "Package version: $PackageVersion"
Write-Host "Package root: $PackageRoot"
Write-Host "Project root: $TargetPath"

Append-Or-Create (Join-Path $TargetPath "CLAUDE.md") (Join-Path $TemplateRoot "CLAUDE.md") "STILL_PROJECT_INSTRUCTIONS_START"
Append-Or-Create (Join-Path $TargetPath "AGENTS.md") (Join-Path $TemplateRoot "AGENTS.md") "STILL_PROJECT_INSTRUCTIONS_START"

Get-ChildItem -LiteralPath $TemplateRoot -Force | ForEach-Object {
  if ($_.Name -in @("CLAUDE.md", "AGENTS.md")) { return }
  $Dest = Join-Path $TargetPath $_.Name
  Copy-TemplateItem $_.FullName $Dest
}

# Canonical per-project installation marker, read by scripts/check-still.ps1 and by any future
# updater. It records what Still installed. It never records or reads credentials.
#
# File classification:
#   managed_files    static files Still owns; a future updater may replace them after
#                    conflict detection.
#   managed_blocks   blocks Still owns inside files owned by the user; only the content
#                    between the markers may be replaced.
#   live_state_files handoff state written by Claude, Codex or the user during normal work.
#                    A future updater must PRESERVE these and never restore them from the
#                    template.
$ManagedFiles = @()
$LiveStateFiles = @()
Get-ChildItem -LiteralPath $TemplateRoot -Recurse -File -Force | ForEach-Object {
  $Relative = $_.FullName.Substring($TemplateRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
  if ($Relative -eq "CLAUDE.md" -or $Relative -eq "AGENTS.md") { return }
  # Everything under .still/ except its README is live handoff state.
  if ($Relative -like ".still/*" -and $Relative -ne ".still/README.md") {
    $LiveStateFiles += $Relative
  } else {
    $ManagedFiles += $Relative
  }
}
$StillDir = Join-Path $TargetPath ".still"
if (Test-Path $StillDir) {
  $Installation = [ordered]@{
    marker_schema_version    = 1
    installed_version        = $PackageVersion
    installed_at             = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssK")
    source_repo              = $SourceRepo
    source_tag               = "unknown"
    installer_version        = $PackageVersion
    installer                = "install-project.ps1"
    managed_files            = @($ManagedFiles)
    managed_blocks           = @(
      [ordered]@{ file = "CLAUDE.md"; start_marker = "<!-- STILL_PROJECT_INSTRUCTIONS_START -->"; end_marker = "<!-- STILL_PROJECT_INSTRUCTIONS_END -->" },
      [ordered]@{ file = "AGENTS.md"; start_marker = "<!-- STILL_PROJECT_INSTRUCTIONS_START -->"; end_marker = "<!-- STILL_PROJECT_INSTRUCTIONS_END -->" }
    )
    live_state_files         = @($LiveStateFiles)
    user_modified_files      = @()
    managed_file_hashes      = $null
    last_check_at            = $null
    last_update_check_result = "never_checked"
  }
  $InstallationPath = Join-Path $StillDir "INSTALLATION.json"
  # ConvertTo-Json performs the JSON escaping, so no value is interpolated by hand.
  ($Installation | ConvertTo-Json -Depth 6) | Set-Content -Path $InstallationPath -Encoding UTF8
  Write-Host "Installation marker written: .still/INSTALLATION.json"
}

Write-Host ""
Write-Host "Still project activation complete. This was setup mode, not audit mode."
Write-Host "Handoff Guard active: .claude/settings.json -> scripts/still-handoff-guard.ps1"
Write-Host ""
Write-Host "Still quedo listo."
Write-Host ""
Write-Host "A partir de ahora:"
Write-Host "1. Usa Claude normalmente para construir."
Write-Host "2. Claude dejara tareas de auditoria en .still/AUDIT_QUEUE.md."
Write-Host "3. Abre Codex y dile: Revisa este proyecto."
Write-Host "4. Codex dejara el diagnostico en .still/CODEX_REPORT.md."
Write-Host "5. Codex tambien debe mostrarte en el chat que encontro, por que importa y que hacer despues."
Write-Host "6. Vuelve a Claude para corregir si hace falta."
Write-Host ""
Write-Host "Run verification from project root:"
Write-Host "powershell -ExecutionPolicy Bypass -File scripts/check-still.ps1"
