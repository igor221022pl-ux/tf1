#!/bin/bash
# Setup user 'tips' with SSH keys and sudo access
# This script ensures the tips user is properly configured

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

check_root

USER_NAME="tips"
SSH_DIR="/home/${USER_NAME}/.ssh"
AUTHORIZED_KEYS="${SSH_DIR}/authorized_keys"

log_info "Setting up user '${USER_NAME}'..."

# Create user if it doesn't exist
if ! id "${USER_NAME}" &>/dev/null; then
    log_info "Creating user '${USER_NAME}'..."
    useradd -m -s /bin/bash "${USER_NAME}"
    log_info "User '${USER_NAME}' created"
else
    log_info "User '${USER_NAME}' already exists"
fi

# Add user to sudo group
if ! groups "${USER_NAME}" | grep -q sudo; then
    log_info "Adding '${USER_NAME}' to sudo group..."
    usermod -aG sudo "${USER_NAME}"
fi

# Configure sudo without password
log_info "Configuring sudo access for '${USER_NAME}'..."
SUDOERS_FILE="/etc/sudoers.d/${USER_NAME}"
echo "${USER_NAME} ALL=(ALL) NOPASSWD:ALL" | tee "${SUDOERS_FILE}"
chmod 0440 "${SUDOERS_FILE}"

# Create .ssh directory
log_info "Setting up SSH directory..."
mkdir -p "${SSH_DIR}"
chmod 700 "${SSH_DIR}"
chown -R "${USER_NAME}:${USER_NAME}" "${SSH_DIR}"

# If SSH public key is provided via environment variable
if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
    log_info "Adding SSH public key to authorized_keys..."
    echo "${SSH_PUBLIC_KEY}" >> "${AUTHORIZED_KEYS}"
    chmod 600 "${AUTHORIZED_KEYS}"
    chown "${USER_NAME}:${USER_NAME}" "${AUTHORIZED_KEYS}"
    log_info "SSH public key added"
else
    log_warn "SSH_PUBLIC_KEY environment variable not set"
    log_warn "You may need to manually add SSH keys to ${AUTHORIZED_KEYS}"
fi

# Ensure authorized_keys file exists with correct permissions
if [ -f "${AUTHORIZED_KEYS}" ]; then
    chmod 600 "${AUTHORIZED_KEYS}"
    chown "${USER_NAME}:${USER_NAME}" "${AUTHORIZED_KEYS}"
fi

log_info "User '${USER_NAME}' setup completed!"
log_info ""
log_info "SSH directory: ${SSH_DIR}"
log_info "Authorized keys: ${AUTHORIZED_KEYS}"

