#!/bin/bash
set -e

DOTFILES="$HOME/dotfiles"

# Collect items: "label|source|target"
items=()
labels=()
if [ -d "$DOTFILES/.config" ]; then
  for item in "$DOTFILES"/.config/*; do
    [ -e "$item" ] || continue
    name=$(basename "$item")
    label=".config/$name"
    items+=("$label|$item|$HOME/.config/$name")
    labels+=("$label")
  done
fi
if [ -d "$DOTFILES/home" ]; then
  for item in "$DOTFILES"/home/*; do
    [ -e "$item" ] || continue
    name=$(basename "$item")
    label="~/$name"
    items+=("$label|$item|$HOME/$name")
    labels+=("$label")
  done
fi

if [ ${#items[@]} -eq 0 ]; then
  echo "No items found in $DOTFILES."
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
    echo "Nothing selected. No changes made."
  fi
}

use_gum_menu() {
  local height
  height=$(tput lines 2>/dev/null || echo 24)
  height=$((height - 5))
  [ "$height" -lt 5 ] && height=5

  local gum_args=(
    choose
    --no-limit
    --height="$height"
    --header="Select what to install (space to toggle, enter to confirm)"
    --cursor-prefix="> "
    --selected-prefix="[x] "
    --unselected-prefix="[ ] "
    --cursor.foreground="255"
    --header.foreground="255"
    --item.foreground="255"
    --selected.foreground="255"
  )
  local label
  for label in "${labels[@]}"; do
    gum_args+=(--selected="$label")
  done

  local tmpfile
  tmpfile=$(mktemp)
  if printf '%s\n' "${labels[@]}" | gum "${gum_args[@]}" > "$tmpfile"; then
    # Mark all unselected first, then mark chosen ones
    for idx in "${!selected[@]}"; do selected[$idx]=0; done
    while IFS= read -r chosen || [ -n "$chosen" ]; do
      [ -z "$chosen" ] && continue
      for idx in "${!labels[@]}"; do
        if [ "${labels[$idx]}" = "$chosen" ]; then
          selected[$idx]=1
          break
        fi
      done
    done < "$tmpfile"
    rm -f "$tmpfile"
    return 0
  else
    rm -f "$tmpfile"
    return 1
  fi
}

use_bash_menu() {
  local cursor=0
  local top=0

  cleanup() {
    tput cnorm 2>/dev/null || true
  }
  trap cleanup EXIT INT TERM

  draw_menu() {
    local term_h
    term_h=$(tput lines 2>/dev/null || echo 24)
    local header_lines=2
    local footer_lines=2
    local visible=$((term_h - header_lines - footer_lines))
    [ "$visible" -lt 3 ] && visible=3
    local total=${#items[@]}
    [ "$visible" -gt "$total" ] && visible=$total

    if [ "$cursor" -lt "$top" ]; then
      top=$cursor
    fi
    if [ "$cursor" -ge $((top + visible)) ]; then
      top=$((cursor - visible + 1))
    fi
    local max_top=$((total - visible))
    [ "$max_top" -lt 0 ] && max_top=0
    if [ "$top" -gt "$max_top" ]; then
      top=$max_top
    fi
    if [ "$top" -lt 0 ]; then
      top=0
    fi

    clear 2>/dev/null || printf '\033[H\033[2J'

    printf "%s\n" "Select what to install (up/down move, space toggle, enter confirm, q quit):"
    printf "%s\n" ""

    local end=$((top + visible))
    [ "$end" -gt "$total" ] && end=$total

    local idx
    for ((idx=top; idx<end; idx++)); do
      IFS='|' read -r label _ _ <<< "${items[$idx]}"
      local mark=" "
      if [ "${selected[$idx]}" -eq 1 ]; then
        mark="x"
      fi
      local pointer=" "
      if [ "$idx" -eq "$cursor" ]; then
        pointer=">"
      fi
      printf "  %s [%s] %s\n" "$pointer" "$mark" "$label"
    done

    local scroll_info=""
    if [ "$total" -gt "$visible" ]; then
      scroll_info="  [$((cursor + 1))/$total]"
    fi

    printf "%s\n" ""
    printf "%s\n" "a = all | n = none${scroll_info}"
  }

  read_key() {
    local key rest seq
    IFS= read -rsn1 key || return 1

    if [[ "$key" == $'\e' ]]; then
      IFS= read -rsn1 -t 0.1 rest || true
      if [[ "$rest" == "[" ]]; then
        IFS= read -rsn1 -t 0.1 seq || true
        case "$seq" in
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
  draw_menu

  while true; do
    local action
    action=$(read_key) || { echo; return 1; }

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
        return 0
        ;;
      q|Q)
        tput cnorm 2>/dev/null || true
        clear 2>/dev/null || printf '\033[H\033[2J'
        return 1
        ;;
      *)
        ;;
    esac
  done
}

if [ ! -t 0 ] || [ ! -t 1 ]; then
  # Non-interactive: install everything (previous behavior)
  install_selected
  exit 0
fi

if command -v gum >/dev/null 2>&1; then
  if ! use_gum_menu; then
    echo "Aborted."
    exit 1
  fi
else
  if ! use_bash_menu; then
    echo "Aborted."
    exit 1
  fi
fi

install_selected
