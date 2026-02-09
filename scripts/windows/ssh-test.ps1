# Script de test rapide de connexion SSH vers Termux
# Usage: .\ssh-test.ps1 [tablette]

param(
    [string]$Host = "tablette"
)

Write-Host "=== Test de connexion SSH ===" -ForegroundColor Cyan
Write-Host ""

# Fonction pour afficher des messages colorés
function Write-Success { Write-Host "✓ $args" -ForegroundColor Green }
function Write-Error { Write-Host "✗ $args" -ForegroundColor Red }
function Write-Info { Write-Host "  $args" -ForegroundColor Gray }

# Test 1 : Vérifier que SSH est disponible
Write-Host "[1/4] Vérification de SSH..." -ForegroundColor Yellow
try {
    $null = ssh -V 2>&1
    Write-Success "SSH disponible"
} catch {
    Write-Error "SSH n'est pas installé"
    exit 1
}

# Test 2 : Vérifier la clé privée
Write-Host "[2/4] Vérification de la clé SSH..." -ForegroundColor Yellow
$privateKey = "$env:USERPROFILE\.ssh\id_ed25519"
if (Test-Path $privateKey) {
    Write-Success "Clé privée trouvée : $privateKey"
} else {
    Write-Error "Clé privée non trouvée : $privateKey"
    Write-Info "Exécutez d'abord : .\setup-ssh-client.ps1"
    exit 1
}

# Test 3 : Vérifier la configuration SSH
Write-Host "[3/4] Vérification de la configuration..." -ForegroundColor Yellow
$sshConfig = "$env:USERPROFILE\.ssh\config"
if (Test-Path $sshConfig) {
    $configContent = Get-Content $sshConfig -Raw
    if ($configContent -match "Host $Host") {
        Write-Success "Configuration trouvée pour '$Host'"

        # Extraire les infos
        $lines = Get-Content $sshConfig
        $inHost = $false
        $hostInfo = @{}

        foreach ($line in $lines) {
            if ($line -match "^Host $Host$") {
                $inHost = $true
            } elseif ($line -match "^Host ") {
                $inHost = $false
            } elseif ($inHost -and $line -match "^\s+(\w+)\s+(.+)$") {
                $hostInfo[$matches[1]] = $matches[2]
            }
        }

        Write-Info "HostName : $($hostInfo['HostName'])"
        Write-Info "Port     : $($hostInfo['Port'])"
        Write-Info "User     : $($hostInfo['User'])"
    } else {
        Write-Error "Aucune configuration trouvée pour '$Host'"
        Write-Info "Exécutez d'abord : .\setup-ssh-client.ps1"
        exit 1
    }
} else {
    Write-Error "Fichier de configuration non trouvé : $sshConfig"
    Write-Info "Exécutez d'abord : .\setup-ssh-client.ps1"
    exit 1
}

# Test 4 : Tester la connexion
Write-Host "[4/4] Test de connexion à '$Host'..." -ForegroundColor Yellow
Write-Info "Tentative de connexion..."
Write-Host ""

# Tester avec une commande simple
try {
    $result = ssh -o ConnectTimeout=5 -o BatchMode=yes $Host "echo 'Connexion réussie' && uname -a && whoami" 2>&1

    if ($LASTEXITCODE -eq 0) {
        Write-Success "Connexion réussie !"
        Write-Host ""
        Write-Host "Informations système :" -ForegroundColor Cyan
        $result | ForEach-Object { Write-Info $_ }
        Write-Host ""

        # Test de transfert de fichier
        Write-Host "Test de transfert de fichier..." -ForegroundColor Yellow
        $testFile = "$env:TEMP\ssh-test-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
        "Test SSH depuis Windows" | Out-File $testFile

        try {
            scp $testFile "$($Host):~/ssh-test.txt" 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Transfert de fichier réussi"
                ssh $Host "rm ~/ssh-test.txt" 2>&1 | Out-Null
            } else {
                Write-Error "Échec du transfert de fichier"
            }
        } finally {
            Remove-Item $testFile -Force -ErrorAction SilentlyContinue
        }

        Write-Host ""
        Write-Host "=== Configuration validée ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Commandes utiles :" -ForegroundColor Cyan
        Write-Info "Connexion              : ssh $Host"
        Write-Info "Connexion verbeux      : ssh -vvv $Host"
        Write-Info "Exécuter une commande  : ssh $Host 'ls -la'"
        Write-Info "Transférer un fichier  : scp fichier.txt $($Host):~/"
        Write-Info "Transférer un dossier  : scp -r dossier/ $($Host):~/"
        Write-Info "Port forwarding        : ssh -L 8080:localhost:8080 $Host"

    } else {
        Write-Error "Échec de la connexion"
        Write-Host ""
        Write-Host "Diagnostic :" -ForegroundColor Yellow

        # Vérifier la connectivité réseau
        $targetHost = $hostInfo['HostName']
        $targetPort = $hostInfo['Port']

        Write-Info "Test de connectivité réseau..."
        try {
            $tcpClient = New-Object System.Net.Sockets.TcpClient
            $tcpClient.Connect($targetHost, $targetPort)
            $tcpClient.Close()
            Write-Success "Port $targetPort accessible sur $targetHost"
        } catch {
            Write-Error "Impossible de joindre $targetHost:$targetPort"
            Write-Info "Vérifiez que :"
            Write-Info "  - La tablette est sur le même réseau WiFi"
            Write-Info "  - Le serveur SSH est démarré sur Termux : sshd"
            Write-Info "  - L'IP de la tablette n'a pas changé"
        }

        Write-Host ""
        Write-Host "Actions recommandées :" -ForegroundColor Yellow
        Write-Info "1. Sur la tablette, vérifier que SSH tourne :"
        Write-Info "   ps aux | grep sshd"
        Write-Info ""
        Write-Info "2. Vérifier l'IP de la tablette :"
        Write-Info "   ip addr show wlan0"
        Write-Info ""
        Write-Info "3. Vérifier la clé publique sur la tablette :"
        Write-Info "   cat ~/.ssh/authorized_keys"
        Write-Info ""
        Write-Info "4. Tester en mode verbeux pour plus de détails :"
        Write-Info "   ssh -vvv $Host"

        exit 1
    }
} catch {
    Write-Error "Erreur lors du test : $_"
    Write-Info "Utilisez 'ssh -vvv $Host' pour plus de détails"
    exit 1
}

Write-Host ""
