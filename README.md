# my-scripts

A collection of day-to-day shell scripts and dotfiles, version-controlled and symlinked into the system for easy management across machines.

---

## Repository structure

```
my-scripts/
├── dotfiles/               # Shell config files (symlinked to ~/)
│   ├── .zprofile           # PATH, JAVA_HOME, Homebrew, Python, env vars
│   ├── .zshrc              # Shell init
│   ├── .zsh_aliases        # Custom shell aliases
│   ├── .bash_profile       # Bash init
│   ├── .profile            # LM Studio, Rust env
│   └── .gitconfig          # Git identity, LFS, global gitignore
├── shell/                  # Shell productivity scripts
├── git/                    # Git helpers
├── dev/                    # Docker and development tooling
├── system/                 # macOS system maintenance
├── network/                # VPN and network utilities
├── utils/                  # General-purpose utilities
├── Brewfile                # Homebrew packages, casks, VS Code extensions, npm globals
├── requirements-core.txt   # Top-level Python packages
├── requirements.txt        # Full pip freeze snapshot (all deps pinned)
├── bootstrap.sh            # One-shot setup script for a fresh Mac
├── Makefile                # Dotfile install / uninstall / list commands
└── .gitignore
```

---

## Bootstrap a new Mac

One command sets up everything — Homebrew, all packages, dotfiles, and Python packages:

```bash
git clone https://github.com/inbravo/my-scripts.git ~/GitHub/my-scripts
cd ~/GitHub/my-scripts
bash bootstrap.sh
```

### What `bootstrap.sh` does

| Step | What happens |
|---|---|
| 1. Xcode CLT | Checks for Xcode Command Line Tools; prompts to install if missing |
| 2. Homebrew | Installs Homebrew if not present |
| 3. Brewfile | Runs `brew bundle install` — installs all formulae, casks, VS Code extensions, npm globals |
| 4. Python 3.13 | Checks if Python 3.13 is installed; warns if not (manual install required) |
| 5. pip packages | Installs core Python packages from `requirements-core.txt` |
| 6. Dotfiles | Symlinks `.zshrc`, `.zprofile`, `.zsh_aliases`, `.gitconfig` into `~/`, backing up any existing files as `*.bak` |

After bootstrap completes, open a new terminal or run:

```bash
source ~/.zshrc
```

### Python 3.13 (manual step)

Python 3.13 is installed via the official installer, not Homebrew. Download it from:

```
https://www.python.org/downloads/
```

Then re-run `bootstrap.sh` — the pip step will pick it up automatically.

---

## What gets installed

### Homebrew formulae

| Package | Purpose |
|---|---|
| `gh` | GitHub CLI |
| `tree` | Directory tree viewer |
| `pandoc` | Document format converter |
| `poppler` | PDF rendering library |
| `node` | Node.js runtime |
| `python@3.11` | Python 3.11 (Homebrew-managed) |
| `databricks` | Databricks CLI |

### Homebrew casks (GUI apps)

| App | Purpose |
|---|---|
| `claude-code` | Anthropic Claude Code CLI |
| `copilot-cli` | GitHub Copilot CLI |
| `libreoffice` | Office suite |

### npm global packages

| Package | Purpose |
|---|---|
| `@mermaid-js/mermaid-cli` | Mermaid diagram renderer |
| `grunt-cli` | Grunt task runner CLI |
| `md-to-pdf` | Markdown to PDF converter |
| `pptxgenjs` | PowerPoint generation |

### Core Python packages

| Package | Purpose |
|---|---|
| `anthropic` | Anthropic Claude SDK |
| `crewai` | Multi-agent AI framework |
| `langchain-*` | LangChain ecosystem |
| `boto3` | AWS SDK |
| `ibis-framework` | Portable dataframe API |
| `pyspark` | Apache Spark |
| `dbt-duckdb` | dbt with DuckDB |
| `fastapi` | Web API framework |
| `pypdf`, `python-pptx`, `mammoth` | Document processing |
| `ipykernel` | Jupyter kernel |

> Full pinned snapshot of all 361 packages (including transitive deps) is in `requirements.txt`.

---

## Keeping your setup in sync

### After installing a new Homebrew package

```bash
brew bundle dump --force   # regenerates Brewfile from current state
git add Brewfile && git commit -m "Add <package> to Brewfile"
```

### After installing new Python packages

```bash
pip3 list --not-required --format=freeze > requirements-core.txt   # top-level only
pip3 freeze > requirements.txt                                      # full snapshot
git add requirements*.txt && git commit -m "Update Python requirements"
```

---

## Dotfiles

Because files in `~/` are symlinks pointing into this repo, edits in either location affect the same file.

**Preferred:** edit in the repo so git context is obvious:

```
~/GitHub/my-scripts/dotfiles/.zsh_aliases
```

Then reload your shell:

```bash
reload
```

And commit:

```bash
git add dotfiles/.zsh_aliases
git commit -m "Add new alias"
```

---

## Makefile reference

| Command | Description |
|---|---|
| `make install` | Symlink dotfiles + scripts (requires sudo for scripts) |
| `make install-dotfiles` | Symlink dotfiles to `~/` only |
| `sudo make install-scripts` | Symlink scripts to `/usr/local/bin` |
| `make uninstall` | Remove all dotfile symlinks from `~/` |
| `make list` | Show symlink status of all tracked dotfiles |

---

## Available scripts

| Script | Location | Description |
|---|---|---|
| `reload` | `shell/` | Reload zsh config without restarting terminal |
| `git-cleanup` | `git/` | Delete local branches already merged into main |
| `docker-cleanup` | `dev/` | Prune stopped containers, images, volumes, networks |
| `brew-update` | `system/` | Update and upgrade all Homebrew packages |
| `vpn` | `network/` | Start / stop GlobalProtect VPN (`vpn start`, `vpn stop`) |
| `find-large-files` | `utils/` | List top 20 largest files in a directory |

---

## Shell aliases reference

| Alias | Command | Description |
|---|---|---|
| `ll` | `ls -ltr` | Long list, sorted by time |
| `la` | `ls -lAh` | Long list, show hidden files |
| `..` / `...` | `cd ..` / `cd ../..` | Quick directory navigation |
| `bup` | `brew update && upgrade && cleanup` | Full Homebrew update |
| `bls` | `brew list` | List installed packages |
| `cls` | `clear` | Clear terminal |
| `reload` | `source ~/.zprofile && ~/.zshrc` | Reload shell config |
| `myip` | `curl -s ifconfig.me` | Show public IP |
| `ports` | `lsof -i -P \| grep LISTEN` | Show listening ports |
| `vpn-start/stop/fix/status` | — | GlobalProtect VPN control |
| `python` | `python3` | Use python3 as default |
| `ollama-logs` | `tail -f ~/.ollama/logs/server.log` | Stream Ollama server logs |
