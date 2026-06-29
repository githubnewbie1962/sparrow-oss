# Sparrow-specific bash configuration

export HISTFILE="$HOME/.bash_history"
export HISTSIZE=10000
export HISTFILESIZE=20000

alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'

if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init bash)" || true
fi

PS1='\u@sparrow:\w\$ '
