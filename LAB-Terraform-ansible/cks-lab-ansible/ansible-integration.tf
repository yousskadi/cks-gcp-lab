# Generate Ansible inventory from Terraform
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tpl", {
    master_ip   = google_compute_instance.cks_master.network_interface[0].access_config[0].nat_ip
    worker_ip   = google_compute_instance.cks_worker.network_interface[0].access_config[0].nat_ip
    ansible_user = var.ansible_user
  })
  filename = "${path.module}/ansible/inventory/hosts.ini"

  depends_on = [
    google_compute_instance.cks_master,
    google_compute_instance.cks_worker
  ]
}

# Generate helper script to run Ansible
resource "local_file" "ansible_run_script" {
  content = <<-EOF
    #!/bin/bash
    # Automated script to run Ansible playbook
    set -e

    echo "==================================="
    echo "  Running Ansible Playbook"
    echo "==================================="
    echo ""

    # Wait for instances to be ready
    echo "Waiting for instances to be ready..."
    sleep 30

    # Check SSH connectivity
    echo "Testing SSH connectivity..."
    gcloud compute ssh cks-master --zone=${var.zone} --command="echo 'Master is ready'" || exit 1
    gcloud compute ssh cks-worker --zone=${var.zone} --command="echo 'Worker is ready'" || exit 1

    # Run Ansible
    cd ansible
    echo ""
    echo "Running Ansible playbook..."
    ansible-playbook -i inventory/hosts.ini site.yml

    echo ""
    echo "==================================="
    echo "  ✓ Cluster Setup Complete!"
    echo "==================================="
    echo ""
    echo "To access the cluster:"
    echo "  gcloud compute ssh cks-master --zone=${var.zone}"
    echo ""
    echo "Useful commands:"
    echo "  cks-status  # Check cluster status"
    echo "  k get nodes # List nodes"
    echo ""
  EOF
  filename = "${path.module}/run-ansible.sh"
  file_permission = "0755"

  depends_on = [local_file.ansible_inventory]
}

# Generate SSH config helper
resource "local_file" "ssh_config" {
  content = <<-EOF
    # SSH Config for CKS Lab
    # Add this to your ~/.ssh/config or use directly

    Host cks-master
        HostName ${google_compute_instance.cks_master.network_interface[0].access_config[0].nat_ip}
        User ${var.ansible_user}
        StrictHostKeyChecking no
        UserKnownHostsFile /dev/null
        IdentityFile ~/.ssh/google_compute_engine

    Host cks-worker
        HostName ${google_compute_instance.cks_worker.network_interface[0].access_config[0].nat_ip}
        User ${var.ansible_user}
        StrictHostKeyChecking no
        UserKnownHostsFile /dev/null
        IdentityFile ~/.ssh/google_compute_engine
  EOF
  filename = "${path.module}/ssh-config"
  file_permission = "0644"
}
