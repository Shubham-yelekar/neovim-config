#!/usr/bin/env bash
# Git branch segment for the tmux status-right, styled to continue the
# folder segment drawn in conf/status.conf. Prints nothing outside a repo,
# so the segment disappears instead of showing an empty pill.
#
#   status-git.sh <path>

dir=${1:-$PWD}

branch=$(git -C "$dir" branch --show-current 2>/dev/null) || exit 0

# Detached HEAD has no branch name; show the short sha like wezterm.lua does.
if [[ -z $branch ]]; then
  branch=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null) || exit 0
fi

[[ -n $branch ]] || exit 0

printf '#[bg=#313244,fg=#45475a]\xee\x82\xb2#[bg=#45475a,fg=#a6e3a1] \xf3\xb0\x98\xac  %s ' "$branch"
