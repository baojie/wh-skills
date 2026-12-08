---
name: whence
description: Trace where something came from: this field, file, convention or parameter. Why it was introduced, what problem it solved at the time, and whether that reason still holds. Use when someone asks "why do we have X?", "where did X come from?", "what was the original motivation?". Not debugging (that is /why).
---

# /whence: where did this come from, and why?

## What it answers

> "Why do we have this abbreviation scheme? Where did it come from?"
> "Why do we extract it this way? What is the purpose?"
> "Every book now gets its own directory under raw/. When did that start, and why?"
> "These empty templates under templates/local/: rebuild from git history why they were created."

**The key word is "originally".** Not how it works now (read the code for that), but **what problem the person who introduced it was solving at the time**.

⚠️ **Not the same as `/why`.** `/why` is a bug diagnostician (symptom → root cause → similar cases → fix). This skill assumes nothing is wrong: the thing usually works fine; nobody remembers why it exists.

## Four steps

### 1. Confirm the present state first

What it is, where it lives, who uses it. **Don't skip this**: half of all "why does this exist" questions end with "it's dead code", and then the question becomes "should we keep it", not "why was it added".

```bash
grep -rn "<symbol>" --include="*.py" --include="*.md" . | head -20   # who uses it
```

### 2. Find where it was introduced

```bash
git log -S "<string>" --oneline -- <path>      # first appearance of content (most useful)
git log --oneline --diff-filter=A -- <path>    # file created
git log --follow --oneline -- <path>           # across renames
git blame -L <start>,<end> <file>              # specific lines
```

Take the **earliest** hit, not the latest. Renames and moves break the chain; use `--follow` and `-S` together.

### 3. Follow the commit to the original argument

A commit message holds one line of conclusion; **the reasoning lives elsewhere**. Typical trail:

```
commit message → issue / proposal / RFC number → design docs, review threads
               → issue number → the issue *with its comments* (decisions are usually in comments, not the body)
               → linked notes, changelogs, decision records
```

### 4. Answer "does that reason still hold?"

**This step is the whole value of /whence.** "Added in abc1234 on 2026-05-12" is not an answer. Name one of three outcomes:

| Outcome | Meaning | What to do |
|---|---|---|
| **Still holds** | the original constraint still exists | leave it; write the reason into a comment or doc |
| **Reason is gone** | what it served no longer exists | candidate for removal: verify, check for other users, then decide |
| **Can't trace it** | no commit evidence, no proposal | **say so**, with your confidence. Do not invent a plausible motive |

## Output

```
<One sentence: what it is and what problem it solves.>

Origin: <7-character short hash, as a link> · <date> · <issue/proposal at the time>
Originally for: <one or two sentences, quoting the original argument>
Now: <still holds / reason is gone / can't trace> (one-sentence basis)
```

Cite commits by **7-character short hash taken from actual command output**. Never type a full 40-character SHA from memory; models fabricate them.

## Rules

1. **If you can't trace it, say so.** A plausible invented motive pollutes the record worse than a blank.
2. **Don't stop at "who changed it".** Names and dates are clues, not answers; the answer is the problem being solved.
3. **Separate the original reason from today's reason.** The most common real finding is "it made sense then; that premise is gone now", which is more useful than the archaeology.
4. **Don't fix.** This skill only explains origin. If it should change, start a separate action (an issue, a proposal).
