find_store() {
  local repo=$1 parent=${1%/*} name=${1##*/} marker
  for marker in "$HOME"/.epics/*/.repo; do
    [[ ! -e $marker || $(< "$marker") != "$repo" ]] || { echo "${marker%/.repo}"; return; }
  done
  while [[ -e $HOME/.epics/$name ]]; do
    name=${parent##*/}-$name
    parent=${parent%/*}
  done
  mkdir -p "$HOME/.epics/$name"
  echo "$repo" > "$HOME/.epics/$name/.repo"
  echo "$HOME/.epics/$name"
}

read_frontmatter() {
  find . -name '*.md' -printf '%P\0' | xargs -0 -r awk '
    FNR == 1 { id = title = status = depends = ""; fences = 0 }
    /^---$/ && ++fences == 2 {
      gsub(/[][ ]/, "", depends)
      print FILENAME "\t" id "\t" status "\t" title "\t" depends
      nextfile
    }
    fences == 1 && sub(/^id: /, "")      { id = $0 }
    fences == 1 && sub(/^title: /, "")   { title = $0 }
    fences == 1 && sub(/^status: /, "")  { status = $0 }
    fences == 1 && sub(/^depends: /, "") { depends = $0 }
  ' | sort
}

read_title() {
  sed -n '/^title: /{s///p;q}' "$1"
}

ids_under() {
  read_frontmatter | awk -F '\t' -v path="$1" '$2 != "" && index($1, path) == 1 { print $2 }'
}

files_depending_on() {
  read_frontmatter | awk -F '\t' -v ids=",($1)," '$5 != "" && "," $5 "," ~ ids { print $1 }'
}

remove_depends() {
  local ids=$1 file modified
  while IFS= read -r file; do
    modified=$(stat -c %y "$file")
    sed -i -E "1,/^---\$/{/^depends:/{s/\b($ids)\b *,? *//g;s/ *, *\]/]/}}" "$file"
    touch -d "$modified" "$file"
  done < <(files_depending_on "$ids")
}

next_id() {
  local last
  last=$({
    find . -name "$1-*" -printf '%f\n'
    [[ ! -e .deleted ]] || cat .deleted
  } | sed -nE "s/^$1-([0-9]+).*/\1/p" | sort -n | tail -1)
  printf '%s-%04d\n' "$1" $((10#${last:-0} + 1))
}
