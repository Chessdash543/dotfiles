#!/bin/bash
set -e

DOTFILES="$HOME/dotfiles"

# Collect items: "label|source|target"
items=()
if [ -d "$DOTFILES/.config" ]; then
  for item in "$DOTFILES"/.config/*; do
    [ -e "$item" ] || continue
    name=$(basename "$item")
    items+=(".config/$name|$item|$HOME/.config/$name")
  done
fi
if [ -d "$DOTFILES/home" ]; then
  for item in "$DOTFILES"/home/*; do
    [ -e "$item" ] || continue
    name=$(basename "$item")
    items+=("~/$name|$item|$HOME/$name")
  done
fi

if [ ${#items[@]} -eq 0 ]; then
  echo "nothing found in $DOTFILES."
  exit 0
fi

# Selection state: 1 = selected, 0 = not selected (default: all selected)
selected=()
for _ in "${items[@]}"; do
  selected+=(1)
done

install_selected() {
  local any=0
  for idx in "${!items[@]}"; do
    if [ "${selected[$idx]}" -ne 1 ]; then
      continue
    fi
    any=1
    IFS='|' read -r label src target <<< "${items[$idx]}"
    mkdir -p "$(dirname "$target")"
    if [ -e "$target" ] || [ -L "$target" ]; then
      sudo rm -rf "$target"
    fi
    sudo cp -a "$src" "$target"
    echo "copy $label OK"
  done
  if [ "$any" -eq 0 ]; then
    echo "Nothing selected"
  fi
}

if [ ! -t 0 ] || [ ! -t 1 ]; then
  # Non-interactive: install everything (previous behavior)
  install_selected
  exit 0
fi

cursor=0

cleanup() {
  tput cnorm 2>/dev/null || true
}
trap cleanup EXIT INT TERM

draw_menu() {
  local lines=()

  lines+=("select what you want to install")
  lines+=("")

  for idx in "${!items[@]}"; do
    IFS='|' read -r label _ _ <<< "${items[$idx]}"
    local mark=" "
    if [ "${selected[$idx]}" -eq 1 ]; then
      mark="x"
    fi
    local pointer=" "
    if [ "$idx" -eq "$cursor" ]; then
      pointer=">"
    fi
    lines+=("  ${pointer} [${mark}] ${label}")
  done

  lines+=("")
  lines+=("a = todos | n = nenhum")

  clear 2>/dev/null || printf '\033[H\033[2J'
  local line
  for line in "${lines[@]}"; do
    printf "%s\n" "$line"
  done
}

read_key() {
  local key rest
  IFS= read -rsn1 key || return 1

  if [[ "$key" == $'\e' ]]; then
    # Read escape sequence (arrow keys etc.)
    IFS= read -rsn1 -t 0.1 rest || true
    if [[ "$rest" == "[" ]]; then
      IFS= read -rsn1 -t 0.1 rest || true
      case "$rest" in
        A) echo "UP"; return 0 ;;
        B) echo "DOWN"; return 0 ;;
      esac
    fi
    echo "ESC"
    return 0
  fi

  if [[ "$key" == "" ]]; then
    echo "ENTER"
    return 0
  fi

  if [[ "$key" == " " ]]; then
    echo "SPACE"
    return 0
  fi

  echo "$key"
}

tput civis 2>/dev/null || true

# Initial draw
draw_menu

while true; do
  action=$(read_key) || { echo; exit 1; }

  case "$action" in
    UP)
      if [ "$cursor" -gt 0 ]; then
        cursor=$((cursor - 1))
      else
        cursor=$((${#items[@]} - 1))
      fi
      draw_menu
      ;;
    DOWN)
      if [ "$cursor" -lt $((${#items[@]} - 1)) ]; then
        cursor=$((cursor + 1))
      else
        cursor=0
      fi
      draw_menu
      ;;
    SPACE)
      if [ "${selected[$cursor]}" -eq 1 ]; then
        selected[$cursor]=0
      else
        selected[$cursor]=1
      fi
      draw_menu
      ;;
    a|A)
      for idx in "${!selected[@]}"; do selected[$idx]=1; done
      draw_menu
      ;;
    n|N)
      for idx in "${!selected[@]}"; do selected[$idx]=0; done
      draw_menu
      ;;
    ENTER)
      tput cnorm 2>/dev/null || true
      clear 2>/dev/null || printf '\033[H\033[2J'
      install_selected
      break
      ;;
    q|Q)
      tput cnorm 2>/dev/null || true
      clear 2>/dev/null || printf '\033[H\033[2J'
      echo "Abortado."
      exit 1
      ;;
    *)
      # ignore other keys
      ;;
  esac
done
