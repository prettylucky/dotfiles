skip_global_compinit=1

# ===== 环境变量与 PATH（从 .bashrc 迁移）=====
export TLDR_LANGUAGE=zh
export EDITOR=nvim
export VISUAL=nvim

export LS_COLORS="ow=01;34:tw=01;34"

export PATH="$HOME/.local/bin:$HOME/.vcpkg/vcpkg:$PATH"

# 移除 WSL 继承的 /mnt PATH，解决 Tab 补全慢
path=(${path:#/mnt/*})

# 重新加入 VS Code 的 Windows PATH
[[ -d "/mnt/d/Software/Microsoft VS Code/bin" ]] && path+=("/mnt/d/Software/Microsoft VS Code/bin")

typeset -U path PATH
export PATH
