# dotfiles

tmux, zsh, fzf and Neovim configuration.

| Directory | Contents |
| --- | --- |
| `tmux/` | `.tmux.conf` (TPM plugins, Claude Code palette) and `tmux-panel.sh`, the command panel on `prefix *` |
| `zsh/` | `.zshrc` for oh-my-zsh, with fzf, mise and zoxide |
| `fzf/` | `.fzf.zsh`, the key bindings and completion loader |
| `bin/` | `rgf`, `loop`, `loopx` and `fzf-env-vars`, linked into `~/.local/bin` |
| `nvim/` | Neovim config based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim), using `vim.pack` |

## Install

```bash
./install.sh
```

This links each config into place, moving any existing file to `<name>.bak-<timestamp>`, and installs oh-my-zsh, fzf, TPM and the zsh plugins if they're missing. The configs also expect fd, ripgrep, bat, zoxide and mise on the `PATH`. Start tmux and press `prefix I` to install its plugins.

Machine-specific settings go in `~/.zshrc.local` and `~/.tmux.local.conf`, which are sourced if they exist and stay out of this repo.

## License

MIT. See [LICENSE](LICENSE). The Neovim config is derived from kickstart.nvim; see [nvim/LICENSE.md](nvim/LICENSE.md).
