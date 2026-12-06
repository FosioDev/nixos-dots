#!/usr/bin/env zsh

setopt errexit nounset pipefail extended_glob

WARN_COLOR="${1:?missing warn color}"
CRIT_COLOR="${2:?missing crit color}"
DIM_COLOR="${3:?missing dim color}"
ICON="${4:-󰾰}"

cache_dir="${XDG_RUNTIME_DIR:-/tmp}"

# ---- MCHOSE ----
mc_bat=""
mc_live=0
mc_charging=0
mc_cache="${cache_dir}/mchose-bat.cache"

if info_out=$(mchose info 2>&1); then
  if [[ $info_out == (#b)*battery[[:space:]]##([0-9]##)* ]]; then
    mc_bat=$match[1]
    mc_live=1
    print -r -- "$mc_bat" >| "$mc_cache"
  fi
  if [[ $info_out == *charging* ]]; then
    mc_charging=1
  fi
elif [[ $info_out != *'empty identity'* ]]; then
  mc_cache=""
fi
if [[ -z $mc_bat && -n $mc_cache && -r $mc_cache && -s $mc_cache ]]; then
  mc_bat=$(<"$mc_cache")
fi

# ---- AKG N9 ----
n9_bat=""
n9_live=0
n9_cache="${cache_dir}/n9ctrl-bat.cache"

if out=$(n9ctrl battery 2>&1); then
  if [[ $out == (#b)[[:space:]]#([0-9]##)%[[:space:]]# ]]; then
    n9_bat=$match[1]
    n9_live=1
    print -r -- "$n9_bat" >| "$n9_cache"
  fi
elif [[ $out != *'headset did not respond'* ]]; then
  n9_cache=""
fi
if [[ -z $n9_bat && -n $n9_cache && -r $n9_cache && -s $n9_cache ]]; then
  n9_bat=$(<"$n9_cache")
fi

# Если оба устройства вообще не подключены и кэша нет — прячем модуль
if [[ -z $mc_bat && -z $n9_bat ]]; then
  print -r -- '{"text": ""}'
  exit 0
fi

# ---- Расчёт важности и сборка тултипа ----
max_sev=0

sev_for() {
  local bat="$1" charging="$2"
  if [[ -z $bat ]] || (( charging == 1 )); then
    echo 0
    return
  fi
  if (( bat <= 15 )); then
    echo 2
  elif (( bat <= 30 )); then
    echo 1
  else
    echo 0
  fi
}

colorize() {
  local txt="$1" sev="$2"
  case "$sev" in
    2) echo "<span color='${CRIT_COLOR}' weight='bold'>${txt}</span>" ;;
    1) echo "<span color='${WARN_COLOR}'>${txt}</span>" ;;
    *) echo "$txt" ;;
  esac
}

fmt_line() {
  local icon="$1" name="$2" bat="$3" live="$4" charging="$5" sev="$6"
  if [[ -z $bat ]]; then
    echo "<span color='${DIM_COLOR}'>${icon} ${name}  off</span>"
    return
  fi
  local suffix=""
  if (( charging == 1 )); then
    suffix=" "
  elif (( live == 0 )); then
    suffix=" <span color='${DIM_COLOR}'>(asleep)</span>"
  fi
  local val
  val=$(colorize "${bat}%" "$sev")
  echo "${icon} ${name}  ${val}${suffix}"
}

n9_sev=$(sev_for "$n9_bat" 0)
mc_sev=$(sev_for "$mc_bat" "$mc_charging")
(( n9_sev > max_sev )) && max_sev=$n9_sev || true
(( mc_sev > max_sev )) && max_sev=$mc_sev || true

n9_line=$(fmt_line "󰋋" "AKG N9   " "$n9_bat" "$n9_live" 0 "$n9_sev")
mc_line=$(fmt_line "󰍽" "MCHOSE L7" "$mc_bat" "$mc_live" "$mc_charging" "$mc_sev")
# На будущее для клавиатуры просто добавишь сюда kb_line (с иконкой 󰌌) и учтёшь kb_sev в max_sev

cls="connected"
(( max_sev == 1 )) && cls="warning"  || true
(( max_sev == 2 )) && cls="critical" || true

text=$(colorize "$ICON" "$max_sev")
tooltip="${n9_line}\n${mc_line}"

printf '{"text": "%s", "tooltip": "%s", "class": "%s"}\n' \
  "${text//\"/\\\"}" "${tooltip//\"/\\\"}" "$cls"
