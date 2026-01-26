#!/bin/bash
# Quick setup script for CKS lab cluster
# This script helps automate the cluster setup process

set -e

echo "==================================================================="
echo "  CKS Lab Cluster Setup Helper"
echo "==================================================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get zone from terraform output or use default
ZONE=${1:-us-central1-a}

echo -e "${YELLOW}Step 1: Setting up Master Node${NC}"
echo "Connecting to cks-master and running installation script..."
echo ""

gcloud compute ssh cks-master --zone=$ZONE --command="
    echo '>>> Running master installation script...'
    sudo bash -c 'curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_master.sh | bash'
"

echo ""
echo -e "${GREEN}✓ Master node setup completed!${NC}"
echo ""
echo -e "${YELLOW}Step 2: Getting join command from master${NC}"

# Get the join command
JOIN_COMMAND=$(gcloud compute ssh cks-master --zone=$ZONE --command="
    sudo kubeadm token create --print-join-command
")

echo ""
echo -e "${GREEN}Join command retrieved:${NC}"
echo "$JOIN_COMMAND"
echo ""

echo -e "${YELLOW}Step 3: Setting up Worker Node${NC}"
echo "Connecting to cks-worker and running installation script..."
echo ""

gcloud compute ssh cks-worker --zone=$ZONE --command="
    echo '>>> Running worker installation script...'
    sudo bash -c 'curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_worker.sh | bash'
    echo '>>> Joining the cluster...'
    sudo $JOIN_COMMAND
"

echo ""
echo -e "${GREEN}✓ Worker node setup completed!${NC}"
echo ""

echo -e "${YELLOW}Step 4: Verifying cluster status${NC}"
sleep 10  # Wait for node to be ready

gcloud compute ssh cks-master --zone=$ZONE --command="
    kubectl get nodes
    echo ''
    kubectl get pods -A
"

echo ""
echo -e "${GREEN}==================================================================="
echo -e "  ✓ CKS Lab Cluster Setup Complete!"
echo -e "===================================================================${NC}"
echo ""
echo "To access your cluster:"
echo "  gcloud compute ssh cks-master --zone=$ZONE"
echo ""
echo "Useful commands:"
echo "  kubectl get nodes"
echo "  kubectl get pods -A"
echo "  kubectl cluster-info"
echo ""
