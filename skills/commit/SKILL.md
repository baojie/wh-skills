---
name: commit
description: Group all current changes by meaning and commit them one group at a time, each with a message drafted by /msg. Interactive by default; with --auto, stages and commits every group without stopping ("commit by group" means --auto). With --this, commits strictly the files this conversation created or changed, each added by its explicit path, never with wildcards.
---

# /commit: one commit, one intent

## Arguments

| Argument | Meaning |
|---|---|
| (none) | Interactive: prepare one group, print the command, wait for the user to run it, then the next group |
| `--auto` | Automatic: stage and commit every group in turn without asking |
| `--this` | **This conversation only**: commit only files this conversation created or changed. Every file is listed and added by its own path. `git add .` / `-A` / `*` are **forbidden**. The message must describe the **files actually committed**, not a generic phrase |

Saying "commit by group", "group commit" or similar means `/commit --auto`: group automatically and commit each group, without falling back to interactive mode. Step 0 and the prohibitions still apply.

## Why groups

A good history answers "what changed, and why" one intent at a time. When many sessions have been editing, `git status` is a pile: a script fix, a new skill, forty content pages, a log rotation. Committing the pile as one blob makes it impossible to revert one intent, review one intent, or later ask `/whence` about one intent. Grouping restores the semantic grain that parallel work destroys.

## Step 0: check the index first (all modes; stop on failure)

Before **any** `git add` or `git commit`:

```bash
git diff --cached --stat
```

- **Not empty** → stop immediately:
  ```
  ⛔ The index already holds staged files from another session. Stopping:
  (print the git diff --cached --stat output)
  ```
  **Do not `git reset` it to continue.** That throws away another session's prepared work. The user decides.
- **Empty** → continue.

> This check protects all three modes. The index is what `git commit` actually commits: whatever you added, anything another session left staged goes into your commit too.

## Step 1: scan

```bash
git status --short
```

Collect every `M`, `A`, `D`, `??` path.

**Exclude submodule pointer changes from every group** (all modes). A submodule shown as `M <submodule>` is not a content change; it is the commit pointer recorded by the parent repository. Detect with `git submodule status` (a leading `+` means the pointer differs) or `git diff --submodule=short`.

**Why:** which way the pointer should move depends on whether the submodule was pushed and whether the local checkout is ahead or behind. `git add <submodule>` welds whichever commit happens to be checked out into history. If the checkout is behind, the commit **moves the pointer backwards**, silently erasing progress made elsewhere, and git reports no error. A pointer bump belongs in its own commit, after the submodule itself is committed and pushed, and only when the user asks.

## Step 2: group by meaning and show the plan

Group by **purpose**, not by directory prefix. Each group is one independent intent; each file belongs to exactly one group. A typical priority table (adapt to your repository):

| Priority | Group | Purpose | Typical paths |
|---|---|---|---|
| 1 | **skills** | agent skills and instructions | `.claude/skills/`, `skills/` |
| 2 | **scripts** | automation and build tools | `scripts/*.py`, `scripts/*.sh` |
| 3 | **frontend** | browser code (JS + CSS together) | `web/js/`, `web/css/` |
| 4 | **content** | pages and data | `content/`, `pages/` |
| 5 | **logs** | process logs, audit trails | `logs/` |
| 6 | **config** | configuration | `*.json`, `.gitignore` |
| 7 | **docs** | documentation and rules | `docs/`, `README.md`, `CHANGELOG.md`, `CLAUDE.md` |
| 8 | **other** | everything else | — |

Look at what a file is **for** first; the path is only a hint. A one-file group that is tightly tied to a neighbor may be merged.

```
📦 Plan (3 groups):

[1/3] scripts (3 files)
  - scripts/record_revision.py
  - scripts/publish.sh
  - scripts/rebuild_recent.py

[2/3] skills (1 file)
  - .claude/skills/wiki/SKILL.md

[3/3] docs (2 files)
  - README.md
  - docs/recent-log.md
```

## Step 3: commit a group

1. `git add <every path in the group>`, each path written out (**never** `-A` or `.`)
2. `git diff --cached --stat` to confirm the index holds exactly this group
3. `git diff --cached` to read the change; `git log --oneline -5` for the house style
4. Draft the message with `/msg` and write it to a temporary file **outside the repository** (`/tmp/gitmsg_<timestamp>.txt`), using the shell, not a file-writing tool aimed at the project
5. Commit with scope locked to the group's paths:
   ```bash
   git commit --only -F /tmp/gitmsg_XXXX.txt -- <every path in the group>
   ```
   or use `scripts/commit_only.sh`, which does the same and prints the files actually committed.

**Interactive mode** prints the command and stops: "Run this, then call /commit again for [2/N]". **`--auto`** runs it and continues, printing `✅ [1/N] scripts: <short hash> <first line>` per group and a summary at the end.

Keep the time between `git add` and `git commit` short. Another session can stage files in that window; `--only` keeps them out of your commit.

## `--this` mode: only this conversation

Commit **only files this conversation actually created or changed**. No scan of the whole tree, no groups: those files are the one group.

1. **Step 0** as above.
2. **Enumerate** every path this conversation wrote (use `/which`). Write each full path into the command:
   ```bash
   git add scripts/page_utils.py skills/review/SKILL.md docs/spec/trace.md
   ```
   **Forbidden:**
   ```bash
   git add scripts/*.py               # ❌ wildcard
   git add skills/review/             # ❌ directory
   git add .                           # ❌ everything
   git add -A                          # ❌ everything
   for f in a b c; do git add $f; done # ❌ hidden wildcard
   ```
3. **Show** the full `git add` command line to the user before committing.
4. **Message** from the actual content of those files. No generic phrases ("docs: update documentation", "feat: add feature"). The first line must tell a log reader which files changed and why.
5. **Commit** with `git commit --only -- <the same paths>`.
6. **Verify**: `git show --stat HEAD` lists exactly those paths, and nothing of yours is left staged.

> `--this` is the strongest constraint: "I only want this conversation's changes." It still cannot tell lines apart: if `/which` marked a file ⚠️ (another session also edited it), use `git add -p` for that file or ask first.

## Prohibitions

- ❌ `git add -A` / `git add .` / `git add --all`, in any mode
- ❌ In `--this`: wildcards, directories, loops, pipes, paths generated by heredoc. Every path is written literally
- ❌ In `--this`: generic messages that don't name the files
- ❌ In interactive mode: running `git commit` yourself (only `--auto` and `--this` are authorized to)
- ❌ Adding a submodule pointer to any group
- ❌ Writing the message file inside the repository

## Edge cases

- **Index already has content**: Step 0 stops. Ask the user whether to include it or leave it to its owner.
- **File fits two groups**: the higher-priority group wins.
- **Only one group**: commit it directly without printing a plan.
- **Only submodule pointers changed**: treat as "nothing to commit".
- **A file was renamed** (`git mv a b`): list **both** paths. `git commit --only -- b` commits the new file but leaves the deletion of `a` staged, and the remote ends up with two copies.
