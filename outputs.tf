output "master_instance_name" {
  description = "Name of the master instance"
  value       = google_compute_instance.cks_master.name
}

output "master_external_ip" {
  description = "External IP address of the master node"
  value       = google_compute_instance.cks_master.network_interface[0].access_config[0].nat_ip
}

output "master_internal_ip" {
  description = "Internal IP address of the master node"
  value       = google_compute_instance.cks_master.network_interface[0].network_ip
}

output "worker_instance_name" {
  description = "Name of the worker instance"
  value       = google_compute_instance.cks_worker.name
}

output "worker_external_ip" {
  description = "External IP address of the worker node"
  value       = google_compute_instance.cks_worker.network_interface[0].access_config[0].nat_ip
}

output "worker_internal_ip" {
  description = "Internal IP address of the worker node"
  value       = google_compute_instance.cks_worker.network_interface[0].network_ip
}

output "ssh_commands" {
  description = "SSH commands to connect to instances"
  value = {
    master = "gcloud compute ssh cks-master --zone=${var.zone}"
    worker = "gcloud compute ssh cks-worker --zone=${var.zone}"
  }
}

output "setup_instructions" {
  description = "Commands to run for cluster setup"
  value = {
    master = "sudo -i && bash <(curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_master.sh)"
    worker = "sudo -i && bash <(curl -s https://raw.githubusercontent.com/killer-sh/cks-course-environment/master/cluster-setup/latest/install_worker.sh)"
  }
}
