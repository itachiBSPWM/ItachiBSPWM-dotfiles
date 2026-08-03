#!/usr/bin/env bash
#
# install.sh — Instalador del entorno ItachiBSPWM (bspwm sobre base XFCE)
# Debian / Ubuntu (apt)
#
# Uso:
#   git clone https://github.com/<tu-usuario>/ItachiBSPWM.git
#   cd ItachiBSPWM
#   chmod +x install.sh
#   ./install.sh
#
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()   { echo -e "${GREEN}[+]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[x]${NC} $1"; }

# ---------- 0. Verificaciones previas ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

for dir in bspwm dunst polybar rofi sxhkd zsh fonts wallpapers; do
    if [ ! -d "$dir" ]; then
        error "No se encontró la carpeta '$dir'. Corré este script desde la raíz del repo ItachiBSPWM."
        exit 1
    fi
done

if [ "$EUID" -eq 0 ]; then
    error "No corras este script como root. Ejecutalo como tu usuario normal (va a pedir sudo cuando lo necesite)."
    exit 1
fi

# ---------- 1. Actualizar sistema ----------
log "Actualizando índices de paquetes..."
sudo apt update && sudo apt upgrade -y

# ---------- 2. Instalar paquetes ----------
PACKAGES=(
    bspwm
    sxhkd
    polybar
    rofi
    dunst
    libnotify-bin
    feh
    picom
    zsh
    fzf
    bat
    lsd
    xfce4
    xfce4-terminal
    xfce4-settings
    thunar
    fonts-font-awesome
    papirus-icon-theme
    git
    curl
    unzip
)

log "Instalando paquetes: ${PACKAGES[*]}"
sudo apt install -y "${PACKAGES[@]}"

# ---------- 3. Backup de configs existentes ----------
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
NEED_BACKUP=false
for dir in bspwm dunst polybar rofi sxhkd; do
    if [ -d "$HOME/.config/$dir" ]; then
        NEED_BACKUP=true
    fi
done

if [ "$NEED_BACKUP" = true ]; then
    warn "Se encontraron configs existentes, se van a respaldar en $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
    for dir in bspwm dunst polybar rofi sxhkd; do
        if [ -d "$HOME/.config/$dir" ]; then
            mv "$HOME/.config/$dir" "$BACKUP_DIR/"
        fi
    done
fi

# ---------- 4. Copiar configs ----------
log "Copiando configuraciones a ~/.config ..."
mkdir -p "$HOME/.config"
for dir in bspwm dunst polybar rofi sxhkd; do
    cp -r "$dir" "$HOME/.config/"
done

chmod +x "$HOME/.config/bspwm/bspwmrc" 2>/dev/null || true
chmod +x "$HOME/.config/polybar/launch.sh" 2>/dev/null || true
find "$HOME/.config/bspwm/scripts" "$HOME/.config/polybar/scripts" -type f -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true

# ---------- 5. Fuentes (incluye ItachiIcons.ttf propia) ----------
log "Instalando fuentes..."
mkdir -p "$HOME/.local/share/fonts"
cp -r fonts/* "$HOME/.local/share/fonts/"
fc-cache -f "$HOME/.local/share/fonts" > /dev/null
log "Fuentes instaladas y cache actualizado."

# ---------- 6. Wallpaper (ruta fija, así bspwmrc nunca necesita tocarse) ----------
log "Configurando wallpaper..."
WALLPAPER_SRC=$(find wallpapers -maxdepth 1 -type f | head -n 1)
if [ -n "$WALLPAPER_SRC" ]; then
    cp "$WALLPAPER_SRC" "$HOME/.config/bspwm/wallpaper"
    log "Wallpaper por defecto instalado ($(basename "$WALLPAPER_SRC"))."
else
    warn "No se encontró ninguna imagen en wallpapers/, saltando este paso."
fi

# ---------- 7. Zsh + Powerlevel10k (vía zinit) ----------
log "Configurando zsh..."
cp zsh/.zshrc "$HOME/.zshrc"
cp zsh/.p10k.zsh "$HOME/.p10k.zsh"

# zinit se instala solo: la primera vez que .zshrc corre el bloque de zinit,
# clona el repo si no existe. No requiere nada manual acá.

if [ "$SHELL" != "$(which zsh)" ]; then
    log "Configurando zsh como shell por defecto..."
    chsh -s "$(which zsh)" "$USER" || warn "No se pudo cambiar el shell automáticamente, hacelo manualmente con: chsh -s \$(which zsh)"
fi

# ---------- 8. Verificar sesión bspwm en el login manager ----------
if [ -f /usr/share/xsessions/bspwm.desktop ]; then
    log "Sesión de bspwm detectada en el login manager."
else
    warn "No se encontró bspwm.desktop en /usr/share/xsessions. Reinstalá el paquete bspwm o revisá tu login manager."
fi

echo
log "¡Listo! Pasos finales:"
echo "   1. Cerrá sesión."
echo "   2. En la pantalla de login, elegí la sesión 'bspwm'."
echo "   3. Abrí una terminal para que zsh termine de instalar zinit y los plugins (primer arranque tarda unos segundos)."
if [ "$NEED_BACKUP" = true ]; then
    echo "   4. Tus configs previas quedaron respaldadas en: $BACKUP_DIR"
fi
