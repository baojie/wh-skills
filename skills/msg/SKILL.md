---
name: msg
description: Draft a commit message from what is staged. With no argument, read only the index and never run git add. With an argument (/msg X), first stage the changes related to X by explicit paths, then draft. Never runs git commit.
---

# /msg: draft a commit message

## Rules

1. **Never run `git commit`.** Output the draft; the user (or `/commit`) decides.
2. **Follow the repository's language and style** (read `git log --oneline -5` first).
3. **Never `git add -A` / `git add .` / `git add --all`.** Only explicit paths.
4. **Write the message file outside the repository** (`/tmp/gitmsg_*.txt`) using the shell.
5. **Two modes:**
   - **`/msg`**: analyze `git diff --cached` only; ignore unstaged changes; no `git add`.
   - **`/msg X`**: stage the changes related to X first, then continue as above.

## `/msg X`

1. `git status --short` to see staged and unstaged changes.
2. Resolve X to a list of files:
   - **X is an existing path** → `git add <X>`.
   - **X is a topic** (for example `logging`, `the parser fix`) → pick the related files from the unstaged list and **write out each path**: `git add <path1> <path2> ...`.
3. Show "Files to stage:" and the list.
4. `git add <explicit paths>`.
5. `git diff --cached --stat` to confirm.
6. Draft (below).

## Drafting

1. `git diff --cached --stat`: the file list
2. `git diff --cached`: the actual change
3. `git log --oneline -5`: house style (for example `type(scope): summary`)
4. Write the draft:

```
First line: what was done, in one sentence (50 characters or so)

Module A:
- add / update / fix / remove <specific thing>

Module B:
- ...
```

- The first line says **what was done**; no version numbers.
- Group the body by module or directory.
- Distinguish add, update, fix, remove.
- Name the specific files or functions; never "update docs".

5. Write it to a unique file and print the command:

```bash
MSGFILE=/tmp/gitmsg_$(date +%Y%m%d_%H%M%S)_$(git diff --cached | sha256sum | cut -c1-6).txt
cat > "$MSGFILE" << 'EOF'
<message>
EOF
echo "$MSGFILE"
```

```
git commit -F /tmp/gitmsg_<timestamp>_<hash>.txt
```

Do not commit, and do not ask whether to commit.
