param(
  [switch]$SkipGlobalInstructions,
  [switch]$NoBackup
)

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch {}
$PackageRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$StillHome = Join-Path $HOME ".still\Claude_Codex_Integration"
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$VersionFile = Join-Path $PackageRoot "VERSION"
$Version = if (Test-Path $VersionFile) { (Get-Content $VersionFile -Raw).Trim() } else { "unknown" }

function Backup-And-Remove($Path) {
  if (Test-Path $Path) {
    if (-not $NoBackup) {
      $Backup = "$Path.backup.$Timestamp"
      Write-Host "Backing up old Still path: $Path -> $Backup"
      Move-Item -Path $Path -Destination $Backup -Force
    } else {
      Write-Host "Removing old Still path: $Path"
      Remove-Item -Path $Path -Recurse -Force
    }
  }
}

function Copy-DirFresh($Source, $Destination) {
  Backup-And-Remove $Destination
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
  Copy-Item -Path $Source -Destination $Destination -Recurse -Force
}

function Append-Or-Replace-Block($TargetFile, $SourceBlockFile) {
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $TargetFile) | Out-Null
  $Block = Get-Content $SourceBlockFile -Raw
  if (Test-Path $TargetFile) {
    if (-not $NoBackup) {
      $Backup = "$TargetFile.backup.$Timestamp"
      Copy-Item $TargetFile $Backup -Force
      Write-Host "Backup created: $Backup"
    }
    $Content = Get-Content $TargetFile -Raw
    $Pattern = "(?s)<!-- STILL_GLOBAL_INSTRUCTIONS_START -->.*?<!-- STILL_GLOBAL_INSTRUCTIONS_END -->"
    if ([regex]::IsMatch($Content, $Pattern)) {
      $NewContent = [regex]::Replace($Content, $Pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $Block })
      Set-Content -Path $TargetFile -Value $NewContent -Encoding UTF8
      Write-Host "Updated Still global instructions in: $TargetFile"
    } else {
      Add-Content -Path $TargetFile -Value "`n`n$Block" -Encoding UTF8
      Write-Host "Appended Still global instructions to: $TargetFile"
    }
  } else {
    Set-Content -Path $TargetFile -Value $Block -Encoding UTF8
    Write-Host "Created Still global instructions in: $TargetFile"
  }
}

$Required = @("global", "project_template", "install-project.ps1", "install-project.sh")
foreach ($Item in $Required) {
  if (-not (Test-Path (Join-Path $PackageRoot $Item))) {
    throw "Package root is invalid. Missing: $Item"
  }
}

Write-Host "Installing Claude_Codex_Integration / Still globally..."
Write-Host "Installer version: $Version"
Write-Host "Package root:      $PackageRoot"
Write-Host "Still home:        $StillHome"

# Hard reset only Still-owned global paths. This avoids stale v2.x skills or cached package files.
Copy-DirFresh (Join-Path $PackageRoot "global\claude\skills\still") (Join-Path $HOME ".claude\skills\still")
Copy-DirFresh (Join-Path $PackageRoot "global\codex\skills\still") (Join-Path $HOME ".agents\skills\still")
Copy-DirFresh (Join-Path $PackageRoot "global\codex\skills\still") (Join-Path $HOME ".codex\skills\still")

Backup-And-Remove $StillHome
New-Item -ItemType Directory -Force -Path $StillHome | Out-Null
$Essentials = @("project_template", "global", "docs", "README.md", "QUICKSTART.md", "INSTALL_WITH_AI.md", "UPDATE.md", "CHANGELOG.md", "SECURITY.md", "ARCHITECTURE.md", "manifest.json", "VERSION", "install-project.ps1", "install-project.bat", "install-project.sh", "verify-global.ps1", "verify-global.bat", "verify-global.sh")
foreach ($Item in $Essentials) {
  $Source = Join-Path $PackageRoot $Item
  if (Test-Path $Source) {
    $Dest = Join-Path $StillHome $Item
    Copy-Item $Source $Dest -Recurse -Force
  }
}

if (-not $SkipGlobalInstructions) {
  Append-Or-Replace-Block (Join-Path $HOME ".claude\CLAUDE.md") (Join-Path $PackageRoot "global\instructions\CLAUDE_GLOBAL_APPEND.md")
  Append-Or-Replace-Block (Join-Path $HOME ".codex\AGENTS.md") (Join-Path $PackageRoot "global\instructions\AGENTS_GLOBAL_APPEND.md")
}

Write-Host ""
Write-Host "Still quedo instalado globalmente."
Write-Host "Version instalada: Claude_Codex_Integration v$Version."
Write-Host ""
Write-Host "IMPORTANTE: si Claude Code o Codex ya estaban abiertos, cierra y vuelve a abrir la sesion para que lean la version nueva."
Write-Host ""
Write-Host "A partir de ahora, cada vez que abras un proyecto donde quieras usar Still:"
Write-Host "1. Abre ese proyecto en VS Code, Claude Code o Codex."
Write-Host "2. Dile a Claude o Codex: Still, configura este proyecto para Claude+Codex_Integration."
Write-Host "3. Cuando la configuracion local termine, veras la guia de uso del proyecto."
Write-Host ""
Write-Host "Para verificar la instalacion global:"
Write-Host "powershell -NoProfile -ExecutionPolicy Bypass -File `"$StillHome\verify-global.ps1`""
