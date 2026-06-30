#!/usr/bin/env bash

set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

###############################################################################
# Load libraries
###############################################################################

for file in \
    logging \
    helpers \
    apt \
    github \
    devtools \
    docker \
    kubernetes \
    aws \
    shell \
    fonts \
    aliases \
    verify
do
    source "${ROOT_DIR}/lib/${file}.sh"
done

    
install_container_stack() {

    install_docker

    install_docker_compose

}

###############################################################################
# Main
###############################################################################

main() {

    banner

    check_os
    check_network
    check_sudo

    backup_existing_files

    apt_update

    install_base_packages

    install_devtools

    install_docker
    install_docker_compose
    install_aws_stack
    install_kubernetes_stack

    install_shell_stack
    install_fonts
    install_shell

    verify_installation

    success "=================================="
    success " Bootstrap completed successfully "
    success "=================================="

    success ""

    success "Bootstrap completed successfully."

}

install_shell() {

    info "Configuring shell..."

    local bashrc="$HOME/.bashrc"

    backup "$bashrc"

    cat >> "$bashrc" <<'EOF'

# ================================
# DevOps Bootstrap Enhancements
# ================================

# Starship
eval "$(starship init bash)"

# Zoxide
eval "$(zoxide init bash)"

# Atuin
eval "$(atuin init bash)"

# FZF
[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# Ble.sh
[[ -f ~/.local/share/blesh/ble.sh ]] && source ~/.local/share/blesh/ble.sh

# Better history
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

EOF

    install_aliases

}