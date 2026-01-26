# Ansible Automation pour CKS Lab

Configuration Ansible complète pour automatiser l'installation et la configuration d'un cluster Kubernetes destiné à la certification CKS.

## 📁 Structure du projet

```
ansible/
├── ansible.cfg                 # Configuration Ansible
├── site.yml                    # Playbook principal
├── requirements.yml            # Dépendances Ansible
├── inventory/
│   ├── hosts.ini              # Inventaire des hôtes (auto-généré par Terraform)
│   └── group_vars/
│       └── all.yml            # Variables globales
└── roles/
    ├── common/                # Préparation système
    │   └── tasks/main.yml
    ├── kubernetes/            # Installation K8s
    │   └── tasks/main.yml
    ├── k8s-master/           # Configuration master
    │   └── tasks/main.yml
    ├── k8s-worker/           # Configuration worker
    │   └── tasks/main.yml
    └── k8s-post-install/     # Tâches post-installation
        └── tasks/main.yml
```

## 🚀 Installation

### 1. Prérequis

**Sur votre machine locale :**

```bash
# Installer Ansible
# Ubuntu/Debian
sudo apt update
sudo apt install ansible

# macOS
brew install ansible

# Vérifier l'installation
ansible --version  # Version >= 2.14 recommandée
```

### 2. Installer les dépendances Ansible

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
```

## 🎯 Utilisation

### Méthode 1 : Avec Terraform (Recommandé)

Le fichier `ansible-integration.tf` génère automatiquement l'inventaire après le déploiement Terraform :

```bash
# 1. Déployer l'infrastructure
terraform apply

# 2. Obtenir votre nom d'utilisateur GCP
gcloud config get-value account | cut -d'@' -f1

# 3. Mettre à jour terraform.tfvars avec votre username
echo 'ansible_user = "votre-username"' >> terraform.tfvars

# 4. Regénérer l'inventaire
terraform apply -refresh-only

# 5. Exécuter Ansible automatiquement
./run-ansible.sh
```

### Méthode 2 : Manuellement

Si vous préférez gérer l'inventaire manuellement :

```bash
# 1. Obtenir les IPs des VMs
terraform output

# 2. Éditer l'inventaire
cd ansible
vim inventory/hosts.ini

# Exemple :
# [master]
# cks-master ansible_host=34.x.x.x ansible_user=votre-username
#
# [worker]
# cks-worker ansible_host=35.x.x.x ansible_user=votre-username

# 3. Tester la connectivité
ansible all -i inventory/hosts.ini -m ping

# 4. Exécuter le playbook
ansible-playbook -i inventory/hosts.ini site.yml
```

### Méthode 3 : Via le Makefile

```bash
# Depuis la racine du projet
make ansible-setup
```

## 📋 Que fait ce playbook ?

### 1. **Rôle `common`** (sur tous les nœuds)
- ✅ Met à jour le système
- ✅ Installe les packages requis
- ✅ Désactive le swap
- ✅ Configure les modules kernel
- ✅ Configure sysctl pour Kubernetes
- ✅ Configure les hostnames

### 2. **Rôle `kubernetes`** (sur tous les nœuds)
- ✅ Installe containerd
- ✅ Configure containerd avec systemd cgroup
- ✅ Ajoute les dépôts Kubernetes
- ✅ Installe kubelet, kubeadm, kubectl
- ✅ Verrouille les versions des packages

### 3. **Rôle `k8s-master`** (sur le master)
- ✅ Initialise le cluster avec kubeadm
- ✅ Configure kubectl
- ✅ Installe le CNI Calico
- ✅ Génère la commande join

### 4. **Rôle `k8s-worker`** (sur les workers)
- ✅ Récupère la commande join
- ✅ Joint le nœud au cluster

### 5. **Rôle `k8s-post-install`** (sur le master)
- ✅ Configure l'autocomplétion kubectl
- ✅ Ajoute des alias utiles (k, kgp, kgs, etc.)
- ✅ Crée des scripts helper (cks-status, cks-reset)
- ✅ Vérifie l'état du cluster

## 🔧 Personnalisation

### Variables configurables

Éditez `ansible/inventory/group_vars/all.yml` :

```yaml
# Version de Kubernetes
kubernetes_version: "1.31"

# CIDR réseau pods
pod_network_cidr: "10.244.0.0/16"

