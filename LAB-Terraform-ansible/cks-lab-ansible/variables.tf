variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region (US location)"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP Zone within the region"
  type        = string
  default     = "us-central1-a"
}

variable "machine_type" {
  description = "Machine type for the instances"
  type        = string
  default     = "e2-medium"
}

variable "image" {
  description = "OS Image for the instances"
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2404-noble-amd64-v20250530"
}

variable "boot_disk_size" {
  description = "Boot disk size in GB"
  type        = number
  default     = 50
}

variable "ansible_user" {
  description = "SSH user for Ansible connections (usually your GCP username)"
  type        = string
  default     = ""
}
