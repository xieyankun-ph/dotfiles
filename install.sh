#!/bin/bash
set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Installing dotfiles from $DOTFILES_DIR"

# 创建软链接函数
link() {
    local src="$DOTFILES_DIR/$1"
    local dst="$HOME/$1"
    if [ -f "$dst" ] && [ ! -L "$dst" ]; then
        echo "  备份已有文件: $dst -> $dst.bak"
        mv "$dst" "$dst.bak"
    fi
    ln -sf "$src" "$dst"
    echo "  链接: $dst -> $src"
}

echo ""
echo "==> 链接配置文件..."
link .zshrc
link .gitconfig
link .gitignore_global
link .tmux.conf
link .p10k.zsh

echo ""
echo "==> 初始化 .zshrc.secret..."
if [ ! -f "$HOME/.zshrc.secret" ]; then
    cp "$DOTFILES_DIR/.zshrc.secret.tpl" "$HOME/.zshrc.secret"
    echo "  已创建 ~/.zshrc.secret，请填入真实的 API keys"
else
    echo "  ~/.zshrc.secret 已存在，跳过"
fi

echo ""
echo "==> 初始化 .gitconfig.local..."
if [ ! -f "$HOME/.gitconfig.local" ]; then
    cp "$DOTFILES_DIR/.gitconfig.local.tpl" "$HOME/.gitconfig.local"
    echo "  已创建 ~/.gitconfig.local，请填入邮箱等信息"
else
    echo "  ~/.gitconfig.local 已存在，跳过"
fi

# Codespace 环境额外安装
if [ -n "$CODESPACES" ]; then
    echo ""
    echo "==> 检测到 Codespace 环境，安装依赖..."

    # zsh
    if ! command -v zsh &> /dev/null; then
        sudo apt-get update -q && sudo apt-get install -y zsh
    fi

    # oh-my-zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi

    # zsh 插件
    ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
        git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
    fi
    if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
        git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
    fi

    # p10k 主题
    if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
        git clone --depth=1 https://github.com/romkatv/powerlevel10k "$ZSH_CUSTOM/themes/powerlevel10k"
    fi

    # 设置默认 shell 为 zsh
    sudo chsh -s "$(which zsh)" "$USER" 2>/dev/null || true

    echo "  Codespace 依赖安装完成"
fi

echo ""
echo "Done! 请执行: source ~/.zshrc"
