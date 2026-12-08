#!/bin/sh
# Current player status + track for the AwesomeWM bar.

status=$(playerctl status 2>/dev/null)
[ -z "$status" ] && exit 0

meta=$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null)
[ -z "$meta" ] && meta=$(playerctl metadata --format '{{title}}' 2>/dev/null)

case "$meta" in
    " - "*) meta=${meta# - } ;;
esac

printf '%s|%s\n' "$status" "$meta"
