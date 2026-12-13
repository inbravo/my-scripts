#!/usr/bin/env bash
# bootstrap.sh — Sets up a fresh Mac with dotfiles and all tools.
# Usage: bash bootstrap.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo_step() { echo -e "\n\033[1;34m==>\033[0m $1"; }
echo_ok()   { echo -e "\033[1;32m  ✓\033[0m $1"; }
echo_warn() { echo -e "\033[1;33m  !\033[0m $1"; }

# ---------------------------------------------------------------
# 1. Xcode Command Line Tools
# ---------------------------------------------------------------
echo_step "Checking Xcode Command Line Tools"
if ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "Re-run this script after the installation completes."
  exit 0
else
  echo_ok "Already installed"
fi

# ---------------------------------------------------------------
# 2. Homebrew
# ---------------------------------------------------------------
echo_step "Checking Homebrew"
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Add brew to PATH for Apple Silicon
  eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || eval "$(/usr/local/bin/brew shellenv)"
else
  echo_ok "Already installed: $(brew --version | head -1)"
fi

# ---------------------------------------------------------------
# 3. Homebrew packages (Brewfile)
# ---------------------------------------------------------------
echo_step "Installing packages from Brewfile"
brew bundle install --file="$REPO_DIR/Brewfile"
echo_ok "Brewfile done"

# ---------------------------------------------------------------
# 4. Python (python.org installer — for 3.13)
# ---------------------------------------------------------------
echo_step "Checking Python 3.13"
if ! /usr/local/bin/python3.13 --version &>/dev/null; then
  echo_warn "Python 3.13 not found — download from https://www.python.org/downloads/"
  echo_warn "Skipping. Install manually and re-run."
else
  echo_ok "Already installed: $(/usr/local/bin/python3.13 --version)"
fi

# ---------------------------------------------------------------
# 5. Python packages
# ---------------------------------------------------------------
echo_step "Installing Python packages (requirements-core.txt)"
if command -v python3 &>/dev/null; then
  python3 -m pip install --upgrade pip --quiet
  python3 -m pip install -r "$REPO_DIR/requirements-core.txt" --quiet
  echo_ok "Python packages installed"
else
  echo_warn "python3 not found — skipping pip install"
fi

# ---------------------------------------------------------------
# 6. Dotfiles — symlink into $HOME
# ---------------------------------------------------------------
echo_step "Symlinking dotfiles"
DOTFILES_DIR="$REPO_DIR/dotfiles"

symlink() {
  local src="$DOTFILES_DIR/$1"
  local dst="$HOME/$1"
  if [ -L "$dst" ]; then
    echo_ok "Already linked: ~/$1"
  elif [ -f "$dst" ]; then
    echo_warn "Backing up existing ~/$1 → ~/$1.bak"
    mv "$dst" "$dst.bak"
    ln -s "$src" "$dst"
    echo_ok "Linked: ~/$1"
  else
    ln -s "$src" "$dst"
    echo_ok "Linked: ~/$1"
  fi
}

symlink ".zshrc"
symlink ".zprofile"
symlink ".zsh_aliases"
symlink ".gitconfig"

# ---------------------------------------------------------------
# 7. Done
# ---------------------------------------------------------------
echo -e "\n\033[1;32mBootstrap complete!\033[0m"
echo "Open a new terminal (or run 'source ~/.zshrc') to load your shell config."
