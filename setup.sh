#!/bin/bash

# Install homebrew and tools (optional)
echo "Installing Homebrew..."
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

echo "Installing apps..."
cd ~/.dotfiles && brew bundle

# configuring omp
omp_agent="$HOME/.omp/agent"
if command -v omp >/dev/null && [ ! -e "$omp_agent/config.yml" ]; then
    echo "Restoring OMP settings..."
    mkdir -p "$omp_agent" || exit 1
    install -m 600 "$HOME/.dotfiles/omp-config.yml" "$omp_agent/config.yml" || exit 1
    if [ ! -e "$omp_agent/AGENTS.md" ]; then
        cp "$HOME/.dotfiles/.omp/agent/AGENTS.md" "$omp_agent/AGENTS.md" || exit 1
    fi
fi

# echo "Installing sdkman"
# curl -s "https://get.sdkman.io" | bash
# source "$HOME/.sdkman/bin/sdkman-init.sh"
# echo "Installing java"
# sdk install java
# echo "Installing gradle"
# sdk install gradle

# Symlink dotfiles (optional)
echo "Stowing..."
stow .

echo "Installing tmux plugins..."
if [ ! -d "$HOME/.config/tmux/plugins/tpm/.git" ]; then
    git clone https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"
fi
# configuring tmux
for plugin_dir in "$HOME/.config/tmux/plugins/"*; do
    [ -d "$plugin_dir" ] || continue
    [ "$plugin_dir" = "$HOME/.config/tmux/plugins/tpm" ] && continue
    rmdir "$plugin_dir" 2>/dev/null || true
done
"$HOME/.config/tmux/plugins/tpm/bin/install_plugins"

# configure global gitignore
git config --global core.excludesfile ~/.gitignore_global

# make dock appear faster from hidden (preference)
defaults write com.apple.dock autohide-delay -float 0; defaults write com.apple.dock autohide-time-modifier -float 0.3; killall Dock

echo "You're all set..."
echo "Well...except for system settings :>>>>"
