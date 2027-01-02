pick_agent() {
  local id=$1 file=$2 choices

  choices=(
    'Start an agent in a worktree' commit "--worktree $id"
    'Start an agent in a worktree, without committing' keep-uncommitted "--worktree $id"
    'Start an agent in this checkout' commit ''
    'Start an agent in this checkout, without committing' keep-uncommitted ''
  )

  printf '%s\t%s\t%s\n' "${choices[@]}" |
    pick_choice "$id  $(read_title "$file")" 'enter start · esc cancel'
}

commit_rule() {
  case $1 in
    commit) echo "Commit only your own changes" ;;
    keep-uncommitted) echo "Don't commit, stash, or discard any changes" ;;
  esac
}

ticket_turns() {
  local ticket=$1 commit_rule=$2
  cat << EOF
One new agent does the whole ticket, one turn at a time:

1. Start it with the Agent tool and <turn_1>.
2. Each time it finishes a turn, send it the next one with SendMessage. If it's waiting on its own background work, let that finish first.
3. If it says it can't finish the ticket, go straight to <turn_5>.

Send each turn word for word, without its tags, and don't tell the agent that more turns follow.
End your own turn after each send. You're told when the agent finishes, so don't poll or schedule a wakeup.

<turn_1>
Implement the ticket at $ticket.

Read the ticket, the INTENT.md and any GLOSSARY.md beside it, and the code the change touches. Use the glossary's terms as the names in the code, and name any other new idea with the create-glossary skill. Then build everything in What and Done when, as if the code had been designed for it from the start. Where the existing code doesn't fit, reshape it instead of working around it.

Throughout this ticket:

- Keep the product's behavior the same, apart from what the ticket changes.
- Write the tests the change needs, but never run any. People run the tests.
- Work alone, without starting other agents.
- Other people and agents may be using this checkout, so leave their changes alone.
- Don't commit or change the ticket's status until you're told to.
</turn_1>

<turn_2>
Align the code you changed, and the surrounding code related to this ticket, with the guidelines for its languages and frameworks. Load every available skill that covers them, and where none does, follow the official style guide. Be ruthless, even about semantics and the names of methods, parameters, and variables.
</turn_2>

<turn_3>
Reorganize that same code better too, and leave unrelated code alone. Move what belongs in another module, split what mixes unrelated jobs, keep each rule in one place, and delete every abstraction and option that isn't worth its complexity.
</turn_3>

<turn_4>
Reread whichever of AGENTS.md, CLAUDE.md, and .claude/rules this repository has, and the files they link to. Check your whole diff against each rule, fix every break, and list what you fixed.
</turn_4>

<turn_5>
Finish the ticket:

1. Trace each scenario in Done when through the code, from what the person does to what they see. Fix every gap you can, then make sure the code and its tests compile.
2. Stop the processes you started and delete your temporary files. Leave anything you didn't start.
3. If the code does everything the ticket asks, set the ticket's status to done. Tests that nobody has run yet don't hold it back. $commit_rule.
4. If it doesn't, keep the status as todo and leave your changes uncommitted.

End with a short summary: what changed, what's missing and why, which tests a person should run, and anything still running.
</turn_5>
EOF
}

ticket_prompt() {
  local ticket=$1 commit_rule=$2
  cat << EOF
Get the ticket at $ticket done by handing it to an agent.
Your part is only to send the agent its turns and pass on its last summary. Start now.

$(ticket_turns "$ticket" "$commit_rule")
EOF
}

epic_prompt() {
  local epic=$1 commit_rule=$2
  cat << EOF
Get every ticket in the epic at $epic done by handing them to agents, one ticket at a time.
Your part is only to choose the next ticket, send its agent the turns, and report at the end.

Choose now, and again each time a ticket's last turn finishes:

- If that ticket isn't done, stop. Say what's missing and why.
- If every ticket is done, stop. Sum up what shipped, which tests a person should run, and anything still running.
- If every todo ticket waits on another epic, stop. Name the tickets they wait on.
- Otherwise, take the next todo ticket whose depends are all done, and replace {ticket} below with its path.

$(ticket_turns '{ticket}' "$commit_rule")
EOF
}

agent_prompt() {
  local file=$1 commit_rule=$2
  case $file in
    */INTENT.md) epic_prompt "$PWD/${file%/*}" "$commit_rule" ;;
    *) ticket_prompt "$PWD/$file" "$commit_rule" ;;
  esac
}

run_agent() {
  local id=$1 file=$2
  local choice commit_choice worktree_flags prompt agent window mcp_flags=()

  choice=$(pick_agent "$id" "$file") || return
  IFS=$'\t' read -r commit_choice worktree_flags <<< "$choice"
  prompt=$(agent_prompt "$file" "$(commit_rule "$commit_choice")")

  [[ ! -e $TICKETS_REPO/.mcp.json ]] || mcp_flags=(--mcp-config .mcp.json --strict-mcp-config)

  agent=(
    claude
    --name "$id"
    "${mcp_flags[@]}"
    --disallowedTools AskUserQuestion
    --dangerously-skip-permissions
    --autocompact 300k
    $worktree_flags
    "$prompt"
  )

  if [[ -n ${TMUX:-} ]]; then
    window=$(tmux new-window -d -P -F '#{window_id}' -c "$TICKETS_REPO" -n "$id" "${agent[@]}")
    tmux set-option -w -t "$window" @ticket "$PWD/$id"
  else
    (cd "$TICKETS_REPO" && "${agent[@]}")
  fi
}

open_window() {
  local window ticket
  while read -r window ticket; do
    [[ $ticket != "$PWD/$1" ]] || { tmux select-window -t "$window"; return; }
  done < <(tmux list-windows -F '#{window_id} #{@ticket}')
  return 1
}

start_agent() {
  local epic=${2:0:7}
  if [[ $3 != ready ]]; then echo "change-footer($1 $3)"
  elif [[ -z ${TMUX:-} ]]; then echo "execute(run_agent $1 $2)"
  elif open_window "$1"; then :
  elif open_window "$epic"; then :
  elif run_agent "$1" "$2"; then echo "change-footer(started $1 in a tmux window · enter opens it)"
  fi
}
