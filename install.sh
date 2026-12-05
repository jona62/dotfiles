#!/usr/bin/env bash
# Link these configs into $HOME, moving anything already there to <name>.bak-<timestamp>,
# then install oh-my-zsh, fzf, TPM and the zsh plugins if they're missing.
set -euo pipefail
DOT=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d%H%M%S)

link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak-$STAMP" && echo "moved $2 to $2.bak-$STAMP"; fi
  ln -sfn "$DOT/$1" "$2"
}

link tmux/.tmux.conf ~/.tmux.conf
link tmux/tmux-panel.sh ~/scripts/tmux-panel.sh
link zsh/.zshrc ~/.zshrc
link fzf/.fzf.zsh ~/.fzf.zsh
link nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
for f in "$DOT"/bin/*; do link "bin/${f##*/}" ~/.local/bin/"${f##*/}"; done

clone() { [ -d "$2" ] || git clone --depth 1 "https://github.com/$1" "$2"; }
clone ohmyzsh/ohmyzsh ~/.oh-my-zsh
[ -d ~/.fzf ] || { clone junegunn/fzf ~/.fzf && ~/.fzf/install --bin; }
clone tmux-plugins/tpm ~/.tmux/plugins/tpm
plugins=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins
clone zsh-users/zsh-autosuggestions "$plugins/zsh-autosuggestions"
clone zdharma-continuum/fast-syntax-highlighting "$plugins/fast-syntax-highlighting"
clone MichaelAquilina/zsh-you-should-use "$plugins/you-should-use"

echo "Done. Start tmux and press prefix I to install its plugins."
