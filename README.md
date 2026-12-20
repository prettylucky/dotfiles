# dotfiles

Linux / WSL 个人配置备份：tmux、Neovim（LazyVim）、Yazi。

> 只保存配置文件，不保存插件源码、二进制文件、缓存、登录凭据或数据库。

## 目录结构

```text
.
├── restore.sh                         # 一键恢复脚本
└── .config/
    ├── nvim/                          # LazyVim 配置
    │   ├── init.lua
    │   ├── lazy-lock.json             # 插件版本锁
    │   ├── lazyvim.json               # 已启用的 LazyExtras
    │   ├── lua/config/                # options / keymaps / autocmds / lazy
    │   └── lua/plugins/               # 插件配置（colorscheme、explorer、opencode、terminal...）
    ├── tmux/
    │   └── tmux.conf                  # TPM、Nord、CPU/RAM、resurrect/continuum
    └── yazi/
        ├── package.toml               # Catppuccin flavors 等包声明
        └── theme.toml                 # dark/light flavor 选择
```

## 一键恢复

```bash
git clone https://github.com/prettylucky/dotfiles.git ~/dotfiles
cd ~/dotfiles
./restore.sh
```

恢复脚本会：

1. 将 `~/.config/nvim`、`~/.config/tmux/tmux.conf`、`~/.config/yazi/{theme,package}.toml` 软链接到仓库
   - 已有文件会先备份为 `*.bak.YYYYMMDD-HHMMSS`
2. 安装依赖：
   - `git`、`curl`、`unzip`、`tar`
   - `fzf`、`fd`（`fd-find`）、`ripgrep`、`build-essential`、`cmake`、`gdb`
   - tmux >= 3.4（apt 版本过旧时尝试源码编译到 `~/.local`）
   - Neovim >= 0.11（缺失或过旧时下载官方最新系统包到 `~/.local/opt/nvim`）
   - `lazygit`、`yazi`、`zoxide`
3. 安装插件/包：
   - TPM：`~/.tmux/plugins/tpm` 及 `tmux.conf` 中的插件
   - LazyVim：`nvim --headless "+Lazy! sync" +qa`
   - Mason：`clangd`、`lua-language-server`、`stylua`、`shfmt`
   - Yazi：`cd ~/.config/yazi && ya pkg install`

### 选项

```bash
./restore.sh --skip-deps       # 只恢复配置软链接，不安装依赖
./restore.sh --skip-plugins    # 恢复配置并装依赖，但不安装插件/flavors
./restore.sh --skip-deps --skip-plugins  # 离线只恢复配置
./restore.sh --help
```

> 建议在 WSL Ubuntu/Debian（x86_64 或 aarch64）使用。非 Debian 系统需要手动安装对应依赖；脚本在缺包时会继续并给出提示。

## 依赖说明

- **tmux**：配置要求 >= 3.4（`allow-passthrough all`、truecolor、TPM、prefix-highlight、tmux-cpu、nordtheme、resurrect、continuum）
- **Neovim**：LazyVim 需要较新的 Neovim；当前锁定版本见 `lazy-lock.json`
- **Yazi**：`package.toml` 使用 `yazi-rs/flavors:catppuccin-latte` 与 `catppuccin-mocha`，`ya pkg install` 会下载到 `~/.config/yazi/flavors/`（不提交到本仓库）
- **OpenCode**：`opencode.nvim` 插件需要 `opencode` 命令；脚本不自动登录/安装它，检测不到会提示。安装后可运行：
  ```bash
  npm install -g @opencode/cli
  ```
- **C++ 开发**：clangd 由 Mason 安装；项目自身还需要 g++/cmake/vcpkg 等（按需安装，不在本仓库内）

## 首次启动

```bash
# 重新加载 shell / 确保 ~/.local/bin 在 PATH 中
hash -r

tmux        # 如插件未自动加载，按 prefix + I (Ctrl+b I)
nvim        # 首次启动会自动加载 LazyVim 并同步插件
yazi        # 会读取 ~/.config/yazi/theme.toml 与 package.toml
```

如需让 zoxide 的 `z` / `zi` 在 zsh 中生效，在 `~/.zshrc` 添加：

```zsh
eval "$(zoxide init zsh)"
```

## 不包含的内容

- 插件源码（`~/.tmux/plugins`、`~/.local/share/nvim/lazy`、`~/.local/share/nvim/mason`）
- `~/.config/opencode/service.json`、OpenCode 数据库、API Key
- `~/.ssh`、`~/.gnupg`、`~/.npmrc`、`~/.config/shell_gpt/.sgptrc` 等凭据
- shell 历史、缓存、日志、二进制文件
- `vcpkg`、C++ 业务项目和构建产物
