#!/usr/bin/env bash

###############################################################################
# GitHub Release Helpers
###############################################################################

github_api() {
    local headers=()
    
    # If a token is provided, use it to bypass the 60 req/hr limit
    if [[ -n "${GITHUB_TOKEN:-}" ]]; then
        headers+=(-H "Authorization: Bearer $GITHUB_TOKEN")
    fi

    curl -fsSL "${headers[@]}" \
        "https://api.github.com/repos/$1/releases/latest"
}

github_latest_tag() {

    github_api "$1" \
        | jq -r '.tag_name'

}

github_asset_url() {

    local repo="$1"
    local pattern="$2"

    github_api "$repo" |
        jq -r \
        --arg PATTERN "$pattern" \
        '.assets[]
        | select(.name|test($PATTERN; "i"))
        | .browser_download_url'
}

download_latest_release() {
    local repo="$1"
    local pattern="$2"
    local output="$3"
    local url

    url=$(github_asset_url "$repo" "$pattern")

    # Replace [[ -n "$url" ]] with this:
    if [[ -z "$url" ]]; then
        error "Failed to resolve GitHub release URL for $repo using pattern $pattern"
        return 1
    fi

    download "$url" "$output"
}