#!/usr/bin/env bash

###############################################################################
# AWS CLI + Session Manager
###############################################################################

install_aws_cli() {

    if command_exists aws; then
        success "AWS CLI already installed."
        return
    fi

    info "Installing AWS CLI v2..."

    local tmp
    tmp=$(mktemp -d)

    (
        cd "$tmp"

        curl -fsSL \
            "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
            -o awscliv2.zip

        unzip awscliv2.zip

        sudo ./aws/install

    )

    rm -rf "$tmp"

    success "AWS CLI installed."

}

install_ssm_plugin() {

    if command_exists session-manager-plugin; then
        success "SSM plugin already installed."
        return
    fi

    info "Installing AWS Session Manager Plugin..."

    curl -fsSL \
        https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_64bit/session-manager-plugin.deb \
        -o /tmp/ssm.deb

    sudo dpkg -i /tmp/ssm.deb || true

    rm -f /tmp/ssm.deb

}

install_aws_stack() {

    install_aws_cli

    install_ssm_plugin

}