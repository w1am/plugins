first_installed() {
  local command
  for command; do
    command -v "${command%% *}" > /dev/null && { echo "$command"; return; }
  done
}

has_fzf() {
  command -v fzf > /dev/null && fzf --version | awk -F '[. ]' '{ exit !($1 > 0 || $2 >= 63) }'
}

pick_choice() {
  local header=$1 footer=${2:-} choices header_lines height options=()
  mapfile -t choices
  mapfile -t header_lines <<< "$header"
  height=$((${#header_lines[@]} + ${#choices[@]}))
  if [[ -n $footer ]]; then
    height=$((height + 2))
    options+=(--footer "$footer")
  fi

  options+=(
    --height "$height"
    --tmux "center,60%,$((height + 2))"
    --reverse
    --no-input
    --delimiter '\t'
    --with-nth 1
    --accept-nth 2..
    --header "$header"
    --bind 'j:down,k:up,q:abort'
  )
  printf '%s\n' "${choices[@]}" | fzf "${options[@]}"
}

tab_bar() {
  local tab label
  for tab in todo done; do
    label=${tab^}
    if [[ $tab != "$1" ]]; then printf ' %s  ' "$label"
    elif (( PAINT )); then printf '\e[1;7m %s \e[0m ' "$label"
    else printf '[%s] ' "$label"
    fi
  done
}

current_tab() {
  echo "${FZF_PROMPT%> }"
}

switch_tab() {
  local next=done
  [[ $(current_tab) == done ]] && next=todo
  echo "change-prompt($next> )+change-header($(tab_bar "$next"))+reload(rows $next)+first"
}

open_in_code() {
  local id=${1:-} file
  [[ -n $id ]] || { code "$PWD"; return; }
  file=$(find . -path "./$id-*/INTENT.md" -o -name "$id-*.md" | sort | head -1)
  [[ -n $file ]] || { echo "no epic or ticket has the id $id" >&2; return 1; }
  code "$PWD" "$file"
}

copy_over_ssh() {
  if [[ -n ${TMUX:-} ]]; then tmux load-buffer -w -
  else printf '\e]52;c;%s\a' "$(base64 | tr -d '\n')" > /dev/tty
  fi
}

copy_id() {
  if printf %s "$1" | $TICKETS_COPY > /dev/null 2>&1; then echo "copied $1"
  else echo "couldn't copy $1, install wl-copy or xclip"
  fi
}

start_search() {
  echo "show-input+unbind($TICKETS_TYPED)"
}

stop_search() {
  if [[ $FZF_INPUT_STATE == hidden ]]; then echo abort
  else echo "clear-query+hide-input+rebind($TICKETS_TYPED)"
  fi
}

restore_visibility() {
  if [[ -e $TICKETS_SAVED/hidden-$1 ]]; then echo "hide-$1"; else echo "show-$1"; fi
}

toggle_visibility() {
  if [[ -e $TICKETS_SAVED/hidden-$1 ]]; then rm "$TICKETS_SAVED/hidden-$1"
  else mkdir -p "$TICKETS_SAVED" && touch "$TICKETS_SAVED/hidden-$1"
  fi
  restore_visibility "$1"
}

shortcuts() {
  cat << 'EOF'
key       | footer | action                                                   | help
enter     | start  | transform(start_agent {1} {2} {5})                       | start an agent on the ticket or epic, or open its tmux window
y         | copy   | transform-footer(copy_id {1})                            | copy the ticket or epic id
e         | edit   | execute($TICKETS_EDITOR {2})+reload(rows $(current_tab)) | edit the ticket or epic
d         |        | execute(delete_item {1} {2})+reload(rows $(current_tab)) | delete the ticket or epic
o         | open   | execute-silent(open_in_code {1})                         | open the ticket or epic in VS Code, beside all the others
/         | search | transform(start_search)                                  | search
esc       |        | transform(stop_search)                                   | stop searching, or quit
J         |        | preview-half-page-down                                   | scroll the preview down
K         |        | preview-half-page-up                                     | scroll the preview up
p         |        | transform(toggle_visibility preview)                     | show or hide the preview, kept for next time
tab       |        | transform(switch_tab)                                    | switch between Todo and Done
r         |        | reload(rows $(current_tab))                              | refresh
?         | keys   | transform-footer(echo "$TICKETS_HELP")                   | show every key
q         |        | abort                                                    | quit
shift-tab |        | transform(switch_tab)                                    |
j         |        | down                                                     |
k         |        | up                                                       |
g         |        | first                                                    |
G         |        | last                                                     |
ctrl-d    |        | half-page-down                                           |
ctrl-u    |        | half-page-up                                             |
start     |        | transform(restore_visibility preview)                    |
EOF
}

menu() {
  local tab=$1 key footer action help hint viewer options=()
  export TICKETS_COPY TICKETS_EDITOR TICKETS_HELP='' TICKETS_TYPED=''
  if [[ -n ${SSH_CONNECTION:-} ]]; then TICKETS_COPY=copy_over_ssh
  else TICKETS_COPY=$(first_installed pbcopy wl-copy 'xclip -selection clipboard' false)
  fi
  TICKETS_EDITOR=${VISUAL:-${EDITOR:-$(first_installed nvim vi)}}
  viewer=$(first_installed 'bat --color=always --style=plain' 'batcat --color=always --style=plain' cat)

  while IFS='|' read -r key footer action help; do
    options+=(--bind "$key:$action")
    [[ -z $footer ]] || hint+="${hint:+ · }$key $footer"
    [[ -z $help ]] || TICKETS_HELP+="${TICKETS_HELP:+$'\n'}$(printf '%-6s %s' "$key" "$help")"
    [[ $key != ? ]] || TICKETS_TYPED+="${TICKETS_TYPED:+,}$key"
  done < <(shortcuts | sed '1d; s/ *| */|/g')

  options+=(
    --ansi --reverse --no-sort --no-input --with-shell 'bash -c'
    --prompt "$tab> " --header "$(tab_bar "$tab")" --header-lines 1
    --delimiter '\t' --with-nth 3
    --preview "$viewer {2}" --preview-window 'right,50%,wrap,<60(down,50%,wrap)'
    --footer "$hint" --bind "focus:change-footer($hint)"
  )

  export -f $(compgen -A function)
  rows "$tab" | fzf "${options[@]}" || [[ $? == 130 ]]
}
