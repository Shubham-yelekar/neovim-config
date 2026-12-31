#!/bin/bash
set -eu

pane=$1
link=$2
case "$link" in
  *://*) exec "$(dirname "$0")/open-url.sh" "$link" ;;
esac

# Accept paths from rg and compiler output, including an optional column.
[[ $link =~ ^(.+):([1-9][0-9]*):[0-9]+:?$ || $link =~ ^(.+):([1-9][0-9]*):?$ ]] || exit 0
path=${BASH_REMATCH[1]}
line=${BASH_REMATCH[2]}
cwd=$(tmux display-message -p -t "$pane" '#{pane_current_path}')
case "$path" in
  /*) ;;
  "~/"*) path=$HOME/${path:2} ;;
  *) path=$cwd/$path ;;
esac
[[ -f $path ]] || exit 0

. "$(dirname "$0")/lib/nvim-detect.sh"
panes=$(tmux list-panes -t "$pane" -F '#{pane_id}|#{pane_pid}|#{pane_current_command}|#{@nvim_server}')
while IFS='|' read -r id pid cmd server; do
  [[ -S $server ]] && pane_runs_nvim "$pid" "$cmd" || continue
  # Vim single-quoted strings escape a literal quote by doubling it.
  escaped=${path//\'/\'\'}
  if nvim --server "$server" --remote-expr "v:lua.TmuxOpenFile('$escaped', $line)" >/dev/null; then
    tmux select-pane -t "$id"
    exit 0
  fi
done <<< "$panes"

tmux split-window -h -t "$pane" -c "$cwd" nvim "+$line" "$path"
