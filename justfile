set shell := ["bash", "-uc"]

root := justfile_directory()

default:
    @just --list

vim:
    ln -sf {{root}}/.vimrc ~/.vimrc

nvim:
    rm -rf ~/.config/nvim
    ln -sf {{root}}/nvim ~/.config/nvim

tmux:
    ln -sf {{root}}/.tmux.conf ~/.tmux.conf
    mkdir -p ~/.config/tmux
    ln -sf {{root}}/tmux/tmux-window-name.sh ~/.config/tmux/tmux-window-name.sh
    ln -sf {{root}}/tmux/tmux-pane-border.sh ~/.config/tmux/tmux-pane-border.sh
    ln -sf {{root}}/tmux/tmux-split.sh ~/.config/tmux/tmux-split.sh
    ln -sf {{root}}/tmux/tmux-open.sh ~/.config/tmux/tmux-open.sh
    test -d ~/.tmux/plugins/tpm || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

alacritty:
    git submodule update --init --recursive
    rm -rf ~/.config/alacritty
    ln -sf {{root}}/alacritty ~/.config/alacritty

bash:
    ln -sf {{root}}/bash/.bashrc ~/.bashrc
    mkdir -p ~/.local/bin
    ln -sf {{root}}/bash/git-clean-worktrees ~/.local/bin/git-clean-worktrees
    ln -sf {{root}}/bash/git-acp ~/.local/bin/git-acp
    ln -sf {{root}}/bash/cresume ~/.local/bin/cresume
    ln -sf {{root}}/bash/dce ~/.local/bin/dce

lazygit:
    mkdir -p ~/.config/lazygit
    ln -sf {{root}}/lazygit/config.yml ~/.config/lazygit/config.yml

atuin:
    mkdir -p ~/.config/atuin
    ln -sf {{root}}/atuin/config.toml ~/.config/atuin/config.toml

herdr:
    mkdir -p ~/.config/herdr
    ln -sf {{root}}/herdr/config.toml ~/.config/herdr/config.toml
    ln -sf {{root}}/herdr/herdr-fzf-url.sh ~/.config/herdr/herdr-fzf-url.sh

btop:
    mkdir -p ~/.config/btop
    ln -sf {{root}}/btop/btop.conf ~/.config/btop/btop.conf

claude:
    mkdir -p ~/.claude/skills
    for d in {{root}}/claude/skills/*/; do ln -sfn "$d" ~/.claude/skills/"$(basename "$d")"; done
    mkdir -p ~/.claude/output-styles
    for f in {{root}}/claude/output-styles/*.md; do ln -sf "$f" ~/.claude/output-styles/"$(basename "$f")"; done
    just mcp

# ~/.claude.json holds runtime state and gets rewritten, so register servers instead of a symlink
mcp:
    for name in $(jq -r 'keys[]' {{root}}/claude/mcp.json); do \
        claude mcp remove -s user "$name" >/dev/null 2>&1 || true; \
        claude mcp add-json -s user "$name" "$(jq -c --arg n "$name" '.[$n]' {{root}}/claude/mcp.json)"; \
    done

symlink: hooks vim nvim tmux herdr alacritty bash lazygit atuin btop claude

# linux only
fonts:
    mkdir -p ~/.local/share/fonts
    cp {{root}}/fonts/UbuntuMono* ~/.local/share/fonts

install:
    brew update
    brew install -f \
        just tmux neovim lazygit git-delta ripgrep alacritty \
        vim luarocks raycast \
        zoxide fzf direnv \
        pyenv \
        atuin bash-preexec jq entr hyperfine mtr termshark lazydocker btop
    brew install --cask obsidian
    brew install --cask font-ubuntu-mono-nerd-font
    just alacritty
hooks:
    git config core.hooksPath .beads/hooks
