#!/bin/bash
# Common functions for Kubernetes installation scripts

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root"
        exit 1
    fi
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Wait for cloud-init to complete
wait_for_cloud_init() {
    log_info "Waiting for cloud-init to complete..."
    while [ ! -f /var/log/cloud-init-complete.log ]; do
        sleep 2
    done
    log_info "Cloud-init completed"
}

# Disable swap
disable_swap() {
    log_info "Disabling swap..."
    swapoff -a
    sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab
    log_info "Swap disabled"
}

# Load required kernel modules
load_kernel_modules() {
    log_info "Loading required kernel modules..."
    cat <<EOF | tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

    modprobe overlay
    modprobe br_netfilter

    # Configure sysctl parameters
    cat <<EOF | tee /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

    sysctl --system
    log_info "Kernel modules loaded and sysctl configured"
}

# Install container runtime (containerd)
install_containerd() {
    if command_exists containerd; then
        log_info "containerd is already installed"
        return
    fi

    log_info "Installing containerd..."
    
    # Install containerd
    apt-get update
    apt-get install -y containerd

    # Configure containerd
    mkdir -p /etc/containerd
    containerd config default | tee /etc/containerd/config.toml >/dev/null 2>&1 || true
    
    # Enable systemd cgroup driver
    sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml

    # Restart containerd
    systemctl restart containerd
    systemctl enable containerd

    log_info "containerd installed and configured"
}

# Install Kubernetes components
install_k8s_components() {
    if command_exists kubeadm && command_exists kubelet && command_exists kubectl; then
        log_info "Kubernetes components are already installed"
        return
    fi

    log_info "Installing Kubernetes components..."

    # Add Kubernetes repository
    apt-get update
    apt-get install -y apt-transport-https ca-certificates curl gpg

    curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

    echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | tee /etc/apt/sources.list.d/kubernetes.list

    # Install kubelet, kubeadm, kubectl
    apt-get update
    apt-get install -y kubelet kubeadm kubectl
    apt-mark hold kubelet kubeadm kubectl

    log_info "Kubernetes components installed"
}

# Main installation function
main_install() {
    log_info "Starting Kubernetes installation..."
    
    check_root
    wait_for_cloud_init
    disable_swap
    load_kernel_modules
    install_containerd
    install_k8s_components
    
    log_info "Kubernetes installation completed successfully!"
    log_info "Next steps:"
    log_info "  - On control plane: Run init-control-plane.sh"
    log_info "  - On worker nodes: Run join-worker.sh with join token"
}

