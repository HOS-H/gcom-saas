@echo off
echo 🚀 Démarrage de Gcom SaaS...

REM Vérifier que Docker est en cours d'exécution
docker info >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker n'est pas démarré. Veuillez démarrer Docker Desktop.
    pause
    exit /b 1
)

echo 🧹 Nettoyage des anciens containers...
docker-compose down

echo 🔨 Construction des images Docker...
docker-compose build

echo 🟢 Démarrage des services...
docker-compose up -d

echo ⏳ Attente du démarrage des services (15 secondes)...
timeout /t 15 /nobreak >nul

echo 🔍 Vérification de l'état des services...

for %%s in ("gcom-mysql" "gcom-backend" "gcom-frontend") do (
    for /f "tokens=*" %%i in ('docker inspect -f "{{.State.Status}}" %%s 2^>nul') do (
        if "%%i"=="running" (
            echo ✅ %%s : running
        ) else (
            echo ❌ %%s : not running
        )
    )
)

echo.
echo 🎉 Gcom est démarré !
echo ==========================================
echo 🌐 Frontend: http://localhost:3001
echo 🔗 Backend API: http://localhost:5001/api/health
echo 📊 MySQL: localhost:3307 (user: gcomuser)
echo ==========================================

set /p choice="Voulez-vous voir les logs ? (o/n): "
if /i "%choice%"=="o" (
    echo 📋 Affichage des logs (Ctrl+C pour arrêter)...
    docker-compose logs -f
) else (
    echo 📋 Pour voir les logs plus tard: docker-compose logs
)