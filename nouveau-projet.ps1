#Requires -Version 5.1
<#
.SYNOPSIS
    Crée un nouveau projet logiciel avec la structure IA Factory.

.DESCRIPTION
    nouveau-projet.ps1 -Nom "mon-app" [-Dossier "C:\Users\marius\Documents\Projets"] [-GitHub "Mar2684/mon-app"]

    Crée :
      - Le dossier du projet avec src/, tests/, releases/
      - AGENTS.md adapté (depuis le template ia-factory)
      - .vibe/hooks.toml (garde-fous factory)
      - git init avec branches main + dev
      - Hub dans le vault mémoire (vault/projets/<nom>/)
      - Mise à jour de vault/index.md et vault/log.md
      - Premier commit
      - Remote GitHub optionnel

.EXAMPLE
    .\nouveau-projet.ps1 -Nom "mon-app"
    .\nouveau-projet.ps1 -Nom "mon-app" -GitHub "Mar2684/mon-app"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Nom,

    [string]$Dossier = "$env:USERPROFILE\Documents\Projets",

    [string]$GitHub = ""
)

$ErrorActionPreference = "Stop"

# ── Chemins ──────────────────────────────────────────────
$ScriptDir = $PSScriptRoot
$TemplateAgents = Join-Path $ScriptDir "templates\AGENTS.md"
$TemplateHooks = Join-Path $ScriptDir "hooks\hooks.toml"
$Vault = Join-Path $env:USERPROFILE "Documents\vault"
$ProjetDir = Join-Path $Dossier $Nom

Write-Host "=== Création du projet '$Nom' ===" -ForegroundColor Cyan
Write-Host "Dossier : $ProjetDir"
Write-Host "Vault   : $Vault"

# ── 1. Créer le dossier projet ───────────────────────────
if (Test-Path $ProjetDir) {
    Write-Host "⚠ Le dossier existe déjà : $ProjetDir" -ForegroundColor Yellow
    $confirm = Read-Host "Continuer quand même ? (o/N)"
    if ($confirm -ne "o") { exit 1 }
} else {
    New-Item -ItemType Directory -Path $ProjetDir -Force | Out-Null
    Write-Host "✓ Dossier créé" -ForegroundColor Green
}

# ── 2. Structure de dossiers ─────────────────────────────
foreach ($d in @("src", "tests", "releases", ".vibe")) {
    New-Item -ItemType Directory -Path (Join-Path $ProjetDir $d) -Force | Out-Null
}
Write-Host "✓ Structure src/ tests/ releases/ .vibe/" -ForegroundColor Green

