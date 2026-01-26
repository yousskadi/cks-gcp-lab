# CKS Lab Infrastructure - Google Cloud Platform

Infrastructure as Code (IaC) pour déployer un cluster Kubernetes destiné à la préparation de la certification **Certified Kubernetes Security Specialist (CKS)** sur Google Cloud Platform.

## 📋 Vue d'ensemble

Ce projet combine **Terraform** et **Ansible** pour automatiser complètement :
- ✅ Provisionnement de l'infrastructure GCP (VMs, réseau, pare-feu)
- ✅ Installation et configuration automatique de Kubernetes
- ✅ Configuration du cluster prêt pour la certification CKS

### Ce qui est créé :
- 1 VM **cks-master** (nœud master Kubernetes)
- 1 VM **cks-worker** (nœud worker Kubernetes)
- Règles de pare-feu nécessaires pour Kubernetes
- Configuration réseau pour la communication inter-nœuds
- Cluster Kubernetes complètement configuré et opérationnel

## 🏗️ Architecture

```
┌─────────────────────────────────────────┐
│         Google Cloud Platform           │
│                                         │
│  ┌──────────────┐    ┌──────────────┐  │
│  │  cks-master  │    │  cks-worker  │  │
│  │  (e2-medium) │◄──►│  (e2-medium) │  │
│  │   Ubuntu     │    │   Ubuntu     │  │
│  │   50GB SSD   │    │   50GB SSD   │  │
│  └──────────────┘    └──────────────┘  │
│         │                    │          │
│         └────────┬───────────┘          │
│                  │                      │
│         ┌────────▼────────┐             │
│         │  VPC Network    │             │
│         │   (default)     │             │
│         └─────────────────┘             │
└─────────────────────────────────────────┘
```

## 📦 Prérequis

