#!/usr/bin/env bash

###############################################################################
# Docker
###############################################################################

install_docker() {

    if command_exists docker; then
        success "Docker already installed."
        return
    fi

    info "Installing Docker..."

    curl -fsSL https://get.docker.com | sudo sh

    sudo usermod -aG docker "$USER"

    success "Docker installed (logout/login required for group changes)."

}

install_docker_compose() {

    if docker compose version >/dev/null 2>&1; then
        success "Docker Compose already installed."
        return
    fi

    info "Installing Docker Compose plugin..."

    apt_install docker-compose-plugin

}