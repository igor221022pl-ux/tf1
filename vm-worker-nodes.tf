locals {
  worker_cloud_init = {
    for name in var.worker_node_names : name => templatefile("${path.module}/templates/cloud-init.yaml", {
      ssh_public_key = var.ssh_public_key
      hostname       = "${name}.${var.vm_domain}"
    })
  }
}

resource "proxmox_virtual_environment_file" "cloud_init_worker" {
  for_each = toset(var.worker_node_names)

  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.proxmox_node

  source_raw {
    data     = local.worker_cloud_init[each.value]
    file_name = "cloud-init-${each.value}.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "worker_nodes" {
  for_each = toset(var.worker_node_names)

  name        = each.value
  description = "Kubernetes Worker Node - ${each.value}"
  node_name   = var.proxmox_node
  tags        = ["k8s", "worker", "homelab1"]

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

    user_data_file_id = proxmox_virtual_environment_file.cloud_init_worker[each.key].id
  }

  lifecycle {
    ignore_changes = [
      disk[0].file_id,
    ]
  }
}

