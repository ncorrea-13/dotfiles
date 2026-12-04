#!/usr/bin/env bash
set -euo pipefail

app_id=$1
width=$2
height=$3
shift 3

if swaymsg -t get_tree | jq -e --arg app_id "$app_id" '.. | objects | select(.app_id? == $app_id)' >/dev/null 2>&1; then
  swaymsg "[app_id=\"$app_id\"] scratchpad show, floating enable, resize set width ${width}px height ${height}px, move position center"
  exit 0
fi

"$@" >/dev/null 2>&1 &

for _ in $(seq 1 50); do
  if swaymsg -t get_tree | jq -e --arg app_id "$app_id" '.. | objects | select(.app_id? == $app_id)' >/dev/null 2>&1; then
    swaymsg "[app_id=\"$app_id\"] floating enable, resize set width ${width}px height ${height}px, move position center, border pixel 1, move to scratchpad, scratchpad show"
    exit 0
  fi
  sleep 0.1
done

echo "scratchpad-toggle-sized: window not found for app_id=$app_id" >&2
exit 1
