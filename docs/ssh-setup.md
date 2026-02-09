# Configuration SSH sécurisée Windows → Tablette Android (Termux)

## Vue d'ensemble

Configuration d'une connexion SSH sécurisée depuis un PC Windows vers une tablette Android avec Termux, sur le même réseau local.

## Étape 1 : Configuration de Termux (Tablette)

### 1.1 Installation d'OpenSSH

```bash
# Sur Termux (tablette)
pkg update && pkg upgrade
pkg install openssh
```

### 1.2 Génération des clés SSH sur la tablette (optionnel)

```bash
# Générer une paire de clés pour la tablette
ssh-keygen -t ed25519 -C "tablette-android"
# Appuyer sur Entrée pour accepter l'emplacement par défaut
# Définir un mot de passe (recommandé) ou laisser vide
```

### 1.3 Configuration du serveur SSH

```bash
# Créer le répertoire .ssh si nécessaire
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Le fichier de configuration est déjà présent
# Vous pouvez le modifier si nécessaire :
# nano $PREFIX/etc/ssh/sshd_config
```

**Configuration recommandée** (dans `$PREFIX/etc/ssh/sshd_config`) :
```
Port 8022
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
```

### 1.4 Trouver l'adresse IP de la tablette

```bash
# Sur Termux
ifconfig | grep -A 1 wlan0
# Ou
ip addr show wlan0

# Notez l'adresse IP (ex: 192.168.1.50)
```

## Étape 2 : Configuration de Windows

### 2.1 Génération des clés SSH sur Windows

Ouvrir PowerShell ou Windows Terminal :

```powershell
# Vérifier si des clés existent déjà
ls ~/.ssh/

# Si pas de clés, en générer une
ssh-keygen -t ed25519 -C "windows-to-tablet"
# Accepter l'emplacement par défaut (C:\Users\VotreNom\.ssh\id_ed25519)
# Définir un mot de passe (recommandé)
```

### 2.2 Copier la clé publique vers la tablette

**Option A : Manuellement (recommandé pour la première fois)**

```powershell
# Sur Windows, afficher la clé publique
cat ~/.ssh/id_ed25519.pub
```

Copier le contenu affiché, puis sur Termux :

```bash
# Sur Termux (tablette)
echo "COLLEZ_ICI_LA_CLÉ_PUBLIQUE" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

**Option B : Via ssh-copy-id (si le serveur SSH est déjà démarré)**

```bash
# Sur Termux, démarrer temporairement SSH avec mot de passe
# Modifier sshd_config : PasswordAuthentication yes
sshd

# Sur Windows
ssh-copy-id -p 8022 -i ~/.ssh/id_ed25519.pub u0_a123@IP_TABLETTE
# Remplacer u0_a123 par votre nom d'utilisateur Termux (voir `whoami`)
# Remplacer IP_TABLETTE par l'IP trouvée en 1.4

# Remettre PasswordAuthentication à no dans sshd_config
```

## Étape 3 : Démarrage et test de la connexion

### 3.1 Démarrer le serveur SSH sur Termux

```bash
# Sur Termux (tablette)
sshd

# Vérifier que le serveur tourne
ps aux | grep sshd
```

**Démarrage automatique au boot** (avec Termux:Boot) :

```bash
# Installer Termux:Boot depuis F-Droid
pkg install termux-services

# Activer le service SSH
sv-enable sshd
```

### 3.2 Se connecter depuis Windows

```powershell
# Sur Windows
ssh -p 8022 u0_a123@IP_TABLETTE
# Remplacer u0_a123 par votre utilisateur Termux (voir `whoami` sur tablette)
# Remplacer IP_TABLETTE par l'IP de la tablette

# Exemple :
ssh -p 8022 u0_a234@192.168.1.50
```

### 3.3 Configuration SSH simplifiée (Windows)

Créer ou éditer `~/.ssh/config` :

```
Host tablette
    HostName 192.168.1.50
    Port 8022
    User u0_a234
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
    ServerAliveCountMax 3
```

Connexion simplifiée :
```powershell
ssh tablette
```

## Étape 4 : Sécurisation avancée

### 4.1 Bloquer l'authentification par mot de passe

Une fois la clé publique configurée et testée :

```bash
# Sur Termux, éditer la config SSH
nano $PREFIX/etc/ssh/sshd_config

# S'assurer que ces lignes sont présentes :
PasswordAuthentication no
PubkeyAuthentication yes
ChallengeResponseAuthentication no

# Redémarrer SSH
pkill sshd
sshd
```

### 4.2 Pare-feu (optionnel)

Si vous utilisez un pare-feu sur la tablette :

```bash
# Termux n'a pas de pare-feu par défaut
# Mais vous pouvez utiliser iptables si root disponible
```

### 4.3 Utiliser un VPN ou Tailscale (recommandé pour connexions hors réseau local)

Pour se connecter même en dehors du réseau local :

```bash
# Sur Termux
pkg install tailscale
sudo tailscale up
```

## Dépannage

### Problème : "Connection refused"

```bash
# Sur Termux, vérifier que sshd tourne
ps aux | grep sshd

# Vérifier les logs
logcat | grep sshd
```

### Problème : "Permission denied (publickey)"

```bash
# Sur Termux, vérifier les permissions
ls -la ~/.ssh/
# authorized_keys doit être 600, .ssh doit être 700

chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Vérifier que la clé publique est bien dans authorized_keys
cat ~/.ssh/authorized_keys
```

### Problème : IP de la tablette change souvent

**Solution 1 : IP statique sur le routeur**
- Configurer une réservation DHCP pour l'adresse MAC de la tablette

**Solution 2 : Tailscale/ZeroTier**
- Utiliser un VPN mesh qui donne une IP fixe

**Solution 3 : mDNS/Avahi**
```bash
# Sur Termux
pkg install avahi-daemon
# Puis se connecter via : ssh tablette.local
```

## Commandes utiles

```bash
# Arrêter SSH sur Termux
pkill sshd

# Tester la connexion avec verbose
ssh -vvv -p 8022 user@IP

# Transférer un fichier (depuis Windows)
scp -P 8022 fichier.txt user@IP:~/

# Monter le système de fichiers Termux en SSHFS (Windows avec WinFsp)
# Installer : https://github.com/winfsp/sshfs-win
# Puis : net use X: \\sshfs\user@IP!8022
```

## Sécurité : Checklist

- [ ] Authentification par clé uniquement (pas de mot de passe)
- [ ] Clés SSH protégées par passphrase
- [ ] Port SSH non-standard (8022 au lieu de 22)
- [ ] `PasswordAuthentication no` dans sshd_config
- [ ] Permissions correctes sur ~/.ssh (700) et authorized_keys (600)
- [ ] Connexion uniquement sur réseau local de confiance
- [ ] Considérer Tailscale/VPN pour connexions externes
- [ ] Termux à jour régulièrement (`pkg upgrade`)

## Automatisation

### Script de démarrage SSH (Termux)

Créer `~/start-ssh.sh` :

```bash
#!/data/data/com.termux/files/usr/bin/bash

echo "Démarrage du serveur SSH..."
sshd

IP=$(ip addr show wlan0 | grep "inet " | awk '{print $2}' | cut -d/ -f1)
USER=$(whoami)

echo "✓ SSH démarré"
echo "Connexion : ssh -p 8022 $USER@$IP"
echo "Ou : ssh tablette (si ~/.ssh/config configuré)"
```

Rendre exécutable :
```bash
chmod +x ~/start-ssh.sh
./start-ssh.sh
```

---

**Date de création :** 2026-02-09
**Environnement :** Windows ↔ Android (Termux) via réseau local
