#!/usr/bin/env zsh

setopt errexit nounset pipefail extended_glob

cache="${XDG_RUNTIME_DIR:-/tmp}/n9ctrl-bat.cache"

bat=""
live=0
if out=$(n9ctrl battery 2>&1); then
  if [[ $out == (#b)[[:space:]]#([0-9]##)%[[:space:]]# ]] {
    bat=$match[1]
    live=1
    print -r -- "$bat" >| "$cache"
  }
elif [[ $out != *'headset did not respond'* ]]; then
  cache=""
fi

[[ -z $bat && -r $cache && -s $cache ]] && bat=$(<"$cache")
if [[ -z $bat ]] { print -r -- '{"text": ""}'; exit 0 }

cls="connected"
(( bat <= 30 )) && cls="warning"
(( bat <= 15 )) && cls="critical"

tooltip="AKG N9: ${bat}%"
(( live == 0 )) && tooltip+=" (cached / asleep)"

printf '{"text": "󰋋 %d%%", "tooltip": "%s", "class": "%s"}\n' "$bat" "$tooltip" "$cls"
