#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MCP_DIR="${BOOKBRAIN_MCP_DIR:-$HOME/.local/share/calibre-mcp}"
MCP_VERSION="0.14.0"

if [ -d "/Applications/calibre.app/Contents/MacOS" ]; then
  export PATH="$PATH:/Applications/calibre.app/Contents/MacOS"
fi

INSTALL_SKILLS=false
FORCE_SKILLS=false
for arg in "$@"; do
  case "$arg" in
    --install-skills) INSTALL_SKILLS=true ;;
    --force) FORCE_SKILLS=true ;;
    -h|--help)
      echo "Usage: ./scripts/setup.sh [--install-skills] [--force]"
      echo "  --install-skills  symlink /sparring and /add-book into detected agent skill dirs"
      echo "  --force           overwrite existing skill symlinks (never deletes real directories)"
      exit 0
      ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

echo "Checking prerequisites..."
for cmd in python3 node npm; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
done

python3 -c 'import sys; assert sys.version_info >= (3, 9), f"Python 3.9+ required (found {sys.version.split()[0]})"'
node -e 'const [ma, mi] = process.versions.node.split(".").map(Number); if (ma < 22 || (ma === 22 && mi < 16)) { console.error(`Node 22.16+ required for calibre-mcp (found ${process.versions.node})`); process.exit(1); }'

if ! command -v calibredb >/dev/null 2>&1 || ! command -v calibre-server >/dev/null 2>&1; then
  echo "Calibre CLI tools (calibredb, calibre-server) not found." >&2
  echo "Install Calibre first:" >&2
  echo "  macOS:  brew install --cask calibre" >&2
  echo "  Linux:  https://calibre-ebook.com/download_linux" >&2
  exit 1
fi

if ! command -v pdftotext >/dev/null 2>&1; then
  echo "Note: 'pdftotext' not found (optional; only needed for PDF imports — install poppler if you plan to add PDFs)."
fi

echo "Installing pinned calibre-mcp@${MCP_VERSION} into ${MCP_DIR} (~500 MB)..."
mkdir -p "$MCP_DIR"
if [ ! -f "$MCP_DIR/package.json" ]; then
  printf '{"private":true}\n' > "$MCP_DIR/package.json"
fi
npm --prefix "$MCP_DIR" install --no-audit --no-fund "calibre-mcp@${MCP_VERSION}"

if [ "$INSTALL_SKILLS" = true ]; then
  echo "Linking /sparring and /add-book skills..."
  # Claude Code, Codex (current ~/.agents/skills + legacy ~/.codex/skills), Cursor, Antigravity
  for host in "$HOME/.claude/skills" "$HOME/.agents/skills" "$HOME/.codex/skills" "$HOME/.cursor/skills" "$HOME/.gemini/config/skills"; do
    parent="$(dirname "$host")"
    if [ ! -d "$parent" ]; then
      echo "  Skipping $host (parent $parent not present)"
      continue
    fi
    mkdir -p "$host"
    for skill in sparring add-book; do
      target="$host/$skill"
      if [ -L "$target" ] && [ "$FORCE_SKILLS" = false ]; then
        echo "  Skipping $target (existing symlink -> $(readlink "$target"); pass --force to replace)"
      elif [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "  Skipping $target (existing non-symlink directory)"
      else
        ln -sfn "$REPO_DIR/skills/$skill" "$target"
        echo "  Linked $target -> $REPO_DIR/skills/$skill"
      fi
    done
  done
  echo ""
  echo "Tip: export BOOKBRAIN_REPO=\"$REPO_DIR\" in your shell profile if you cloned outside ~/agent-book-brain."
else
  echo ""
  echo "Setup complete. To link /sparring and /add-book into Claude Code, Codex, Cursor, and Antigravity:"
  echo "  ./scripts/setup.sh --install-skills"
fi
