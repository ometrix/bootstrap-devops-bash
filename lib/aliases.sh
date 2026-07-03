#!/usr/bin/env bash

###############################################################################
# Aliases (DevOps Focus)
###############################################################################

install_aliases() {

    info "Configuring aliases..."

    local file="$HOME/.bash_aliases"

    touch "$file"

    # Idempotency: don't append duplicate alias blocks on re-run.
    if grep -q "# Kubernetes" "$file" 2>/dev/null; then
        success "Aliases already configured."
        return
    fi

    cat >> "$file" <<'EOF'

############################
# Git
############################
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gco='git checkout'

############################
# Kubernetes
############################
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes'
alias kaf='kubectl apply -f'
alias kdel='kubectl delete'

############################
# Docker
############################
alias d='docker'
alias dps='docker ps'
alias di='docker images'
alias dex='docker exec -it'

############################
# Terraform
############################
alias tf='terraform'
alias tfp='terraform plan'
alias tfa='terraform apply'

############################
# System
############################
alias ll='ls -lah'
alias cls='clear'

EOF

}