# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A modular Bash bootstrap system that turns a fresh **Linux Mint 22.3 / Ubuntu 24.04** machine into a DevOps workstation (Docker, Kubernetes, AWS, Terraform, language runtimes, and a Starship/Ble.sh shell). It is a set of shell scripts run against the local machine — there is no build step, no package manifest, and no test suite.

## Commands

```bash
./bootstrap-devops.sh              # Full install (default; same as -i / --install)
./bootstrap-devops.sh --restore    # Restore configs from the most recent backup
./bootstrap-devops.sh --help       # Usage

shellcheck bootstrap-devops.sh install.sh lib/*.sh   # Lint (shellcheck is the only linter; it is installed by the base package set)
```

There is no automated test harness. Validating a change means running the relevant `install_*` function on a disposable Ubuntu/Mint VM or container, since every function shells out to `apt`, `sudo`, and network installers.

## Architecture

**Entry flow:** `bootstrap-devops.sh` (CLI arg parsing) → sources `install.sh` → `install.sh` sources every `lib/*.sh` module in a fixed order, then defines `main()`. `main()` is the single orchestrator that calls the `install_*_stack` / `install_*` functions in sequence.

**Module layout (`lib/`):** each file is a namespace of functions, not an executable. They are sourced, never run directly (no `main` guards). Rough responsibilities:
- `logging.sh` — `banner`, color vars, and the `log`/`info`/`warn`/`success`/`error` logger. Sourced first; everything else depends on it.
- `helpers.sh` — cross-cutting utilities: `command_exists`, `architecture` (maps `uname -m` → `amd64`/`arm64`), `download`, backup/restore, and the preflight checks `check_os` / `check_network` / `check_sudo`.
- `apt.sh` — `apt_install` (idempotent; skips already-installed via `dpkg -s`), plus `add_gpg_key` / `add_repository` helpers used by modules that add third-party APT repos.
- `github.sh` — `github_api` + `download_latest_release` for installing tools from GitHub release assets (respects `GITHUB_TOKEN` to dodge the 60 req/hr anon limit).
- `devtools.sh`, `docker.sh`, `kubernetes.sh`, `aws.sh`, `shell.sh`, `fonts.sh`, `aliases.sh` — the actual installers.
- `verify.sh` — `verify_installation` loops over an expected-tool list and warns on anything missing.

### Conventions to follow when editing

- **Idempotency is the core contract.** Every `install_*` function must early-`return` when the tool is already present (guard with `command_exists <tool>`, or `apt_install` which self-skips). New installers must follow this so a re-run is a safe no-op.
- **All user-facing output goes through the logger** (`info`/`success`/`warn`/`error`), never bare `echo`. This keeps the colored `[LEVEL]` formatting consistent.
- **Strict mode is on** (`set -Eeuo pipefail` in the entry scripts). Guard commands that may legitimately fail with `|| true` (as existing code does for `dpkg -i`, `git-delta`, etc.).
- **Wiring a new module:** add its filename to the sourced list in `install.sh` AND call its stack function from `main()`. Both are required.
- **Backups:** config-touching functions call `backup "$file"` before modifying. All backups from one run share `$BOOTSTRAP_RUN_ID` (exported once in `bootstrap-devops.sh`) so they land in a single timestamped folder under `~/.bootstrap-backup/`, which `--restore` reads back.

## Known rough edges (verify before trusting)

- **`configs/` is dead weight right now.** The dotfiles in `configs/` (`bashrc`, `gitconfig`, `tmux.conf`, `starship.toml`, `aliases.sh`, etc.) are **not referenced by any script**. Shell setup is instead hardcoded as a heredoc inside `install_shell()` in `install.sh`, and aliases are hardcoded in `lib/aliases.sh`. If asked to change shell/git/tmux config, confirm whether the intent is to wire up `configs/` or to edit the inlined heredocs.
- **Duplicate / redundant definitions exist.** `install_shell_stack` is defined twice in `lib/shell.sh` (the second wins). `install_docker` and `install_docker_compose` are invoked both directly in `main()` and via the unused `install_container_stack` in `install.sh`. `verify.sh` lists `terraform` as expected but nothing installs it, and lists `kubectl`/`helm` twice.
- Some installers are **x86_64-only** despite the `architecture` helper existing — e.g. `install_aws_cli` hardcodes the `x86_64` download URL.
