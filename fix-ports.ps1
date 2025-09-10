Write-Host "🔧 Résolution des problèmes de ports..." -ForegroundColor Yellow

# Arrêter tous les containers
docker-compose down

# Libérer les ports utilisés
$ports = @(3000, 3001, 5000, 5001, 3306, 3307)
foreach ($port in $ports) {
    Write-Host "Vérification du port $port..." -ForegroundColor Cyan
    $process = netstat -ano | findstr ":$port "
    if ($process) {
        $pidMatch = $process | Select-String '\s+(\d+)$'
        if ($pidMatch.Matches.Success) {
            $pid = $pidMatch.Matches.Groups[1].Value
            Write-Host "Arrêt du processus $pid utilisant le port $port" -ForegroundColor Red
            taskkill /PID $pid /F
        }
    }
}

# Mettre à jour les variables d'environnement
$backendEnv = Get-Content backend/.env -Raw
$backendEnv = $backendEnv -replace "FRONTEND_URL=http://localhost:3000", "FRONTEND_URL=http://localhost:3001"
$backendEnv | Set-Content backend/.env

$frontendEnv = Get-Content frontend/.env -Raw
$frontendEnv = $frontendEnv -replace "VITE_API_URL=http://localhost:5000", "VITE_API_URL=http://localhost:5001"
$frontendEnv | Set-Content frontend/.env

# Redémarrer les services
Write-Host "🔄 Redémarrage des services..." -ForegroundColor Green
docker-compose up -d

Write-Host "✅ Résolution terminée. Testez maintenant:" -ForegroundColor Green
Write-Host "   Frontend: http://localhost:3001" -ForegroundColor White
Write-Host "   Backend:  http://localhost:5001/api/health" -ForegroundColor White