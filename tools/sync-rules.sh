#!/bin/bash
# 통합 규칙 원본(이 저장소의 unified-rules.md)을 다른 저장소에 복사해 올린다. 규칙 방에서만 쓴다.
# 사용: tools/sync-rules.sh <저장소들이 있는 폴더> <브랜치> "<커밋 메시지>"
set -u
ROOT=$(cd "$1" && pwd); BR=$2; MSG=$3
SRC=$(cd "$(dirname "$0")/.." && pwd)
for d in "$ROOT"/*/; do
  d=${d%/}; r=$(basename "$d"); [ -d "$d/.git" ] || continue
  [ "$(git -C "$d" branch --show-current)" = "$BR" ] || { echo "건너뜀(브랜치 다름): $r"; continue; }
  [ "$d" -ef "$SRC" ] || cp "$SRC/unified-rules.md" "$d/unified-rules.md"
  f="$d/CLAUDE.md"
  if ! grep -q '통합규칙:시작' "$f" 2>/dev/null; then
    { cat "$SRC/tools/rules-block.md"; if [ -f "$f" ]; then echo; cat "$f"; fi; } > "$f.new" && mv "$f.new" "$f"
  fi
  git -C "$d" add unified-rules.md CLAUDE.md || { echo "담기 실패: $r"; continue; }
  [ "$d" -ef "$SRC" ] && git -C "$d" add tools/sync-rules.sh tools/rules-block.md
  if git -C "$d" diff --cached --quiet; then echo "그대로: $r"; else git -C "$d" commit -q -m "$MSG" || { echo "커밋 실패: $r"; continue; }; fi
  timeout 60 git -C "$d" push -q -u origin "$BR" && echo "올림: $r $(git -C "$d" rev-parse --short HEAD)" || echo "올리기 실패: $r"
done