# ── 3. AGENTS.md adapté ──────────────────────────────────
$agentsContent = Get-Content $TemplateAgents -Raw -Encoding UTF8
$agentsContent = $agentsContent -replace '<NOM_DU_PROJET>', $Nom -replace '<nom>', $Nom.ToLower()
# Retirer le BOM si présent
$agentsContent = $agentsContent.TrimStart([char]0xFEFF)
[System.IO.File]::WriteAllText((Join-Path $ProjetDir "AGENTS.md"), $agentsContent, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "✓ AGENTS.md (adapté pour '$Nom')" -ForegroundColor Green

# ── 4. Hooks ─────────────────────────────────────────────
Copy-Item $TemplateHooks (Join-Path $ProjetDir ".vibe\hooks.toml") -Force
Write-Host "✓ .vibe/hooks.toml" -ForegroundColor Green

# ── 5. Git init main + dev ───────────────────────────────
Push-Location $ProjetDir
try {
    if (-not (Test-Path ".git")) {
        git init -b main 2>&1 | Out-Null
    }
    $branches = git branch --list
    if ($branches -notmatch "dev") {
        git checkout -b dev 2>&1 | Out-Null
    }
    Write-Host "✓ Git init (main + dev)" -ForegroundColor Green

    # Remote GitHub optionnel
    if ($GitHub) {
        git remote add origin "https://github.com/$GitHub.git" 2>$null
        if ($LASTEXITCODE -eq 0) { Write-Host "✓ Remote origin → github.com/$GitHub" -ForegroundColor Green }
    }

    # Premier commit
    git add -A
    git -c user.name="Marius" -c user.email="marius@ia-factory.dev" commit -m "🎯 init $Nom — structure IA Factory (AGENTS.md + hooks + dev)" 2>&1 | Out-Null
    Write-Host "✓ Commit initial" -ForegroundColor Green
} finally {
    Pop-Location
}

# ── 6. Hub dans le vault ─────────────────────────────────
if (Test-Path $Vault) {
    $hubDir = Join-Path $Vault "projets\$Nom"
    New-Item -ItemType Directory -Path "$hubDir\cadrage" -Force | Out-Null

    $hubContent = @"
# $Nom — Hub du projet

Projet créé le $(Get-Date -Format "yyyy-MM-dd") par nouveau-projet.ps1.

## Notes du projet

- [[projets/$Nom/cadrage/v1|CDC v1]] — cadrage (à créer)
- [[projets/$Nom/etat|état]] — état vérifié

## Liens

- Repo local : ``$ProjetDir``
$(if ($GitHub) { "- GitHub : $GitHub" })
- Vault : projets/$Nom/
"@
    [System.IO.File]::WriteAllText((Join-Path $hubDir "$Nom.md"), $hubContent, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "✓ Hub vault créé" -ForegroundColor Green

    # Mettre à jour index.md (ajouter une ligne dans la section Projets)
    $indexPath = Join-Path $Vault "index.md"
    if (Test-Path $indexPath) {
        $index = Get-Content $indexPath -Raw -Encoding UTF8
        if ($index -notmatch [regex]::Escape("projets/$Nom/")) {
            $newLine = "- [[projets/$Nom/$Nom|$Nom]] : créé le $(Get-Date -Format 'yyyy-MM-dd'), en cadrage - hub du projet"
            # Insérer après la dernière ligne de la section Projets
            $lines = $index -split "`r?`n"
            $insertAt = -1
            for ($i = 0; $i -lt $lines.Count; $i++) {
                if ($lines[$i] -match '^- \[\[projets/') { $insertAt = $i }
            }
            if ($insertAt -ge 0) {
                $lines = $lines[0..$insertAt] + $newLine + $lines[($insertAt+1)..($lines.Count-1)]
            } else {
                $lines += $newLine
            }
            [System.IO.File]::WriteAllText($indexPath, ($lines -join "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
            Write-Host "✓ vault/index.md mis à jour" -ForegroundColor Green
        }
    }

    # Ajouter entrée dans log.md
    $logPath = Join-Path $Vault "log.md"
    if (Test-Path $logPath) {
        $logEntry = @"

## [$(Get-Date -Format "yyyy-MM-dd")] création | nouveau projet $Nom
- Dossier : ``$ProjetDir``, branches main + dev, AGENTS.md + hooks factory installés.
- Hub vault : [[projets/$Nom/$Nom]].
"@
        Add-Content -Path $logPath -Value $logEntry -Encoding UTF8
        Write-Host "✓ vault/log.md mis à jour" -ForegroundColor Green
    }
} else {
    Write-Host "⚠ Vault non trouvé à $Vault — hub non créé (crée le vault d'abord)" -ForegroundColor Yellow
}

# ── Résumé ───────────────────────────────────────────────
Write-Host ""
Write-Host "=== ✅ Projet '$Nom' prêt ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Prochaines étapes :"
Write-Host "  cd $ProjetDir"
Write-Host "  # dans Vibe CLI :"
Write-Host "  /reload                          # si pas encore fait (charge skills + agents + MCP)"
Write-Host "  /factory <description du logiciel>   # lance la boucle complète"
Write-Host ""
Write-Host "Mémoire :"
Write-Host "  /lire-memoire <sujet>            # lire le vault"
Write-Host "  /ecrire-memoire fiche <titre>    # écrire dans le vault"
Write-Host ""
Write-Host "Git :"
Write-Host "  feature/* → dev → main (/factory-release vX.Y.Z)"
