---
name: what
description: One sentence on what this session is actually doing. Use when too many sessions are open to remember which is which. Prints a location line (repository, plus any job or round this session is running), then the topic and a table of outputs. Reports only what this session did; never reads git log to fill in.
---

# /what: what is this session doing?

## Output (hard limit: one location line, one sentence, one table, one line of open items)

```
Location: <repository · job/round if any>

<one-sentence topic>

| # | What was done | Output |
|---|---|---|
| 1 | … | `sha` / #issue / file |

Open: <one line; "none" if nothing>
```

The limits are limits: at most 8 table rows; merge similar items. No background, no reasons, no retelling of the process.

## The location line

When many windows are open, the first answer to "what is this session doing" is often **which repository, and which run of which job**. Order from large to small: repository first, then the job framework, then the mode.

| Part | Example | Taken from |
|---|---|---|
| **Repository** (always) | `wiki-engine` | the session's working directory; no command needed |
| Job / round | `nightly-review round 91 · queue 6/7` | the value returned when *this session* claimed the round |
| Issue processing | `issue #1384 · implementing` | the issue this session is working on, and its stage |
| Not in any framework | repository only | — |

If the session is inside two frameworks at once, write two lines.

### Only claim a round number this session obtained itself

The location line has exactly one valid source: **the actual return value of a command this session ran**. A round number seen on screen, in an error message, in a status listing or in someone else's log belongs to someone else.

> A real failure: three sessions collided on an instance name. Two that did not get a round number read "an active instance already holds round 70" from the error text, and both started logging their work as round 70.
>
> When unsure, write "none". Missing a location line is much cheaper than claiming another session's round.

## Rules

1. **Only report what this session did.** Do not run `git log` or `git status` to pad the list: they mix in parallel sessions' changes, and presenting those as your own is a lie. Every output must come from the actual output of a command this session ran.
2. **If unsure whether you did it, leave it out.** Missing one item beats claiming someone else's.
3. **Open items are only things still owed and needing a human**: waiting to push, waiting for confirmation, blocked. Finished work does not count.
4. **No suggestions, no "what next".** The question is "what are you doing", not "what should we do".

## Evidence that this session did something

In order of reliability: tool calls this session made and their results > files this session wrote > things the user said in this session. If the context was compacted and early work is fuzzy, **say so** ("the early part was compacted; this is what I remember"). Do not guess to fill the gap.
