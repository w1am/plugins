confirm_delete() {
  local id=$1 title=$2 ids=$3 subject=$1 ticket_count
  if [[ $id == EP-* ]]; then
    ticket_count=$(grep -c '^TK-' <<< "$ids")
    case $ticket_count in
      0) ;;
      1) subject+=" and 1 ticket" ;;
      *) subject+=" and $ticket_count tickets" ;;
    esac
  fi

  [[ $(printf '%s\t%s\n' Cancel cancel Delete delete | pick_choice "Permanently delete $subject?"$'\n'"$title") == delete ]]
}

delete_item() {
  local id=$1 file=$2 path=${2%/INTENT.md} ids
  ids=$(ids_under "$path")
  confirm_delete "$id" "$(read_title "$file")" "$ids" || return

  echo "$ids" >> .deleted
  rm -r -- "$path" || return
  remove_depends "${ids//$'\n'/|}"
}
