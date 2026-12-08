# wh-skills

Eight small skills for running **many AI coding sessions in parallel on the same repositories** without losing track of what each one did, and without one session committing another session's work.

They were written for [Claude Code](https://claude.com/claude-code) skills (`SKILL.md` files) but are plain Markdown instructions, so any agent that reads instruction files can use them.

| Skill | Question it answers | Scope | Source of truth |
|---|---|---|---|
| `/what` | What is *this* session doing? | this session, now | the session's own tool calls |
| `/where` | How did *this* conversation get here? | this session, over time | the conversation itself |
| `/which` | Which uncommitted files did *this* session change? | this session, unsaved work | `git status` ∩ files this session wrote |
| `/when` | What did I do over the last N hours or days? | all sessions, a time window | `git log` |
| `/whence` | Where did this thing come from, and is the reason still valid? | one object | `git log -S`, `blame`, linked issues |
| `/why` | What is the root cause of this bug, and where else does it occur? | one failure | the code, the logs, a reproduction |
| `/commit` | Commit my changes, one intent per commit | the repo, or `--this` session only | `git status`, `git diff` |
| `/msg` | Draft a commit message for what is staged | the index | `git diff --cached` |

## Why these exist

A git repository assumes one person at the keyboard: one working tree and one index (staging area). When five or twenty agent sessions work in the same checkout, that assumption breaks in predictable ways:

- **A commit takes someone else's files.** Session A stages 21 files; session B stages 5 more a second later; A's `git commit` ships 26.
- **A session claims someone else's work.** Asked "what did you do?", it reads `git log` and reports a parallel session's commits as its own.
- **Nobody remembers why something exists.** The session that added a flag is long gone; its reasoning is in a commit message, an issue comment, or nowhere.

The skills split one vague question ("what's going on?") into six precise ones, each with **one source of truth**. The boundaries are not wording; they are information sources. `/what` forgets after a context compaction, while `/when` does not; `/when` cannot see uncommitted work, which is exactly what `/which` is for.

## Install

Copy (or symlink) the folders under `skills/` into your agent's skills directory, for example:

```bash
git clone https://github.com/baojie/wh-skills
mkdir -p ~/.claude/skills
cp -r wh-skills/skills/* ~/.claude/skills/
```

Optional: `scripts/commit_only.sh` is a small commit wrapper that locks the commit scope to the paths you name (`git commit --only`) and prints what was actually committed. `examples/settings.json` shows a permission deny list that makes the wrapper the only way an agent can commit.

## Rules the skills share

1. **Only report what this session actually did.** If you are not sure a change is yours, leave it out. Claiming another session's work is worse than missing one item.
2. **Never `git add -A` / `git add .`.** Name every path.
3. **If the index already holds files you didn't stage, stop.** Don't `git reset` them: that throws away another session's work-in-progress.
4. **Paths are not lines.** `git commit --only -- file` protects you from *other files*, not from *another session's edits inside the same file*. Look at the diff.
5. **Numbers are counted, not estimated.** "About twenty commits" is not an answer; `git log ... | wc -l` is.
6. **Verify state, not reports.** After a push, read the remote back (`git ls-remote`, `git merge-base --is-ancestor`).

## License

MIT
