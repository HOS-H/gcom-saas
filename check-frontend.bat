@echo off
echo ==========================================
echo   VERIFICATION FRONTEND GCOM
echo ==========================================
echo.

REM Vérifier le dossier frontend
if not exist frontend (
    echo ERREUR: Dossier frontend manquant
    pause
    exit /b 1
)

echo ✅ Dossier frontend présent
echo.

REM Vérifier les fichiers essentiels
echo 📋 Fichiers essentiels:
if exist frontend\package.json (
    echo ✅ package.json
) else (
    echo ❌ package.json MANQUANT
)

if exist frontend\index.html (
    echo ✅ index.html
) else (
    echo ❌ index.html MANQUANT
)

if exist frontend\vite.config.js (
    echo ✅ vite.config.js
) else (
    echo ❌ vite.config.js MANQUANT
)

if exist frontend\src\main.jsx (
    echo ✅ src/main.jsx
) else (
    echo ❌ src/main.jsx MANQUANT
)

if exist frontend\src\App.jsx (
    echo ✅ src/App.jsx
) else (
    echo ❌ src/App.jsx MANQUANT
)

echo.

REM Vérifier les dépendances
if exist frontend\node_modules (
    echo ✅ node_modules présent
) else (
    echo ❌ node_modules MANQUANT
    echo.
    echo 📦 Installation des dépendances...
    cd frontend
    npm install
    cd ..
)

echo.
echo ==========================================
echo   URLs D'ACCÈS:
echo   Frontend: http://localhost:3001
echo   Backend:  http://localhost:5001/api/health
echo ==========================================
echo.

pause