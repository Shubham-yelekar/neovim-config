# Prompt: oh-my-posh with the same theme file Windows uses, so both machines
# draw the identical bar. ~/.zshrc is a symlink into the repo; :A resolves it,
# which is how this finds win/powershell/prompt.omp.yaml without a second copy.
# Falls back to powerlevel10k when oh-my-posh is not installed
# (brew install jandedobbeleer/oh-my-posh/oh-my-posh).
OMP_CONFIG="${${(%):-%x}:A:h:h:h}/win/powershell/prompt.omp.yaml"
if (( $+commands[oh-my-posh] )) && [[ -r $OMP_CONFIG ]]; then
  USE_OMP=1
else
  USE_OMP=0
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if (( ! USE_OMP )) && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes

if (( USE_OMP )); then
  ZSH_THEME=""
else
  ZSH_THEME="powerlevel10k/powerlevel10k"
fi
# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

if (( USE_OMP )); then
  # Edit the theme in win/powershell/prompt.omp.yaml - it is shared.
  eval "$(oh-my-posh init zsh --config "$OMP_CONFIG")"
else
  # To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
  [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
fi

# history setup
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ---- Eza (better ls) -----

alias ls="eza --icons=always"
alias ll="eza --icons=always --long --git"
alias la="eza --icons=always --long --git --all"
alias lt="eza --icons=always --tree --level=2"
alias ff='fastfetch -c "$HOME/.config/fastfetch/config.jsonc"'

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"

alias cd="z"

# ---- Project pickers ----
v() {
  if (( $# )); then
    nvim "$@"
  else
    nvim .
  fi
}

_project_candidates() {
  if [[ $1 == recent ]]; then
    zoxide query -l
  else
    # A worktree has a .git file. Prune .git directories before descending.
    fd --hidden --no-ignore --max-depth 5 --type d --type f --glob .git --prune \
      --exclude node_modules --exclude .next --exclude .cache "$HOME/Developer" |
      sed -E 's|/\.git/?$||' | sort -u
  fi
}

_pick_project() {
  local source=$1 selection
  shift
  selection=$(_project_candidates "$source" |
    fzf --height 50% --reverse --prompt 'repo> ' --query "$*" --select-1 --exit-0) || return
  [[ -n $selection ]] && builtin cd -- "$selection"
}

s()  { _pick_project recent "$@"; }
sv() { s "$@" && v; }
r()  { _pick_project repos "$@"; }
rv() { r "$@" && v; }

# Keep any text already typed at the prompt when the picker closes.
_pick_repo_widget() {
  zle -I
  r
  zle reset-prompt
}
zle -N _pick_repo_widget
bindkey '^G' _pick_repo_widget

# t opens the session menu; t <name> attaches to or creates that session.
t() {
  local name choice snapshot restore_script bootstrap target item
  local -a sessions saved
  if (( $# )); then
    name=$1
  else
    sessions=("${(@f)$(tmux list-sessions -F '#{session_name}' 2>/dev/null)}")
    sessions=("${(@)sessions:#}")
    local save_dir
    save_dir=$(tmux show-option -gqv @resurrect-dir 2>/dev/null)
    save_dir=${save_dir/#\~/$HOME}
    if [[ -z $save_dir ]]; then
      if [[ -d $HOME/.tmux/resurrect ]]; then
        save_dir=$HOME/.tmux/resurrect
      else
        save_dir=${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect
      fi
    fi
    snapshot=$save_dir/last
    # Keep terminal styling optional; never interpret session names as escapes.
    local accent='' muted='' bold='' reset='' saved_at stamp
    if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR+x} ]]; then
      accent=$'\e[38;5;111m'
      muted=$'\e[38;5;245m'
      bold=$'\e[1m'
      reset=$'\e[0m'
    fi
    printf '\n  %s%sTMUX%s  %ssessions%s\n' "$bold" "$accent" "$reset" "$muted" "$reset"
    printf '  %s────────────────────────────────────%s\n' "$muted" "$reset"
    local i=1
    if (( ${#sessions} )); then
      printf '\n  %sLIVE%s\n' "$muted" "$reset"
      for item in "${sessions[@]}"; do
        printf '  %s%2d%s  %s\n' "$accent" "$i" "$reset" "$item"
        (( i++ ))
      done
    else
      printf '\n  %sNo live sessions%s\n' "$muted" "$reset"
    fi
    if [[ -r $snapshot ]]; then
      saved=("${(@f)$(awk -F '\t' '$1 == "pane" {print $2}' "$snapshot" | sort -u)}")
      stamp=$(readlink "$snapshot")
      stamp=${stamp##*/}
      stamp=${stamp#tmux_resurrect_}
      stamp=${stamp%.txt}
      saved_at=$(date -j -f '%Y%m%dT%H%M%S' "$stamp" '+%d %b %Y · %H:%M' 2>/dev/null)
      printf '\n  %sSAVED WORKSPACE%s\n' "$muted" "$reset"
      printf '  %s r%s  %s\n' "$accent" "$reset" "${(j:, :)saved}"
      [[ -z $saved_at ]] || printf '      %s%s%s\n' "$muted" "$saved_at" "$reset"
    fi
    printf '\n  %s n%s  New session\n' "$accent" "$reset"
    printf '  %s q   Cancel%s\n' "$muted" "$reset"
    printf '\n  %s›%s ' "$accent" "$reset"
    read -r choice || return
    case $choice in
      q|'') return ;;
      n)
        printf '\n  Session name › '
        read -r name || return
        [[ -n $name ]] || return
        if tmux has-session -t "=$name" 2>/dev/null; then
          print -u2 'That session already exists. Select it from the menu.'
          return 1
        fi
        ;;
      r)
        [[ -r $snapshot ]] || { print -u2 'No saved workspace.'; return 1; }
        restore_script=$HOME/.config/tmux/plugins/tmux-resurrect/scripts/restore.sh
        [[ -x $restore_script ]] || { print -u2 'tmux-resurrect is not installed.'; return 1; }
        # A temporary session keeps the server alive during restoration.
        bootstrap="restore-$$-$RANDOM"
        tmux new-session -d -s "$bootstrap" -c "$PWD" || return
        tmux run-shell "${(q)restore_script}"
        target=${saved[1]}
        if ! tmux has-session -t "=$target" 2>/dev/null; then
          print -u2 "Restore did not create $target; temporary session: $bootstrap"
          return 1
        fi
        tmux kill-session -t "=$bootstrap"
        name=$target
        ;;
      *)
        if [[ $choice != <-> ]] || (( choice < 1 || choice > ${#sessions} )); then
          print -u2 'Invalid selection.'
          return 1
        fi
        name=${sessions[$choice]}
        ;;
    esac
  fi
  [[ $name != *[.:]* && $name != -* ]] || {
    print -u2 'Use a session name without dots, colons, or a leading dash.'
    return 1
  }
  if [[ -n $TMUX ]]; then
    tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$PWD" || return
    tmux switch-client -t "=$name"
  else
    tmux new-session -A -s "$name" -c "$PWD"
  fi
}

# ---- Claude Code ----
# Personal API key, so it lives in the macOS Keychain and never in this file -
# this repo is public. Store it once (interactively, to keep it out of history):
#   security add-generic-password -a "$USER" -s anthropic-api-key -w
# The wrapper scopes the key to the claude process rather than exporting it into
# every shell. With no Keychain entry it falls through to whatever auth claude
# already has, so a fresh machine still works before the key is set up.
claude() {
  local key
  if key=$(security find-generic-password -a "$USER" -s anthropic-api-key -w 2>/dev/null); then
    ANTHROPIC_API_KEY="$key" command claude "$@"
  else
    command claude "$@"
  fi
}
