# 🚀 Quick Start Guide - CKS Lab

Guide de démarrage rapide pour déployer votre lab CKS en quelques minutes.

## ⏱️ Temps estimé : 15 minutes

## 📋 Prérequis (5 min)

```bash
# 1. Vérifier gcloud
gcloud version

# 2. Installer Terraform (si pas déjà fait)
# Ubuntu/Debian
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# macOS
brew install terraform

# 3. Installer Ansible
# Ubuntu/Debian
sudo apt update && sudo apt install ansible

# macOS
brew install ansible

# 4. Vérifier les installations
terraform version
ansible --version
```

## 🎯 Déploiement (10 min)

### Étape 1 : Configuration (2 min)

```bash
# Cloner le repo
git clone <votre-repo>
cd cks-lab-gcp

# Se connecter à GCP
gcloud auth login
gcloud auth application-default login

# Créer le fichier de configuration
cp terraform.tfvars.example terraform.tfvars

# Obtenir votre username GCP
USERNAME=$(gcloud config get-value account | cut -d'@' -f1)
echo "Votre username: $USERNAME"

# Éditer terraform.tfvars
cat > terraform.tfvars << EOF
project_id   = "VOTRE-PROJECT-ID"
region       = "us-central1"
zone         = "us-central1-a"
ansible_user = "$USERNAME"
EOF
```

### Étape 2 : Déploiement infrastructure (3 min)

```bash
# Initialiser Terraform
terraform init

# Déployer les VMs
terraform apply -auto-approve
```

### Étape 3 : Installation Kubernetes (5 min)

```bash
# Installer les dépendances Ansible
cd ansible
ansible-galaxy collection install -r requirements.yml
cd ..

# Installer Kubernetes automatiquement
./run-ansible.sh
```

## ✅ Vérification (1 min)

```bash
# Se connecter au master
gcloud compute ssh cks-master --zone=us-central1-a

# Vérifier le cluster
kubectl get nodes
kubectl get pods -A
cks-status

# Tester un pod
kubectl run nginx --image=nginx
kubectl get pods
```

## 🎉 C'est prêt !

Votre cluster Kubernetes est maintenant opérationnel pour la préparation CKS.

### Commandes utiles

```bash
# Se connecter
gcloud compute ssh cks-master --zone=us-central1-a

# Voir le statut
cks-status

# Alias kubectl
k get nodes
kgp -A

# Arrêter les VMs (économiser)
gcloud compute instances stop cks-master cks-worker --zone=us-central1-a

# Redémarrer
gcloud compute instances start cks-master cks-worker --zone=us-central1-a

# Détruire tout
terraform destroy -auto-approve
```

## 🆘 Problèmes courants

### "Permission denied" sur Ansible

```bash
# Vérifier les clés SSH
gcloud compute config-ssh
ls -la ~/.ssh/google_compute_engine

# Tester manuellement
gcloud compute ssh cks-master --zone=us-central1-a
```

### Le cluster ne démarre pas

```bash
# Voir les logs
gcloud compute ssh cks-master --zone=us-central1-a
sudo journalctl -xeu kubelet

# Relancer Ansible
cd ansible
ansible-playbook site.yml -i inventory/hosts.ini
```

### Erreur Terraform "project_id required"

```bash
# Vérifier que terraform.tfvars contient bien votre project_id
cat terraform.tfvars

# Ou définir la variable
export TF_VAR_project_id="votre-project-id"
```

## 📚 Prochaines étapes

1. Suivre le cours CKS
2. Pratiquer les labs de sécurité
3. Consulter le [README.md](README.md) complet pour plus de détails
4. Consulter [ansible/README.md](ansible/README.md) pour la documentation Ansible

## 💰 N'oubliez pas !

```bash
# Arrêter les VMs quand vous ne les utilisez pas
gcloud compute instances stop cks-master cks-worker --zone=us-central1-a

# Ou détruire complètement
terraform destroy
```

---

**Bon courage pour la certification CKS ! 🎓**
