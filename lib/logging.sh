#!/usr/bin/env bash

###############################################################################
# Banner
###############################################################################

banner() {

    local os
    local kernel
    local user

    os="$(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')"
    kernel="$(uname -r)"
    user="$(id -un)"

cat <<EOF

============================================================
 🚀 Bootstrap DevOps Workstation
============================================================

 OS        : ${os}
 Kernel    : ${kernel}
 User      : ${user}

 Stack     : Docker • Kubernetes • AWS • Terraform
 Shell     : Bash + Starship + Zoxide + Ble.sh
 Mode      : Automated Bootstrap Installer

============================================================

EOF

}

###############################################################################
# Colors
###############################################################################

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"
RESET="\033[0m"

###############################################################################
# Logger
###############################################################################

log() {

    local color="$1"
    local level="$2"

    shift 2

    printf "%b[%s]%b %s\n" \
        "$color" \
        "$level" \
        "$RESET" \
        "$*"

}

info() {

    log "$CYAN" INFO "$@"

}

warn() {

    log "$YELLOW" WARN "$@"

}

success() {

    log "$GREEN" OK "$@"

}

error() {

    log "$RED" ERROR "$@"

}