# One-line prompt for the Git Bash that Neovim runs (floaterm, :terminal).
#
# Sourced from ~/.bashrc, and only when $NVIM is set - Neovim exports it into
# every terminal it starts - so a plain Git Bash window keeps Git's prompt.
# ~/.bashrc is the hook because nvim starts bash as a non-login shell: it never
# reads ~/.bash_profile, and Git's /etc/profile.d/git-prompt.sh runs at the end
# of /etc/bash.bashrc and overwrites any PS1 set before it.
#
# Git's prompt is three lines (blank, user@host MINGW64 path, then $) and the
# blank one is the gap at the top of every new terminal. This is one line:
#
#   ~/shubham-git/neovim-config/win/wezterm main ❯
#
# the path in grey with the folder itself in bold text, branch in grey, ❯
# green, or rust when the last command failed. The colours are ANSI slots, so
# they follow the colorscheme's terminal palette (colors/miasma-phosphor.lua:
# 7 text, 8 grey, 2 green, 1 rust).
#
# On a new machine, add to ~/.bashrc:
#   [ -n "$NVIM" ] && . /e/shubham-git/neovim-config/win/bash/nvim-prompt.sh

__nvim_prompt() {
  local status=$? mark='\[\e[32m\]'
  [ "$status" -ne 0 ] && mark='\[\e[31m\]'
  # Split the path into its parent (grey) and the folder (bold). They are
  # referenced from PS1 by name, so bash substitutes them as plain text and a
  # backslash or $ in a folder name can't be read as a prompt escape.
  local dir=${PWD/#$HOME/\~}
  if [[ $dir == */* && $dir != / ]]; then
    __nvim_parent=${dir%/*}/
    __nvim_base=${dir##*/}
  else
    __nvim_parent=
    __nvim_base=$dir
  fi
  __nvim_branch=$(__git_ps1 ' %s' 2>/dev/null)
  PS1='\[\e[90m\]${__nvim_parent}\[\e[0;1;37m\]${__nvim_base}\[\e[0;90m\]${__nvim_branch}\[\e[0m\] '"${mark}"'❯\[\e[0m\] '
}
PROMPT_COMMAND=__nvim_prompt
