# Не загружать Oh My Zsh повторно, если он уже подключён в ~/.zshrc.
(( $+functions[omz] )) && return 0

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="spaceship"
plugins=(git zsh-autosuggestions)

source "$ZSH/oh-my-zsh.sh"
