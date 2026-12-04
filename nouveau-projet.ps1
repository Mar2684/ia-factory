#Requires -Version 5.1
<#
.SYNOPSIS
    Cree un nouveau projet logiciel avec la structure IA Factory.

.DESCRIPTION
    .
ouveau-projet.ps1 -Nom "mon-app" [-Dossier "C:\Users\marius\Documents\Projets"] [-GitHub "Mar2684/mon-app"]

    Cree :
      - Le dossier du projet avec src/, tests/, releases/
      - AGENTS.md adapte (depuis le template ia-factory)
      - .vibe/hooks.toml (garde-fous factory)
      - git init avec branches main + dev
      - Hub dans le vault memoire
      - Mise a jour de vault/index.md et vault/log.md
      - Premier commit
      - Remote GitHub optionnel

.EXAMPLE
    .\nouveau-projet.ps1 -Nom "mon-app"
    .\nouveau-projet.ps1 -Nom "mon-app" -GitHub "Mar2684/mon-app"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Nom,

    [string]$Dossier = (Join-Path $env:USERPROFILE "Documents\Projets"),

    [string]$GitHub = ""
)

$ErrorActionPreference = "Stop"

# --- Chemins ---
$ScriptDir = $PSScriptRoot
$TemplateAgents = Join-Path $ScriptDir "templates\AGENTS.md"
$TemplateHooks = Join-Path $ScriptDir "hooks\hooks.toml"
$Vault = Join-Path $env:USERPROFILE "Documents\vault"
$ProjetDir = Join-Path $Dossier $Nom

Write-Host "=== Creation du projet '$Nom' ===" -ForegroundColor Cyan
Write-Host "Dossier : $ProjetDir"
Write-Host "Vault   : $Vault"

# --- 1. Creer le dossier projet ---
if (Test-Path $ProjetDir) {
    Write-Host "Le dossier existe deja : $ProjetDir" -ForegroundColor Yellow
    $confirm = Read-Host "Continuer quand meme ? (o/N)"
    if ($confirm -ne "o") { exit 1 }
} else {
    New-Item -ItemType Directory -Path $ProjetDir -Force | Out-Null
    Write-Host "[OK] Dossier cree" -ForegroundColor Green
}

# --- 2. Structure de dossiers ---
foreach ($d in @("src", "tests", "releases", ".vibe")) {
    New-Item -ItemType Directory -Path (Join-Path $ProjetDir $d) -Force | Out-Null
}
Write-Host "[OK] Structure src/ tests/ releases/ .vibe/" -ForegroundColor Green

# --- 3. AGENTS.md adapte ---
$agentsContent = Get-Content $TemplateAgents -Raw -Encoding UTF8
$agentsContent = $agentsContent.Replace('<NOM_DU_PROJET>', $Nom)
$agentsContent = $agentsContent.Replace('<nom>', $Nom.ToLower())
if ($agentsContent.Length -gt 0 -and $agentsContent[0] -eq [char]0xFEFF) {
    $agentsContent = $agentsContent.Substring(1)
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path $ProjetDir "AGENTS.md"), $agentsContent, $utf8NoBom)
Write-Host "[OK] AGENTS.md (adapte pour '$Nom')" -ForegroundColor Green

# --- 4. Hooks ---
Copy-Item $TemplateHooks (Join-Path $ProjetDir ".vibe\hooks.toml") -Force
Write-Host "[OK] .vibe/hooks.toml" -ForegroundColor Green

# --- 5. Git init main + dev ---
Push-Location $ProjetDir
try {
    if (-not (Test-Path ".git")) {
        git init -b main 2>&1 | Out-Null
    }
    $branches = git branch --list 2>$null
    if ($branches -notmatch "dev") {
        git checkout -b dev 2>&1 | Out-Null
    }
    Write-Host "[OK] Git init (main + dev)" -ForegroundColor Green

    if ($GitHub) {
        $existing = git remote 2>$null
        if ($existing -notmatch "origin") {
            git remote add origin "https://github.com/$GitHub.git" 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "[OK] Remote origin -> github.com/$GitHub" -ForegroundColor Green
            }
        }
    }

    git add -A
    git -c user.name="Marius" -c user.email="marius@ia-factory.dev" commit -m "init $Nom - structure IA Factory (AGENTS.md + hooks + dev)" 2>&1 | Out-Null
    Write-Host "[OK] Commit initial" -ForegroundColor Green
}
finally {
    Pop-Location
}

# --- 6. Hub dans le vault ---
if (Test-Path $Vault) {
    $hubDir = Join-Path $Vault "projets\$Nom"
    New-Item -ItemType Directory -Path "$hubDir\cadrage" -Force | Out-Null

    $dateStr = Get-Date -Format "yyyy-MM-dd"
    $githubLine = if ($GitHub) { "- GitHub : $GitHub" } else { "" }
    $hubContent = @"
# $Nom - Hub du projet

Projet cree le $dateStr par nouveau-projet.ps1.

## Notes du projet

- [[projets/$Nom/cadrage/v1|CDC v1]] - cadrage (a creer)
- [[projets/$Nom/etat|etat]] - etat verifie

## Liens

- Repo local : $ProjetDir
$githubLine
- Vault : projets/$Nom/
"@
    [System.IO.File]::WriteAllText((Join-Path $hubDir "$Nom.md"), $hubContent, $utf8NoBom)
    Write-Host "[OK] Hub vault cree" -ForegroundColor Green

    # index.md
    $indexPath = Join-Path $Vault "index.md"
    if (Test-Path $indexPath) {
        $index = Get-Content $indexPath -Raw -Encoding UTF8
        $needle = "projets/$Nom/"
        if ($index -notlike "*$needle*") {
            $newLine = "- [[projets/$Nom/$Nom|$Nom]] : cree le $dateStr, en cadrage - hub du projet"
            $lines = $index -split "`r?`n"
            $insertAt = -1
            for ($i = 0; $i -lt $lines.Count; $i++) {
                if ($lines[$i] -match '^- \[\[projets/') { $insertAt = $i }
            }
            if ($insertAt -ge 0) {
                $before = $lines[0..$insertAt]
                $after = $lines[($insertAt+1)..($lines.Count-1)]
                $lines = $before + $newLine + $after
            } else {
                $lines = $lines + $newLine
            }
            [System.IO.File]::WriteAllText($indexPath, ($lines -join "`r`n"), $utf8NoBom)
            Write-Host "[OK] vault/index.md mis a jour" -ForegroundColor Green
        }
    }

    # log.md
    $logPath = Join-Path $Vault "log.md"
    if (Test-Path $logPath) {
        $logEntry = @"

## [$dateStr] creation | nouveau projet $Nom
- Dossier : $ProjetDir, branches main + dev, AGENTS.md + hooks factory installes.
- Hub vault : [[projets/$Nom/$Nom]].
"@
        Add-Content -Path $logPath -Value $logEntry -Encoding UTF8
        Write-Host "[OK] vault/log.md mis a jour" -ForegroundColor Green
    }
} else {
    Write-Host "Vault non trouve a $Vault - hub non cree" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Projet '$Nom' pret ===" -ForegroundColor Cyan
Write-Host "Prochaines etapes :"
Write-Host "  cd $ProjetDir"
Write-Host "  # dans Vibe CLI : /reload puis lance ta mission"
