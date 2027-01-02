#!/usr/bin/env bash
set -euo pipefail

session_fields() {
  jq -r '
    .model.display_name,
    .workspace.current_dir,
    (.context_window.used_percentage // 0 | floor),
    (.cost.total_cost_usd // 0),
    (.cost.total_duration_ms // 0 | floor),
    (.session_id // "")
  '
}

color() {
  printf '\e[%sm%s\e[0m' "$1" "$2"
}

usage_bar() {
  local percent=$1 hue=32 filled empty
  if (( percent >= 90 )); then hue=31
  elif (( percent >= 70 )); then hue=33
  fi
  printf -v filled '%*s' $(( percent / 10 )) ''
  printf -v empty '%*s' $(( 10 - percent / 10 )) ''
  color "$hue" "${filled// /█}${empty// /░}"
}

location_line() {
  local model=$1 directory=$2 session=$3 branch
  branch=$(git branch --show-current 2> /dev/null) || branch=
  printf '%s 📁 %s' "$(color 36 "[$model]")" "${directory##*/}"
  [[ -z $branch ]] || printf ' | 🌿 %s' "$branch"
  [[ -z $session ]] || printf ' | 🆔 %s' "$session"
  echo
}

usage_line() {
  local percent=$1 cost=$2 seconds=$(( $3 / 1000 ))
  printf '%s %s%% | %s | ⏱️ %dm %ds\n' \
    "$(usage_bar "$percent")" "$percent" "$(color 33 "$(printf '$%.2f' "$cost")")" \
    $(( seconds / 60 )) $(( seconds % 60 ))
}

main() {
  local model directory percent cost milliseconds session
  {
    read -r model
    read -r directory
    read -r percent
    read -r cost
    read -r milliseconds
    read -r session
  } < <(session_fields)

  location_line "$model" "$directory" "$session"
  usage_line "$percent" "$cost" "$milliseconds"
}

main
