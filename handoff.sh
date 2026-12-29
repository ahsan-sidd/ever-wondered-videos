#!/bin/bash
# Put the newest finished video on the "latest" branch (replacing the one before) and print its public link.
#   bash handoff.sh <video.mp4> <name-in-repo.mp4>     name: letters, digits, dash, dot only
set -euo pipefail
cd "$(dirname "$0")"; SRC="$1"; NAME="$2"
[[ "$NAME" =~ ^[A-Za-z0-9.-]+\.mp4$ ]] || { echo "bad name: $NAME" >&2; exit 2; }
SIZE=$(stat -c %s "$SRC"); [ "$SIZE" -lt 95000000 ] || { echo "too big for GitHub (limit 95 MB): $SIZE" >&2; exit 2; }
B=$(git hash-object -w "$SRC"); TREE=$(printf '100644 blob %s\t%s\n' "$B" "$NAME" | git mktree)
C=$(git -c user.name=Claude -c user.email=noreply@anthropic.com commit-tree "$TREE" -m "Newest video: $NAME")
git push -f origin "$C:refs/heads/latest" >&2
URL="https://raw.githubusercontent.com/ahsan-sidd/ever-wondered-videos/$C/$NAME"
for i in 1 2 3 4 5 6; do GOT=$(curl -sL "$URL" | wc -c); [ "$GOT" = "$SIZE" ] && { echo "$URL"; exit 0; }; sleep 10; done
echo "the link did not return the whole file ($GOT of $SIZE bytes)" >&2; exit 1
