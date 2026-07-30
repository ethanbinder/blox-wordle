---
title: Blox Wordle — PR 5: stats, share grid, countdown, sounds
author: Ethan Binder
date: 2026-07-29
---

# Tech Plan: Blox Wordle — polish (PR 5 of 5)

**Author**: Ethan Binder

**Objective**: Close the retention loop: persistent stats presentation, the shareable emoji grid, a next-daily countdown, and sound feedback.

**PRD & Design Link**: N/A — mirrors NYT Wordle's post-game flow (stats modal auto-opens after the daily, share grid, countdown) with Roblox-appropriate constraints.

---

## Problem Statement

Winning a round is a dead end without the Wordle ritual: seeing your streak and distribution, sharing the spoiler-free emoji grid, and knowing when the next daily drops. Roblox scripts can't write the clipboard, so sharing needs a selectable-text approach.

## Changes Made

- `src/client/Ui/StatsModal.luau` — overlay modal: played/win%/streak/max tiles, guess-distribution bars scaled to the max count, live `NEXT DAILY IN hh:mm:ss` countdown, and a read-only `TextBox` holding the share grid (players select-and-copy; scripts cannot write the clipboard).
- `src/client/Sounds.luau` — key click, invalid buzz, reveal tick, win arpeggio, lose tone — all pitch-shifted from one guaranteed built-in asset (`rbxasset://sounds/electronicpingshort.wav`), no uploaded audio dependencies.
- `src/client/Ui/Header.luau` — 📊 stats button (top-right) + `onStatsClicked` callback.
- `src/client/GameController.luau` — tracks row tile-states client-side for the share grid ("Blox Wordle #N x/6" + 🟩🟨⬛ rows, built for finished dailies including restored ones), wires `GetStats`, auto-opens the modal 2.2s after a daily finishes, sound hooks on typing/invalid/reveal/win/lose.

## Testing

- `lune run tests/run.luau` (13 groups), `stylua --check src tests`, `selene src`, `rojo build` all pass locally; CI runs the same.
- Manual verification in Studio at hand-off: stats button, auto-open after daily, distribution bars, countdown ticking, share grid matches the played board, sounds on all five triggers.

## Risks

- Share is select-to-copy (platform limitation), slightly more friction than NYT's one-tap copy.
- The win-percentage and distribution render assumes `GetStats` returns the PR 3 shape; both sides share `GameConfig.MAX_GUESSES`.
