@echo off
echo 🔧 Résolution des problèmes de ports...

REM Arrêter tous les containers
docker-compose down

REM Libérer les ports utilisés
for %%p in (3000 3001 5000 5001 3306 3307) do (
    echo Vérification du port %%p...
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%%p "') do (
        echo Arrêt du processus %%a utilisant le port %%p
        taskkill /PID %%a /F
    )
)

REM Mettre à jour les variables d'environnement
powershell -Command "(Get-Content backend/.env) -replace 'FRONTEND_URL=http://localhost:3000', 'FRONTEND_URL=http://localhost:3001' | Set-Content backend/.env"
powershell -Command "(Get-Content frontend/.env) -replace 'VITE_API_URL=http://localhost:5000', 'VITE_API_URL=http://localhost:5001' | Set-Content frontend/.env"

REM Redémarrer les services
echo 🔄 Redémarrage des services...
docker-compose up -d

echo ✅ Résolution terminée. Testez maintenant:
echo    Frontend: http://localhost:3001
echo    Backend:  http://localhost:5001/api/health
pause