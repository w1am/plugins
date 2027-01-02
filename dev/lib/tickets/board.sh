export AWK_COLOR='function color(code, text) { return ENVIRON["PAINT"] ? "\033[" code "m" text "\033[0m" : text }'

epic_dates() {
  find . -name '*.md' -printf '%P\t%T@\n'
}

draw() {
  awk -F '\t' -v tab="$1" "$AWK_COLOR"'
    FILENAME == ARGV[1] { changed[$1] = $2; next }

    {
      epic = $1
      sub(/\/[^\/]*$/, "", epic)
      if ($1 ~ /\/INTENT\.md$/) { epic_id[epic] = $2; heading[epic] = $4 }
      else if ($2 != "") {
        has_tickets[epic] = 1
        if (($3 == "done") != (tab == "done")) next
        id = $2
        ticket[epic, ++tickets[epic]] = id
        home[id] = epic
        status[id] = $3
        title[id] = $4
        path[id] = $1
        depends[id] = $5
      }
    }

    function row(epic, id, file, line, where, state) {
      print rank[epic] "\t" id "\t" file "\t" line "\t  " color("2", where) "\t" state
    }

    function show_epic(epic, state,   line) {
      line = color("1;34", "■") " " color("33", epic_id[epic]) "  " color("1", heading[epic])
      if (!tickets[epic]) line = line " " color("1;36", "(idea)")
      row(epic, epic_id[epic], epic "/INTENT.md", line, epic, state)
    }

    function unlocks(id, root,   i, kid, n) {
      for (i = 1; i <= waiting[id]; i++) {
        kid = waiter[id, i]
        if ((root, kid) in reached) continue
        reached[root, kid] = 1
        n += 1 + unlocks(kid, root)
      }
      return n
    }

    function show_ticket(id, branch, indent, hue,   ready, line, i, last, n) {
      ready = !(id in blockers)
      line = "  " branch (ready ? color("1;32", "●") : color(hue, "○")) " " color("33", id)
      if (status[id] != "todo") line = line " " color("1;36", "(" status[id] ")")
      line = line "  " (ready ? color("1", title[id]) : title[id])
      if (branch == "" && ready && (n = unlocks(id, id))) line = line "  " color("32", "unlocks " n)
      row(home[id], id, path[id], line, id in shown ? "↑ above" : path[id], ready ? "ready" : "waits on " blockers[id])
      if (id in shown) return
      shown[id] = 1
      for (i = 1; i <= nested[id]; i++) {
        last = i == nested[id]
        show_ticket(nest[id, i], color(hue, indent (last ? "└── " : "├── ")), indent (last ? "    " : "│   "), hue)
      }
    }

    function draw_todo(   epic, id, i, j, n, needs, ready, waiters, hues, palette, roots) {
      for (epic in tickets)
        for (i = 1; i <= tickets[epic]; i++) {
          id = ticket[epic, i]
          n = split(depends[id], needs, ",")
          for (j = 1; j <= n; j++) {
            if (!(needs[j] in home)) continue
            waiter[needs[j], ++waiting[needs[j]]] = id
            blockers[id] = blockers[id] (blockers[id] == "" ? "" : ", ") needs[j]
            if (home[needs[j]] == epic) { nest[needs[j], ++nested[needs[j]]] = id; nests_under[id] = 1 }
          }
        }

      for (id in home) if (id in blockers) waiters++; else ready[home[id]] = 1
      print "\t\t\t" color("2", length(home) - waiters " ready, " waiters + 0 " waiting")

      hues = split("35 34 36 31 32 33", palette, " ")
      for (epic in tickets) {
        rank[epic] = (epic in ready ? 0 : 1) epic
        show_epic(epic, epic in ready ? "ready" : "waits on tickets in other epics")
        for (i = 1; i <= tickets[epic]; i++)
          if (!(ticket[epic, i] in nests_under)) show_ticket(ticket[epic, i], "", "", palette[roots++ % hues + 1])
      }
      for (epic in heading)
        if (!(epic in has_tickets)) {
          rank[epic] = 1 epic
          show_epic(epic, "has no tickets yet")
        }
    }

    function draw_done(   epic, id, i, at, finished) {
      print "\t\t\t" color("2", length(home) " done")
      for (epic in tickets) {
        finished = 0
        for (i = 1; i <= tickets[epic]; i++) {
          at = (path[ticket[epic, i]] in changed) ? changed[path[ticket[epic, i]]] : 9999999999
          if (at + 0 > finished) finished = at + 0
        }
        rank[epic] = sprintf("%010d", 9999999999 - finished) epic
        show_epic(epic, "is an epic, pick one of its tickets")
        for (i = tickets[epic]; i > 0; i--) {
          id = ticket[epic, i]
          row(epic, id, path[id], "  " color("32", "✓") " " color("33", id) "  " title[id], path[id], "is done")
        }
      }
    }

    END { if (tab == "done") draw_done(); else draw_todo() }
  ' <(epic_dates) -
}

rows() {
  read_frontmatter | draw "$1" | sort -s -t $'\t' -k 1,1 | cut -f 2-
}
