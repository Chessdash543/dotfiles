#!/bin/bash
set -e

#!/usr/bin/env bash

printf "This dotfiles will overwrite your dotfiles.\nDo you want to continue? (y/n): "
read -r answer

case "$answer" in
    [Yy])
        echo "Continuing..."
        ;;
    [Nn])
        echo "Aborted."
        exit 1
        ;;
    *)
        echo "Invalid option."
        exit 1
        ;;
esac

echo "[2/1] Installing pkgs"
./install-pkgs.sh
echo "[2/2] Installing dotfiles"
./install-dotfiles.sh

echo "Setup completed"
