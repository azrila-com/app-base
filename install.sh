#!/bin/bash
set -euo pipefail

NAME="$1"
FILE="${NAME// /-}"
REPO="azrila-com/$(tr '[:upper:]' '[:lower:]' <<< "$FILE")"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

echo "Installing $NAME"
curl -fsSL "https://github.com/$REPO/releases/latest/download/$FILE.zip" -o "$WORK/$FILE.zip"
ditto -x -k "$WORK/$FILE.zip" "$WORK"

if pkill -x "$NAME"; then
  sleep 1
fi
rm -rf "/Applications/$NAME.app"
mv "$WORK/$NAME.app" /Applications

open "/Applications/$NAME.app"
echo "$NAME is in your Applications folder."
