.PHONY: help init plan apply destroy ssh-master ssh-worker setup-cluster clean

# Default region and zone
ZONE ?= us-central1-a

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

init: ## Initialize Terraform
	terraform init

plan: ## Show Terraform execution plan
	terraform plan

apply: ## Apply Terraform configuration
	terraform apply

destroy: ## Destroy all infrastructure
	terraform destroy

validate: ## Validate Terraform configuration
	terraform validate
	terraform fmt -check

format: ## Format Terraform files
	terraform fmt -recursive

ssh-master: ## SSH into master node
	gcloud compute ssh cks-master --zone=$(ZONE)

ssh-worker: ## SSH into worker node
	gcloud compute ssh cks-worker --zone=$(ZONE)

setup-cluster: ## Automatically setup Kubernetes cluster on both nodes
	./setup-cluster.sh $(ZONE)

get-ips: ## Display instance IP addresses
	@terraform output -json | jq -r '.master_external_ip.value, .worker_external_ip.value'

status: ## Show cluster status
	gcloud compute ssh cks-master --zone=$(ZONE) --command="kubectl get nodes; kubectl get pods -A"

stop: ## Stop all instances (save costs)
	gcloud compute instances stop cks-master cks-worker --zone=$(ZONE)

start: ## Start all instances
	gcloud compute instances start cks-master cks-worker --zone=$(ZONE)

clean: ## Clean Terraform files
	rm -rf .terraform .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup

create-tfvars: ## Create terraform.tfvars from example
	cp terraform.tfvars.example terraform.tfvars
	@echo "✓ terraform.tfvars created. Please edit it with your project ID."

ansible-setup: ## Run Ansible playbook to setup Kubernetes cluster
	./run-ansible.sh

ansible-ping: ## Test Ansible connectivity to all hosts
	cd ansible && ansible all -i inventory/hosts.ini -m ping

ansible-run: ## Run Ansible playbook manually
	cd ansible && ansible-playbook -i inventory/hosts.ini site.yml

ansible-check: ## Run Ansible in check mode (dry-run)
	cd ansible && ansible-playbook -i inventory/hosts.ini site.yml --check

ansible-install-deps: ## Install Ansible Galaxy dependencies
	cd ansible && ansible-galaxy collection install -r requirements.yml
