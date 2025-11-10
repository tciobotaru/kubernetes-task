terraform {
  required_version = ">= 1.3.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.zone
  deletion_protection = false

  remove_default_node_pool = true
  initial_node_count       = 1

  network    = var.network
  subnetwork = var.subnetwork
}

resource "google_container_node_pool" "arm_pool" {
  name     = "${var.cluster_name}-arm"
  cluster  = google_container_cluster.primary.name
  location = google_container_cluster.primary.location

  # ARM64 node config
  node_config {
    machine_type = var.arm_machine_type    
    labels = {
      arch = "arm64"
    }
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]
  }

  # Start with ONE NODE ONLY
  initial_node_count = var.arm_node_count  

  autoscaling {
    min_node_count = var.arm_min_node_count 

    max_node_count = var.arm_max_node_count 
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}

output "cluster_name" {
  value = google_container_cluster.primary.name
}

output "cluster_location" {
  value = google_container_cluster.primary.location
}

