# HomeLab1 - Kubernetes Cluster on Proxmox

HomeLab1 is a Home Laboratory project for building a testing environment with Kubernetes cluster deployed on Proxmox using OpenTofu.

## Project Overview

This project automates the creation of a Kubernetes cluster with:
- **1 Control Plane node** (k8s-control-plane)
- **2 Worker nodes** (k8s-worker-1, k8s-worker-2)

Each VM is configured with:
- 2 CPUs
- 8GB RAM
- 40GB disk
- Ubuntu 24.04 LTS

## Prerequisites

1. **Proxmox VE** installed and accessible
2. **OpenTofu** (or Terraform) installed
3. **Ubuntu 24.04 LTS cloud-init template** in Proxmox
4. **Proxmox API Token** with appropriate permissions
5. **SSH public key** for user `tips`

## Project Structure

```
tf1/
├── main.tf                    # Proxmox provider configuration
├── variables.tf               # Project variables
├── outputs.tf                 # Project outputs
├── vm-control-plane.tf        # Control plane VM resource
├── vm-worker-nodes.tf         # Worker nodes VM resources
├── templates/
│   └── cloud-init.yaml        # Cloud-init configuration template
├── scripts/
│   ├── common.sh              # Common functions
│   ├── install-k8s.sh         # Kubernetes installation script
│   ├── init-control-plane.sh  # Control plane initialization
│   ├── join-worker.sh         # Worker node join script
│   └── setup-user-tips.sh     # User setup script
└── README.md                  # This file
```

## Setup Instructions

### 1. Prepare Proxmox

Ensure you have:
- A Proxmox node running
- Ubuntu 24.04 LTS cloud-init template (named `ubuntu-24.04-cloudinit` by default)
- Storage configured for VM disks
- Network bridge (default: `vmbr0`)

### 2. Create Proxmox API Token

1. In Proxmox web UI, go to **Datacenter** → **Permissions** → **API Tokens**
2. Create a new token with appropriate permissions
3. Note the Token ID and Secret

### 3. Configure Variables

Create a `terraform.tfvars` file (or use environment variables):

```hcl
proxmox_api_url         = "https://proxmox.example.com:8006/api2/json"
proxmox_api_token_id    = "user@pam!token-name"
proxmox_api_token_secret = "your-secret-here"
proxmox_node            = "pve"
proxmox_storage         = "local-lvm"
vm_network_bridge       = "vmbr0"
ssh_public_key          = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQ..."
vm_template             = "ubuntu-24.04-cloudinit"
```

### 4. Initialize and Apply

```bash
# Initialize OpenTofu
tofu init

# Review the plan
tofu plan

# Apply the configuration
tofu apply
```

### 5. Wait for VM Provisioning

After applying, wait for:
- VMs to be created and started
- Cloud-init to complete (check `/var/log/cloud-init-complete.log` on VMs)
- SSH access to be available

### 6. Install Kubernetes

#### On all nodes (control plane and workers):

```bash
# Copy scripts to each VM
scp scripts/*.sh tips@<vm-ip>:~/

# SSH into the VM
ssh tips@<vm-ip>

# Run installation (as root or with sudo)
sudo ./install-k8s.sh
```

#### On control plane only:

```bash
# SSH into control plane
ssh tips@<control-plane-ip>

# Initialize the cluster
sudo ./init-control-plane.sh

# Note the join command from the output
# Or retrieve it from /root/k8s-join-command.sh
```

#### On each worker node:

```bash
# SSH into worker node
ssh tips@<worker-ip>

# Join the cluster (use the join command from control plane)
sudo ./join-worker.sh "kubeadm join <control-plane-ip>:6443 --token <token> ..."
```

### 7. Verify Cluster

From control plane (as user `tips`):

```bash
export KUBECONFIG=/home/tips/.kube/config
kubectl get nodes
```

All nodes should show as `Ready` after a few minutes.

## Scripts Description

### `install-k8s.sh`
Installs Kubernetes components (containerd, kubeadm, kubelet, kubectl) on Ubuntu 24.04 LTS.

### `init-control-plane.sh`
Initializes the Kubernetes control plane and installs Calico CNI plugin.

### `join-worker.sh`
Joins a worker node to the existing Kubernetes cluster.

### `setup-user-tips.sh`
Configures the `tips` user with SSH keys and sudo access (usually handled by cloud-init).

### `common.sh`
Common functions used by other scripts (logging, checks, etc.).

## Outputs

After applying the configuration, you can get:

```bash
# Control plane IP
tofu output control_plane_ip

# Worker node IPs
tofu output worker_node_ips

# SSH commands
tofu output control_plane_ssh_command
tofu output worker_node_ssh_commands

# Kubeconfig download command
tofu output kubeconfig_download_command
```

## User Configuration

All VMs are configured with:
- User: `tips`
- SSH access: via provided public key
- Sudo: passwordless sudo access
- Kubernetes: kubectl configured for `tips` user

## Network Configuration

- VMs use DHCP by default
- Network bridge: configurable via `vm_network_bridge` variable
- Pod network CIDR: `10.244.0.0/16` (Calico default)

## Troubleshooting

### VM not starting
- Check Proxmox logs
- Verify template exists
- Check storage availability

### Cloud-init not completing
- Check `/var/log/cloud-init.log` on VM
- Verify network connectivity
- Check cloud-init configuration

### Kubernetes installation fails
- Ensure swap is disabled
- Check kernel modules are loaded
- Verify network connectivity to Kubernetes repositories

### Worker nodes not joining
- Verify join token is valid (tokens expire after 24 hours)
- Check network connectivity between nodes
- Ensure firewall allows port 6443

### kubectl not working
- Verify kubeconfig path: `~/.kube/config`
- Check file permissions
- Ensure cluster is initialized

## Customization

### Change VM resources
Edit `vm-control-plane.tf` and `vm-worker-nodes.tf`:
- CPU: `cpu.cores`
- Memory: `memory.dedicated` (in MB)
- Disk: `disk.size` (in GB)

### Change Kubernetes version
Edit `scripts/common.sh`:
- Update Kubernetes repository URL
- Change version in `apt-get install` command

### Change Pod network CIDR
Edit `scripts/init-control-plane.sh`:
- Set `POD_CIDR` environment variable before running

## Cleanup

To destroy all resources:

```bash
tofu destroy
```

**Warning**: This will delete all VMs and associated resources.

## Notes

- This is an OpenTofu project (compatible with Terraform)
- VMs are created from a cloud-init template
- Kubernetes uses Calico as the CNI plugin
- All scripts require root/sudo access
- SSH keys are configured via cloud-init

## License

This project is for educational and testing purposes.

