# Bootstrap DevOps Workstation

A modular Bash-based bootstrap system to transform a fresh **Linux Mint 22.3 / Ubuntu 24.04** installation into a full DevOps workstation.

---

## 🚀 Features

### System
- Safe installation (idempotent)
- Automatic backups
- Logging system

### DevOps Stack
- Docker + Compose
- Kubernetes (kubectl, helm, k9s, kubectx)
- AWS CLI + SSM
- Terraform + OpenTofu

### Developer Tools
- Go
- Node.js LTS
- Python (pipx, venv, uv)
- Git + Delta + Lazygit
- Neovim + tmux

### Shell Experience
- Ble.sh (autosuggestions + syntax highlight)
- Starship prompt
- Zoxide smart navigation
- Atuin history
- FZF fuzzy search

---

## 📦 Installation

```bash
git clone https://github.com/your-repo/bootstrap-devops
cd bootstrap-devops
chmod +x bootstrap-devops.sh
./bootstrap-devops.sh