# Script de Vérification Frontend Gcom pour Windows
# Version corrigée sans erreurs de syntaxe

function Write-Color {
    param([string]$Message, [string]$Color = "White")
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] $Message" -ForegroundColor $Color
}

function Test-FileExists {
    param([string]$Path, [string]$Description)
    if (Test-Path $Path) {
        Write-Color "OK $Description : Present" "Green"
        return $true
    } else {
        Write-Color "ERREUR $Description : MANQUANT" "Red"
        Write-Color "Chemin: $Path" "Gray"
        return $false
    }
}

function Test-DirectoryExists {
    param([string]$Path, [string]$Description)
    if (Test-Path $Path) {
        $fileCount = (Get-ChildItem $Path | Measure-Object).Count
        Write-Color "OK $Description : Present ($fileCount fichiers)" "Green"
        return $true
    } else {
        Write-Color "ERREUR $Description : MANQUANT" "Red"
        return $false
    }
}

function Test-NpmDependencies {
    param([string]$Path)
    if (Test-Path "$Path/package.json") {
        try {
            $packageJson = Get-Content "$Path/package.json" | ConvertFrom-Json
            $depsCount = 0
            $devDepsCount = 0
            
            if ($packageJson.dependencies) {
                $depsCount = ($packageJson.dependencies | Get-Member -MemberType NoteProperty).Count
            }
            if ($packageJson.devDependencies) {
                $devDepsCount = ($packageJson.devDependencies | Get-Member -MemberType NoteProperty).Count
            }
            
            Write-Color "Dependances : $depsCount production, $devDepsCount dev" "Cyan"
            
            if (Test-Path "$Path/node_modules") {
                $nodeModulesSize = (Get-ChildItem "$Path/node_modules" -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
                Write-Color "OK node_modules : Present (${nodeModulesSize} MB)" "Green"
                return $true
            } else {
                Write-Color "ERREUR node_modules : MANQUANT" "Red"
                return $false
            }
        } catch {
            Write-Color "ERREUR lecture package.json" "Red"
            return $false
        }
    } else {
        Write-Color "ERREUR package.json MANQUANT" "Red"
        return $false
    }
}

function Test-ViteConfig {
    param([string]$Path)
    if (Test-Path "$Path/vite.config.js") {
        try {
            $configContent = Get-Content "$Path/vite.config.js" -Raw
            $hasHost = $configContent -match "host.*true"
            $hasPort = $configContent -match "port.*3000"
            
            if ($hasHost) {
                Write-Color "OK Vite config : host configure" "Green"
            } else {
                Write-Color "ATTENTION Vite config : host non configure" "Yellow"
            }
            
            if ($hasPort) {
                Write-Color "OK Vite config : port 3000 configure" "Green"
            } else {
                Write-Color "ATTENTION Vite config : port non configure" "Yellow"
            }
            
            return $true
        } catch {
            Write-Color "ERREUR lecture vite.config.js" "Red"
            return $false
        }
    } else {
        Write-Color "ERREUR vite.config.js MANQUANT" "Red"
        return $false
    }
}

function Test-ReactApp {
    param([string]$Path)
    $appFiles = @(
        "$Path/src/main.jsx",
        "$Path/src/App.jsx",
        "$Path/src/index.css"
    )
    
    $allExist = $true
    foreach ($file in $appFiles) {
        if (-not (Test-Path $file)) {
            Write-Color "ERREUR Fichier manquant : $(Split-Path $file -Leaf)" "Red"
            $allExist = $false
        }
    }
    
    if ($allExist) {
        Write-Color "OK Structure React : Complete" "Green"
        return $true
    } else {
        Write-Color "ERREUR Structure React : Incomplete" "Red"
        return $false
    }
}

function Repair-Frontend {
    param([string]$Path)
    Write-Color "REPARATION AUTOMATIQUE..." "Yellow"
    
    # Vérifier et créer les fichiers manquants
    $essentialFiles = @{
        "$Path/index.html" = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Gcom - Gestion d'Espaces de Détente</title>
</head>
<body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
</body>
</html>
"@
        
        "$Path/vite.config.js" = @"
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    host: true,
    port: 3000,
    strictPort: true,
  },
  build: {
    outDir: 'dist',
    sourcemap: false
  }
})
"@
        
        "$Path/src/main.jsx" = @"
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './index.css'

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
"@
        
        "$Path/src/App.jsx" = @"
