# install.ps1
# Scaffolds an Obsidian-Claude wiki vault into a target directory.
# Idempotent — re-running will refresh commands but never overwrite existing
# user content (CLAUDE.md, index.md, log.md, sources/, pages/).
#
# Usage:
#   # From inside the cloned obsidian-claude-wiki repo, targeting current dir as the new wiki:
#   .\install.ps1
#
#   # Targeting a specific path:
#   .\install.ps1 -Target D:\my\new-wiki
#
#   # Also copy fetch-trending.ps1 + a .scripts/ stub for automation:
#   .\install.ps1 -WithTrending

param(
    [string]$Target = $PWD.Path,
    [switch]$WithTrending,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# --- Resolve paths ---
$repoRoot = $PSScriptRoot
if (-not (Test-Path (Join-Path $repoRoot 'commands\recap.md'))) {
    throw "install.ps1 must be run from inside the obsidian-claude-wiki repo (expected commands/recap.md alongside this script)."
}

$resolved = Resolve-Path -Path $Target -ErrorAction SilentlyContinue
if (-not $resolved) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
    $resolved = Resolve-Path -Path $Target
}
$Target = $resolved.Path

Write-Host ""
Write-Host "Installing Obsidian-Claude wiki into: $Target"
Write-Host ""

# --- Directories ---
$dirs = @(
    'sources\articles',
    'sources\papers',
    'sources\notes',
    'sources\sessions',
    'pages\entities',
    'pages\topics',
    'pages\summaries',
    'pages\operating-rules',
    'attachments',
    '.claude\commands'
)
foreach ($d in $dirs) {
    $full = Join-Path $Target $d
    if (-not (Test-Path $full)) {
        New-Item -ItemType Directory -Path $full -Force | Out-Null
        Write-Host "  + dir   $d"
    }
}

# --- Slash commands (always refresh — these are the "library" part) ---
$cmds = Get-ChildItem (Join-Path $repoRoot 'commands') -Filter '*.md'
foreach ($c in $cmds) {
    $dest = Join-Path $Target ".claude\commands\$($c.Name)"
    $exists = Test-Path $dest
    Copy-Item $c.FullName $dest -Force
    Write-Host "  $(if ($exists) { '~' } else { '+' }) cmd   .claude/commands/$($c.Name)"
}

# --- Templates (place into vault, then user's content references them) ---
function Copy-Template {
    param([string]$Src, [string]$Dest, [string]$Label)
    $full = Join-Path $Target $Dest
    if ((Test-Path $full) -and -not $Force) {
        Write-Host "  = keep  $Dest (already exists; use -Force to overwrite)"
        return
    }
    Copy-Item (Join-Path $repoRoot $Src) $full -Force
    Write-Host "  $(if (Test-Path $full) { '+' } else { '~' }) tpl   $Dest"
}

Copy-Template -Src 'templates\_session-template.md'         -Dest 'sources\sessions\_template.md'
Copy-Template -Src 'templates\_operating-rule-template.md'  -Dest 'pages\operating-rules\_template.md'

# CLAUDE.md.template → CLAUDE.md (only if missing; this is the user's project config)
$claudeMd = Join-Path $Target 'CLAUDE.md'
if (-not (Test-Path $claudeMd)) {
    Copy-Item (Join-Path $repoRoot 'templates\CLAUDE.md.template') $claudeMd
    Write-Host "  + tpl   CLAUDE.md"
} else {
    Write-Host "  = keep  CLAUDE.md (already exists; not overwritten)"
}

# --- index.md + log.md starter stubs ---
$indexPath = Join-Path $Target 'index.md'
if (-not (Test-Path $indexPath)) {
    @'
# Index

## Operating rules
*(distilled rules from sessions/auto-memory — promoted versions live in CLAUDE.md files)*

## Topics
*(synthesis pages spanning multiple sources)*

## Entities

### People
### Organizations
### Products
### Repositories
### Tools / Software
### Publications
### Concepts

## Sources
*(newest first, with date prefix and source-mode annotation in parens)*
'@ | Out-File $indexPath -Encoding utf8
    Write-Host "  + stub  index.md"
}

$logPath = Join-Path $Target 'log.md'
if (-not (Test-Path $logPath)) {
    $today = Get-Date -Format 'yyyy-MM-dd'
    @"
# Log

> Append-only operation log. Never rewrite. Format: ``YYYY-MM-DD OPERATION ... -> result``

$today INIT obsidian-claude-wiki vault created -> 0 sources, 0 pages
"@ | Out-File $logPath -Encoding utf8
    Write-Host "  + stub  log.md"
}

# --- Optional: scripts/fetch-trending.ps1 ---
if ($WithTrending) {
    $scriptsDir = Join-Path $Target '.scripts'
    if (-not (Test-Path $scriptsDir)) { New-Item -ItemType Directory -Path $scriptsDir | Out-Null }
    Copy-Item (Join-Path $repoRoot 'scripts\fetch-trending.ps1') (Join-Path $scriptsDir 'fetch-trending.ps1') -Force
    Write-Host "  + scr   .scripts/fetch-trending.ps1"
    Write-Host ""
    Write-Host "  fetch-trending.ps1 is installed. To use /trending-ingest manually:"
    Write-Host "      .\.scripts\fetch-trending.ps1 -Since weekly -Top 10"
    Write-Host "      # then in Claude Code:  /trending-ingest"
    Write-Host ""
    Write-Host "  For weekly automation, copy examples/automation/* from the repo and adapt."
}

Write-Host ""
Write-Host "[OK] Installed."
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open $Target in Obsidian (set as vault root)."
Write-Host "  2. Start Claude Code in $Target — it will read CLAUDE.md automatically."
Write-Host "  3. Drop your first source into sources/articles/ (or sources/notes/), then ask Claude to 'ingest this'."
Write-Host "  4. After a session with real corrections/confirmations, run  /recap  to capture it."
Write-Host "  5. After several recaps, run  /distill  to extract operating-rules drafts."
Write-Host ""
