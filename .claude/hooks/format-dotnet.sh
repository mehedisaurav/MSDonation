#!/usr/bin/env bash
# PostToolUse hook: runs `dotnet format` on a C# file Claude just edited.
# Reads the hook JSON from stdin. Never blocks Claude: always exits 0.
input=$(cat)
file=$(printf '%s' "$input" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
case "$file" in
  *.cs) ;;
  *) exit 0 ;;
esac
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
[ -f MSDonation.sln ] || [ -f MSDonation.slnx ] || exit 0
command -v dotnet >/dev/null 2>&1 || exit 0
sln=$(ls MSDonation.sln* 2>/dev/null | head -1)
rel=${file#"$PWD"/}
dotnet format "$sln" --include "$rel" --no-restore >/dev/null 2>&1 || true
exit 0
