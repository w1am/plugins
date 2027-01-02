---
name: merge-worktree
description: Use when a worktree's work is ready to move onto main. Run it from inside the worktree.
disable-model-invocation: true
allowed-tools:
  - Bash(${CLAUDE_PLUGIN_ROOT}/skills/merge-worktree/merge-to-main.sh)
  - Bash(git status:*)
  - Bash(git diff:*)
  - Bash(git log:*)
  - Bash(git show:*)
  - Bash(git add:*)
  - Bash(git commit:*)
  - Bash(GIT_EDITOR=true git rebase --continue)
  - Bash(git rebase --abort)
  - Read
  - Edit
---

Move all the work in this worktree onto main. The script below rebases the branch onto main, then fast-forwards main to
it. Use it for the move, and don't run the merge yourself.

## Steps

1. Run the script:

   ```sh
   ${CLAUDE_PLUGIN_ROOT}/skills/merge-worktree/merge-to-main.sh
   ```

2. If it stops, fix the cause and run it again:
   - **Uncommitted changes:** The script moves only commits. Read the changes, show the person the files and a commit
     message, and point out any file that doesn't look like part of the work. Commit only after they agree, and stop if
     they don't.
   - **Conflicts with main:** Resolve each file so that it keeps what both sides meant to do, using the
     `resolving-merge-conflicts` skill if you have it. Stage the files, run `GIT_EDITOR=true git rebase --continue`, and
     repeat for each commit that conflicts. If you can't tell what one side meant, run `git rebase --abort` and tell the
     person which files conflict.
   - **Anything else:** Leave main as it is, and tell the person why the script stopped.
3. When it finishes, tell the person in one line which commits moved onto main.
