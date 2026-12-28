#!/usr/bin/env bash
# Restore tmux / Neovim / Yazi / zsh configs and install their dependencies.
# Tested target: Ubuntu/Debian WSL or Linux (x86_64 / aarch64).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN_DIR="$HOME/.local/bin"
export PATH="$BIN_DIR:$PATH"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

SKIP_DEPS=0
SKIP_PLUGINS=0

usage() {
  cat <<'EOF'
Usage: ./restore.sh [options]

Options:
  --skip-deps     Only link config files; do not install dependencies
  --skip-plugins  Do not clone/install tmux, Neovim or Yazi plugins/packages
  -h, --help      Show this help

What this script does:
  1. Asks for a proxy IP/port (optional) for GitHub downloads and writes
     PROXY_HOST/PROXY_PORT into .config/.zshrc.diy; leaves it unchanged if left empty.
  2. Symlinks tmux / nvim / yazi configs into ~/.config and zsh dotfiles
     (.zshrc / .zshenv / .zimrc) into $HOME
     (existing paths are backed up as *.bak.YYYYMMDD-HHMMSS).
  3. Installs required tools (zsh, tmux, Neovim, fzf, zoxide, bat, ripgrep, fd, eza, htop, lazygit, yazi, starship).
  4. Installs TPM plugins, LazyVim plugins, Mason tools and Yazi flavors.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --skip-deps|--no-deps) SKIP_DEPS=1 ;;
    --skip-plugins|--no-plugins) SKIP_PLUGINS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

log()  { printf '\033[1;34m[dotfiles]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[dotfiles]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[dotfiles]\033[0m %s\n' "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

relative_target() {
  local src="$1" dst="$2"
  realpath --relative-to="$(dirname "$dst")" "$src"
}

backup_and_link() {
  local src="$1" dst="$2" rel
  [ -e "$src" ] || die "缺少仓库配置: $src"
  mkdir -p "$(dirname "$dst")"
  rel="$(relative_target "$src" "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst" 2>/dev/null || true)" = "$rel" ]; then
    log "已链接，跳过: $dst"
    return 0
  fi

  if [ -L "$dst" ] && [ "$(readlink -f "$dst" 2>/dev/null || true)" = "$(readlink -f "$src")" ]; then
    ln -sfn "$rel" "$dst"
    log "已更新为相对链接: $dst -> $rel"
    return 0
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="${dst}.bak.${TIMESTAMP}"
    mv "$dst" "$backup"
    log "备份 $dst -> $backup"
  fi

  ln -s "$rel" "$dst"
  log "链接 $dst -> $rel"
}

