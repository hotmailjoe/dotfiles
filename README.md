# Portable engineering environment

This repository is a public, secret-free chezmoi dotfiles starter plus reproducible container development environments. Treat the configuration and environment spec as the product: review changes, test them on each target OS, and pin dependencies before relying on them.

## What goes where

- **GitHub**: source, reviews, CI, and versioned environment specifications.
- **chezmoi**: portable user configuration and small, explicit setup scripts.
- **Docker / Podman**: project development environments; never mount the host Docker socket into an AI coding container.
- **Vercel**: deploy a documentation site or web app, not dotfiles or a development container.

The Ubuntu `Dockerfile` is the default Dev Container. `Containerfile.fedora` is a Fedora/Podman alternative. Both create an unprivileged `developer` user. These are starting points, not a security boundary: do not put credentials in the image, and review container capabilities, mounts, and network access before using an AI agent with untrusted code.

## Install

Install [chezmoi](https://www.chezmoi.io/install/) on each machine, then:

```sh
chezmoi init --apply YOUR_GITHUB_ACCOUNT/dotfiles
```

Replace the account and repository with yours. Inspect the changes first with `chezmoi diff`; apply only after review. Keep private values out of this repository. For secrets, use a password manager or a supported chezmoi secret manager (for example 1Password, Bitwarden, or age-encrypted files with keys stored off-repository).

## Platform notes

| Environment | Shell / version-manager notes |
| --- | --- |
| Windows 11 PowerShell | Use PowerShell profile templates. For Node/Python, use Windows-native managers such as `nvm-windows` and `pyenv-win`; the Unix `nvm`, `pyenv`, and `asdf` shims do not run natively in PowerShell. |
| WSL2 | Treat WSL as its own Linux environment. Install Linux tools inside WSL; do not share Windows and Linux runtime-manager directories. |
| Fedora Linux | Bash or Zsh; install runtime managers and their versions locally in Fedora. |
| macOS | Zsh by default; `nvm`, `pyenv`, and `asdf` can be installed per user. |
| Ubuntu 24.04 laptop / Ubuntu Server | Bash or Zsh; use the same checked-in shell configuration, but install only the tools needed on each host. |

`asdf` is not a native Windows PowerShell manager. Use it in WSL, macOS, and Linux. It can coexist with the other tools, but avoid managing the same language with multiple managers on one machine.

## Runtime-version strategy

Commit project-level version declarations (for example `.nvmrc`, `.python-version`, and `.tool-versions`) with each project. Dotfiles may configure manager initialization, but should not sync installed runtimes, caches, shims, or absolute paths between machines. Install the same declared versions independently on each OS. Keep package-manager bootstrap and upgrades opt-in rather than running them automatically on every `chezmoi apply`.

The shell template initializes managers only when their commands exist. Install the manager using its official instructions first. In WSL, Linux, and macOS, `nvm` is a shell function and must be sourced into each shell; do not point Windows PowerShell at the Unix `nvm` installation.

## WSL2 profile and hostname

After reviewing and applying the dotfiles, run `sh postapply.sh` from the chezmoi source directory. It detects WSL2, writes a local profile marker under `~/.config/dotfiles/`, and records the current hostname as metadata. It does **not** change the OS hostname or Windows hostname. That is deliberate: changing the hostname is a privileged, host-specific operation and WSL hostname behavior depends on `/etc/wsl.conf` and the WSL systemd configuration. If you truly need a custom WSL hostname, configure it explicitly in the WSL distribution and restart WSL; do not silently change it during dotfiles apply.

## Container workflows

```sh
# Docker, Ubuntu base
docker build -t engineering-env .
docker run --rm -it engineering-env

# Podman, Fedora base
podman build -f Containerfile.fedora -t engineering-env-fedora .
podman run --rm -it engineering-env-fedora
```

Open this repository in VS Code's Dev Containers to use `.devcontainer/devcontainer.json`. The container does not include credentials or an AI agent. For remote servers, use SSH/VS Code Remote SSH or a managed remote development host; keep the same repo and container spec, and provision credentials through the host's secret mechanism rather than copying local secret files.

## Public repository safety

A public dotfiles repository is reasonable if it contains only intentionally public configuration. Assume every commit, tag, branch, issue, and generated artifact is permanently public—even after deletion. Never commit tokens, private keys, `.env` files, credential stores, internal hostnames/IPs, personal paths, or machine-specific sensitive details. Use placeholders and add local secret files to `.gitignore`; scan before every push and enable secret scanning/push protection where available. Rotate any credential that is accidentally published; deleting the file does not revoke it.

For most people, use **one public dotfiles repository** with generic templates and explicit per-host profiles. Use a separate **private** repository only for genuinely sensitive machine configuration, and keep secrets in a secret manager rather than either repository. Multiple GitHub accounts do not make a public repo safer; use separate accounts only for a real identity/ownership boundary, and configure Git author identity and SSH keys per repository. Do not copy credentials or private dotfiles between accounts.

## Deployment

Deploy only a documentation site or application from this repository to Vercel. Set its project root/build settings explicitly and do not expose dotfiles, private configuration, or build-time secrets in client-side output. A dotfiles repository itself generally has nothing that needs Vercel deployment.
