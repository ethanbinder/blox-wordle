# Blox Wordle

A Roblox-themed Wordle game for Roblox. Guess the 5-letter Roblox word — top games, memorabilia, community slang — in 6 tries. Classic NYT Wordle rules: 🟩 right letter/right spot, 🟨 right letter/wrong spot, ⬛ not in the word.

- **Daily mode** — everyone worldwide gets the same word each UTC day; streaks and stats persist via DataStore.
- **Practice mode** — unlimited random rounds.
- Guesses can be any common 5-letter English word or Roblox term; answers are always Roblox-themed.

## Development

Built file-based with [Rojo](https://rojo.space) + Luau, so the whole game is code-reviewable.

```sh
# toolchain (pinned versions)
rokit install            # or: brew install rojo stylua selene

# build a place file
rojo build --output BloxWordle.rbxlx

# live-sync into Roblox Studio (install the Rojo plugin in Studio first)
rojo serve
```

### Checks

```sh
stylua --check src   # formatting
selene src           # lint
```

Both run in CI on every PR.

## Project structure

```
default.project.json   Rojo project → DataModel mapping
src/
  shared/              ReplicatedStorage.Shared — config, word lists, pure Wordle logic
  server/              ServerScriptService.Server — round lifecycle, guess validation, stats
  client/              StarterPlayerScripts.Client — board UI, keyboard, animations
```

## Publishing to Roblox

1. `rojo build --output BloxWordle.rbxlx`
2. Open `BloxWordle.rbxlx` in Roblox Studio.
3. **File → Publish to Roblox As…** and name the experience **Blox Wordle**.
4. For stats/streaks in Studio playtesting: **Game Settings → Security → Enable Studio Access to API Services** (DataStores need a published place).
