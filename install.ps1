#Requires -Version 5.1
<#
.SYNOPSIS
    IA Factory - Installateur Windows (niveau machine, une seule fois).

.DESCRIPTION
    Copie skills, agents, MCP agent-desktop dans ~/.vibe/
    Usage: .\install.ps1
#>

$ErrorActionPreference = "Stop"

$SRC = $PSScriptRoot
$VIBE_HOME = Join-Path $env:USERPROFILE ".vibe"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Installation IA Factory dans $VIBE_HOME" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# --- 1. Skills (depuis le repo) ---
$skillsDest = Join-Path $VIBE_HOME "skills"
if (-not (Test-Path $skillsDest)) { New-Item -ItemType Directory -Path $skillsDest -Force | Out-Null }

$skillsSrc = Join-Path $SRC "skills"
Get-ChildItem -Path $skillsSrc -Directory | ForEach-Object {
    $dest = Join-Path $skillsDest $_.Name
    Write-Host "[OK] Skill $($_.Name)" -ForegroundColor Green
    if (Test-Path $dest) { Remove-Item -Path $dest -Recurse -Force }
    Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
}

# --- 2. Agents (profils TOML) ---
$agentsDest = Join-Path $VIBE_HOME "agents"
if (-not (Test-Path $agentsDest)) { New-Item -ItemType Directory -Path $agentsDest -Force | Out-Null }

$agentsSrc = Join-Path $SRC "agents"
Get-ChildItem -Path $agentsSrc -Filter "*.toml" | ForEach-Object {
    Write-Host "[OK] Agent $($_.Name)" -ForegroundColor Green
    Copy-Item -Path $_.FullName -Destination (Join-Path $agentsDest $_.Name) -Force
}

# --- 3. Skill agent-desktop (depuis le binaire npm) ---
$AD_BIN = Join-Path $env:APPDATA "npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe"
if (Test-Path $AD_BIN) {
    Write-Host "[OK] Skill agent-desktop depuis le binaire npm" -ForegroundColor Green
    $adSkillDir = Join-Path $skillsDest "agent-desktop"
    $adRefsDir = Join-Path $adSkillDir "references"
    if (-not (Test-Path $adRefsDir)) { New-Item -ItemType Directory -Path $adRefsDir -Force | Out-Null }

    $core = & $AD_BIN skills get desktop 2>$null | ConvertFrom-Json
    $platform = & $AD_BIN skills get platform 2>$null | ConvertFrom-Json
    $workflows = & $AD_BIN skills get desktop workflows 2>$null | ConvertFrom-Json
    $obs = & $AD_BIN skills get desktop commands-observation 2>$null | ConvertFrom-Json
    $inter = & $AD_BIN skills get desktop commands-interaction 2>$null | ConvertFrom-Json
    $sys = & $AD_BIN skills get desktop commands-system 2>$null | ConvertFrom-Json

    $skillMd = "---`nname: agent-desktop`ndescription: Operate Windows desktop apps via UI Automation (agent-desktop CLI v1.3.1). 61 commands, snapshot/ref loop, headless by default.`nuser-invocable: false`nallowed-tools: bash`n---`n`n" +
        $core.data.content + "`n`n" + $platform.data.content + "`n`n" + $workflows.data.content
    [System.IO.File]::WriteAllText((Join-Path $adSkillDir "SKILL.md"), $skillMd, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $adRefsDir "commands-observation.md"), $obs.data.content, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $adRefsDir "commands-interaction.md"), $inter.data.content, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $adRefsDir "commands-system.md"), $sys.data.content, (New-Object System.Text.UTF8Encoding($false)))
} else {
    Write-Host "[WARN] agent-desktop non trouve. Installe: npm install -g agent-desktop" -ForegroundColor Yellow
}

# --- 4. MCP agent-desktop dans config.toml ---
$configPath = Join-Path $VIBE_HOME "config.toml"
$configContent = if (Test-Path $configPath) { Get-Content $configPath -Raw } else { "" }
if ($configContent -notmatch "agent-desktop") {
    $mcpBlock = @"

[[mcp_servers]]
name = "agent-desktop"
transport = "stdio"
command = "$env:APPDATA\npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe"
args = ["mcp"]
"@
    Add-Content -Path $configPath -Value $mcpBlock -Encoding UTF8
    Write-Host "[OK] MCP agent-desktop ajoute a config.toml" -ForegroundColor Green
} else {
    Write-Host "[OK] MCP agent-desktop deja configure" -ForegroundColor Green
}

# --- 5. Hooks utilisateur ---
$hooksDest = Join-Path $VIBE_HOME "hooks.toml"
if (-not (Test-Path $hooksDest)) {
    Copy-Item (Join-Path $SRC "hooks\hooks.toml") $hooksDest -Force
    Write-Host "[OK] hooks.toml utilisateur copie" -ForegroundColor Green
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Installation terminee." -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Nouveau projet :"
Write-Host "  cd $env:USERPROFILE\ia-factory"
Write-Host "  .\nouveau-projet.ps1 -Nom 'mon-app' -GitHub 'Mar2684/mon-app'"
Write-Host "  cd $env:USERPROFILE\Documents\Projets\mon-app"
Write-Host "  # dans Vibe CLI : /reload  puis  /cadrage <idee>  puis  /factory"
Write-Host ""
Write-Host "Lance /reload dans Vibe pour charger skills/agents/MCP."
