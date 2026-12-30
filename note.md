# 常用软件
## dotfiles
配置文件统一放在 ~/dotfiles 文件夹中软连接至 .confg/** 文件夹下，并维护恢复脚本，由git管理。

## shell
- shell：zsh
- 配置框架: zim
- prompt：starship

"小工具"
- fzf: 模糊查找文件, ctrl+r 模糊查找历史记录，ctrl+t 交互式查找文件并将文件路径输出，alt+c 搜索目录并自动进入（有点类似zi）
- zoxide: 快速智能进入目录，替代cd
- bat: 带颜色的cat
- ripgrep: grep替代品
- fd: find替代品，相比于fzf，fd属于精确查找，可以在脚本中使用，日常终端交互使用fzf.
- eza：ls替代品
- htop: top 替代品
- lazygit

"网络测试工具"
- nmap
- nc
- tcpdump
- nslookup: DNS查询，name server look up

## tmux

- 主配置：`~/.config/tmux/tmux.conf`
- 插件目录：`~/.tmux/plugins`（配置中显式设置 `TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins/"`，避免 XDG 配置下 TPM 改用 `~/.config/tmux/plugins`）
- tmux 版本：3.8a（`~/.local/bin/tmux`，旧的 `/usr/bin/tmux` 3.2a 已移除）
- 插件管理：TPM（`prefix + I` 安装，`prefix + U` 更新；prefix 为 `Ctrl+b`）

已安装插件（9 个）：

- `tmux-plugins/tpm`：tmux 插件管理器
- `tmux-plugins/tmux-sensible`：更合理的默认设置
- `tmux-plugins/tmux-prefix-highlight`：状态栏前缀键高亮（显示 `^B`）
- `tmux-plugins/tmux-yank`：复制到系统剪贴板
- `tmux-plugins/tmux-cpu`：状态栏显示 CPU 使用率
- `christoomey/vim-tmux-navigator`：Neovim/Vim 与 tmux 分屏无缝跳转（`Ctrl+h/j/k/l`）
- `nordtheme/tmux`：Nord 配色主题
- `tmux-plugins/tmux-resurrect`：手动保存/恢复 tmux 环境（`prefix + Ctrl+s` 保存，`prefix + Ctrl+r` 恢复）
- `tmux-plugins/tmux-continuum`：自动保存与启动时自动恢复；当前配置 `@continuum-save-interval '15'`、`@continuum-restore 'on'`




## neovim

### 当前配置（LazyVim）

- 使用 **LazyVim starter**：`~/.config/nvim/`
- 插件管理：`lazy.nvim`，leader 键为空格

在 LazyVim 基础上新增的插件：

- `~/.config/nvim/lua/plugins/colorscheme.lua`
  - `shaunsingh/nord.nvim`
- `~/.config/nvim/lua/plugins/tmux-navigator.lua`
  - `christoomey/vim-tmux-navigator`



## lazygit

## yazi/ranger



# 常用命令
## nmap
- `nmap -sn 192.168.0.1/24`：扫描网段内存活的主机。（-sn 表示不扫描端口，只做主机存活探测; 另外有 -sP 表示不做ping，适合ban ping的网络场景）
- `nmap 192.168.0.1`: 不加参数，默认扫描主机常见端口。(-sS root权限默认扫描方式,SYN半开扫描，不做完整tcp连接； 非root权限执行时默认使用 -sT 参数，使用tcp全连接探测)

## tcpdump
- `tcpdump -i eth0 -nn -w output_path 'src/dst host 192.168.1.1 and port 80 and tcp'`
- -i: 指定网卡
- -nn: -n不做域名解析，-nn不做域名解析&端口解析
- -w: 指定抓包输出路径，不加-w默认不保存数据包。

## tar
- `tar -czvf a.tar.gz dir/`: -c --create创建，-z --gzip 使用gzip压缩，-v --verbose 详细， -f --file 文件名（后面紧跟压缩文件名）
- `tar -xzvf a.tar.gz -C /dir/`: -x --extract 解压缩， -C 指定目录，如果不指定则解压在当前目录

## 其他常用
- ps aux | grep xx : 查进程
- ss -tlnp | grep xx : 查端口, -t --tcp, -l --listen, -n numeric 不做名称解析，以数字形式显示ip和端口, -p --processes 显示占用端口的进程名和pid
- nc -zv 192.168.1.1 22 : 测试端口连通性
- curl -I www.baidu.com : 测试http站点状态，-I --head只显示响应头
- mkdir -p /xx/xx : -p 递归创建目录, --parents，表示一并创建父目录
- cp -r /xx/xx/ /yy : -r 拷贝文件夹需要加 -r --recursive 递归
- grep -i xxx ： -i --ignore 忽略大小写
- ln -s target link : -s创建软链接，不加创建硬链接。（ln -sfn new-version current 强制更新软链接指向新目标）
