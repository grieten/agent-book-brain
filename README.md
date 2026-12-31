# agent-book-brain

Turn DRM-free business and strategy books into a local, quote-verified sparring library for coding agents (Claude Code, Codex, Cursor, Antigravity).

Raw PDF vector search returns noisy chunks with no awareness of where an author's advice breaks down, while one-skill-per-book setups bloat context and hallucinate quotes. **agent-book-brain** separates local storage, structured synthesis, and project facts into four small pieces:

```text
Your DRM-free EPUBs / PDFs (local only, never in git)
   │
   ▼
1. Calibre + calibre-mcp          Local full-text library & semantic search (read-only, localhost)
   │
   ▼
2. books/<slug>/cards.md          12–30 concept cards per book: Idea, Works when, Fails when,
                                  Evidence strength, and a quote verified by `bin/book check`
   │
   ▼
3. contradictions.md              Explicit clashes where two authors recommend opposite actions
   │
   ▼
4. /sparring skill                Runs inside your project folder: reads your project's actual facts
                                  first, pulls matching cards + passages, drops what doesn't fit
```

~600 lines of Python and Bash total, with no Python dependencies beyond the standard library.

## What a `/sparring` answer looks like

Run inside your own project folder (`/sparring` in Claude Code, Cursor, Antigravity; `$sparring` in Codex):

```markdown
> /sparring Should we launch an enterprise tier alongside our self-serve plan?

**Advice (medium confidence):** Keep self-serve untouched and run a 6-week pilot for 5 mid-market
accounts with a concierge onboarding add-on. Do not build custom enterprise SSO or roles yet.

**From your library:**
- *Protect Downside First* (`art-of-war`, Ch. IV): Protect existing self-serve cashflow before
  taking offensive bets—"To secure ourselves against defeat lies in our own hands..."
- *Dropped:* *Strike Weak Points* (`art-of-war`, Ch. VI)—incumbents are not weak in enterprise
  security; competing there head-on burns engineering runway.

**Own reasoning:** Your support log shows 11 of 14 mid-market asks are billing/invoicing, not SSO.

**Experiments (max 3):**
1. Offer annual invoicing + setup call at 2.5x self-serve to 10 existing power-user teams (stop if <2 buy).
```

## Quickstart

### Prerequisites & footprint

- **Python 3.9+**, **Node 22.16+**, **Calibre** (~1.5 GB), and **poppler** (`pdftotext`, optional—only needed for PDF imports)
- `setup.sh` installs `calibre-mcp@0.14.0` (~500 MB); first-time indexing downloads a local embedding model (~150 MB)

### 1. Install Calibre and `calibre-mcp`

On macOS:

```bash
brew install --cask calibre
git clone https://github.com/grieten/agent-book-brain.git ~/agent-book-brain
cd ~/agent-book-brain
./scripts/setup.sh --install-skills
```

On Linux, install [Calibre](https://calibre-ebook.com/download_linux) first, then run `./scripts/setup.sh --install-skills`.

`setup.sh` checks Node/Python versions, installs pinned [`calibre-mcp`](https://github.com/caelum29/calibre-mcp) (`0.14.0`) into `~/.local/share/calibre-mcp`, and symlinks `sparring` and `add-book` into detected agent skill directories without overwriting existing symlinks (pass `--force` to replace).

### 2. Run the demo

The repo ships with 12 concept cards for Sun Tzu's *The Art of War* ([`books/art-of-war/cards.md`](books/art-of-war/cards.md)). To download the Project Gutenberg #132 EPUB (Lionel Giles 1910 translation; public domain in the US) into an isolated `.demo-library`, index it, verify every quote, and run a test search:

```bash
./scripts/demo.sh
```

### 3. Add your own books and start sparring

Keep the Calibre GUI closed while running commands (Calibre locks its database while open).

- **Full workflow (import + concept cards + contradictions):** invoke `/add-book` (`$add-book` in Codex). The agent imports the file, reads the entire book, writes `books/<slug>/cards.md`, updates `contradictions.md`, and runs `bin/book check --strict --book <slug>`.
- **CLI only (import, search, read, verify—does not write cards):**

```bash
# Import a DRM-free EPUB or PDF (EPUB strongly preferred)
./bin/book add ~/Downloads/your-book.epub \
  --slug your-book \
  --title "Your Book Title" \
  --author "Author Name" \
  --source "purchased ebook (epub), 2026-12-31"

# Verify one book's cards against its local text
./bin/book check --strict --book your-book

# Search across imported books with 3–6 short English terms
./bin/book search "pricing" "positioning" "switching costs"

# Read a chapter or character offset directly
./bin/book chapters your-book
./bin/book read your-book --chapter 3
```

Then open your agent inside **any project repo** and run `/sparring <your question>` (`$sparring` in Codex).

## Why cards + quote verification?

- **Search alone only finds what you ask for.** `bin/book cards` lets an agent scan every concept in your library in one call and spot frameworks you did not think to search for.
- **Every card states limits and evidence.** Under [`CARDS.md`](CARDS.md), each idea requires `Works when`, `Fails when` (prefixed with `Inferred:` when the author omits limits), and `Evidence` (`author experience`, `third-party example`, `data`, `research`, or `reasoning only`).
- **Checked quotes, not memory.** `bin/book check --strict --book <slug>` verifies that every quote is <= 25 words and appears on whole-word boundaries in `text/<slug>.txt` (case- and punctuation-normalized).
- **Personal notes stay separate.** Add dated notes in `books/<slug>/notes.md`; `/sparring` reads them and is allowed to push back.

## Configuration

| Environment variable | Default | Purpose |
|---|---|---|
| `BOOKBRAIN_REPO` | CLI repo root (`~/agent-book-brain` in skills) | Path to your book library repo |
| `BOOKBRAIN_LIBRARY` | `~/Calibre Library` | Path to your Calibre library folder |
| `BOOKBRAIN_MCP_DIR` | `~/.local/share/calibre-mcp` | Directory containing `calibre-mcp` |
| `BOOKBRAIN_PORT` | `8180` | Localhost port used temporarily by `calibre-server` |

## Privacy & copyright

- **Keep your personal book repo private.** Do *not* fork this public repo on GitHub (forks of public repos are always public). Clone it and push to your own private repo instead:
  ```bash
  git remote rename origin upstream
  gh repo create my-book-brain --private --source=. --push
  ```
- **Full book text never enters git.** `.gitignore` excludes `text/` (including local Calibre IDs in `text/*.meta.json`), `.demo-library/`, and ebook files (`*.epub`, `*.pdf`, `*.mobi`, `*.azw3`).
- Use DRM-free, legally acquired ebooks. The demo downloads Project Gutenberg #132 (public domain in the US; check local copyright law outside the US).
- Keep company secrets and project metrics out of your book repo—`/sparring` reads them from the project you run it in.

## License

[MIT](LICENSE)
