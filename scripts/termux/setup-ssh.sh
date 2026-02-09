#!/data/data/com.termux/files/usr/bin/bash
# Script de configuration SSH pour Termux
# Usage: ./setup-ssh.sh

set -e

echo "=== Configuration SSH sécurisée pour Termux ==="
echo ""

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Vérifier si on est bien dans Termux
if [ ! -d "$PREFIX" ]; then
    echo -e "${RED}Erreur: Ce script doit être exécuté dans Termux${NC}"
    exit 1
fi

# 1. Installer OpenSSH si nécessaire
echo -e "${YELLOW}[1/6] Vérification d'OpenSSH...${NC}"
if ! command -v sshd &> /dev/null; then
    echo "Installation d'OpenSSH..."
    pkg install -y openssh
else
    echo -e "${GREEN}✓ OpenSSH déjà installé${NC}"
fi
echo ""

# 2. Créer le répertoire .ssh
echo -e "${YELLOW}[2/6] Configuration du répertoire .ssh...${NC}"
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
echo -e "${GREEN}✓ Répertoire .ssh configuré${NC}"
echo ""

# 3. Configurer sshd_config
echo -e "${YELLOW}[3/6] Configuration du serveur SSH...${NC}"
SSHD_CONFIG="$PREFIX/etc/ssh/sshd_config"

# Backup de la config originale
if [ ! -f "$SSHD_CONFIG.backup" ]; then
    cp "$SSHD_CONFIG" "$SSHD_CONFIG.backup"
    echo "Sauvegarde créée : $SSHD_CONFIG.backup"
fi

# Appliquer la configuration sécurisée
cat > "$SSHD_CONFIG" << 'EOF'
# Configuration SSH sécurisée pour Termux
Port 8022
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
PrintMotd yes
PrintLastLog yes
Subsystem sftp /data/data/com.termux/files/usr/libexec/sftp-server
EOF

echo -e "${GREEN}✓ Configuration SSH appliquée (Port 8022, authentification par clé uniquement)${NC}"
echo ""

# 4. Afficher les informations réseau
echo -e "${YELLOW}[4/6] Informations réseau...${NC}"
IP=$(ip addr show wlan0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d/ -f1)
USER=$(whoami)

if [ -z "$IP" ]; then
    echo -e "${RED}⚠ Impossible de détecter l'IP WiFi${NC}"
    echo "Vérifiez votre connexion WiFi et réessayez avec : ifconfig"
else
    echo -e "${GREEN}IP de la tablette : $IP${NC}"
fi
echo -e "${GREEN}Utilisateur Termux : $USER${NC}"
echo ""

# 5. Instructions pour ajouter la clé publique
echo -e "${YELLOW}[5/6] Ajout de la clé publique Windows...${NC}"
echo ""
echo "Sur votre PC Windows, exécutez dans PowerShell :"
echo -e "${GREEN}cat ~/.ssh/id_ed25519.pub${NC}"
echo ""
echo "Puis copiez la clé affichée et collez-la ci-dessous."
echo "Appuyez sur Entrée pour continuer, ou tapez 'skip' pour configurer plus tard..."
read -r response

if [ "$response" != "skip" ]; then
    echo "Collez la clé publique (Ctrl+Shift+V dans Termux) et appuyez sur Entrée :"
    read -r pubkey

    if [ -n "$pubkey" ]; then
        echo "$pubkey" >> ~/.ssh/authorized_keys
        echo -e "${GREEN}✓ Clé publique ajoutée à authorized_keys${NC}"
    else
        echo -e "${YELLOW}⚠ Aucune clé fournie, vous devrez l'ajouter manuellement${NC}"
    fi
else
    echo -e "${YELLOW}Configuration de la clé reportée${NC}"
    echo "Pour l'ajouter plus tard :"
    echo "  echo 'VOTRE_CLÉ_PUBLIQUE' >> ~/.ssh/authorized_keys"
fi
echo ""

# 6. Démarrer le serveur SSH
echo -e "${YELLOW}[6/6] Démarrage du serveur SSH...${NC}"
pkill sshd 2>/dev/null || true
sshd

if ps aux | grep -q "[s]shd"; then
    echo -e "${GREEN}✓ Serveur SSH démarré avec succès${NC}"
else
    echo -e "${RED}⚠ Erreur lors du démarrage du serveur SSH${NC}"
    echo "Vérifiez les logs avec : logcat | grep sshd"
fi
echo ""

# Résumé
echo "=== Configuration terminée ==="
echo ""
echo -e "${GREEN}Connexion depuis Windows :${NC}"
if [ -n "$IP" ]; then
    echo "  ssh -p 8022 $USER@$IP"
else
    echo "  ssh -p 8022 $USER@<IP_TABLETTE>"
fi
echo ""
echo -e "${YELLOW}Configuration SSH recommandée sur Windows (~/.ssh/config) :${NC}"
echo ""
echo "Host tablette"
if [ -n "$IP" ]; then
    echo "    HostName $IP"
else
    echo "    HostName <IP_TABLETTE>"
fi
echo "    Port 8022"
echo "    User $USER"
echo "    IdentityFile ~/.ssh/id_ed25519"
echo ""
echo "Puis connectez-vous simplement avec : ${GREEN}ssh tablette${NC}"
echo ""
echo -e "${YELLOW}Pour démarrer SSH automatiquement au démarrage de Termux :${NC}"
echo "  pkg install termux-services"
echo "  sv-enable sshd"
echo ""
echo -e "${YELLOW}Commandes utiles :${NC}"
echo "  Démarrer SSH  : sshd"
echo "  Arrêter SSH   : pkill sshd"
echo "  Statut SSH    : ps aux | grep sshd"
echo "  Voir IP       : ip addr show wlan0"
echo ""