function App() {
  return (
    <div>
      <h1>Gcom - Application en Construction</h1>
      <p>Backend et base de données en cours de configuration...</p>
      <p>Serveur backend: <a href="http://localhost:5001/api/health" target="_blank">Vérifier</a></p>
    </div>
  )
}

export default App
"@
        
        "$Path/src/index.css" = @"
body {
  margin: 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen',
    'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue',
    sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
  background-color: #f5f5f5;
}

#root {
  padding: 2rem;
  text-align: center;
}

h1 {
  color: #2c5530;
  margin-bottom: 1rem;
}

p {
  color: #666;
  font-size: 1.1rem;
}
"@
    }
    
    foreach ($filePath in $essentialFiles.Keys) {
        $directory = Split-Path $filePath -Parent
        if (-not (Test-Path $directory)) {
            New-Item -ItemType Directory -Path $directory -Force | Out-Null
        }
        
        if (-not (Test-Path $filePath)) {
            Set-Content -Path $filePath -Value $essentialFiles[$filePath]
            Write-Color "Fichier créé : $filePath" "Green"
        }
    }
    
    # Installer les dépendances si manquantes
    if (-not (Test-Path "$Path/node_modules")) {
        Write-Color "Installation des dépendances..." "Yellow"
        Set-Location $Path
        npm install
        Set-Location ..
    }
}

# ==================== DÉBUT DU SCRIPT ====================
Write-Color "DIAGNOSTIC FRONTEND GCOM" "Cyan"
Write-Color "==========================================" "Cyan"

$frontendPath = "frontend"

# 1. Vérification du dossier frontend
Write-Color "1. STRUCTURE DU PROJET" "Yellow"
Test-DirectoryExists $frontendPath "Dossier frontend"

# 2. Fichiers essentiels
Write-Color "2. FICHIERS ESSENTIELS" "Yellow"
Test-FileExists "$frontendPath/package.json" "package.json"
Test-FileExists "$frontendPath/index.html" "index.html"
Test-FileExists "$frontendPath/vite.config.js" "vite.config.js"

# 3. Configuration Vite
Write-Color "3. CONFIGURATION VITE" "Yellow"
Test-ViteConfig $frontendPath

# 4. Structure React
Write-Color "4. STRUCTURE REACT" "Yellow"
Test-ReactApp $frontendPath

# 5. Dépendances NPM
Write-Color "5. DEPENDANCES NPM" "Yellow"
$depsOk = Test-NpmDependencies $frontendPath

# 6. Résumé
Write-Color "6. RESUME" "Cyan"
Write-Color "==========================================" "Cyan"

# Vérifier si une réparation est nécessaire
$missingFiles = @()
$essentialFiles = @(
    "$frontendPath/package.json",
    "$frontendPath/index.html",
    "$frontendPath/vite.config.js",
    "$frontendPath/src/main.jsx",
    "$frontendPath/src/App.jsx",
    "$frontendPath/src/index.css"
)

foreach ($file in $essentialFiles) {
    if (-not (Test-Path $file)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0 -or -not $depsOk) {
    Write-Color "Problemes detectes :" "Red"
    foreach ($file in $missingFiles) {
        Write-Color " - $file manquant" "Red"
    }
    if (-not $depsOk) {
        Write-Color " - Dependances non installees" "Red"
    }
    
    $repairChoice = Read-Host "Voulez-vous reparer automatiquement ? (o/n)"
    if ($repairChoice -eq "o" -or $repairChoice -eq "oui") {
        Repair-Frontend $frontendPath
        Write-Color "Reparation terminee" "Green"
    }
} else {
    Write-Color "Tous les systemes fonctionnent correctement !" "Green"
}

# 7. Commandes utiles
Write-Color "7. COMMANDES UTILES" "Cyan"
Write-Color "==========================================" "Cyan"
Write-Color "npm run dev        # Demarrage developpement" "White"
Write-Color "npm run build      # Build production" "White"
Write-Color "npm run preview    # Preview build" "White"
Write-Color "npm install        # Installation dependances" "White"

Write-Color "URLS D'ACCES:" "Cyan"
Write-Color "Frontend: http://localhost:3001" "White"
Write-Color "Backend:  http://localhost:5001/api/health" "White"

Write-Color "==========================================" "Cyan"
Write-Color "Diagnostic termine a $(Get-Date -Format 'HH:mm:ss')" "Cyan"

# Attendre une entrée utilisateur
Write-Host "Appuyez sur une touche pour continuer..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")