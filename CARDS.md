# How to Write Concept Cards

Each book has one card file: `books/<slug>/cards.md`. A card captures one transferable idea you can apply to another business or decision. Read the entire book first, chapter by chapter, before choosing which cards to write.

- **Count:** 12 to 30 cards per book. Fewer and sharper is better. Never create a card for an anecdote, slogan, or self-promotion.
- **Language:** English throughout (or match your team's language, keeping quotes in the book's original language).
- **Honesty:** Write what the author actually claims. Anything you infer yourself must start with `Inferred:`. If the author states no boundary under `Fails when`, infer one and prefix it with `Inferred:`.
- **Evidence:** Start with one of `author experience:`, `third-party example:`, `data:`, `research:`, or `reasoning only:`, followed by a brief description. Author stories about their own company are not independent proof.
- **Quote:** At most 25 words, copied verbatim from `text/<slug>.txt`, followed by the chapter or section location in parentheses. `bin/book check` fails any quote that does not appear literally in the book.

Each card must follow this exact structure, with every field on a single line:

```markdown
## Concept Name
- **Topic:** strategy, positioning
- **Idea:** One to three sentences capturing the transferable mechanism.
- **Works when:** Conditions where this idea holds.
- **Fails when:** Conditions where this breaks down (prefix with "Inferred:" if the author omits limits).
- **Best for:** Business model, customer type, or stage where it applies.
- **Evidence:** author experience: brief description of the actual evidence cited.
- **Quote:** "Exact verbatim quote of at most 25 words from the book." (Chapter X: Title)
```

Above the cards, include the book title (`# Title (Author)`) and three bullets:
- **Core:** the book in two sentences.
- **For whom:** what kind of reader or business the author writes for.
- **Blind spot:** where the book is silent, biased, or overconfident.

Allowed topics (1 to 3 per card, only from this list):
`offer`, `pricing`, `guarantee`, `scarcity-urgency`, `market-selection`, `positioning`, `leads`, `content`, `cold-outreach`, `paid-ads`, `partners-referrals`, `upsell`, `subscription`, `retention`, `sales`, `network-effects`, `metrics-cashflow`, `team-execution`, `strategy`
