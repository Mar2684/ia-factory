@echo off
REM ============================================================
REM  IA Factory - Installateur Windows (niveau machine, 1 fois)
REM  Copie skills, agents, hooks, MCP agent-desktop dans ~/.vibe/
REM ============================================================
setlocal enabledelayedexpansion

set "SRC=%~dp0"
set "VIBE_HOME=%USERPROFILE%\.vibe"

echo ============================================
echo  Installation IA Factory dans %VIBE_HOME%
echo ============================================

REM --- 1. Skills (depuis le repo) ---
if not exist "%VIBE_HOME%\skills" mkdir "%VIBE_HOME%\skills"
for /d %%D in ("%SRC%skills\*") do (
    echo [OK] Skill %%~nxD
    if exist "%VIBE_HOME%\skills\%%~nxD" rmdir /s /q "%VIBE_HOME%\skills\%%~nxD"
    xcopy /E /I /Y "%SRC%skills\%%~nxD" "%VIBE_HOME%\skills\%%~nxD" >nul
)

REM --- 2. Agents (profils TOML) ---
if not exist "%VIBE_HOME%\agents" mkdir "%VIBE_HOME%\agents"
for %%F in ("%SRC%agents\*.toml") do (
    echo [OK] Agent %%~nxF
    copy /Y "%SRC%agents\%%~nxF" "%VIBE_HOME%\agents\%%~nxF" >nul
)

REM --- 3. Skill agent-desktop (depuis le binaire npm) ---
set "AD_BIN=%APPDATA%\npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe"
if exist "%AD_BIN%" (
    echo [OK] Skill agent-desktop depuis le binaire npm
    if not exist "%VIBE_HOME%\skills\agent-desktop\references" mkdir "%VIBE_HOME%\skills\agent-desktop\references"
    "%AD_BIN%" skills get desktop > "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get platform >> "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get desktop workflows >> "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get desktop commands-observation > "%VIBE_HOME%\skills\agent-desktop\references\commands-observation.md" 2>nul
    "%AD_BIN%" skills get desktop commands-interaction > "%VIBE_HOME%\skills\agent-desktop\references\commands-interaction.md" 2>nul
    "%AD_BIN%" skills get desktop commands-system > "%VIBE_HOME%\skills\agent-desktop\references\commands-system.md" 2>nul
) else (
    echo [WARN] agent-desktop non trouve. Installe: npm install -g agent-desktop
)

REM --- 4. MCP agent-desktop dans config.toml ---
findstr /C:"agent-desktop" "%VIBE_HOME%\config.toml" >nul 2>&1
if errorlevel 1 (
    echo [OK] MCP agent-desktop ajoute a config.toml
    echo. >> "%VIBE_HOME%\config.toml"
    echo [[mcp_servers]] >> "%VIBE_HOME%\config.toml"
    echo name = "agent-desktop" >> "%VIBE_HOME%\config.toml"
    echo transport = "stdio" >> "%VIBE_HOME%\config.toml"
    echo command = "%APPDATA%\npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe" >> "%VIBE_HOME%\config.toml"
    echo args = ["mcp"] >> "%VIBE_HOME%\config.toml"
) else (
    echo [OK] MCP agent-desktop deja configure
)

REM --- 5. Hooks utilisateur (garde-fous globaux) ---
if not exist "%VIBE_HOME%\hooks.toml" (
    copy /Y "%SRC%hooks\hooks.toml" "%VIBE_HOME%\hooks.toml" >nul
    echo [OK] hooks.toml utilisateur copie
)

echo.
echo ============================================
echo  Installation terminee.
echo ============================================
echo.
echo  Pour chaque nouveau projet logiciel:
echo    1. Terminal PowerShell Windows:
echo         cd %%USERPROFILE%%\ia-factory
echo         .\nouveau-projet.ps1 -Nom "mon-app" -GitHub "Mar2684/mon-app"
echo    2. Dans Vibe CLI dans le dossier du projet: /reload
echo    3. /cadrage ^<idee^>  puis  /factory
echo.
echo  Pense a lancer /reload dans Vibe pour charger skills/agents/MCP.
