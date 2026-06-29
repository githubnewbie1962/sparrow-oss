#!/bin/bash

WALLPAPER_DIR="/macos/Pictures/fonds"
INTERVAL_SECONDS=5400

sleep 20

while true; do
  if [ -d "$WALLPAPER_DIR" ]; then
    WALLPAPER="$(
      find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) \
        | shuf -n 1
    )"

    if [ -n "$WALLPAPER" ]; then
      for PROP in $(xfconf-query -c xfce4-desktop -l | grep '/last-image$'); do
        xfconf-query -c xfce4-desktop -p "$PROP" -s "$WALLPAPER" || true
      done
    fi
  fi

  sleep "$INTERVAL_SECONDS"
done
