#!/data/data/com.termux/files/usr/bin/bash
# Script rapide pour démarrer SSH et afficher les infos de connexion
# Usage: ./ssh-start.sh

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}=== Démarrage SSH Termux ===${NC}"
echo ""

# Arrêter SSH s'il tourne déjà
pkill sshd 2>/dev/null

# Démarrer SSH
sshd

# Vérifier que le serveur tourne
if ps aux | grep -q "[s]shd"; then
    echo -e "${GREEN}✓ Serveur SSH démarré${NC}"
    echo ""

    # Récupérer les infos
    IP=$(ip addr show wlan0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d/ -f1)
    USER=$(whoami)
    PORT=8022

    if [ -z "$IP" ]; then
        echo -e "${YELLOW}⚠ WiFi non détecté${NC}"
        echo "Connectez-vous au WiFi et relancez ce script"
        exit 1
    fi

    echo -e "${CYAN}Informations de connexion :${NC}"
    echo -e "  IP       : ${GREEN}$IP${NC}"
    echo -e "  User     : ${GREEN}$USER${NC}"
    echo -e "  Port     : ${GREEN}$PORT${NC}"
    echo ""
    echo -e "${CYAN}Connexion depuis Windows :${NC}"
    echo -e "  ${GREEN}ssh -p $PORT $USER@$IP${NC}"
    echo ""
    echo -e "${CYAN}Ou si ~/.ssh/config configuré :${NC}"
    echo -e "  ${GREEN}ssh tablette${NC}"
    echo ""

    # Afficher les clients connectés
    CLIENTS=$(ss -tn state established '( sport = :8022 )' 2>/dev/null | grep -v "^State" | wc -l)
    if [ "$CLIENTS" -gt 0 ]; then
        echo -e "${GREEN}✓ $CLIENTS client(s) connecté(s)${NC}"
        ss -tn state established '( sport = :8022 )' 2>/dev/null | grep -v "^State"
    else
        echo -e "${YELLOW}Aucun client connecté${NC}"
    fi
    echo ""

    # Commandes utiles
    echo -e "${CYAN}Commandes utiles :${NC}"
    echo "  pkill sshd             # Arrêter SSH"
    echo "  ./ssh-start.sh         # Relancer ce script"
    echo "  ps aux | grep sshd     # Vérifier le statut"

else
    echo -e "${RED}✗ Erreur lors du démarrage SSH${NC}"
    echo "Vérifiez la configuration : $PREFIX/etc/ssh/sshd_config"
    echo "Logs : logcat | grep sshd"
    exit 1
fi
