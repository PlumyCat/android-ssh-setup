# Script de configuration du client SSH Windows pour se connecter à Termux
# Usage: .\setup-ssh-client.ps1

param(
    [string]$TabletIP,
    [string]$TabletUser
)

$ErrorActionPreference = "Stop"

Write-Host "=== Configuration client SSH Windows → Termux ===" -ForegroundColor Cyan
Write-Host ""

# Fonction pour afficher des messages colorés
function Write-Success { Write-Host "✓ $args" -ForegroundColor Green }
function Write-Warning { Write-Host "⚠ $args" -ForegroundColor Yellow }
function Write-Error { Write-Host "✗ $args" -ForegroundColor Red }
function Write-Info { Write-Host "  $args" -ForegroundColor Gray }

# 1. Vérifier que SSH est disponible
Write-Host "[1/5] Vérification de SSH..." -ForegroundColor Yellow
try {
    $sshVersion = ssh -V 2>&1
    Write-Success "SSH installé : $sshVersion"
} catch {
    Write-Error "SSH n'est pas installé sur ce système"
    Write-Info "Installez OpenSSH depuis : Paramètres > Applications > Fonctionnalités facultatives"
    exit 1
}
Write-Host ""

# 2. Vérifier/Créer les clés SSH
Write-Host "[2/5] Vérification des clés SSH..." -ForegroundColor Yellow
$sshDir = "$env:USERPROFILE\.ssh"
$privateKey = "$sshDir\id_ed25519"
$publicKey = "$privateKey.pub"

if (-not (Test-Path $sshDir)) {
    New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
    Write-Success "Répertoire .ssh créé"
}

if (Test-Path $publicKey) {
    Write-Success "Clé SSH existante trouvée"
    Write-Info "Clé publique : $publicKey"
} else {
    Write-Warning "Aucune clé SSH trouvée, génération en cours..."
    Write-Info "Appuyez sur Entrée pour accepter l'emplacement par défaut"
    Write-Info "Définissez un mot de passe fort (recommandé) ou laissez vide"
    ssh-keygen -t ed25519 -C "windows-to-termux"

    if (Test-Path $publicKey) {
        Write-Success "Clé SSH générée avec succès"
    } else {
        Write-Error "Échec de la génération de la clé"
        exit 1
    }
}
Write-Host ""

# 3. Afficher la clé publique
Write-Host "[3/5] Clé publique à copier sur la tablette :" -ForegroundColor Yellow
Write-Host ""
Write-Host "----------------------------------------" -ForegroundColor Cyan
Get-Content $publicKey
Write-Host "----------------------------------------" -ForegroundColor Cyan
Write-Host ""
Write-Info "Copiez cette clé et exécutez sur Termux (tablette) :"
Write-Host "  echo 'VOTRE_CLÉ_PUBLIQUE' >> ~/.ssh/authorized_keys" -ForegroundColor Green
Write-Host ""

# 4. Demander les informations de connexion
if (-not $TabletIP) {
    Write-Host "[4/5] Configuration de la connexion..." -ForegroundColor Yellow
    Write-Warning "IP de la tablette non fournie"
    Write-Info "Pour trouver l'IP sur Termux : ip addr show wlan0"
    $TabletIP = Read-Host "Entrez l'IP de la tablette (ex: 192.168.1.50)"
}

if (-not $TabletUser) {
    Write-Warning "Utilisateur Termux non fourni"
    Write-Info "Pour trouver l'utilisateur sur Termux : whoami"
    $TabletUser = Read-Host "Entrez le nom d'utilisateur Termux (ex: u0_a234)"
}
Write-Host ""

# 5. Configurer le fichier SSH config
Write-Host "[5/5] Configuration du fichier SSH config..." -ForegroundColor Yellow
$sshConfig = "$sshDir\config"
$configEntry = @"

# Connexion à la tablette Android (Termux)
Host tablette
    HostName $TabletIP
    Port 8022
    User $TabletUser
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
    ServerAliveCountMax 3
    StrictHostKeyChecking accept-new

"@

if (Test-Path $sshConfig) {
    # Vérifier si la config existe déjà
    $existingConfig = Get-Content $sshConfig -Raw
    if ($existingConfig -match "Host tablette") {
        Write-Warning "Une configuration 'tablette' existe déjà dans $sshConfig"
        $overwrite = Read-Host "Voulez-vous la remplacer ? (o/n)"
        if ($overwrite -eq "o") {
            # Supprimer l'ancienne entrée (simpliste, améliorer si nécessaire)
            $lines = Get-Content $sshConfig
            $newLines = @()
            $skip = $false
            foreach ($line in $lines) {
                if ($line -match "^Host tablette") {
                    $skip = $true
                }
                if (-not $skip) {
                    $newLines += $line
                }
                if ($skip -and $line -match "^Host " -and $line -notmatch "tablette") {
                    $skip = $false
                    $newLines += $line
                }
            }
            $newLines -join "`n" | Set-Content $sshConfig
            Add-Content $sshConfig $configEntry
            Write-Success "Configuration mise à jour"
        } else {
            Write-Info "Configuration conservée"
        }
    } else {
        Add-Content $sshConfig $configEntry
        Write-Success "Configuration ajoutée à $sshConfig"
    }
} else {
    Set-Content $sshConfig $configEntry
    Write-Success "Fichier de configuration créé : $sshConfig"
}
Write-Host ""

# Résumé
Write-Host "=== Configuration terminée ===" -ForegroundColor Cyan
Write-Host ""
Write-Success "Étapes suivantes :"
Write-Host ""
Write-Host "1. Sur la tablette (Termux), assurez-vous que :" -ForegroundColor Yellow
Write-Info "   - Le serveur SSH est démarré : sshd"
Write-Info "   - La clé publique est dans ~/.ssh/authorized_keys"
Write-Host ""
Write-Host "2. Testez la connexion depuis Windows :" -ForegroundColor Yellow
Write-Host "   ssh tablette" -ForegroundColor Green
Write-Host ""
Write-Host "   Ou en mode verbeux pour debug :" -ForegroundColor Yellow
Write-Host "   ssh -vvv tablette" -ForegroundColor Green
Write-Host ""
Write-Host "3. Commandes utiles :" -ForegroundColor Yellow
Write-Info "   Connexion simple        : ssh tablette"
Write-Info "   Transférer un fichier   : scp fichier.txt tablette:~/"
Write-Info "   Transférer un dossier   : scp -r dossier/ tablette:~/"
Write-Info "   Exécuter une commande   : ssh tablette 'ls -la'"
Write-Info "   Port forwarding local   : ssh -L 8080:localhost:8080 tablette"
Write-Host ""
Write-Warning "Si la connexion échoue :"
Write-Info "   - Vérifiez que les deux appareils sont sur le même réseau"
Write-Info "   - Vérifiez l'IP de la tablette : ip addr show wlan0"
Write-Info "   - Vérifiez que sshd tourne : ps aux | grep sshd"
Write-Info "   - Consultez : docs/ssh-setup.md pour plus de détails"
Write-Host ""
