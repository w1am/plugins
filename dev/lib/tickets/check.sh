check() {
  local problems
  problems=$({
    find . -mindepth 2 -type d -printf '%P: epic folders must sit directly in the epics folder\n'
    find . -maxdepth 1 -type f ! -name .repo ! -name .deleted -printf '%P: files must sit in an epic folder\n'
    find . -mindepth 1 -maxdepth 1 -type d ! -name 'EP-[0-9][0-9][0-9][0-9]-*' \
      -printf '%P: epic folders must be named EP-NNNN-title-slug\n'
    find . -mindepth 1 -maxdepth 1 -type d ! -exec test -e '{}/INTENT.md' ';' -printf '%P: has no INTENT.md\n'
    find . -mindepth 2 -type f ! -name INTENT.md ! -name GLOSSARY.md ! -name CHANGES.md ! -name 'TK-[0-9][0-9][0-9][0-9]-*.md' \
      -printf '%P: must be INTENT.md, GLOSSARY.md, CHANGES.md, or a ticket named TK-NNNN-title-slug.md\n'
    find . -mindepth 2 \( -name INTENT.md -o -name 'TK-[0-9][0-9][0-9][0-9]-*.md' \) -printf '%P\0' | xargs -0 -r awk '
      function problem(file, text) { print file ": " text }

      function finish(   name) {
        if (file == "") return
        if (fences < 2) problem(file, "needs frontmatter between two --- lines")
        if (title == "") problem(file, "needs a title")
        name = file
        sub(/\/INTENT\.md$/, "", name)
        sub(/.*\//, "", name)
        if (id == "") problem(file, "needs an id")
        else if (id "-" != substr(name, 1, length(id) + 1) || length(id) != 7) problem(file, "id " id " must match the name " name)
        else if (id in owner) problem(file, "id " id " is also used by " owner[id])
        else owner[id] = file
        if (file ~ /\/INTENT\.md$/) return
        if (status != "todo" && status != "done") problem(file, "status must be todo or done, not \"" status "\"")
        if (depends !~ /^\[[^][]*\]$/) problem(file, "depends must be a list, such as [] or [TK-0001, TK-0002]")
        else if (id != "") {
          gsub(/[][ ]/, "", depends)
          needs[id] = depends
          home[id] = file
        }
      }

      function visit(id,   list, n, i) {
        if (state[id] == 1) { problem(home[id], id " is part of a depends cycle"); return }
        if (state[id] == 2) return
        state[id] = 1
        n = split(needs[id], list, ",")
        for (i = 1; i <= n; i++) if (list[i] in needs) visit(list[i])
        state[id] = 2
      }

      FNR == 1 { finish(); file = FILENAME; fences = 0; id = title = status = depends = "" }
      (FNR == 1 || fences == 1) && /^---$/ { fences++; next }
      fences == 1 && sub(/^id: */, "")      { id = $0 }
      fences == 1 && sub(/^title: */, "")   { title = $0 }
      fences == 1 && sub(/^status: */, "")  { status = $0 }
      fences == 1 && sub(/^depends: */, "") { depends = $0 }

      END {
        finish()
        for (id in needs) {
          n = split(needs[id], list, ",")
          for (i = 1; i <= n; i++)
            if (list[i] == id) problem(home[id], id " depends on itself")
            else if (list[i] !~ /^TK-/ || !(list[i] in owner)) problem(home[id], "depends on " list[i] ", which no ticket has")
        }
        for (id in needs) visit(id)
      }
    '
  } | sort -u)
  [[ -z $problems ]] || { echo "$problems" >&2; return 1; }
  echo "epics are valid"
}
