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

    # Idempotency: never append the block twice. Duplicate init lines stack
    # prompt hooks on every re-run and are a classic cause of shell lag.
    if grep -q "DevOps Bootstrap Enhancements" "$bashrc" 2>/dev/null; then
        success "Shell enhancements already configured."
        install_aliases
        return
    fi

    backup "$bashrc"

    cat >> "$bashrc" <<'EOF'

# ================================
# DevOps Bootstrap Enhancements
# ================================

# Ble.sh — MUST load first (autosuggestions + syntax highlighting).
# Load detached here; ble-attach runs at the very end of this block.
[[ $- == *i* && -f ~/.local/share/blesh/ble.sh ]] && \
    source ~/.local/share/blesh/ble.sh --attach=none

# Starship prompt
command -v starship >/dev/null && eval "$(starship init bash)"

# Zoxide (smart cd)
command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# Atuin (searchable history) — keep the normal Up arrow, use Ctrl-R for atuin
command -v atuin >/dev/null && eval "$(atuin init bash --disable-up-arrow)"

# FZF
[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# Better history
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend

# Ble.sh — attach LAST, after every other prompt/history hook is registered.
[[ ${BLE_VERSION-} ]] && ble-attach

EOF

    install_aliases

}