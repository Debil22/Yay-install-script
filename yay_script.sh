#!/usr/bin/env bash
# Автоматическая установка yay (AUR helper) в Arch Linux.
# Скрипт запускается от обычного пользователя: root нельзя использовать для makepkg.
set -Eeuo pipefail

log()  { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
die()  { printf '\n\033[1;31m[ОШИБКА] %s\033[0m\n' "$*" >&2; exit 1; }

cleanup() {
    if [[ -n "${tmpdir:-}" && -d "$tmpdir" ]]; then
        rm -rf "$tmpdir"
    fi
}
trap cleanup EXIT

# makepkg запрещено запускать от root
if [[ $EUID -eq 0 ]]; then
    die "Не запускайте скрипт от root. Запустите от обычного пользователя — sudo понадобится только для pacman."
fi

# Проверка, что это Arch Linux / система с pacman
if [[ ! -f /etc/arch-release ]] && ! command -v pacman >/dev/null 2>&1; then
    die "Скрипт предназначен для Arch Linux (не найден pacman)."
fi

for cmd in git makepkg sudo pacman; do
    command -v "$cmd" >/dev/null 2>&1 || die "Не найдена команда $cmd."
done

if command -v yay >/dev/null 2>&1; then
    log "yay уже установлен: $(yay --version | head -n1)"
    log "Для обновления используйте: yay -Syu"
    exit 0
fi

log "Установка git и base-devel..."
sudo pacman -S --needed --noconfirm git base-devel

tmpdir="$(mktemp -d)"
log "Клонирование yay из AUR..."
git clone --depth 1 https://aur.archlinux.org/yay.git "$tmpdir/yay"

log "Сборка и установка yay..."
(cd "$tmpdir/yay" && makepkg -si --noconfirm)

log "Готово: $(yay --version | head -n1)"
