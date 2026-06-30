#!/usr/bin/env bash

###############################################################################
# Base Packages
###############################################################################

install_base_packages() {

    apt_install \
        curl \
        wget \
        git \
        unzip \
        zip \
        tar \
        gzip \
        jq \
        yq \
        make \
        gcc \
        g++ \
        build-essential \
        ca-certificates \
        apt-transport-https \
        software-properties-common \
        bash-completion \
        xclip \
        ripgrep \
        fd-find \
        bat \
        tree \
        btop \
        tmux \
        neovim \
        htop \
        ncdu \
        shellcheck \
        fzf

}

install_go() {

    if command_exists go; then
        success "Go already installed."
        return
    fi

    info "Installing Go..."

    local version arch url

    # Stable official source (ONLY valid releases)
    version=$(curl -fsSL https://go.dev/VERSION?m=text | head -n1 | tr -d '\r\n')

    arch=$(architecture)

    if [[ "$arch" == "unsupported" ]]; then
        error "Unsupported architecture"
        return 1
    fi

    url="https://go.dev/dl/${version}.linux-${arch}.tar.gz"

    info "Downloading Go from: $url"

    # validate URL BEFORE downloading
    if ! curl -fsSL --head "$url" >/dev/null; then
        error "Go version not available on download server: $version"
        return 1
    fi

    download "$url" /tmp/go.tar.gz

    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf /tmp/go.tar.gz

    rm -f /tmp/go.tar.gz

    success "Go installed successfully (${version})"
}

install_node() {

    if command_exists node; then
        return
    fi

    curl -fsSL \
        https://deb.nodesource.com/setup_lts.x \
        | sudo -E bash -

    apt_install nodejs

}

install_python() {

    info "Installing Python toolchain..."

    apt_install \
        python3 \
        python3-pip \
        python3-dev \
        python3-venv \
        pipx

    # Only run ensurepath if needed
    if ! grep -q "$HOME/.local/bin" <<< "$PATH"; then
        info "Configuring pipx PATH..."
        pipx ensurepath
    else
        success "pipx PATH already configured"
    fi

    success "Python environment ready"

}

install_github_cli() {

    command_exists gh && return

    add_gpg_key \
        githubcli \
        https://cli.github.com/packages/githubcli-archive-keyring.gpg

    add_repository \
        githubcli \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main"

    refresh_repository

    apt_install gh

}

install_lazygit() {

    command_exists lazygit && return

    local arch
    arch=$(uname -m)

    download_latest_release \
        jesseduffield/lazygit \
        "Linux_${arch}.*tar.gz" \
        /tmp/lazygit.tar.gz

    tar xf /tmp/lazygit.tar.gz -C /tmp

    sudo install /tmp/lazygit \
        /usr/local/bin/lazygit

    rm -f \
        /tmp/lazygit \
        /tmp/lazygit.tar.gz

}

install_delta() {

    apt_install git-delta || true

    git config --global core.pager delta

    git config --global delta.navigate true

    git config --global delta.side-by-side true

}

install_devtools() {

    info "Installing developer tools..."

    install_base_packages

    install_go

    install_node

    install_python

    install_github_cli

    install_lazygit

    install_delta

    success "Developer tools installed."

}