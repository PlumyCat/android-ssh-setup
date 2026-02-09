# Android SSH Setup

Configuration simple et sécurisée d'une connexion SSH entre Windows et une tablette Android avec Termux.

## 🎯 Objectif

Ce projet fournit des scripts automatisés pour établir une connexion SSH sécurisée depuis un PC Windows vers une tablette Android équipée de Termux, sur un réseau local.

## ✨ Fonctionnalités

- ✅ Configuration automatique du serveur SSH sur Termux
- ✅ Configuration automatique du client SSH sur Windows
- ✅ Authentification par clé publique uniquement (pas de mot de passe)
- ✅ Port SSH non-standard (8022) pour plus de sécurité
- ✅ Scripts de test et diagnostic
- ✅ Documentation complète avec dépannage

## 📋 Prérequis

### Sur la tablette Android
- Termux installé (depuis [F-Droid](https://f-droid.org/packages/com.termux/) recommandé)
- Connexion WiFi active

### Sur Windows
- Windows 10/11 avec OpenSSH client (inclus par défaut)
- PowerShell

### Réseau
- Les deux appareils doivent être sur le même réseau local WiFi

## 🚀 Installation rapide

### 1️⃣ Sur la tablette (Termux)

```bash
# Cloner le dépôt
pkg install git
git clone https://github.com/VOTRE_USERNAME/android-ssh-setup.git
cd android-ssh-setup/scripts/termux

# Rendre le script exécutable et lancer la configuration
chmod +x setup-ssh.sh
./setup-ssh.sh
```

Le script va :
- Installer OpenSSH si nécessaire
- Configurer le serveur SSH de manière sécurisée
- Vous guider pour ajouter la clé publique de votre PC Windows
- Démarrer le serveur SSH
- Afficher les informations de connexion

### 2️⃣ Sur Windows (PowerShell)

```powershell
# Cloner le dépôt
git clone https://github.com/VOTRE_USERNAME/android-ssh-setup.git
cd android-ssh-setup\scripts\windows

# Autoriser l'exécution des scripts (première fois uniquement)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Lancer la configuration
.\setup-ssh-client.ps1
```

Le script va :
- Vérifier/générer vos clés SSH
- Afficher la clé publique à copier sur la tablette
- Configurer automatiquement `~/.ssh/config`
- Vous donner les instructions pour vous connecter

### 3️⃣ Connexion

```powershell
# Depuis Windows, se connecter à la tablette
ssh tablette
```

C'est tout ! 🎉

## 📁 Structure du projet

```
android-ssh-setup/
├── README.md                          # Ce fichier
├── docs/
│   └── ssh-setup.md                   # Guide détaillé avec dépannage
├── scripts/
│   ├── README.md                      # Documentation des scripts
│   ├── termux/
│   │   ├── setup-ssh.sh              # Configuration serveur SSH
│   │   └── ssh-start.sh              # Démarrage rapide de SSH
│   └── windows/
│       ├── setup-ssh-client.ps1      # Configuration client SSH
│       └── ssh-test.ps1              # Test et diagnostic
└── LICENSE
```

## 📖 Documentation

- **[Guide complet](docs/ssh-setup.md)** : Instructions détaillées, configuration avancée, dépannage
- **[Guide des scripts](scripts/README.md)** : Utilisation des scripts, commandes utiles

## 🔒 Sécurité

Cette configuration implémente les meilleures pratiques de sécurité :

- **Authentification par clé uniquement** : Les mots de passe sont désactivés
- **Port non-standard** : SSH écoute sur le port 8022 au lieu de 22
- **Permissions strictes** : Fichiers SSH configurés avec les permissions correctes
- **Keepalive** : Connexion maintenue pour éviter les déconnexions

### Recommandations supplémentaires

- Protégez votre clé privée avec un mot de passe fort
- Ne partagez jamais votre clé privée
- Gardez Termux et OpenSSH à jour : `pkg upgrade`
- N'exposez pas SSH sur Internet (réseau local uniquement)
- Considérez [Tailscale](https://tailscale.com/) pour accéder à votre tablette depuis l'extérieur

## 🛠️ Utilisation

### Commandes de base

```powershell
# Connexion simple
ssh tablette

# Transférer un fichier vers la tablette
scp fichier.txt tablette:~/

# Transférer un dossier
scp -r mon-dossier/ tablette:~/

# Exécuter une commande sur la tablette
ssh tablette "ls -la"

# Port forwarding (exemple : serveur web sur la tablette)
ssh -L 8080:localhost:8080 tablette
```

### Sur la tablette

```bash
# Démarrer SSH rapidement
./ssh-start.sh

# Ou manuellement
sshd

# Arrêter SSH
pkill sshd

# Vérifier le statut
ps aux | grep sshd
```

## 🔧 Dépannage

### Connection refused

Sur la tablette, vérifier que SSH tourne :
```bash
ps aux | grep sshd
```

Si non, le démarrer :
```bash
sshd
```

### Permission denied (publickey)

Vérifier que la clé publique est bien présente sur la tablette :
```bash
cat ~/.ssh/authorized_keys
```

Vérifier les permissions :
```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

### L'IP de la tablette change

**Solution recommandée** : Configurer une réservation DHCP sur votre routeur

**Alternative** : Utiliser Tailscale pour une IP fixe

Voir la [documentation complète](docs/ssh-setup.md) pour plus de solutions.

## 🧪 Test de la configuration

Sur Windows, tester la connexion :

```powershell
cd scripts\windows
.\ssh-test.ps1
```

Ce script vérifie :
- Présence de SSH et des clés
- Configuration correcte
- Connectivité réseau
- Transfert de fichier

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à :
- Signaler des bugs
- Proposer des améliorations
- Soumettre des pull requests

## 📝 License

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 🙏 Remerciements

- [Termux](https://termux.com/) : Terminal Android extraordinaire
- [OpenSSH](https://www.openssh.com/) : Le standard SSH

## 📞 Support

- **Documentation** : Consultez [docs/ssh-setup.md](docs/ssh-setup.md)
- **Issues** : Ouvrez une issue sur GitHub

---

**Créé avec ❤️ pour simplifier SSH sur Android**