configure_proxy() {
  local zshrc_diy="$REPO_DIR/.config/.zshrc.diy"
  local current="" cur_host cur_port proxy_ip proxy_port proxy_url

  if [ -f "$zshrc_diy" ]; then
    cur_host="$(sed -nE 's/^[[:space:]]*(export[[:space:]]+)?PROXY_HOST=["'"'"']?([^"'"'"'[:space:]#]+).*/\2/p' "$zshrc_diy" | tail -n1)"
    cur_port="$(sed -nE 's/^[[:space:]]*(export[[:space:]]+)?PROXY_PORT=["'"'"']?([0-9]+).*/\2/p' "$zshrc_diy" | tail -n1)"
    if [ -n "$cur_host" ] && [ -n "$cur_port" ]; then
      current="http://${cur_host}:${cur_port}"
    fi
  fi
  printf '\n[dotfiles] 配置代理（用于恢复期间访问 GitHub，留空跳过）\n'
  if [ -n "$current" ]; then
    printf '[dotfiles] 当前代理配置: %s\n' "$current"
  fi

  if ! read -r -p '代理 IP: ' proxy_ip; then
    log "未输入代理 IP，跳过代理配置"
    return 0
  fi
  if [ -z "$proxy_ip" ]; then
    log "跳过代理配置"
    return 0
  fi
  while [[ ! "$proxy_ip" =~ ^[A-Za-z0-9._-]+$ ]]; do
    warn "代理 IP/主机名格式无效: $proxy_ip"
    if ! read -r -p '代理 IP: ' proxy_ip; then
      log "未输入代理 IP，跳过代理配置"
      return 0
    fi
    if [ -z "$proxy_ip" ]; then
      log "跳过代理配置"
      return 0
    fi
  done

  if ! read -r -p '代理端口 (1-65535): ' proxy_port; then
    warn "未输入代理端口，跳过代理配置"
    return 0
  fi
  while [[ ! "$proxy_port" =~ ^[0-9]+$ ]] || [ "$proxy_port" -lt 1 ] || [ "$proxy_port" -gt 65535 ]; do
    warn "代理端口无效: $proxy_port"
    if ! read -r -p '代理端口 (1-65535): ' proxy_port; then
      warn "未输入代理端口，跳过代理配置"
      return 0
    fi
  done

  proxy_url="http://${proxy_ip}:${proxy_port}"
  export http_proxy="$proxy_url"
  export https_proxy="$proxy_url"
  export HTTP_PROXY="$proxy_url"
  export HTTPS_PROXY="$proxy_url"

  mkdir -p "$(dirname "$zshrc_diy")"
  if [ ! -f "$zshrc_diy" ]; then
    printf '%s\n' '# 每台电脑本地自定义配置（已被 .gitignore 忽略，不会提交到 Git）' '' '# 代理服务器地址（proxy set 使用）' > "$zshrc_diy"
  fi
  if grep -qE '^[[:space:]]*(export[[:space:]]+)?PROXY_HOST=' "$zshrc_diy"; then
    sed -i -E "s|^[[:space:]]*(export[[:space:]]+)?PROXY_HOST=.*|PROXY_HOST=\"${proxy_ip}\"|" "$zshrc_diy"
  else
    printf '\nPROXY_HOST="%s"\n' "$proxy_ip" >> "$zshrc_diy"
  fi
  if grep -qE '^[[:space:]]*(export[[:space:]]+)?PROXY_PORT=' "$zshrc_diy"; then
    sed -i -E "s|^[[:space:]]*(export[[:space:]]+)?PROXY_PORT=.*|PROXY_PORT=\"${proxy_port}\"|" "$zshrc_diy"
  else
    printf 'PROXY_PORT="%s"\n' "$proxy_port" >> "$zshrc_diy"
  fi
  if grep -qF "PROXY_HOST=\"${proxy_ip}\"" "$zshrc_diy" && grep -qF "PROXY_PORT=\"${proxy_port}\"" "$zshrc_diy"; then
    log "已更新 $zshrc_diy 的代理配置: $proxy_url"
  else
    warn "未能写入 $zshrc_diy 的代理配置"
  fi
  log "本次恢复已启用代理: $proxy_url"
}

link_configs() {
  log "恢复配置文件..."
  backup_and_link "$REPO_DIR/.config/nvim" "$CONFIG_DIR/nvim"
  mkdir -p "$CONFIG_DIR/tmux" "$CONFIG_DIR/yazi"
  backup_and_link "$REPO_DIR/.config/tmux/tmux.conf" "$CONFIG_DIR/tmux/tmux.conf"
  backup_and_link "$REPO_DIR/.config/yazi/theme.toml" "$CONFIG_DIR/yazi/theme.toml"
  backup_and_link "$REPO_DIR/.config/yazi/package.toml" "$CONFIG_DIR/yazi/package.toml"
  backup_and_link "$REPO_DIR/.zshrc" "$HOME/.zshrc"
  backup_and_link "$REPO_DIR/.zshenv" "$HOME/.zshenv"
  backup_and_link "$REPO_DIR/.zimrc" "$HOME/.zimrc"
}

version_ge() {
  [ -n "${1:-}" ] && [ -n "${2:-}" ] || return 1
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]
}

sudo_run() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif have sudo; then
    sudo "$@"
  else
    return 1
  fi
}

