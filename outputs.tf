output "control_plane_ip" {
  description = "IP address of the control plane VM"
  value       = proxmox_virtual_environment_vm.control_plane.ipv4_addresses[0][0]
}

output "worker_node_ips" {
  description = "IP addresses of worker node VMs"
  value = {
    for idx, worker in proxmox_virtual_environment_vm.worker_nodes : worker.name => worker.ipv4_addresses[0][0]
  }
}

output "control_plane_ssh_command" {
  description = "SSH command to connect to control plane"
  value       = "ssh tips@${proxmox_virtual_environment_vm.control_plane.ipv4_addresses[0][0]}"
}

output "worker_node_ssh_commands" {
  description = "SSH commands to connect to worker nodes"
  value = {
    for idx, worker in proxmox_virtual_environment_vm.worker_nodes : worker.name => "ssh tips@${worker.ipv4_addresses[0][0]}"
  }
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file on control plane"
  value       = "/home/tips/.kube/config"
}

output "kubeconfig_download_command" {
  description = "Command to download kubeconfig from control plane"
  value       = "scp tips@${proxmox_virtual_environment_vm.control_plane.ipv4_addresses[0][0]}:~/.kube/config ./kubeconfig"
}

