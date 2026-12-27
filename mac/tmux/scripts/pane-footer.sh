#!/usr/bin/env bash
# Pane footer for tmux's pane-border-format (conf/status.conf): the same bar
# the shell prompt draws outside tmux - path, then branch.
#
#    ~/../code/Github/neovim-config  main ✱ 
#
#   pane-footer.sh <path> <pane_active>

dir=${1:-$PWD}

if [[ $2 == 1 ]]; then
  bg='#45475a' path_fg='#89b4fa' branch_fg='#a6e3a1' dirty_fg='#f9e2af'
else
  bg='#313244' path_fg='#7f849c' branch_fg='#7f849c' dirty_fg='#7f849c'
fi

# Path: $HOME as ~, and past three folders deep, the root then .. then the
# last three - oh-my-posh's agnoster_short, which the prompt copies too.
path=$dir root=/
if [[ $path == "$HOME" || $path == "$HOME"/* ]]; then
  path=${path#"$HOME"} root='~/'
fi
# Indexes counted by hand: macOS ships bash 3.2, which has no ${a[-1]}.
IFS=/ read -ra parts <<< "${path#/}"
if (( ${#parts[@]} > 3 )); then
  n=${#parts[@]}
  shown="${root}../${parts[n-3]}/${parts[n-2]}/${parts[n-1]}"
elif (( ${#parts[@]} )); then
  shown="${root}$(IFS=/; echo "${parts[*]}")"
else
  shown=${root%/}
  shown=${shown:-/}
fi

out="#[bg=$bg,fg=$path_fg] $shown "

# Branch, or the short sha on a detached HEAD. Nothing outside a repo.
branch=$(git -C "$dir" branch --show-current 2>/dev/null)
if [[ $? -eq 0 && -z $branch ]]; then
  branch=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)
fi
if [[ -n $branch ]]; then
  fg=$branch_fg
  if [[ -n $(git -C "$dir" status --porcelain 2>/dev/null | head -1) ]]; then
    fg=$dirty_fg branch+=' ✱'
  fi
  out+="#[fg=#6c7086]\xee\x82\xb1#[fg=$fg] $branch "
fi

printf "%b" "$out#[bg=default,fg=$bg]\xee\x82\xb0#[default]"
