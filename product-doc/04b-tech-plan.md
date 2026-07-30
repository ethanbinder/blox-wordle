---
title: Blox Wordle — PR 2: core Wordle logic and word lists
author: Ethan Binder
date: 2026-07-29
---

# Tech Plan: Blox Wordle — core logic + word lists (PR 2 of 5)

**Author**: Ethan Binder

**Objective**: Ship the pure, fully-tested Wordle evaluation engine and the word data (curated Roblox answers + permissive guess dictionary) that the server (PR 3) and UI (PR 4) build on.

**PRD & Design Link**: N/A — game spec agreed in session: classic 5-letter/6-guess rules with NYT duplicate-letter behavior; answers are Roblox-themed; any common English 5-letter word is a legal guess.

---

## Problem Statement

The game needs a correct, dependency-free implementation of Wordle's tile-evaluation rules (greens first, then yellows consuming remaining letter counts left-to-right) plus its word data, testable outside Roblox so CI can gate regressions.

## Changes Made

- `src/shared/WordleLogic.luau` — pure `evaluate(guess, answer) → {TileState}` with the NYT duplicate-letter rule, `isWin`, and the canonical `States` enum. Zero requires so it loads in both Roblox and Lune.
- `src/shared/Words/Answers.luau` — 70 curated 5-letter Roblox answers (games, memorabilia, community slang), each with a why-it's-Roblox comment.
- `src/shared/Words/ValidGuesses.luau` — generated dictionary of 12,754 accepted guesses (5-letter words from `/usr/share/dict/words`, naive s-plurals, all answers) parsed into a set at require time.
- `scripts/gen-valid-guesses.mjs` — reproducible generator for the dictionary file.
- `tests/run.luau` — Lune test suite: duplicate-letter cases (single/double answer letters, green-consumes-copy), case-insensitivity, `isWin`, and answer-pool integrity (length, lowercase, uniqueness, dictionary membership).
- `src/shared/GameConfig.luau` — removed tile-state constants; `WordleLogic.States` is the single source of truth.
- `rokit.toml` / `.github/workflows/ci.yml` — added Lune 0.10.5 and a CI test step.

## Testing

- `lune run tests/run.luau` — all 11 test groups pass (tile-state tables verified by hand against NYT rules).
- `stylua --check src tests`, `selene src`, `rojo build` all pass locally; CI runs the same plus the new test step.

## Risks

- The guess dictionary is intentionally permissive (naive plurals include some junk words); this only loosens the "not in word list" rejection, never the curated answer pool.
