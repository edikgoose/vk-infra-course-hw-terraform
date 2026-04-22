variable "project_id" {
  description = "VK Cloud project ID"
  type        = string
  default     = "284a043ae552429191ecc2624d094d04"
}

variable "username" {
  description = "VK Cloud username (email)"
  type        = string
  default     = "edikgoose@gmail.com"
}

variable "password" {
  description = "VK Cloud password"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "VK Cloud region"
  type        = string
  default     = "RegionOne"
}

variable "availability_zone" {
  description = "Availability zone for VMs and load balancer"
  type        = string
  default     = "GZ1"
}

variable "vm_count" {
  description = "Number of virtual machines and ports to create"
  type        = number
  default     = 2
}

variable "image_os_distro" {
  description = "OS distro property for image lookup (mcs_os_distro)"
  type        = string
  default     = "ubuntu"
}

variable "image_os_version" {
  description = "OS version property for image lookup (mcs_os_version)"
  type        = string
  default     = "22.04"
}

variable "flavor_name" {
  description = "Compute flavor for VMs"
  type        = string
  default     = "Basic-1-2-20"
}

variable "volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 10
}

variable "volume_type" {
  description = "Root volume type"
  type        = string
  default     = "ceph-ssd"
}

variable "external_network_name" {
  description = "Name of the external (internet) network"
  type        = string
  default     = "internet"
}

variable "private_network_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
  default     = "192.168.100.0/24"
}

variable "prefix" {
  description = "Prefix for naming all created resources"
  type        = string
  default     = "test"
}
