#!/usr/bin/env bash

###############################################################################
# APT Helpers
###############################################################################

apt_update() {

    info "Updating package index..."

    sudo apt-get update -qq

}

apt_upgrade() {

    info "Upgrading installed packages..."

    sudo DEBIAN_FRONTEND=noninteractive \
        apt-get upgrade -y

}

apt_install() {

    local packages=()

    for package in "$@"; do

        if dpkg -s "$package" >/dev/null 2>&1; then
            continue
        fi

        packages+=("$package")

    done

    if ((${#packages[@]} == 0)); then

        success "Packages already installed."

        return

    fi

    info "Installing ${packages[*]}"

    sudo DEBIAN_FRONTEND=noninteractive \
        apt-get install -y "${packages[@]}"

}

apt_remove() {

    sudo apt-get remove -y "$@"

}

add_gpg_key() {

    local name="$1"
    local url="$2"

    sudo mkdir -p /etc/apt/keyrings

    if [[ ! -f "/etc/apt/keyrings/${name}.gpg" ]]; then

        curl -fsSL "$url" \
            | sudo gpg --dearmor \
            -o "/etc/apt/keyrings/${name}.gpg"

    fi

}

add_repository() {

    local name="$1"
    local repository="$2"

    echo "$repository" \
        | sudo tee "/etc/apt/sources.list.d/${name}.list" \
        >/dev/null

}

refresh_repository() {

    apt_update

}