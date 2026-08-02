# The Fourth Pillar

Read the BIBLE in full before writing any code:
https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229395/THE+FOURTH+PILLAR+BIBLE

Section 2 (INVARIANTS) is not a set of preferences. If a requirement
conflicts with it, STOP and report the conflict. Do not resolve it yourself.

This file is a thin pointer, not a copy. See `spec/README.md` for why the
specs live in Confluence instead of this repo, and how to reach them without
the Atlassian connector.

## Before touching

| Area | Read |
| --- | --- |
| the database | `DATA-SCHEMA` |
| any metric | `MEASUREMENT-SPEC` |
| any UI copy | `EDITORIAL-STYLE-GUIDE` |
| any prompt | `PROMPT-REGISTRY` |
| the corpus / source list | `SOURCE-INCLUSION-POLICY` |
| the lexicon | `LEXICON-SPEC-IN` |
| the gazetteer | `GAZETTEER-IN` |
| onboarding / personalization | `ONBOARDING-SPEC` |
| video / Story Reels | `VIDEO-CONTENT-POLICY`, `APP-REELS-SPEC` |
| claim-level comparison | `CLAIM-LEDGER-SPEC` |

Page IDs and links are in `spec/README.md`.

If a referenced doc does not exist yet, or is still a STUB missing the
section you need: **STOP and say so.** Do not improvise its contents.

## Commands

Not yet defined — infra doesn't exist. Per TECH-BLUEPRINT §7, week 1 ships
the VPS, Docker Compose, Postgres + pgvector + Redis, and CI. Once that
lands, this section becomes:

```
make dev        - local stack
make test       - unit + integration
make lint       - includes the banned-identifier and banned-copy checks
make migrate    - apply migrations
```

## Conventions

TypeScript for the web app, Python for the pipeline. They never call each
other — Postgres is the only interface (TECH-BLUEPRINT §2.1).

No banned identifier from BIBLE §3, anywhere, ever: `bias`, `bias_score`,
`lean`, `leaning`, `slant`, `trust_score`, `rating`, `grade`,
`pro_government`, `anti_national`, `left_wing`, `right_wing`,
`credibility_score`, `agenda`, `propaganda`, `favourability`,
`sentiment_score`, `tone_score`, `fact` (for TFP-issued claim status),
`recommendation`, `price_target`, `buy_sell_hold`. Full list and rationale
in the BIBLE and in `EDITORIAL-STYLE-GUIDE`.

No composite or aggregate score of an outlet, anywhere — not in a schema
column, not as an internal sort key, not in a log line (BIBLE §2.1).

No LLM ever assigns, suggests, or drafts an outlet-level characterisation.
Entity and lexicon counting is deterministic gazetteer string-matching,
never a model (BIBLE §2.2).

## Repo layout

```
/                   this file, CNAME, the static launch page (temporary)
spec/README.md      pointer to the Confluence spec, not a copy of it
```

Note: the folder is `spec/`, not `docs/` — this repo already has a `Docs/`
directory (gitignored; holds local credentials) and Windows' case-insensitive
filesystem would silently merge the two.

Everything else — the Next.js app, the Python pipeline, the DDL — does not
exist yet. TECH-BLUEPRINT §7 is the build order.

## Decisions that override or extend this file

`DECISION-LOG` is the record of anything that contradicts or extends the
BIBLE. Check it before assuming a rule above is still current:
https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229479/DECISION-LOG
