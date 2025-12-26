#!/bin/bash
# Join worker node to Kubernetes cluster
# Usage: ./join-worker.sh <join-command-from-control-plane>
# Example: ./join-worker.sh "kubeadm join 192.168.1.100:6443 --token abc123..."

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

check_root

if [ $# -eq 0 ]; then
    log_error "Usage: $0 <kubeadm-join-command>"
    log_error "Example: $0 'kubeadm join 192.168.1.100:6443 --token abc123...'"
    exit 1
fi

JOIN_COMMAND="$1"

log_info "Joining worker node to Kubernetes cluster..."
log_info "Join command: ${JOIN_COMMAND}"

# Execute join command
eval "${JOIN_COMMAND}"

log_info "Worker node joined successfully!"
log_info ""
log_info "You can verify the node status from the control plane with:"
log_info "  kubectl get nodes"

