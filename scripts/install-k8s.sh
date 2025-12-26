#!/bin/bash
# Install Kubernetes components on Ubuntu 24.04 LTS
# This script installs containerd, kubeadm, kubelet, and kubectl

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

main_install

