#!/usr/bin/env bash

###############################################################################
# Shell Experience Layer
# - Starship prompt
# - Zoxide
# - FZF
# - Atuin
# - Ble.sh
#
# This module ONLY configures the user shell experience.
###############################################################################

###############################################################################
# Starship
###############################################################################

install_starship() {

    if command_exists starship; then
        success "Starship already installed."
        return
    fi

    info "Installing Starship..."

    curl -fsSL https://starship.rs/install.sh | sh -s -- -y

    success "Starship installed."

}

init_starship() {

    if command_exists starship; then
        eval "$(starship init bash)"
    fi

}

###############################################################################
# Zoxide
###############################################################################

install_zoxide() {

    if command_exists zoxide; then
        success "Zoxide already installed."
        return
    fi

    info "Installing Zoxide..."

    curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

    success "Zoxide installed."

}

init_zoxide() {

    if command_exists zoxide; then
        eval "$(zoxide init bash)"
    fi

}

###############################################################################
# Atuin (Smart history)
###############################################################################

install_atuin() {

    if command_exists atuin; then
        success "Atuin already installed."
        return
    fi

    info "Installing Atuin..."

    curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh

    success "Atuin installed."

}

init_atuin() {

    if command_exists atuin; then
        eval "$(atuin init bash)"
    fi

}

###############################################################################
# FZF
###############################################################################

install_fzf() {

    if [[ -d "$HOME/.fzf" ]]; then
        success "FZF already installed."
        return
    fi

    info "Installing FZF..."

    git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"

    "$HOME/.fzf/install" --all

    success "FZF installed."

}

init_fzf() {

    if [[ -f "$HOME/.fzf.bash" ]]; then
        source "$HOME/.fzf.bash"
    fi

}

###############################################################################
# Ble.sh (Bash Line Editor)
###############################################################################

install_blesh() {

    if [[ -d "$HOME/.local/share/blesh" ]]; then
        success "Ble.sh already installed."
        return
    fi

    info "Installing Ble.sh..."

    git clone --recursive \
        https://github.com/akinomyoga/ble.sh.git \
        "$HOME/.local/share/blesh"

    (
        cd "$HOME/.local/share/blesh"
        make
    )

    success "Ble.sh installed."

}

init_blesh() {

    if [[ -f "$HOME/.local/share/blesh/ble.sh" ]]; then
        source "$HOME/.local/share/blesh/ble.sh"
    fi

}

###############################################################################
# Shell Stack Installation
###############################################################################

install_shell_stack() {

    info "Installing shell UX stack..."

    install_starship
    install_zoxide
    install_atuin
    install_fzf
    install_blesh

    success "Shell UX stack installed."

}

###############################################################################
# Shell Initialization (runtime)
###############################################################################

install_shell_stack() {

    install_starship
    install_zoxide
    install_atuin
    install_fzf
    install_blesh

}