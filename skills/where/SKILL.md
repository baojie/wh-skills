---
name: where
description: Explain how this conversation got to where it is now. Use in a long conversation when the starting point, the turns along the way, or the current goal have been lost. Prints a location line, then a chain from start through turning points to now. Rebuilt only from the conversation itself; no git, no issue lookups.
---

# /where: how did we get here?

## Division of labor with /what

| | Answers | Shape |
|---|---|---|
| `/what` | what this session **is doing** | cross-section: topic + outputs |
| `/where` | how this conversation **got here** | timeline: start → turns → now |

Too many windows, can't tell them apart → `/what`. One window open too long, forgot why it was opened → `/where`.

## Output (location line + three parts, one screen at most)

```
Location: <repository · job/round if any>

Start: "<the user's opening request, quoted>" (what it asked for at the time)

1. <who pushed> → <what it became>
2. …
   ↳ Turn: <why this step left the original direction>
N. …

Now: <one sentence on the current work>. Still owed: <one line; "none" if nothing>
```

- **3 to 8 steps** in the chain; merge similar ones. One line per step.
- **Always judge the main line**: is the current topic still the thing the conversation started with? If it drifted, say how far ("none of the main outputs are what the opening request asked for; all grew up along the way").

## The location line

Same rules as `/what`: repository always, then any job or round this session is running. Take it **only from the conversation**: a round number this session actually obtained, a stage it actually reached. Don't run commands to write this line, and don't adopt a round number seen on screen. When unsure, write "none".

Switching rounds mid-conversation (closing one, claiming the next) is itself a turning point and belongs in the chain.

## Rules

1. **Rebuild only from the conversation. No `git log`, no issues, no reading files.** The user is asking about this conversation; the answer is entirely in it. Running git mixes in parallel sessions' changes and presents them as "what we did". (A real failure: an answer that first ran three tools counted another session's uncommitted changes as this conversation's work.)
2. **Mark the turning points: that is the whole value of /where.** Anyone can write a log; what people forget is "at which step did this stop being the original task". Turning points are usually one of three kinds: the user asked for something new, I got something wrong and was corrected, or a fact was discovered along the way.
3. **Include my own mistakes and rejected directions.** Detours are part of the chain; delete them and the user cannot understand why we ended up here.
4. **No suggestions, no "what next".**
5. **If the context was compacted, say so.** "Before the compaction point, rebuilt from the summary; may be incomplete." Don't fill in early details by guessing.
6. **If the conversation is very short (under three exchanges), just say so** in one sentence instead of forcing three sections.

## Also useful for the agent itself

When an agent suspects it has drifted (for example, it filed a proposal and immediately moved to the next topic, leaving the three source issues open), running /where on itself, even silently, is the cheapest way to notice.
