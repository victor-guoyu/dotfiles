#!/bin/bash -eu

source "$(dirname "$0")/utils.sh"
source "$(dirname "$0")/zsh/install.sh"

mkdir -p ${XDG_CONFIG_HOME:=$HOME/.config}

# symlink dotfiles
# TODO: replace with GNU stow
#
# First, before anything that needs root or the network: the links are the
# config itself, and -e means any later failure would otherwise leave nvim
# starting with no config at all. (zsh's links are made in install_zsh.)

# ghostty
link_dotfiles "ghostty" "${XDG_CONFIG_HOME}/ghostty"

#nvim
link_dotfiles "nvim" "${XDG_CONFIG_HOME}/nvim"

# hammerspoon
link_dotfiles "hammerspoon" "${HOME}/.hammerspoon"

# claude code
mkdir -p "${HOME}/.claude"
link_dotfiles ".claude/settings.json" "${HOME}/.claude/settings.json"
link_dotfiles ".claude/CLAUDE.md" "${HOME}/.claude/CLAUDE.md"

# git (identity/signing go in untracked ~/.gitconfig.local)
link_dotfiles "git/gitconfig" "${HOME}/.gitconfig"

# tmux
link_dotfiles "tmux/tmux.conf" "${HOME}/.tmux.conf"

# mise
link_dotfiles "mise" "${XDG_CONFIG_HOME}/mise"

# install packages
install_homebrew
install_cask "font-code-new-roman-nerd-font"
install_cask "rectangle"
install_cask "hammerspoon"
install_cask "ghostty"
install_cask "hiddenbar"

# What a bare Ubuntu image lacks and the rest of this script and LazyVim
# assume: git and curl for the installers below, unzip for Mason, and a C
# compiler for the treesitter parsers. macOS has all four.
debian_install "git"
debian_install "curl"
debian_install "unzip"
debian_install "build-essential"

install_package "wget"
install_package "tmux"
install_package "ripgrep"
install_package "tree"
install_fzf
install_package "zoxide"
install_neovim

brew_install "fd"
debian_install "fd-find"

# node: required by the typescript LSP server (vtsls/tsserver). mise manages
# the node you use (see mise/config.toml); this system one is a fallback for
# anything that runs before mise's shims are on PATH.
brew_install "node"
debian_install "nodejs"
# Ubuntu splits npm out of nodejs (brew's node bundles it), and Mason installs
# pyright and vtsls with npm -- without it both fail with "Could not find
# executable npm".
debian_install "npm"

# mise: Go and node, and the tools a repo's mise.toml pins. nvim's Go support
# needs it: Mason builds gopls, goimports, gofumpt and delve with `go install`.
install_mise

# buf: protobuf toolchain. Backs nvim's proto support — buf_ls is `buf lsp
# serve` from this same binary, and conform formats .proto with `buf format`.
install_buf

# cue: the CUE CLI. Backs nvim's CUE support — `cue lsp` is the language
# server and conform formats .cue with `cue fmt`.
install_cue

# zsh
install_zsh

clone_repo "https://github.com/tmux-plugins/tpm" "${HOME}/.tmux/plugins/tpm"

echo "✅ all done!"
