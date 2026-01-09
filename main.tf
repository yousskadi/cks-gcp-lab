terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Master Node
resource "google_compute_instance" "cks_master" {
  name         = "cks-master"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.image
      size  = var.boot_disk_size
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {
      // Ephemeral public IP
    }
  }

  metadata = {
    startup-script = <<-EOF
      #!/bin/bash
      # The actual cluster setup will be run manually after instance creation
      echo "CKS Master Node - Ready for manual setup"
    EOF
  }

  tags = ["cks-cluster", "cks-master"]

  labels = {
    environment = "cks-lab"
    role        = "master"
  }
}

# Worker Node
resource "google_compute_instance" "cks_worker" {
  name         = "cks-worker"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = var.image
      size  = var.boot_disk_size
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {
      // Ephemeral public IP
    }
  }

  metadata = {
    startup-script = <<-EOF
      #!/bin/bash
      # The actual cluster setup will be run manually after instance creation
      echo "CKS Worker Node - Ready for manual setup"
    EOF
  }

  tags = ["cks-cluster", "cks-worker"]

  labels = {
    environment = "cks-lab"
    role        = "worker"
  }
}

# Firewall rule for Kubernetes API Server
resource "google_compute_firewall" "k8s_api" {
  name    = "cks-allow-k8s-api"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["6443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["cks-master"]
}

# Firewall rule for NodePort Services
resource "google_compute_firewall" "k8s_nodeport" {
  name    = "cks-allow-nodeport"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["30000-32767"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["cks-cluster"]
}

# Firewall rule for inter-node communication
resource "google_compute_firewall" "k8s_internal" {
  name    = "cks-allow-internal"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_tags = ["cks-cluster"]
  target_tags = ["cks-cluster"]
}