### Outils requis
- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.14
- [gcloud CLI](https://cloud.google.com/sdk/docs/install)
- Compte Google Cloud Platform avec un projet actif

### Installation d'Ansible

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install ansible

# macOS
brew install ansible

# Vérifier
ansible --version
```

### Configuration GCP

1. **Authentification** :
```bash
gcloud auth login
gcloud auth application-default login
```

2. **Activer les APIs nécessaires** :
```bash
gcloud services enable compute.googleapis.com
```

3. **Définir le projet par défaut** :
```bash
gcloud config set project YOUR_PROJECT_ID
```

## 🚀 Installation et déploiement

### Méthode recommandée : Terraform + Ansible (Tout automatique)

#### 1. Cloner le dépôt

```bash
git clone <votre-repo>
cd cks-lab-gcp
```

#### 2. Configurer les variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Éditer `terraform.tfvars` avec vos valeurs :

```hcl
project_id   = "votre-projet-gcp"
region       = "us-central1"
zone         = "us-central1-a"
ansible_user = "votre-username"  # Votre nom d'utilisateur GCP
```

💡 **Comment obtenir votre username GCP** :
```bash
gcloud config get-value account | cut -d'@' -f1
```

#### 3. Installer les dépendances Ansible

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
cd ..
```

#### 4. Initialiser Terraform

```bash
terraform init
```

#### 5. Déployer l'infrastructure ET installer Kubernetes

```bash
# Déployer les VMs
terraform apply

# Installer automatiquement Kubernetes avec Ansible
./run-ansible.sh
```

Et voilà ! ✨ Votre cluster Kubernetes est prêt en ~10 minutes.

### Méthode alternative : Avec Makefile (encore plus simple)

```bash
# Créer et configurer terraform.tfvars
make create-tfvars
# Éditer terraform.tfvars avec vos valeurs

# Tout en une commande
make init
make apply
make ansible-install-deps
make ansible-setup
```

## ⚙️ Vérification du cluster

Si vous avez utilisé Ansible (recommandé), le cluster est déjà configuré ! Vérifiez simplement :

```bash
# Se connecter au master
gcloud compute ssh cks-master --zone=us-central1-a

# Vérifier les nœuds
kubectl get nodes
# Résultat attendu :
# NAME         STATUS   ROLES           AGE   VERSION
# cks-master   Ready    control-plane   5m    v1.31.x
# cks-worker   Ready    <none>          2m    v1.31.x

# Vérifier tous les pods
kubectl get pods -A

# Utiliser le script de statut
cks-status
```

### Configuration manuelle (si vous n'utilisez pas Ansible)

Si vous préférez configurer manuellement comme dans les scripts killer-sh :

### Sur le nœud Master

1. **Se connecter au master** :
```bash
gcloud compute ssh cks-master --zone=us-central1-a
```

2. **Exécuter le script d'installation** :
```bash
sudo -i
bash <(curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_master.sh)
```

3. **Récupérer la commande de join** :
Le script affichera une commande `kubeadm join` à la fin. Copiez-la pour l'utiliser sur le worker.

### Sur le nœud Worker

1. **Se connecter au worker** :
```bash
gcloud compute ssh cks-worker --zone=us-central1-a
```

2. **Exécuter le script d'installation** :
```bash
sudo -i
bash <(curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_worker.sh)
```

3. **Joindre le cluster** :
Exécutez la commande `kubeadm join` copiée depuis le master.

### Vérification

De retour sur le master, vérifiez que les nœuds sont prêts :

```bash
kubectl get nodes
```

Résultat attendu :
```
NAME         STATUS   ROLES           AGE   VERSION
cks-master   Ready    control-plane   5m    v1.x.x
cks-worker   Ready    <none>          2m    v1.x.x
```

## 🔧 Variables disponibles

| Variable        | Description                          | Valeur par défaut                           |
|----------------|--------------------------------------|---------------------------------------------|
| `project_id`   | ID du projet GCP                     | (obligatoire)                               |
| `region`       | Région GCP                           | `us-central1`                               |
| `zone`         | Zone GCP                             | `us-central1-a`                             |
| `machine_type` | Type de machine                      | `e2-medium`                                 |
| `image`        | Image OS                             | `ubuntu-2404-noble-amd64-v20250530`         |
| `boot_disk_size`| Taille du disque en GB              | `50`                                        |
| `ansible_user` | Utilisateur SSH pour Ansible         | `""` (votre username GCP)                   |

## 🌎 Régions US disponibles

```
us-central1  - Iowa
us-east1     - South Carolina
us-east4     - Northern Virginia
us-east5     - Columbus
us-south1    - Dallas
us-west1     - Oregon
us-west2     - Los Angeles
us-west3     - Salt Lake City
us-west4     - Las Vegas
```

## 🔥 Règles de pare-feu créées

Le Terraform configure automatiquement les règles suivantes :

| Règle               | Ports        | Description                          |
|--------------------|--------------|--------------------------------------|
| `cks-allow-k8s-api`| 6443         | API Server Kubernetes                |
| `cks-allow-nodeport`| 30000-32767 | Services NodePort                    |
| `cks-allow-internal`| ALL         | Communication inter-nœuds            |

## 📊 Outputs

Après le déploiement, Terraform affiche :

```
master_external_ip   = "34.x.x.x"
master_internal_ip   = "10.x.x.x"
worker_external_ip   = "35.x.x.x"
worker_internal_ip   = "10.x.x.x"
ssh_commands         = {
  master = "gcloud compute ssh cks-master --zone=us-central1-a"
  worker = "gcloud compute ssh cks-worker --zone=us-central1-a"
}
```

## 💰 Estimation des coûts

**Configuration par défaut** (2x e2-medium dans us-central1) :
- **Compute** : ~$50-60 USD/mois (si les VMs tournent 24/7)
- **Stockage** : ~$10 USD/mois (100GB SSD)
- **Réseau** : Quelques dollars/mois pour l'egress

**💡 Conseil** : Arrêtez les VMs quand vous ne les utilisez pas pour économiser :

```bash
# Arrêter
gcloud compute instances stop cks-master cks-worker --zone=us-central1-a

# Redémarrer
gcloud compute instances start cks-master cks-worker --zone=us-central1-a
```

## 🧹 Nettoyage

Pour détruire toute l'infrastructure :

```bash
terraform destroy
```

Tapez `yes` pour confirmer la destruction.

## 🎓 Ressources CKS

- [Environnement CKS officiel](https://github.com/killer-sh/cks-course-environment)
- [Documentation Kubernetes Security](https://kubernetes.io/docs/concepts/security/)
- [Exam CKS](https://www.cncf.io/certification/cks/)
- [Documentation Ansible](https://docs.ansible.com/)
- [Kubeadm Documentation](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/)

## 🎯 Fonctionnalités Ansible

L'automatisation Ansible installe et configure :

✅ **Système** : Mise à jour, swap désactivé, modules kernel
✅ **Containerd** : Runtime avec systemd cgroup
✅ **Kubernetes** : kubelet, kubeadm, kubectl (v1.31)
✅ **CNI** : Calico pour le réseau
✅ **Outils** : kubectl autocompletion, aliases (k, kgp, kgs, etc.)
✅ **Scripts** : `cks-status` et `cks-reset`

### Aliases configurés automatiquement

```bash
k           # kubectl
kgp         # kubectl get pods
kgs         # kubectl get svc
kgn         # kubectl get nodes
kdp         # kubectl describe pod
kds         # kubectl describe svc
export do='--dry-run=client -o yaml'
export now='--grace-period=0 --force'
```

### Scripts disponibles

```bash
cks-status   # Affiche l'état complet du cluster
cks-reset    # Réinitialise le cluster
```

## 🐛 Dépannage

### Problème de connexion SSH

```bash
# Générer les clés SSH GCP si nécessaire
gcloud compute config-ssh

# Tester la connexion
gcloud compute ssh cks-master --zone=us-central1-a
```

### Ansible ne peut pas se connecter

```bash
# Vérifier l'inventaire
cat ansible/inventory/hosts.ini

# Tester la connexité
cd ansible
ansible all -m ping -i inventory/hosts.ini

# Si erreur de clé
ssh-keygen -R <IP_ADDRESS>
```

### Le cluster ne démarre pas

```bash
# Voir les logs sur le master
gcloud compute ssh cks-master --zone=us-central1-a
sudo journalctl -xeu kubelet
sudo journalctl -xeu containerd

# Réinitialiser et recommencer
cd ansible
ansible-playbook site.yml -i inventory/hosts.ini
```

### Réinstallation complète

```bash
# Détruire et recréer
terraform destroy
terraform apply
./run-ansible.sh
```

## 🔐 Sécurité

⚠️ **Important** :
- Les VMs sont exposées sur Internet avec des IPs publiques
- Limitez l'accès SSH via les règles de pare-feu si nécessaire
- Ne commitez jamais `terraform.tfvars` contenant vos credentials
- Utilisez des Service Accounts pour les environnements de production

## 📝 Structure du projet

```
.
├── main.tf                    # Configuration principale Terraform
├── variables.tf               # Déclaration des variables
├── outputs.tf                 # Outputs Terraform
├── ansible-integration.tf     # Intégration Terraform/Ansible
├── terraform.tfvars.example   # Exemple de configuration
├── .gitignore                 # Fichiers à ignorer
├── Makefile                   # Raccourcis pour opérations courantes
├── run-ansible.sh            # Script d'exécution Ansible
├── setup-cluster.sh          # Script alternatif (sans Ansible)
├── README.md                 # Ce fichier
├── templates/
│   └── inventory.tpl         # Template d'inventaire Ansible
└── ansible/
    ├── ansible.cfg           # Configuration Ansible
    ├── site.yml              # Playbook principal
    ├── requirements.yml      # Dépendances Ansible
    ├── README.md            # Documentation Ansible détaillée
    ├── inventory/
    │   ├── hosts.ini        # Inventaire (auto-généré)
    │   └── group_vars/
    │       └── all.yml      # Variables globales
    └── roles/
        ├── common/          # Préparation système
        ├── kubernetes/      # Installation K8s
        ├── k8s-master/     # Configuration master
        ├── k8s-worker/     # Configuration worker
        └── k8s-post-install/ # Post-installation
```

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à ouvrir une issue ou une pull request.

## 📄 Licence

MIT License - Libre d'utilisation pour vos labs et formations.

---

**Bonne préparation pour la certification CKS ! 🚀**
