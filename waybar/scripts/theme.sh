#!/usr/bin/env bash

TEMA_ATUAL=$(gsettings get org.gnome.desktop.interface color-scheme)

if [ "$1" = "toggle" ]; then

    # Animação crossfade do niri, remover caso utilize outro compositor (opcional)
    [ -n "$NIRI_SOCKET" ] && niri msg action do-screen-transition

    if [ "$TEMA_ATUAL" = "'prefer-dark'" ]; then
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
        pkill -USR2 -x foot 2>/dev/null || true # foot related
    else
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
        pkill -USR1 -x foot 2>/dev/null || true # foot related
    fi
    pkill -RTMIN+8 waybar
    exit 0
fi

if [ "$TEMA_ATUAL" = "'prefer-dark'" ]; then
    echo "dark"
else
    echo "light"
fi
