@echo off
REM IA Factory — Installateur Windows
REM Copie les skills, agents, hooks et configure le MCP dans ~/.vibe/

setlocal enabledelayedexpansion
set "SRC=%~dp0"
set "VIBE_HOME=%USERPROFILE%\.vibe"

echo === Installation IA Factory dans %VIBE_HOME% ===

REM 1. Skills
if not exist "%VIBE_HOME%\skills" mkdir "%VIBE_HOME%\skills"
for /d %%D in ("%SRC%skills\*") do (
    echo Copie du skill %%~nxD ...
    xcopy /E /I /Y "%SRC%skills\%%~nxD" "%VIBE_HOME%\skills\%%~nxD" >nul
)

REM 2. Agents (profils TOML)
if not exist "%VIBE_HOME%\agents" mkdir "%VIBE_HOME%\agents"
for %%F in ("%SRC%agents\*.toml") do (
    echo Copie de l'agent %%~nxF ...
    copy /Y "%SRC%agents\%%~nxF" "%VIBE_HOME%\agents\%%~nxF" >nul
)

REM 3. Skill agent-desktop (depuis le binaire npm)
set "AD_BIN=%APPDATA%\npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe"
if exist "%AD_BIN%" (
    echo Installation du skill agent-desktop ...
    if not exist "%VIBE_HOME%\skills\agent-desktop\references" mkdir "%VIBE_HOME%\skills\agent-desktop\references"
    "%AD_BIN%" skills get desktop > "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get platform >> "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get desktop workflows >> "%VIBE_HOME%\skills\agent-desktop\SKILL.md" 2>nul
    "%AD_BIN%" skills get desktop commands-observation > "%VIBE_HOME%\skills\agent-desktop\references\commands-observation.md" 2>nul
    "%AD_BIN%" skills get desktop commands-interaction > "%VIBE_HOME%\skills\agent-desktop\references\commands-interaction.md" 2>nul
    "%AD_BIN%" skills get desktop commands-system > "%VIBE_HOME%\skills\agent-desktop\references\commands-system.md" 2>nul
    echo Skill agent-desktop installe.
) else (
    echo ATTENTION: agent-desktop non trouve. Installez-le: npm install -g agent-desktop
)

REM 4. MCP agent-desktop dans config.toml
echo Configuration du MCP agent-desktop ...
findstr /C:"agent-desktop" "%VIBE_HOME%\config.toml" >nul 2>&1
if errorlevel 1 (
    echo. >> "%VIBE_HOME%\config.toml"
    echo [[mcp_servers]] >> "%VIBE_HOME%\config.toml"
    echo name = "agent-desktop" >> "%VIBE_HOME%\config.toml"
    echo transport = "stdio" >> "%VIBE_HOME%\config.toml"
    echo command = "%APPDATA%\npm\node_modules\agent-desktop\bin\agent-desktop-win32-x64.exe" >> "%VIBE_HOME%\config.toml"
    echo args = ["mcp"] >> "%VIBE_HOME%\config.toml"
    echo MCP agent-desktop ajoute a config.toml
) else (
    echo MCP agent-desktop deja configure.
)

REM 5. Hooks (à copier dans chaque projet, pas globalement)
echo.
echo === Installation terminee ===
echo.
echo Pour chaque nouveau projet logiciel:
echo   1. Creer le dossier dans ~/Documents/Projets/<nom>/
echo   2. Copier templates\AGENTS.md a la racine du projet
echo   3. Creer .vibe\hooks.toml avec le contenu de hooks\hooks.toml
echo   4. Lancer: /factory <idee>
echo.
echo Pensez a lancer /reload dans Vibe pour prendre en compte les nouveaux skills/agents.