apt_install() {
  have apt-get || return 1
  local missing=() p
  for p in "$@"; do
    dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
  done
  [ ${#missing[@]} -eq 0 ] && return 0

  log "安装 apt 包: ${missing[*]}"
  sudo_run apt-get update -qq || return 1
  sudo_run env DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}"
}

latest_asset_url() {
  local repo="$1" pattern="$2"
  curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null \
    | grep -oE 'https://[^"]+' \
    | grep -E "$pattern" \
    | head -n1 || true
}

tmux_version() {
  tmux -V 2>/dev/null | awk '{print $2}' | sed 's/[^0-9.].*$//'
}

nvim_version() {
  nvim --version 2>/dev/null | head -n1 | sed -E 's/.*v([0-9]+\.[0-9]+\.[0-9]+).*/\1/'
}

ensure_tmux() {
  if have tmux && version_ge "$(tmux_version)" "3.4"; then
    return 0
  fi

  apt_install tmux || true
  if have tmux && version_ge "$(tmux_version)" "3.4"; then
    return 0
  fi

  warn "apt 的 tmux 版本过旧（配置需要 >= 3.4），尝试从源码编译安装到 ~/.local..."
  apt_install libevent-dev libncurses-dev bison autoconf automake pkg-config build-essential || true

  local url tmp src
  url="$(latest_asset_url tmux/tmux 'tmux-[0-9][^" ]*\.tar\.gz')"
  if [ -z "$url" ]; then
    warn "无法获取 tmux 最新安装包，请手动安装 tmux >= 3.4"
    return 0
  fi

  tmp="$(mktemp -d)"
  if ! curl -fsSL "$url" -o "$tmp/tmux.tar.gz"; then
    warn "tmux 下载失败"
    rm -rf "$tmp"
    return 0
  fi
  if ! tar -xzf "$tmp/tmux.tar.gz" -C "$tmp"; then
    warn "tmux 压缩包解压失败"
    rm -rf "$tmp"
    return 0
  fi
  src="$(find "$tmp" -maxdepth 1 -type d -name 'tmux-*' | head -n1)"
  if [ -n "$src" ] && (
    cd "$src"
    [ -x ./configure ] || ./autogen.sh
    ./configure --prefix="$HOME/.local"
    make -j"$(nproc 2>/dev/null || echo 2)"
    make install
  ); then
    log "tmux 已安装到 $HOME/.local/bin/tmux"
  else
    warn "tmux 源码编译失败，请手动安装 tmux >= 3.4"
  fi
  rm -rf "$tmp"
  hash -r 2>/dev/null || true
}

ensure_neovim() {
  if have nvim && version_ge "$(nvim_version)" "0.11.0"; then
    return 0
  fi

  log "安装 Neovim 最新稳定版..."
  local arch url tmp dir
  case "$(uname -m)" in
    x86_64|amd64) arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) warn "不支持的架构 $(uname -m)，跳过 Neovim 安装"; return 0 ;;
  esac

  url="$(latest_asset_url neovim/neovim "nvim-linux-${arch}\.tar\.gz")"
  if [ -z "$url" ]; then
    warn "无法获取 Neovim 安装包，请手动安装 Neovim >= 0.11"
    return 0
  fi

  tmp="$(mktemp -d)"
  if ! curl -fsSL "$url" -o "$tmp/nvim.tar.gz"; then
    warn "Neovim 下载失败"
    rm -rf "$tmp"
    return 0
  fi
  if ! tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"; then
    warn "Neovim 压缩包解压失败"
    rm -rf "$tmp"
    return 0
  fi
  dir="$(find "$tmp" -maxdepth 1 -type d -name "nvim-linux-${arch}" | head -n1)"
  if [ -n "$dir" ]; then
    mkdir -p "$HOME/.local/opt" "$BIN_DIR"
    rm -rf "$HOME/.local/opt/nvim"
    mv "$dir" "$HOME/.local/opt/nvim"
    ln -sfn "$(relative_target "$HOME/.local/opt/nvim/bin/nvim" "$BIN_DIR/nvim")" "$BIN_DIR/nvim"
    log "Neovim 已安装: $BIN_DIR/nvim"
  else
    warn "Neovim 压缩包结构异常"
  fi
  rm -rf "$tmp"
}

ensure_lazygit() {
  have lazygit && return 0

  local arch url tmp
  case "$(uname -m)" in
    x86_64|amd64) arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) warn "不支持的架构 $(uname -m)，跳过 lazygit"; return 0 ;;
  esac

  url="$(latest_asset_url jesseduffield/lazygit "lazygit_[0-9][^\" ]*_linux_${arch}\.tar\.gz")"
  if [ -z "$url" ]; then
    warn "无法获取 lazygit 安装包"
    return 0
  fi

  tmp="$(mktemp -d)"
  if curl -fsSL "$url" -o "$tmp/lazygit.tar.gz" && tar -xzf "$tmp/lazygit.tar.gz" -C "$tmp" lazygit; then
    install -m 0755 "$tmp/lazygit" "$BIN_DIR/lazygit"
    log "lazygit 已安装: $BIN_DIR/lazygit"
  else
    warn "lazygit 安装失败"
  fi
  rm -rf "$tmp"
}

