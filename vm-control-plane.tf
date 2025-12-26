locals {
  control_plane_hostname = "${var.control_plane_name}.${var.vm_domain}"
  control_plane_cloud_init = templatefile("${path.module}/templates/cloud-init.yaml", {
    ssh_public_key = var.ssh_public_key
    hostname       = local.control_plane_hostname
  })
}

resource "proxmox_virtual_environment_file" "cloud_init_control_plane" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.proxmox_node

  source_raw {
    data = local.control_plane_cloud_init
    file_name = "cloud-init-${var.control_plane_name}.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "control_plane" {
  name        = var.control_plane_name
  description = "Kubernetes Control Plane Node"
  node_name   = var.proxmox_node
  tags        = ["k8s", "control-plane", "homelab1"]

  agent {
    enabled = true
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 8192
  }

  disk {
    datastore_id = var.proxmox_storage
    file_id      = var.vm_template
    interface    = "scsi0"
    size         = 40
    file_format  = "raw"
  }

  network_device {
    bridge = var.vm_network_bridge
  }

  operating_system {
    type = "l26"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_init_control_plane.id
  }

  lifecycle {
    ignore_changes = [
      disk[0].file_id,
    ]
  }
}

