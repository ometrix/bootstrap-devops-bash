#!/usr/bin/env bash

###############################################################################
# Verification
###############################################################################

verify_installation() {

    info "Verifying installation..."

    local tools=(
        git curl wget docker kubectl helm go node python3 aws gh
        terraform kubectl helm starship zoxide fzf
    )

    for tool in "${tools[@]}"; do

        if command_exists "$tool"; then
            success "$tool OK"
        else
            warn "$tool missing"
        fi

    done

}