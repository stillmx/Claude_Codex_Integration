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

Write-Host "Activating Still v2.9 in project..."
Write-Host "Package root: $PackageRoot"
Write-Host "Project root: $TargetPath"

Append-Or-Create (Join-Path $TargetPath "CLAUDE.md") (Join-Path $TemplateRoot "CLAUDE.md") "STILL_PROJECT_INSTRUCTIONS_START"
Append-Or-Create (Join-Path $TargetPath "AGENTS.md") (Join-Path $TemplateRoot "AGENTS.md") "STILL_PROJECT_INSTRUCTIONS_START"

Get-ChildItem -LiteralPath $TemplateRoot -Force | ForEach-Object {
  if ($_.Name -in @("CLAUDE.md", "AGENTS.md")) { return }
  $Dest = Join-Path $TargetPath $_.Name
  Copy-TemplateItem $_.FullName $Dest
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
