#!/usr/bin/env bash

command_exists() {

    command -v "$1" >/dev/null 2>&1

}

backup() {
    local file="$1"
    
    # If the file doesn't exist, just return silently
    [[ -f "$file" ]] || return

    local run_id="${BOOTSTRAP_RUN_ID:-$(date +%F-%H%M%S)}"
    local backup_dir="$HOME/.bootstrap-backup/$run_id"
    
    mkdir -p "$backup_dir"
    
    # Safely copy the file while preserving its path
    cp --parents "$file" "$backup_dir/" 
}

backup_existing_files() {

    info "Creating system backup of critical config files..."

    local run_id="${BOOTSTRAP_RUN_ID:-$(date +%F-%H%M%S)}"
    local backup_dir="$HOME/.bootstrap-backup/$run_id"

    mkdir -p "$backup_dir"

    # List of important files to backup
    local files=(
        "$HOME/.bashrc"
        "$HOME/.bash_aliases"
        "$HOME/.gitconfig"
        "$HOME/.profile"
    )

    for file in "${files[@]}"; do

        [[ -f "$file" ]] || continue

        cp --parents "$file" "$backup_dir/"

    done

    success "Backup created at $backup_dir"

}

restore_latest_backup() {

    local base_backup_dir="$HOME/.bootstrap-backup"

    if [[ ! -d "$base_backup_dir" ]]; then
        error "No backup directory found at $base_backup_dir."
        return 1
    fi

    local latest_backup
    latest_backup=$(ls -td "$base_backup_dir"/*/ 2>/dev/null | head -n 1)

    if [[ -z "$latest_backup" ]]; then
        error "No backups found to restore."
        return 1
    fi

    info "Restoring from: $latest_backup"

    # Restore ONLY user home config safely
    sudo cp -a "$latest_backup/home/"* "$HOME/" 2>/dev/null || true

    success "Restoration completed successfully!"
}

download() {

    curl -fsSL "$1" -o "$2"

}

github_latest() {

    curl -fsSL \
        "https://api.github.com/repos/$1/releases/latest"

}

architecture() {

    case "$(uname -m)" in

        x86_64)

            echo amd64

            ;;

        aarch64)

            echo arm64

            ;;

        *)

            echo unsupported

            ;;

    esac

}

###############################################################################
# OS Detection
###############################################################################

check_os() {

    info "Checking operating system..."

    if [[ ! -f /etc/os-release ]]; then
        error "/etc/os-release not found. Unsupported system."
        exit 1
    fi

    # shellcheck disable=SC1091
    source /etc/os-release

    local os_name="${PRETTY_NAME:-unknown}"

    case "$ID" in

        linuxmint)
            success "Detected Linux Mint: $os_name"
            ;;

        ubuntu)
            success "Detected Ubuntu: $os_name"
            ;;

        *)
            warn "Unsupported OS detected: $os_name"
            warn "This installer is optimized for Linux Mint / Ubuntu"
            ;;
    esac

}

###############################################################################
# Network Check
###############################################################################

check_network() {

    info "Checking network connectivity..."

    # 1. Basic internet connectivity
    if ! ping -c 1 8.8.8.8 >/dev/null 2>&1; then
        error "No internet connection (ping 8.8.8.8 failed)"
        exit 1
    fi

    # 2. DNS resolution check
    if ! getent hosts github.com >/dev/null 2>&1; then
        error "DNS resolution failed (github.com not resolvable)"
        exit 1
    fi

    # 3. HTTPS check (important for installers)
    if ! curl -fsSL https://github.com >/dev/null 2>&1; then
        error "HTTPS connectivity failed (github.com unreachable)"
        exit 1
    fi

    success "Network connectivity OK"

}

###############################################################################
# Sudo Check
###############################################################################

check_sudo() {

    info "Checking sudo access..."

    # Must be able to run sudo non-interactively
    if ! sudo -n true 2>/dev/null; then

        warn "Sudo requires password or is not available non-interactively."

        # Try interactive sudo once
        sudo -v || {
            error "Sudo access failed. Cannot continue bootstrap."
            exit 1
        }

    fi

    success "Sudo access OK"

}