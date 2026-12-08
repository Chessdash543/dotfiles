
#!/bin/bash

WALLPAPER_DIR="$HOME/.config/hypr/wallpapers/ryarch"
PREVIEW_DIR="$HOME/.config/hypr/wallpapers/previews/"

SELECTED=$(
    find "$WALLPAPER_DIR" -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) |
    sort -V |
    while IFS= read -r file; do
        name=$(basename "$file")
        name="${name%.*}"

        preview="$PREVIEW_DIR/$name.png"

        [[ ! -f "$preview" ]] && continue

        printf '%s\0icon\x1f%s\n' "$file" "$preview"
    done |
    rofi -dmenu \
        -show-icons \
        -i \
        -theme "$HOME/.config/rofi/wallpaper.rasi" \
        -p ""
)

[[ -z "$SELECTED" ]] && exit 0

awww img "$SELECTED" \
    --transition-type wipe \
    --transition-duration 2 \
    --transition-fps 60

