# LinuxHomeConfig

Linux / WSL 家目录常用配置（tmux、Neovim）。只保存配置文件，不保存插件源码。

## 文件

- `.config/tmux/tmux.conf`：tmux 配置（WSL + Windows Terminal，启用 truecolor、剪贴板 OSC 52、TPM 插件）
- `.config/nvim/init.lua`：Neovim 配置（lazy.nvim 插件管理）
- `.config/nvim/lazy-lock.json`：lazy.nvim 插件版本锁文件

## 恢复步骤

### tmux

```bash
mkdir -p ~/.config/tmux
cp .config/tmux/tmux.conf ~/.config/tmux/tmux.conf

# 安装 TPM（插件管理器），插件源码不需要上传
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# 启动 tmux 后按 prefix + I（默认 Ctrl+b 然后 I）安装配置中声明的插件
tmux
```

要求 tmux >= 3.4（配置使用了 `allow-passthrough all`）。剪贴板链路：Windows Terminal + tmux 3.8a + `set -g set-clipboard on` + `set -g allow-passthrough all`。

已安装插件（由 TPM 自动拉取）：

- tmux-plugins/tpm
- tmux-plugins/tmux-sensible
- tmux-plugins/tmux-prefix-highlight
- tmux-plugins/tmux-yank
- tmux-plugins/tmux-cpu
- christoomey/vim-tmux-navigator
- nordtheme/tmux

### Neovim

```bash
mkdir -p ~/.config/nvim
cp .config/nvim/init.lua ~/.config/nvim/init.lua
cp .config/nvim/lazy-lock.json ~/.config/nvim/lazy-lock.json

# 首次启动 Neovim 会自动安装 lazy.nvim 及配置中的插件
nvim
```

如需恢复插件到锁定版本：

```vim
:Lazy restore
```
