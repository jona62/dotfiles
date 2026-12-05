case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="${PATH:+$PATH:}$HOME/.local/bin" ;; esac

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(
  git
  tmux
  you-should-use
  zsh-autosuggestions
  fast-syntax-highlighting
  mise
)
# Lighter blue for directories in ls: the system default (256-colour 27) is too dark on a dark background.
export LS_COLORS="${LS_COLORS}:di=1;38;5;75"
source $ZSH/oh-my-zsh.sh

# Machine-specific settings, kept out of the dotfiles repo. Sourced before the tool setup below,
# so pyenv and mise stay ahead of anything it adds to PATH.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

alias ll='ls -l'
alias la='ls -al'
alias workspace='cd ~/workspace'
alias path='print -l $path'
# Listening TCP ports and the process that owns each (ss doesn't exist on macOS)
if [[ $OSTYPE == darwin* ]]; then alias ports='lsof -iTCP -sTCP:LISTEN -nP'; else alias ports='ss -tlnp'; fi

# fzf: list files with fd (skips .git and gitignored paths such as build/), and preview them with bat on Ctrl-T
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --line-range :200 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export EDITOR=nvim
export BAT_PAGER="less -RF"

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init -)"
  eval "$(pyenv virtualenv-init -)"
fi

# zoxide: z <part of a path> jumps to the best match among directories you've visited (installed by mise)
eval "$(zoxide init zsh)"
