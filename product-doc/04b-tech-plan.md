---
title: Blox Wordle — PR 4: client UI
author: Ethan Binder
date: 2026-07-29
---

# Tech Plan: Blox Wordle — client UI (PR 4 of 5)

**Author**: Ethan Binder

**Objective**: Ship the full playable interface — board, keyboard, animations, mode switching — on top of the PR 3 remote API, entirely in code so it stays reviewable.

**PRD & Design Link**: N/A — visual spec: classic Wordle dark theme (green/yellow/gray tiles) with a Roblox-red accent; must work with mouse, touch, and physical keyboard.

---

## Problem Statement

The backend can run rounds but players have no way to play: the game needs a responsive 6×5 board with Wordle's signature feedback animations (typing pop, flip reveal, invalid-word shake, win bounce), an on-screen QWERTY keyboard with letter-state coloring, and Daily/Practice switching.

## Changes Made

- `src/client/Ui/Theme.luau` — palette (classic Wordle tile colors + Roblox-red accent), fonts, animation timings, `colorForState`.
- `src/client/Ui/Board.luau` — 6×5 grid (UIGridLayout + aspect constraint); typing pop, sequential flip reveal (instant path for restored boards), row shake, staggered win bounce, reset.
- `src/client/Ui/Keyboard.luau` — three-row QWERTY with ENTER/⌫, per-letter best-state coloring (correct > present > absent, never downgrades).
- `src/client/Ui/Header.luau` — "BLOX WORDLE" title, Daily/Practice toggle, status line ("Daily #N — everyone gets the same word").
- `src/client/Ui/Toast.luau` — transient messages with fade-out and generation guard against overlapping shows.
- `src/client/GameController.luau` — screen layout (scale-based + aspect ratio, mobile-friendly), round state machine, remote calls in pcall, physical keyboard input (A–Z/Return/Backspace with `gameProcessedEvent` guard), daily-board restore, practice replay via Enter.
- `src/client/init.client.luau` — boots the controller.

## Testing

- `stylua --check src tests`, `selene src`, `lune run tests/run.luau` (13 groups), `rojo build` all pass locally; CI runs the same.
- Manual verification in Studio Play Solo happens at the end of the stack (PR 5 hand-off): typing/enter/backspace on both keyboards, invalid-word shake + toast, flip reveal colors, win bounce, lose reveals answer, daily restore after rejoin, practice reroll.

## Risks

- UI is scale-based with aspect constraints rather than pixel-perfect breakpoints; extreme aspect ratios (very wide phones) may show letterboxing — acceptable for v1.
- `LAUNCH_DAY = 20664` (2026-07-29 UTC) anchors the "Daily #N" label; purely cosmetic if wrong by a day.
