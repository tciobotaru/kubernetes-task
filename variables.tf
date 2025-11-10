variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west4"
}

variable "zone" {
  type    = string
  default = "europe-west4-a"
}

variable "cluster_name" {
  type    = string
  default = "petclinic-toma"
}

variable "location" {
  type    = string
  default = "europe-west4"
}

variable "network" {
  type    = string
  default = "default"
}

variable "subnetwork" {
  type    = string
  default = null
}

# ARM Node Pool
variable "create_arm_pool" {
  type    = bool
  default = true
}

variable "arm_machine_type" {
  type    = string
  default = "t2a-standard-1"
}

variable "arm_node_count" {
  type    = number
  default = 1
}

variable "arm_min_node_count" {
  type    = number
  default = 1
}

variable "arm_max_node_count" {
  type    = number
  default = 1
}

# Optional AMD pool
variable "create_amd_pool" {
  type    = bool
  default = false
}
