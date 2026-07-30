---
title: Blox Wordle — PR 3: server-authoritative game services
author: Ethan Binder
date: 2026-07-29
---

# Tech Plan: Blox Wordle — server game services (PR 3 of 5)

**Author**: Ethan Binder

**Objective**: Ship the server-authoritative round lifecycle (Daily + Practice), remote API, and persistent stats/streaks so the client UI (PR 4) has a complete, exploit-safe backend.

**PRD & Design Link**: N/A — game spec agreed in session; key constraint: the answer must never replicate to the client mid-round.

---

## Problem Statement

Wordle is trivially cheatable if the answer reaches the client, and a daily puzzle needs a replay lock plus streak/stat persistence. All game state, validation, and evaluation must therefore live on the server behind a small remote API.

## Changes Made

- `src/shared/DailySchedule.luau` — pure deterministic scheduling: own LCG + Fisher–Yates permutation (no Roblox `Random`, so the schedule is platform-stable forever), `dayNumber`, `wordForDay` cycling the shuffled pool.
- `src/shared/Remotes.luau` — shared RemoteFunction accessor (server creates, client waits).
- `src/server/GameService.luau` — `StartRound` (daily restore/lock via persisted progress, practice reroll), `SubmitGuess` (type/length/alpha/dictionary validation, rate limit, evaluation, round finish), `GetStats`; answer included in responses only after the round ends.
- `src/server/StatsService.luau` — DataStore-backed stats (played, wins, guess distribution, streak/max streak, daily progress) with session cache, retrying saves, `PlayerRemoving` + `BindToClose` flushes, and a session-only fallback when DataStores are unavailable.
- `src/server/init.server.luau` — boots both services.
- `src/shared/GameConfig.luau` — dropped the unused `REMOTE_GET_STATE` constant.
- `tests/run.luau` — DailySchedule tests: permutation validity, determinism, full-pool coverage without repeats within a cycle, cycling behavior, `dayNumber` flooring.

## Testing

- `lune run tests/run.luau` — 13 test groups pass (new DailySchedule coverage included).
- `stylua --check src tests`, `selene src`, `rojo build` pass locally; CI runs all four.
- Full gameplay verification happens in Studio once the UI lands (PR 4): daily lock across rejoin, practice reroll, stats persistence.

## Risks

- Daily completion saves immediately on finish; a DataStore outage at that moment falls back to retries and, at worst, a replayable daily for that player — acceptable failure mode.
- `MIN_GUESS_INTERVAL` (0.2s) is light anti-spam, not full rate limiting; fine for a puzzle game's remote surface.
