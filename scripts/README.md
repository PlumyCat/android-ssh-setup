# Scripts de configuration SSH

Configuration simplifiée d'une connexion SSH sécurisée entre Windows et une tablette Android (Termux).

## Vue d'ensemble

Ces scripts automatisent la configuration d'une connexion SSH sécurisée :
- **Serveur SSH** sur la tablette Android avec Termux
- **Client SSH** sur Windows pour se connecter à la tablette

## Utilisation

### Sur la tablette (Termux)

```bash
# 1. Télécharger le script (via git clone ou copier le fichier)
cd ~/
git clone https://github.com/PlumyCat/cc-config.git
cd cc-config/scripts

# 2. Rendre le script exécutable
chmod +x setup-ssh.sh

# 3. Exécuter le script
./setup-ssh.sh
```

Le script va :
- Installer OpenSSH si nécessaire
- Configurer le répertoire `.ssh` avec les bonnes permissions
- Créer une configuration SSH sécurisée (port 8022, clé publique uniquement)
- Vous guider pour ajouter la clé publique de votre Windows
- Démarrer le serveur SSH
- Afficher les informations de connexion

### Sur Windows (PowerShell)

```powershell
# 1. Ouvrir PowerShell en tant qu'utilisateur normal (pas admin)
cd C:\chemin\vers\cc-config\scripts

# 2. Autoriser l'exécution du script (si première fois)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 3. Exécuter le script
.\setup-ssh-client.ps1

# Ou avec paramètres
.\setup-ssh-client.ps1 -TabletIP 192.168.1.50 -TabletUser u0_a234
```

Le script va :
- Vérifier que SSH est installé
- Générer une paire de clés SSH si nécessaire
- Afficher la clé publique à copier sur la tablette
- Configurer le fichier `~/.ssh/config` pour une connexion simplifiée
- Vous donner les instructions pour tester la connexion

## Après la configuration

### Connexion simple

```powershell
# Sur Windows
ssh tablette
```

### Commandes utiles

```powershell
# Transférer un fichier vers la tablette
scp fichier.txt tablette:~/

# Transférer un dossier vers la tablette
scp -r dossier/ tablette:~/

# Exécuter une commande sur la tablette
ssh tablette "ls -la ~/"

# Port forwarding (exemple : accéder à un serveur web sur la tablette)
ssh -L 8080:localhost:8080 tablette
```

### Sur la tablette

```bash
# Démarrer le serveur SSH
sshd

# Arrêter le serveur SSH
pkill sshd

# Vérifier si SSH tourne
ps aux | grep sshd

# Voir l'IP de la tablette
ip addr show wlan0
```

## Sécurité

Les scripts configurent automatiquement :

- ✅ Authentification par clé publique uniquement (pas de mot de passe)
- ✅ Port SSH non-standard (8022 au lieu de 22)
- ✅ Permissions correctes sur les fichiers SSH
- ✅ Configuration sécurisée de sshd

**Important :**
- Protégez votre clé privée Windows avec un mot de passe fort
- Ne partagez jamais votre clé privée
- Gardez Termux et OpenSSH à jour : `pkg upgrade`

## Dépannage

### "Connection refused"

```bash
# Sur la tablette, vérifier que sshd tourne
ps aux | grep sshd

# Si pas lancé, démarrer
sshd
```

### "Permission denied (publickey)"

```bash
# Sur la tablette, vérifier les permissions
ls -la ~/.ssh/

# Corriger si nécessaire
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Vérifier que la clé est bien présente
cat ~/.ssh/authorized_keys
```

### L'IP de la tablette change souvent

**Solution recommandée :** Configurer une IP statique sur votre routeur pour la tablette

**Alternative :** Utiliser mDNS
```bash
# Sur Termux
pkg install avahi-daemon
# Puis se connecter via : ssh tablette.local
```

### Connexion lente ou qui se coupe

Le paramètre `ServerAliveInterval` est déjà configuré dans le script Windows. Si le problème persiste :

```powershell
# Éditer ~/.ssh/config et ajuster :
ServerAliveInterval 30
ServerAliveCountMax 5
```

## Documentation complète

Pour plus de détails, consultez [`docs/ssh-setup.md`](../docs/ssh-setup.md)

## Support

- **Documentation :** `docs/ssh-setup.md`
- **Scripts :** `scripts/setup-ssh.sh` (Termux) et `scripts/setup-ssh-client.ps1` (Windows)
- **Dépôt :** https://github.com/PlumyCat/cc-config

---

**Dernière mise à jour :** 2026-02-09
