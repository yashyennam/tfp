#!/usr/bin/env node
// Banned-word / banned-identifier lint — BIBLE §2.7, §3; acceptance gate
// INVARIANT-LINT (BIBLE §13); design detailed in EDITORIAL-STYLE-GUIDE.
//
// Two tiers, not one. A naive "banned substring anywhere" lint produces
// constant false positives: several banned terms (fact, always, rating,
// grade, recommendation, confirmed) are ordinary English words this
// product's own specs use constantly in unproblematic ways ("just the
// facts" summaries, "fact-checked by", "the pipeline always retries").
// A lint that cries wolf gets disabled within a month, which is worse
// than no lint. So:
//
//   HARD  — fails the build (exit 1). Multi-word political phrases and
//           snake_case identifiers with ~zero legitimate incidental use
//           anywhere in this product's copy or code.
//   WARN  — printed, does not fail the build. Single ordinary-English
//           words whose problematic sense depends on the sentence
//           around them; a human has to read it. Two phrases ("the
//           truth", "most biased"/"least trustworthy" superlatives) are
//           kept here too, as a deliberate exception to the "phrases are
//           HARD" rule, because they collide too often with ordinary
//           sentences to hard-fail on sight.
//
// Scope: only scans reader-facing copy and app code (INCLUDE_EXT below).
// Meta-docs that must quote the banned words in order to document them
// (CLAUDE.md, spec/**) are intentionally excluded — seeing "bias_score"
// inside a bulleted list of banned identifiers is not a violation.

import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, extname, relative } from 'node:path';

const ROOT = process.cwd();

const INCLUDE_EXT = new Set(['.html', '.ts', '.tsx', '.js', '.jsx', '.mdx']);
const EXCLUDE_PATHS = new Set([
  'CLAUDE.md',
  'spec',
  'node_modules',
  '.git',
  'scripts',
]);

// HARD — multi-word phrases and snake_case identifiers only.
const HARD = [
  /\bbias_score\b/i,
  /\btrust_score\b/i,
  /\bcredibility_score\b/i,
  /\bsentiment_score\b/i,
  /\btone_score\b/i,
  /\bpro_government\b/i,
  /\banti_national\b/i,
  /\bleft_wing\b/i,
  /\bright_wing\b/i,
  /\bprice_target\b/i,
  /\bbuy_sell_hold\b/i,
  /godi media/i,
  /\bleft-wing\b/i,
  /\bright-wing\b/i,
  /\bpro-government\b/i,
  /\banti-national\b/i,
];

// WARN — single ordinary-English words (problematic sense is contextual),
// plus the two named phrase exceptions above.
const WARN = [
  /\bbias(ed)?\b/i,
  /\bslant(ed)?\b/i,
  /\blean(ing)?\b/i,
  /\bagenda\b/i,
  /\bfavou?rability\b/i,
  /\bmouthpiece\b/i,
  /\bpropaganda\b/i,
  /\brating\b/i,
  /\bgrade\b/i,
  /\brecommendation\b/i,
  /\bconfirmed\b/i,
  /\bthe truth\b/i,
  /\balways\b/i,
  /\bconsistently\b/i,
  /\bsystematically\b/i,
  /\bworst\b/i,
  /\bmost biased\b/i,
  /\bleast trustworthy\b/i,
  /\bignores\b/i,
  /\bsuppresses\b/i,
  /\bburies\b/i,
  /\bpushes\b/i,
  /\bfact\b(?!-check|_check| check)/i,
];

function walk(dir, files = []) {
  for (const entry of readdirSync(dir)) {
    const full = join(dir, entry);
    const rel = relative(ROOT, full).replace(/\\/g, '/');
    if (EXCLUDE_PATHS.has(rel) || [...EXCLUDE_PATHS].some(p => rel.startsWith(p + '/'))) continue;
    const st = statSync(full);
    if (st.isDirectory()) {
      walk(full, files);
    } else if (INCLUDE_EXT.has(extname(full))) {
      files.push(full);
    }
  }
  return files;
}

const hardHits = [];
const warnHits = [];

for (const file of walk(ROOT)) {
  const lines = readFileSync(file, 'utf8').split('\n');
  const rel = relative(ROOT, file).replace(/\\/g, '/');
  lines.forEach((line, i) => {
    for (const re of HARD) {
      if (re.test(line)) hardHits.push({ file: rel, line: i + 1, pattern: re.source, text: line.trim() });
    }
    for (const re of WARN) {
      if (re.test(line)) warnHits.push({ file: rel, line: i + 1, pattern: re.source, text: line.trim() });
    }
  });
}

if (warnHits.length) {
  console.log(`\n⚠ ${warnHits.length} WARN hit(s) — review, does not fail the build:\n`);
  for (const h of warnHits) {
    console.log(`  ${h.file}:${h.line}  [${h.pattern}]  ${h.text}`);
  }
}

if (hardHits.length) {
  console.error(`\n✖ ${hardHits.length} HARD banned-term hit(s) — BIBLE §3 / §2.7:\n`);
  for (const h of hardHits) {
    console.error(`  ${h.file}:${h.line}  [${h.pattern}]  ${h.text}`);
  }
  console.error('\nINVARIANT-LINT gate failed (BIBLE §13). Fix the copy/identifier above.\n');
  process.exit(1);
}

console.log(`\n✓ INVARIANT-LINT passed. ${warnHits.length} warn(s), 0 hard fail(s).\n`);
