#!/usr/bin/env bash

set -euo pipefail

branch=$(git branch --show-current)
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')

fail() { echo "$1" >&2; exit 1; }

[[ $branch && $branch != main ]] || fail "Run this from a worktree's branch, not from main"
[[ -z $(git status --porcelain) ]] || fail "This worktree has uncommitted changes. Commit them first, because only commits move."
[[ $(git -C "$main" branch --show-current) == main ]] || fail "$main is not on main"

if ! git merge-base --is-ancestor main HEAD; then
    git rebase --quiet main >/dev/null 2>&1 \
        || fail "Rebasing onto main hit conflicts in: $(git diff --name-only --diff-filter=U | xargs)"
fi

before=$(git rev-parse main)
git -C "$main" merge --ff-only --quiet "$branch"
git log --oneline "$before..main"
