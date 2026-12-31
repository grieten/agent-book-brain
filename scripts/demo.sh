#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export BOOKBRAIN_REPO="$REPO_DIR"
export BOOKBRAIN_LIBRARY="$REPO_DIR/.demo-library"
export BOOKBRAIN_PORT="${BOOKBRAIN_PORT:-8189}"

TMP_DIR="$(mktemp -d)"
TMP_EPUB="$TMP_DIR/art-of-war.epub"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "1. Downloading EPUB: The Art of War (Project Gutenberg #132; public domain in the US)..."
curl -fsSL "https://www.gutenberg.org/cache/epub/132/pg132.epub" -o "$TMP_EPUB"

echo "2. Importing into isolated demo Calibre library (.demo-library)..."
rm -rf "$BOOKBRAIN_LIBRARY"
"$REPO_DIR/bin/book" add "$TMP_EPUB" \
  --slug art-of-war \
  --title "The Art of War" \
  --author "Sun Tzu" \
  --source "Project Gutenberg #132 (Lionel Giles 1910 translation; public domain in the US)" \
  --force

echo "3. Verifying every quote in books/art-of-war/cards.md against the book text..."
"$REPO_DIR/bin/book" check --strict --book art-of-war

echo "4. Running a sample semantic search..."
"$REPO_DIR/bin/book" search "know the enemy" "weak points" "protracted war" --book art-of-war -n 3 --length 220

echo ""
echo "Demo passed. Remove .demo-library, text/art-of-war.txt, and text/art-of-war.meta.json anytime to reset."