# CIDR réseau services
service_cidr: "10.96.0.0/12"

# Version Calico
calico_version: "v3.26.1"

# Activer l'autocomplétion
enable_kubectl_completion: true
```

### Exécuter des tâches spécifiques

```bash
# Seulement le rôle common
ansible-playbook site.yml --tags common

# Sauter un rôle
ansible-playbook site.yml --skip-tags k8s-post-install

# Mode vérification (dry-run)
ansible-playbook site.yml --check

# Mode verbeux
ansible-playbook site.yml -vvv

# Exécuter sur un seul hôte
ansible-playbook site.yml --limit cks-master
```

## 🛠️ Scripts utiles installés

Après l'exécution, ces scripts sont disponibles sur le master :

### `cks-status`
Affiche l'état complet du cluster :
```bash
cks-status
```

### `cks-reset`
Réinitialise le cluster (pour recommencer à zéro) :
```bash
cks-reset
```

## 🎨 Alias configurés

Automatiquement ajoutés au `.bashrc` du master :

```bash
k           # kubectl
kgp         # kubectl get pods
kgs         # kubectl get svc
kgn         # kubectl get nodes
kdp         # kubectl describe pod
kds         # kubectl describe svc
kdn         # kubectl describe node
export do='--dry-run=client -o yaml'
export now='--grace-period=0 --force'
```

Exemples :
```bash
k get nodes
kgp -A
k run nginx --image=nginx $do
```

## 🧪 Vérification

Après l'exécution du playbook :

```bash
# Se connecter au master
gcloud compute ssh cks-master --zone=us-central1-a

# Vérifier les nœuds
kubectl get nodes
# Résultat attendu :
# NAME         STATUS   ROLES           AGE   VERSION
# cks-master   Ready    control-plane   5m    v1.31.x
# cks-worker   Ready    <none>          2m    v1.31.x

# Vérifier tous les pods système
kubectl get pods -A

# Utiliser le script de vérification
cks-status
```

## 🐛 Dépannage

### Erreur de connexion SSH

```bash
# Vérifier la clé SSH
ls -la ~/.ssh/google_compute_engine

# Tester la connexion manuellement
gcloud compute ssh cks-master --zone=us-central1-a

# Vérifier avec Ansible
ansible all -m ping -i inventory/hosts.ini
```

### Erreur "Host key verification failed"

```bash
# Nettoyer les clés SSH connues
ssh-keygen -R <IP_ADDRESS>

# Ou utiliser l'option dans ansible.cfg (déjà configuré)
host_key_checking = False
```

### Le cluster ne s'initialise pas

```bash
# Se connecter au master
gcloud compute ssh cks-master

# Vérifier les logs kubeadm
sudo journalctl -xeu kubelet

# Réinitialiser et recommencer
sudo kubeadm reset -f
```

### Les pods ne démarrent pas

```bash
# Vérifier containerd
sudo systemctl status containerd

# Vérifier les logs containerd
sudo journalctl -u containerd

# Redémarrer containerd
sudo systemctl restart containerd
```

## 🔄 Réexécuter l'installation

Le playbook est idempotent, vous pouvez le réexécuter sans problème :

```bash
ansible-playbook site.yml -i inventory/hosts.ini
```

Pour forcer une réinstallation complète :

```bash
# Sur chaque nœud (via Ansible ou manuellement)
sudo kubeadm reset -f
sudo rm -rf /etc/kubernetes /etc/cni/net.d /root/.kube
sudo reboot

# Puis réexécuter le playbook
ansible-playbook site.yml -i inventory/hosts.ini
```

## 📚 Ressources

- [Documentation Ansible](https://docs.ansible.com/)
- [Kubernetes avec kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/)
- [Calico Documentation](https://docs.tigera.io/calico/latest/about/)
- [CKS Exam](https://www.cncf.io/certification/cks/)

## 🤝 Contribution

Améliorations bienvenues ! Les points d'amélioration possibles :

- [ ] Support de plusieurs CNI (Flannel, Weave)
- [ ] Installation de metrics-server
- [ ] Installation du Dashboard Kubernetes
- [ ] Support de différentes versions de K8s
- [ ] Playbook de backup/restore

## 📄 Licence

MIT License - Libre d'utilisation pour vos labs et formations.

---

**Bon lab CKS avec Ansible ! 🚀**
