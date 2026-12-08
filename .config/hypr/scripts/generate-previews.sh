#!/bin/bash

SOURCE="$HOME/.config/hypr/wallpapers/ryarch"
OUTPUT="$HOME/.config/hypr/wallpapers/previews/"

mkdir -p "$OUTPUT"

for file in "$SOURCE"/*; do
    [[ -f "$file" ]] || continue

    case "${file,,}" in
        *.png|*.jpg|*.jpeg|*.webp) ;;
        *) continue ;;
    esac

    name=$(basename "${file%.*}")
    preview="$OUTPUT/$name.png"

    echo "Processing: $name"

    magick "$file" \
        -thumbnail 130x130^ \
        -gravity center \
        -extent 130x130 \
        \( +clone \
            -alpha extract \
            -draw 'fill black polygon 0,0 0,20 20,0 fill white circle 20,20 20,0' \
            -draw 'fill black polygon 320,0 300,0 320,20 fill white circle 300,20 300,0' \
            -draw 'fill black polygon 0,320 0,300 20,320 fill white circle 20,300 20,320' \
            -draw 'fill black polygon 320,320 300,320 320,300 fill white circle 300,300 300,320' \
        \) \
        -compose CopyOpacity \
        -composite \
        "$preview" || echo "ERROR: $name"

done
