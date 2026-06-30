#!/usr/bin/env bash

###############################################################################
# Kubernetes Tools
###############################################################################

install_kubectl() {

    if command_exists kubectl; then
        success "kubectl already installed."
        return
    fi

    info "Installing kubectl..."

    curl -fsSL \
        https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key \
        | sudo gpg --dearmor \
        -o /etc/apt/keyrings/kubernetes.gpg

    echo \
"deb [signed-by=/etc/apt/keyrings/kubernetes.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /" \
        | sudo tee /etc/apt/sources.list.d/kubernetes.list

    apt_update

    apt_install kubectl

}

install_helm() {

    if command_exists helm; then
        success "Helm already installed."
        return
    fi

    info "Installing Helm..."

    curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

}

install_k9s() {

    command_exists k9s && return

    info "Installing k9s..."

    curl -fsSL https://webinstall.dev/k9s | bash

}

install_kubectx() {

    command_exists kubectx && return

    info "Installing kubectx/kubens..."

    sudo git clone https://github.com/ahmetb/kubectx /opt/kubectx

    sudo ln -sf /opt/kubectx/kubectx /usr/local/bin/kubectx

    sudo ln -sf /opt/kubectx/kubens /usr/local/bin/kubens

}

install_kubernetes_stack() {

    install_kubectl

    install_helm

    install_k9s

    install_kubectx

}