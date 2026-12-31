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

# Miasma-Phosphor: the dot and icon in bg3, the branch in sage.
# \xee\x9c\xa5 is U+E725, the Nerd Font git-branch glyph wezterm.lua uses.
printf '#[fg=#16402a]\xc2\xb7 \xee\x9c\xa5 #[fg=#9bb89b]%s' "$branch"
