#!/usr/bin/env bash

###############################################################################
# Fonts (Nerd Fonts)
###############################################################################

install_fonts() {

    info "Installing JetBrains Mono Nerd Font..."

    mkdir -p "$HOME/.local/share/fonts"

    local url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

    curl -L "$url" -o /tmp/font.zip

    unzip -o /tmp/font.zip -d "$HOME/.local/share/fonts"

    fc-cache -fv >/dev/null 2>&1 || true

    success "Fonts installed (restart terminal to apply)."

}