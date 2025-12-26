#!/bin/bash
# Initialize Kubernetes control plane
# This script should be run on the control plane node after install-k8s.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

check_root

# Get control plane IP
CONTROL_PLANE_IP=$(hostname -I | awk '{print $1}')
POD_CIDR=${POD_CIDR:-"10.244.0.0/16"}

log_info "Initializing Kubernetes control plane..."
log_info "Control plane IP: ${CONTROL_PLANE_IP}"
log_info "Pod CIDR: ${POD_CIDR}"

# Initialize cluster
kubeadm init \
    --pod-network-cidr=${POD_CIDR} \
    --apiserver-advertise-address=${CONTROL_PLANE_IP} \
    --control-plane-endpoint=${CONTROL_PLANE_IP}

# Configure kubectl for root
mkdir -p /root/.kube
cp -i /etc/kubernetes/admin.conf /root/.kube/config
chown root:root /root/.kube/config

# Configure kubectl for tips user
if id "tips" &>/dev/null; then
    log_info "Configuring kubectl for user 'tips'..."
    mkdir -p /home/tips/.kube
    cp -i /etc/kubernetes/admin.conf /home/tips/.kube/config
    chown -R tips:tips /home/tips/.kube
    log_info "kubectl configured for user 'tips'"
fi

# Install CNI plugin (Calico)
log_info "Installing Calico CNI plugin..."
kubectl --kubeconfig=/etc/kubernetes/admin.conf apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.0/manifests/calico.yaml

# Get join command
JOIN_TOKEN=$(kubeadm token create --print-join-command)
JOIN_COMMAND_FILE="/root/k8s-join-command.sh"

log_info "Saving join command to ${JOIN_COMMAND_FILE}..."
echo "#!/bin/bash" > ${JOIN_COMMAND_FILE}
echo "# Run this command on worker nodes to join the cluster" >> ${JOIN_COMMAND_FILE}
echo "${JOIN_TOKEN}" >> ${JOIN_COMMAND_FILE}
chmod +x ${JOIN_COMMAND_FILE}

# Also save for tips user
if id "tips" &>/dev/null; then
    cp ${JOIN_COMMAND_FILE} /home/tips/k8s-join-command.sh
    chown tips:tips /home/tips/k8s-join-command.sh
fi

log_info "Control plane initialized successfully!"
log_info ""
log_info "To join worker nodes, run the following command on each worker:"
log_info "${JOIN_TOKEN}"
log_info ""
log_info "Join command saved to: ${JOIN_COMMAND_FILE}"
log_info ""
log_info "To use kubectl as non-root user (tips), run:"
log_info "  export KUBECONFIG=/home/tips/.kube/config"
log_info ""
log_info "Check cluster status with:"
log_info "  kubectl get nodes"

