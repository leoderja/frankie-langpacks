@echo off
setlocal enabledelayedexpansion

echo === Frankie Langpacks: Push a GitHub + Create Release ===
echo.
echo REQUISITOS:
echo - GitHub CLI (gh) instalado: https://cli.github.com/
echo - Autenticado en GitHub: ejecuta "gh auth login" si aun no lo hiciste
echo.
pause

cd /d "%~dp0"

echo.
echo 1. Agregando remote origin...
git remote add origin https://github.com/leoderja/frankie-langpacks.git
git branch -M main

echo.
echo 2. Pusheando a origin/main...
git push -u origin main
if errorlevel 1 (
  echo ERROR: push fallido. Verifica que el repo existe en GitHub.
  pause
  exit /b 1
)

echo.
echo 3. Creando Release v1.0.0...
gh release create v1.0.0 ^
  --title "v1.0.0 — Initial language packs" ^
  --notes "Fast models (4 langs: de/fr/it/pt) + Best models (6 langs: de/en/fr/it/pt/es)" ^
  fast/*.traineddata best/*.traineddata

if errorlevel 1 (
  echo ERROR: release fallido. Verifica permisos en GitHub.
  pause
  exit /b 1
)

echo.
echo === LISTO ===
echo Repo: https://github.com/leoderja/frankie-langpacks
echo Release: https://github.com/leoderja/frankie-langpacks/releases/tag/v1.0.0
echo.
pause