ensure_yazi() {
  have yazi && have ya && return 0

  local arch url tmp
  case "$(uname -m)" in
    x86_64|amd64) arch="x86_64" ;;
    aarch64|arm64) arch="aarch64" ;;
    *) warn "不支持的架构 $(uname -m)，跳过 Yazi"; return 0 ;;
  esac

  url="$(latest_asset_url sxyazi/yazi "yazi-${arch}-unknown-linux-gnu\.zip")"
  if [ -z "$url" ]; then
    warn "无法获取 Yazi 安装包"
    return 0
  fi

  tmp="$(mktemp -d)"
  if curl -fsSL "$url" -o "$tmp/yazi.zip" && unzip -q "$tmp/yazi.zip" -d "$tmp/out"; then
    local yazi_bin ya_bin
    yazi_bin="$(find "$tmp/out" -type f -name yazi | head -n1)"
    ya_bin="$(find "$tmp/out" -type f -name ya | head -n1)"
    [ -n "$yazi_bin" ] && install -m 0755 "$yazi_bin" "$BIN_DIR/yazi"
    [ -n "$ya_bin" ] && install -m 0755 "$ya_bin" "$BIN_DIR/ya"
    log "Yazi 已安装: $BIN_DIR/yazi"
  else
    warn "Yazi 安装失败"
  fi
  rm -rf "$tmp"
}

ensure_zoxide() {
  have zoxide && return 0

  if have apt-cache && apt-cache show zoxide >/dev/null 2>&1; then
    apt_install zoxide || true
    have zoxide && return 0
  fi

  log "通过官方脚本安装 zoxide..."
  if ! curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh; then
    warn "zoxide 安装失败"
  fi
}

ensure_fzf() {
  if have fzf && version_ge "$(fzf --version 2>/dev/null | awk '{print $1}')" "0.48"; then
    return 0
  fi

  local arch url tmp
  case "$(uname -m)" in
    x86_64|amd64) arch="amd64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) warn "不支持的架构 $(uname -m)，跳过 fzf 安装"; return 0 ;;
  esac

  url="$(latest_asset_url junegunn/fzf "fzf-[0-9][^\" ]*-linux_${arch}\\.tar\\.gz")"
  if [ -z "$url" ]; then
    warn "无法获取 fzf 安装包"
    return 0
  fi

  tmp="$(mktemp -d)"
  if curl -fsSL "$url" -o "$tmp/fzf.tar.gz" && tar -xzf "$tmp/fzf.tar.gz" -C "$tmp"; then
    local fzf_bin
    fzf_bin="$(find "$tmp" -type f -name fzf | head -n1)"
    if [ -n "$fzf_bin" ]; then
      mkdir -p "$BIN_DIR"
      install -m 0755 "$fzf_bin" "$BIN_DIR/fzf"
      hash -r 2>/dev/null || true
      log "fzf 已安装: $BIN_DIR/fzf"
    else
      warn "fzf 压缩包结构异常"
    fi
  else
    warn "fzf 安装失败"
  fi
  rm -rf "$tmp"
}

ensure_eza() {
  have eza && return 0

  local arch url tmp
  case "$(uname -m)" in
    x86_64|amd64) arch="x86_64" ;;
    aarch64|arm64) arch="aarch64" ;;
    *) warn "不支持的架构 $(uname -m)，跳过 eza"; return 0 ;;
  esac

  url="$(latest_asset_url eza-community/eza "eza_${arch}-unknown-linux-gnu\\.tar\\.gz")"
  if [ -z "$url" ]; then
    warn "无法获取 eza 安装包"
    return 0
  fi

  tmp="$(mktemp -d)"
  if curl -fsSL "$url" -o "$tmp/eza.tar.gz" && tar -xzf "$tmp/eza.tar.gz" -C "$tmp"; then
    local eza_bin
    eza_bin="$(find "$tmp" -type f -name eza | head -n1)"
    if [ -n "$eza_bin" ]; then
      mkdir -p "$BIN_DIR"
      install -m 0755 "$eza_bin" "$BIN_DIR/eza"
      log "eza 已安装: $BIN_DIR/eza"
    else
      warn "eza 压缩包结构异常"
    fi
  else
    warn "eza 安装失败"
  fi
  rm -rf "$tmp"
}

