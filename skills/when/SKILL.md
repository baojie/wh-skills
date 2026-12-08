---
name: when
description: Answer "what have I done over this period?". Takes a time window (default the past 24 hours), summarizes commits, closed issues and outputs under your name across all sessions, grouped into a few themes rather than a list of commits. Unlike /what and /which, which only see this session, this one spans every session over a time window. Use for weekly reports, handoffs, or "what have you been busy with?".
---

# /when: what have I done over this period?

## The family differs only in scope

| | Answers | Scope |
|---|---|---|
| `/what` | what this session is doing | this session (cross-section) |
| `/where` | how this conversation got here | this session (timeline) |
| `/which` | files this session changed, not committed | this session (unsaved) |
| `/whence` | where this thing came from | one object's history |
| **`/when`** | **what I did over a period** | **all sessions, by time window** |

`/what` is forbidden to read `git log`, because it only reports what this session remembers. **`/when` must read `git log`**, because its whole job is the part this session doesn't know: parallel sessions, closed ones, yesterday's window.

Usage: `/when` (24 hours), `/when 3d`, `/when this week`, `/when since last Monday`.

## First: decide who "I" is

This is the only genuinely hard part, and **counting before you settle it is always wrong**. One person can appear under several names, and they are not equivalent:

| Identity | Taken from | Trap |
|---|---|---|
| **git author** | `git log --author=` | agent sessions commit under the same author name: one name covers many parallel sessions, not only what the person typed |
| **job / agent instance** | names in commit messages | another person's instance can run on the same machine under the same git author |
| **issue-tracker account** | who closed an issue | the closer is not necessarily the one who did the work; bulk clean-ups credit everything to the cleaner |

Default: **git author** (widest coverage, includes work that never reached the tracker), with one line at the end saying what that includes. If the user asks about someone else, use their author name and also check instance names: those distinguish parallel operators.

## Steps

1. **Fix the window.** No argument = the past 24 hours. Convert relative phrases ("this week", "last Monday") to absolute times in the user's time zone and print them. If the project has its own workday boundary (for example, days start at 07:00), "yesterday" uses that boundary while "past 24 hours" is a sliding window; don't mix them.
2. **Commits:** `git log --since=<start> --until=<end> --author=<who> --pretty=format:"%cd|%s" --date=format:'%m-%d %H:%M'`. Also count all authors in the same window to get "others committed N times". **Give the number only.**
3. **Closed issues** (if the project uses a tracker): query by closed date; attribute through the close event's actor, not by guessing from a list.
4. **Existing written logs** for the window (daily notes, reports): **cite them, don't rewrite them.**
5. **Group by theme**, not by commit (below).

Work in other repositories within the window counts too: the question is "what did I do", not "what happened in this repository". Run once per repository, one section each.

## Output (hard limit: one paragraph + one table by time block + one line on method)

```
<One paragraph: N commits / M closed issues; the main line was these two or three things. Under 120 words.>

| Time | What was done |
|---|---|
| 09-02 12:43–15:29 | … |
| 09-03 04:38–06:59 | … |

Method: <author name / window / others' commit count, one line>
```

**Rows are time blocks, not commits.** A 24-hour window usually has twenty or thirty commits; listing them is just pasting `git log`, which the user can run. At most 8 rows; merge adjacent blocks. Each row is **one piece of work** (a proposal carried through, a feature landed, a routine reconciliation), not one commit.

To find themes: cluster by issue and proposal numbers in commit messages, then by the object of `feat` / `fix` / `chore`. Opening, implementing and back-filling one proposal is one piece of work. Routine actions (logs, snapshots) go into one row.

## Rules

1. **Don't present agent work as typed by the user, or the reverse.** Say "26 commits under your name", not "you wrote 26 commits". When unsure, say "under your name".
2. **Others' work: numbers only.** Listing six other people's 68 commits drowns the answer.
3. **Read only.** No commits, no tags, no file edits.
4. **Cite existing logs; don't recompute them.**
5. **Numbers are counted.** "Twenty-something commits" is not acceptable; run `wc -l` and give the exact number.
6. **Print the window's start and end.** "The past 24 hours" read tomorrow points to a different period.

## Why this is not a flag on /what

`/what` reads **this session's tool history**; `/when` reads **git and the tracker**. They behave oppositely after a context compaction: `/what` forgets, `/when` doesn't. And `/when` cannot see changes that were never committed; that is `/which`'s job. The three skills' boundaries are the boundaries of three information sources, not three wordings.
