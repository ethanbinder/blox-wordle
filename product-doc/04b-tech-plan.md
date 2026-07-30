---
title: Blox Wordle — PR 1: Rojo project scaffold
author: Ethan Binder
date: 2026-07-29
---

# Tech Plan: Blox Wordle — Rojo project scaffold (PR 1 of 5)

**Author**: Ethan Binder

**Objective**: Stand up the file-based Roblox project so the Wordle gameplay stack (logic → server → UI → polish) can ship as small, reviewable PRs with CI enforcement.

**PRD & Design Link**: N/A — game spec agreed in session: classic 5-letter/6-guess Wordle rules, Roblox-themed answers, Daily + Practice modes, server-authoritative evaluation.

---

## Problem Statement

Roblox games are normally built as opaque binary place files inside Studio, which can't be code-reviewed or CI-checked. We need a Rojo-based repo layout so every subsequent PR in the Blox Wordle stack is plain Luau text with lint, format, and build checks.

## Changes Made

- `default.project.json` — Rojo DataModel mapping (`src/shared` → ReplicatedStorage.Shared, `src/server` → ServerScriptService.Server, `src/client` → StarterPlayerScripts.Client) plus a minimal dark-themed world (baseplate, spawn, night lighting) since the game is UI-only.
- `src/shared/GameConfig.luau` — frozen config table: word length, max guesses, daily-seed constants, remote names, tile-state and mode enums.
- `src/server/init.server.luau`, `src/client/init.client.luau` — bootstrap scripts (services/UI land in PRs 3–4).
- `rokit.toml` — pinned toolchain (Rojo 7.7.0, StyLua 2.5.2, Selene 0.31.0).
- `selene.toml`, `stylua.toml` — lint/format config (Roblox std, tabs, 100 cols).
- `.github/workflows/ci.yml` — CI: StyLua check, Selene lint, Rojo build on every PR.
- `CLAUDE.md`, `README.md` — commands, conventions, release process, Studio publish steps.

## Testing

- Local: `stylua --check src`, `selene src`, and `rojo build --output BloxWordle.rbxlx` all pass.
- CI runs the same three checks on the PR.

## Risks

- `CompeyDev/setup-rokit` pins the CI toolchain from `rokit.toml`; if the action breaks, CI can fall back to downloading release binaries directly.
- `DAILY_SHUFFLE_SEED` must never change after launch or the daily-word schedule reshuffles for all players.
