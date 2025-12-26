variable "proxmox_api_url" {
  description = "Proxmox API URL (e.g., https://proxmox.example.com:8006/api2/json)"
  type        = string
}

variable "proxmox_api_token_id" {
  description = "Proxmox API Token ID"
  type        = string
  sensitive   = true
}

variable "proxmox_api_token_secret" {
  description = "Proxmox API Token Secret"
  type        = string
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Allow insecure TLS connections to Proxmox"
  type        = bool
  default     = false
}

variable "proxmox_node" {
  description = "Proxmox node name where VMs will be created"
  type        = string
}

variable "proxmox_storage" {
  description = "Proxmox storage name for VM disks"
  type        = string
  default     = "local-lvm"
}

variable "vm_network_bridge" {
  description = "Network bridge interface for VMs (e.g., vmbr0)"
  type        = string
  default     = "vmbr0"
}

variable "ssh_public_key" {
  description = "SSH public key for user 'tips'"
  type        = string
}

variable "vm_template" {
  description = "VM template name for Ubuntu 24.04 LTS"
  type        = string
  default     = "ubuntu-24.04-cloudinit"
}

variable "vm_domain" {
  description = "Domain name for VMs"
  type        = string
  default     = "homelab.local"
}

variable "control_plane_name" {
  description = "Name for control plane VM"
  type        = string
  default     = "k8s-control-plane"
}

variable "worker_node_names" {
  description = "Names for worker node VMs"
  type        = list(string)
  default     = ["k8s-worker-1", "k8s-worker-2"]
}

