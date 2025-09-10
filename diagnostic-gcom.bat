@echo off
echo 🔍 Diagnostic Gcom SaaS...
echo.

REM Vérifier Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker non installé
    pause
    exit /b 1
)

REM Vérifier Docker Desktop
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Desktop non démarré
    pause
    exit /b 1
)

echo ✅ Docker fonctionnel
echo.

REM Vérifier les containers
echo 📦 État des containers:
docker-compose ps

echo.
echo 🌐 URLs:
echo    Frontend: http://localhost:3001
echo    Backend:  http://localhost:5001/api/health
echo    MySQL:    localhost:3307

echo.
echo 📋 Logs backend:
docker-compose logs backend --tail=10

echo.
pause