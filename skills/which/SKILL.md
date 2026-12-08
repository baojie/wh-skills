---
name: which
description: List the files this session changed that are not yet committed. A repository often has several sessions editing in parallel and git status mixes all of their changes; this skill keeps only the ones this session touched, marks each as staged / unstaged / new, and warns about files another session has also edited, which must not be added whole. Use before committing, or to see what this session still owes.
---

# /which: which of my changes are not committed yet?

## Division of labor

| | Answers | Shape |
|---|---|---|
| `/what` | what this session is doing | topic + outputs |
| `/where` | how this conversation got here | start → turns → now |
| `/which` | which uncommitted files this session changed | list: path + state + one line |

`/what` forbids reading `git status` to pad its answer. `/which` must read it, **but only as a filter**:

```
final list = (uncommitted paths from git status) ∩ (files this session actually wrote)
```

Anything outside the intersection is not listed: it belongs to another session or to earlier work.

## Steps

1. `git status --porcelain`: all uncommitted paths (staged, unstaged, untracked).
2. Intersect with the files this session wrote (evidence below).
3. Print by state. If the intersection is empty, say "none".

If the session also changed files in other repositories (a skills folder, another project, `/tmp`), **run it once per repository and list each separately**: cross-repo changes are the easiest to forget to commit. Files outside any git repository get their own section marked "not under git".

## Warning: the same file may also have been edited by another session

**The intersection is computed per file; changes happen per line.** A file in the list only means "this session touched it", not "every change in it is this session's". A parallel session may have edited the same file after you. Adding the whole file then commits the other session's half-finished work, and this list is exactly what people use to decide what to add.

**Check each file for three signals; any one of them means ⚠️:**

1. **The file's mtime is later than this session's last write to it** (`stat -c %Y`).
2. **A write was rejected as stale** (the tool reported the file changed on disk after it was read). This is the strongest evidence.
3. **The diff has hunks this session doesn't recognize** (`git diff -- <file>`). For large files, the hunk headers are enough to see which regions changed.

Files with ⚠️ are shown as `unstaged ⚠️ mixed with other changes`, and the summary adds: **do not add these whole**; use `git add -p` to pick only this session's hunks, or check with the other session first.

When unsure, mark ⚠️. **A false alarm costs one look at a diff; a miss commits someone else's work.**

## Output (hard limit: location line + table + one summary line)

```
Location: <repository · job/round if any>

| File | State | What changed |
|---|---|---|
| `path/a.md` | staged | … |
| `path/b.py` | unstaged ⚠️ mixed with other changes | … |
| `path/c.md` | new, untracked | … |

N files not committed. <If the index also holds files that are not this session's, say so in one line.>
⚠️ `path/b.py`: do not add the whole file (<signal, e.g. "mtime later than this session's last write">)
```

Only three state words: **staged / unstaged / new, untracked**, plus the ⚠️ suffix. "What changed" is one line, no reasons. Over 15 rows: group by directory and give counts.

## Rules

1. **List only this session's changes.** Nothing else from `git status`, not even an explanation of what it is.
2. **If unsure whether a file is yours, leave it out.** Better to miss one than to claim another session's work: people `git add` straight from this table.
3. **Read only.** No `git add`, no `git commit`, no file edits. To commit, use `/commit --this`.
4. **No suggestions, no "should I commit?".**
5. **If the index holds files that are not this session's, say so in one line** (no details), because `git commit` commits everything staged, not only what you added.
6. **Files also edited by another session must carry ⚠️ and the signal.** "I changed this file" is not "every change in this file is mine". Rule 2 prevents one extra file; this rule prevents a few extra lines.

## Evidence that this session changed a file

In order of reliability: paths written by this session's write/edit tools > output paths returned by scripts this session ran > paths explicitly written by this session's shell commands.

If the context was compacted and early writes are fuzzy, **say so** ("the early part was compacted; this is what I remember"). Never use `git status` timestamps or content to reconstruct the list: that is exactly how you claim someone else's changes.
