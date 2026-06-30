#!/usr/bin/env bash
###############################################################################
#
# Bootstrap DevOps Workstation
#
###############################################################################

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/install.sh"

# Export a single run ID so all backups in one execution go to the same folder
export BOOTSTRAP_RUN_ID="$(date +%F-%H%M%S)"

usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -i, --install    Run the full workstation installation (Default)"
    echo "  -r, --restore    Restore files from the most recent backup"
    echo "  -h, --help       Show this help menu"
    echo ""
}

# CLI Argument Parsing
case "${1:-}" in
    -r|--restore)
        banner
        restore_latest_backup
        ;;
    -h|--help)
        usage
        ;;
    -i|--install|"")
        main "$@"
        ;;
    *)
        echo "Error: Unknown option '$1'"
        usage
        exit 1
        ;;
esac