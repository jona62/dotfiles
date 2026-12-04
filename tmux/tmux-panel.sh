#!/usr/bin/env bash
# Command panel for tmux, opened by prefix * in the directory of the pane it was opened from.
# Looks up shortcuts (from SHORTCUTS.md), finds files, greps, and opens scratch notes or a throwaway Claude.
set -u
export PATH="$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$HOME/.fzf/bin:$PATH"
# Shell-quoted, since fzf runs the commands they appear in through a shell
SELF=$(printf %q "$(realpath "$0")")
NOTES=$(printf %q ~/scripts/scratch.md)
TAB=$'\t'

# Every source prints "kind<TAB>value<TAB>line<TAB>display". The kind decides what the keys do, and the
# line (1 when there is none, since read collapses empty tab-separated fields) is where grep matched.
src() {
  case $1 in
    shortcuts)
      awk -F'|' '
        /^## / { split($0, w, " "); section = tolower(w[2]) }
        /^\| / && section != "" && $2 !~ /^ *-+ *$/ && $3 !~ /^ *(Does|File) *$/ {
          keys = $2; desc = $3; gsub(/^ +| +$/, "", keys); gsub(/^ +| +$/, "", desc)
          code = keys; sub(/^[^`]*`/, "", code); sub(/`.*/, "", code)
          kind = code ~ /^prefix / ? "tmux" : section == "zsh" ? "zsh" : "ref"
          gsub(/`/, "", keys); gsub(/\*\*/, "", desc)
          printf "%s\t%s\t1\t%-6s %-34s %s\n", kind, code, section, keys, desc
        }' ~/scripts/SHORTCUTS.md ;;
    files) fd --type f --hidden --exclude .git --strip-cwd-prefix | awk -v OFS="$TAB" '{ print "file", $0, 1, $0 }' ;;
    # ./ stops rg from searching stdin instead of the directory. Tab-separated fields keep colons in file names intact.
    grep) [ -n "${2:-}" ] && rg --line-number --no-heading --color=never --smart-case --field-match-separator "$TAB" -- "$2" ./ |
            awk -F"$TAB" -v OFS="$TAB" '{ f = substr($1, 3); m = substr($0, length($1 $2) + 3); print "grep", f ":" $2, $2, f ":" $2 ":" m }' ;;
  esac
}

preview() {
  IFS=$TAB read -r kind value line _ <<<"$1"
  case $kind in
    file) bat --color=always --style=numbers --line-range :300 -- "$value" ;;
    grep) bat --color=always --style=numbers --highlight-line "$line" -- "${value%:*}" ;;
  esac
}

# enter: run a tmux shortcut, or type the command / path into the pane (without running it)
# copy: copy to the Mac clipboard (OSC 52 through tmux)    open: open the file in nvim in a split beside the pane
act() {
  IFS=$TAB read -r kind value line _ <<<"$2"
  [ -n "$kind" ] || return
  local text=$value file=$value
  [ "$kind" = grep ] && file=${value%:*}
  # Shortcut commands are typed up to their first placeholder, e.g. "rgf <pattern>" becomes "rgf "
  [ "$kind" = zsh ] && text="$(sed -E 's/ *[<"…].*//' <<<"$value") "
  [ "$kind" = file ] || [ "$kind" = grep ] && text=$(printf '%q' "$file")
  case $1 in
    copy)
      printf '%s' "$text" | tmux load-buffer -w -t "$PANEL_CLIENT" -
      tmux display-message -l -c "$PANEL_CLIENT" "Copied: $text" ;;
    open)
      [ "$kind" = file ] || [ "$kind" = grep ] &&
        tmux split-window -h -t "$PANEL_PANE" -c "$PWD" nvim +"$line" -- "$file" ;;
    enter)
      case $kind in
        tmux) # Replay the keys on the client once this popup has closed, so popups they open can show
          local key=${value#prefix }
          tmux run-shell -b -d 0.2 -C "send-keys -K -c '$PANEL_CLIENT' $(tmux show -gv prefix) '${key%% *}'" ;;
        ref) ;;
        *) # Only type into a shell, so keys never land in nvim or another program by accident
          if [[ $(tmux display -p -t "$PANEL_PANE" '#{pane_current_command}') =~ ^-?(zsh|bash|sh)$ ]]; then
            tmux send-keys -t "$PANEL_PANE" -l -- "$text"
          else
            act copy "$2"
          fi ;;
      esac ;;
  esac
}

# Start a throwaway Claude here, seeded with the query and pointed at the recent output of the pane
agent() {
  local ctx=${XDG_CACHE_HOME:-$HOME/.cache}/tmux-panel/pane-${PANEL_PANE#%}.txt
  mkdir -p "${ctx%/*}" && tmux capture-pane -pJ -t "$PANEL_PANE" -S -300 >"$ctx"
  local note="The last 300 lines of the terminal I opened you from are in $ctx. Read it if my request refers to it."
  exec claude --append-system-prompt "$note" ${1:+"$1"}
}

case ${1:-} in
  src | preview | act | agent) "$@"; exit ;;
esac

# The pane and client this popup was opened from (display-popup -e doesn't expand formats)
export PANEL_PANE=$(tmux display -p '#{pane_id}') PANEL_CLIENT=$(tmux display -p '#{client_name}')

mode() { echo "unbind(change)+enable-search+change-prompt($1> )+change-preview-window($2)+reload($SELF src $1)"; }
HELP='enter run or type into pane · ^Y copy · ^O open in nvim split · ^S back to shortcuts · esc close'
src shortcuts | fzf --reverse --tiebreak index --delimiter "$TAB" --with-nth 4.. --prompt 'shortcuts> ' \
  --header '^F files  ^G grep  ^E notes  ^A claude  · ? keys' \
  --color 'header:#999999,prompt:#d77757,pointer:#d77757,hl:#d77757,hl+:#d77757,info:#505050,border:#505050,separator:#505050' \
  --preview "$SELF preview {}" --preview-window hidden \
  --bind "start:unbind(change)" \
  --bind "ctrl-s:$(mode shortcuts hidden)" \
  --bind "ctrl-f:$(mode files right,55%)" \
  --bind "ctrl-g:rebind(change)+disable-search+change-prompt(grep> )+change-preview-window(right,55%,+{3}/2)+reload($SELF src grep {q})" \
  --bind "change:reload($SELF src grep {q})" \
  --bind "enter:become($SELF act enter {})" \
  --bind "ctrl-y:become($SELF act copy {})" \
  --bind "ctrl-o:become($SELF act open {})" \
  --bind "?:transform:[ -n {q} ] && echo 'put(?)' || echo 'change-header:$HELP'" \
  --bind "ctrl-e:become(nvim $NOTES)" \
  --bind "ctrl-a:become($SELF agent {q})"
