# Script de démarrage Gcom pour Windows
Write-Host "🚀 Démarrage de Gcom SaaS..." -ForegroundColor Green

# Vérifier que Docker est en cours d'exécution
$dockerStatus = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker n'est pas démarré. Veuillez démarrer Docker Desktop." -ForegroundColor Red
    exit 1
}

# Nettoyer les anciens containers
Write-Host "🧹 Nettoyage des anciens containers..." -ForegroundColor Yellow
docker-compose down

# Construire les images
Write-Host "🔨 Construction des images Docker..." -ForegroundColor Yellow
docker-compose build

# Démarrer les services
Write-Host "🟢 Démarrage des services..." -ForegroundColor Yellow
docker-compose up -d

# Attendre que les services soient prêts
Write-Host "⏳ Attente du démarrage des services..." -ForegroundColor Cyan
Start-Sleep -Seconds 15

# Vérifier l'état des services
Write-Host "🔍 Vérification de l'état des services..." -ForegroundColor Cyan

$services = @("gcom-mysql", "gcom-backend", "gcom-frontend")
foreach ($service in $services) {
    $status = docker inspect -f "{{.State.Status}}" $service 2>$null
    if ($status -eq "running") {
        Write-Host "✅ $service : $status" -ForegroundColor Green
    } else {
        Write-Host "❌ $service : $status" -ForegroundColor Red
    }
}

# Afficher les informations d'accès
Write-Host "`n🎉 Gcom est démarré !" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "🌐 Frontend: http://localhost:3001" -ForegroundColor White
Write-Host "🔗 Backend API: http://localhost:5001/api/health" -ForegroundColor White
Write-Host "📊 MySQL: localhost:3307 (user: gcomuser)" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan

# Option pour voir les logs
$choice = Read-Host "`nVoulez-vous voir les logs ? (o/n)"
if ($choice -eq "o" -or $choice -eq "oui") {
    Write-Host "📋 Affichage des logs (Ctrl+C pour arrêter)..." -ForegroundColor Cyan
    docker-compose logs -f
}