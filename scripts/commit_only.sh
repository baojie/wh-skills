#!/usr/bin/env bash
# commit_only.sh: commit exactly the paths you name, and show what was committed.
#
# Usage:
#   scripts/commit_only.sh -F /tmp/msg.txt -- path/a path/b
#   scripts/commit_only.sh -m "fix(parser): handle empty lines" -- src/parser.py
#   scripts/commit_only.sh --paths-from list.txt -F /tmp/msg.txt
#
# Why: several sessions often share one checkout, and therefore one index.
# Between your `git add` and your `git commit`, another session can stage its
# own files, and a plain `git commit` ships them too. `git commit --only -- <paths>`
# ignores everything else in the index.
#
# Limit: --only locks *paths*, not *lines*. It commits the working-tree version
# of each path, so if another session edited the same file, its lines go in too.
# Check `git diff -- <path>` first, or use `git add -p`.
set -euo pipefail

msg_args=()
paths=()
paths_file=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -m|-F) [ "$#" -ge 2 ] || { echo "error: $1 needs a value" >&2; exit 2; }
           msg_args+=("$1" "$2"); shift 2 ;;
    --paths-from) paths_file="$2"; shift 2 ;;
    --) shift; paths+=("$@"); break ;;
    *) echo "error: unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ -n "$paths_file" ]; then
  while IFS= read -r p; do [ -n "$p" ] && paths+=("$p"); done < "$paths_file"
fi
[ "${#msg_args[@]}" -gt 0 ] || { echo "error: give -m or -F (never opens an editor)" >&2; exit 2; }
[ "${#paths[@]}" -gt 0 ] || { echo "error: name at least one path" >&2; exit 2; }

for p in "${paths[@]}"; do
  case "$p" in *'*'*|*'?'*|.|./) echo "error: wildcard or '.' not allowed: $p" >&2; exit 2 ;; esac
  # A new file must be known to git before --only can commit it.
  if ! git ls-files --error-unmatch -- "$p" >/dev/null 2>&1; then
    if [ -e "$p" ]; then git add --intent-to-add -- "$p"; fi
  fi
done

git commit --only "${msg_args[@]}" -- "${paths[@]}"

echo "── files actually committed ──"
git show --stat --format='%h %s' HEAD
