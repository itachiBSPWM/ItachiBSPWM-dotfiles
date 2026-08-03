# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- Instalación de zinit (si no existe) ---
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# --- Tema: Powerlevel10k (carga inmediata, es el prompt) ---
zinit ice depth=1
zinit light romkatv/powerlevel10k

# --- Plugins en carga normal (rápidos / necesarios pronto) ---
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::colored-man-pages
zinit snippet OMZP::command-not-found
zinit snippet OMZP::extract

# --- fzf-tab: integra fzf en el menú de autocompletado con Tab ---
zinit light Aloxaf/fzf-tab

# --- Plugins pesados: carga diferida (turbo mode) ---
zinit ice wait"0" lucid
zinit light zsh-users/zsh-autosuggestions

zinit ice wait"0" lucid
zinit light zsh-users/zsh-completions

zinit ice wait"0" lucid
zinit light zsh-users/zsh-history-substring-search

# zsh-syntax-highlighting SIEMPRE al final, después de todo lo demás
zinit ice wait"0" lucid atinit"zicompinit; zicdreplay"
zinit light zsh-users/zsh-syntax-highlighting

# --- Bindkeys para history-substring-search ---
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# --- Historial ---
HISTSIZE=5000
SAVEHIST=5000
HISTFILE=~/.zsh_history
HISTDUP=erase            # borra duplicados anteriores, deja solo el más reciente
setopt appendhistory     # agrega al archivo en vez de sobrescribir al cerrar
setopt sharehistory      # comparte historial en tiempo real entre terminales abiertas
setopt hist_ignore_space # comando con espacio adelante no se guarda en el historial
setopt hist_find_no_dups # al buscar (Ctrl+R / flechas), no repite resultados duplicados

# --- Completion styling ---
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd --color=always $realpath'

# --- Aliases de red / recon ---
alias ports='sudo ss -tulwn'
alias myip='curl -s ifconfig.me'
alias localip='ip -4 addr show | grep inet'
alias listening='sudo lsof -i -P -n | grep LISTEN'
alias ping1='ping -c 1'

# nmap rápidos
alias nmapquick='nmap -T4 -F'
alias nmapfull='sudo nmap -sS -sV -sC -O -p- -T4'
alias nmapvuln='sudo nmap --script vuln'

# lsd aliases
alias ls="lsd"
alias ll="lsd -lh"
alias la="lsd -lha"
alias lt="lsd --tree"
alias l="lsd -l"

# bat alias
alias cat="batcat"

alias yt='ytfzf -c yt'
alias ytm='ytfzf -c yt -m audio'

# --- Funciones útiles ---

# Resolver geolocalización de una IP
geoip() {
  curl -s "https://ipinfo.io/$1/json"
}

# Servidor HTTP rápido para exfil/test de archivos
serve() {
  local port="${1:-8000}"
  python3 -m http.server "$port"
}

# Decodificar/codificar base64 rápido
b64d() { echo "$1" | base64 -d; }
b64e() { echo "$1" | base64; }

# --- Shell integrations ---
# Requiere el binario fzf instalado: sudo apt install fzf
eval "$(fzf --zsh)"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh


# Created by `pipx` on 2026-07-04 18:24:53
export PATH="$PATH:$HOME/.local/bin"
