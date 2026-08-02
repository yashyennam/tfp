# Where the specs actually live

This repo has no `/docs/*.md` mirror of the spec. The BIBLE is explicit about
why: a second copy drifts, and an agent ends up reading the stale one. The
canonical documents live in Confluence, space "Yash Yennam", and are read
live through the Atlassian connector rather than copied here.

Cloud ID to use with the connector: `yashsworkspace-45959585.atlassian.net`

## Document registry

Statuses below were last verified on the date shown for each row. If you're
about to rely on one, re-fetch the page rather than trusting this table —
that's the whole point of not mirroring it.

### P0 — before writing code

| Doc | Page ID | Status (last checked) |
| --- | --- | --- |
| [BIBLE](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229395) | 229395 | DRAFT — pending legal review |
| [TECH-BLUEPRINT](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164120) | 164120 | COMPLETE — v1.1 |
| [MEASUREMENT-SPEC](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164142) | 164142 | Legal review needed |
| [BUSINESS-PLAN](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229500) | 229500 | PARTIAL — see D-001 |
| [DATA-SCHEMA](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/393218) | 393218 | **NOT STARTED** (2026-08-02) — Purpose + checklist only, zero DDL |
| [EDITORIAL-STYLE-GUIDE](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229416) | 229416 | **STUB — EXPANDED** (2026-08-02) — §1/§3 real, banned-word list + CI lint impl still missing |
| [SOURCE-INCLUSION-POLICY](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164099) | 164099 | STUB |
| [LEXICON-SPEC-IN](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164057) | 164057 | STUB |
| [GAZETTEER-IN](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164078) | 164078 | STUB |
| [PROMPT-REGISTRY](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/65884) | 65884 | STUB |
| [ONBOARDING-SPEC](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229437) | 229437 | STUB |
| [DECISION-LOG](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229479) | 229479 | LIVE |
| CLAUDE.md (Confluence draft) | 229458 | Superseded by the repo-root `CLAUDE.md` this file sits alongside |

### P0.5 — additional surfaces (conditional on the feature being built)

| Doc | Page ID | Status |
| --- | --- | --- |
| [VIDEO-CONTENT-POLICY](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/393243) | 393243 | COMPLETE — v1 |
| [APP-REELS-SPEC](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/65932) | 65932 | NOT STARTED |
| [CLAIM-LEDGER-SPEC](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/229524) | 229524 | COMPLETE — v1 |

### Not in the P0–P3 build sequence

| Doc | Page ID | Note |
| --- | --- | --- |
| [TFP-FINANCE-CONCEPT](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/164173) | 164173 | Concept only, pre-legal-review. Gated on `SEBI-DETERMINATION`. |
| [YEAR-1-OPERATING-PLAN](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/393306) | 393306 | |
| [LAUNCH-PAGE](https://yashsworkspace-45959585.atlassian.net/wiki/spaces/~5d243d158b90870c0e828f69/pages/1146881) | 1146881 | The doc behind `index.html` in this repo. **This is "LAUNCH-PAGE (2)"** — page 950274 is an older duplicate under the same BIBLE parent and should be deleted or merged. |

## The ordering note that matters

BIBLE §14 says: if you write only four documents before touching code,
write `DATA-SCHEMA`, `EDITORIAL-STYLE-GUIDE`, `LEXICON-SPEC-IN`, and
`CLAUDE.md`. As of 2026-08-02, `CLAUDE.md` is done (this file's sibling at
the repo root); the other three are not. `DATA-SCHEMA` is the long pole —
it's a checklist of 15 tables with no DDL written yet.