ensure_bat_alias() {
  if have batcat && ! have bat; then
    mkdir -p "$BIN_DIR"
    ln -sfn "$(relative_target "$(command -v batcat)" "$BIN_DIR/bat")" "$BIN_DIR/bat"
    log "创建 bat -> batcat 软链接"
  fi
}

ensure_starship() {
  have starship && return 0

  log "通过官方脚本安装 Starship..."
  mkdir -p "$BIN_DIR"
  if ! curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$BIN_DIR"; then
    warn "Starship 安装失败"
  fi
}

ensure_fd_alias() {
  if have fdfind && ! have fd; then
    mkdir -p "$BIN_DIR"
    ln -sfn "$(relative_target "$(command -v fdfind)" "$BIN_DIR/fd")" "$BIN_DIR/fd"
    log "创建 fd -> fdfind 软链接"
  fi
}

install_deps() {
  log "检查并安装依赖..."
  if have apt-get; then
    apt_install git curl unzip tar ca-certificates fd-find ripgrep bat htop build-essential cmake gdb make zsh || warn "部分 apt 依赖安装失败"
  else
    warn "未检测到 apt-get；跳过系统包安装，仅尝试常用工具安装"
  fi

  ensure_fd_alias
  ensure_bat_alias
  ensure_fzf
  ensure_tmux
  ensure_neovim
  ensure_lazygit
  ensure_yazi
  ensure_zoxide
  ensure_eza
  ensure_starship

  if have zsh && [ "$(basename "${SHELL:-bash}")" != "zsh" ]; then
    warn "当前登录 shell 不是 zsh，可运行: chsh -s $(command -v zsh)"
  fi
  if ! have opencode; then
    warn "未检测到 opencode；opencode.nvim 需要它，可安装后重启 Neovim（例如 npm i -g @opencode/cli）"
  fi
}

install_plugins() {
  log "安装插件与工具链..."

  # tmux plugins (TPM)
  mkdir -p "$HOME/.tmux/plugins"
  if [ ! -d "$HOME/.tmux/plugins/tpm/.git" ]; then
    if ! git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"; then
      warn "TPM 下载失败，请手动 clone tmux-plugins/tpm 到 ~/.tmux/plugins/tpm"
    fi
  fi

  if have tmux && [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
    local had_sessions=0
    if tmux list-sessions >/dev/null 2>&1; then
      had_sessions=1
    fi
    tmux -f "$CONFIG_DIR/tmux/tmux.conf" start-server 2>/dev/null || true
    "$HOME/.tmux/plugins/tpm/bin/install_plugins" || warn "部分 tmux 插件安装失败，可在 tmux 中按 prefix + I 重试"
    if [ "$had_sessions" -eq 0 ] && ! tmux list-sessions >/dev/null 2>&1; then
      tmux kill-server 2>/dev/null || true
    fi
  else
    warn "缺少 tmux 或 TPM，跳过 tmux 插件安装"
  fi

  # Neovim plugins + Mason tools
  if have nvim; then
    log "同步 Neovim 插件（Lazy sync）..."
    nvim --headless "+Lazy! sync" +qa || warn "Lazy sync 失败，请启动 Neovim 后执行 :Lazy sync"
    log "安装 Mason 工具（clangd / lua-language-server / stylua / shfmt）..."
    nvim --headless "+MasonInstall clangd lua-language-server stylua shfmt" +qa \
      || warn "Mason 工具安装失败，请启动 Neovim 后执行 :MasonInstall clangd lua-language-server stylua shfmt"
  else
    warn "缺少 nvim，跳过 Neovim 插件安装"
  fi

  # Yazi flavors / packages
  if have ya; then
    log "安装 Yazi packages..."
    (cd "$CONFIG_DIR/yazi" && ya pkg install) || warn "Yazi package 安装失败，可在 Yazi 配置目录执行 ya pkg install"
  else
    warn "缺少 ya，跳过 Yazi package 安装"
  fi
}

main() {
  configure_proxy
  link_configs
  if [ "$SKIP_DEPS" -eq 0 ]; then
    install_deps
  else
    log "已跳过依赖安装（--skip-deps）"
  fi
  if [ "$SKIP_PLUGINS" -eq 0 ]; then
    install_plugins
  else
    log "已跳过插件安装（--skip-plugins）"
  fi
  log "恢复完成。请重新打开终端；tmux 中按 prefix + I 可重载插件，Neovim 首次启动会加载 LazyVim。"
}

main "$@"
