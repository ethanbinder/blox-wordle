# Blox Wordle — project guide

Roblox-themed Wordle built with Rojo + Luau. Classic rules: 5 letters, 6 guesses, daily word shared by everyone plus an unlimited practice mode. The answer never replicates to the client — all guess evaluation is server-side.

## Commands

- **Build place file:** `rojo build --output BloxWordle.rbxlx`
- **Live sync into Studio:** `rojo serve` (requires the Rojo Studio plugin)
- **Format:** `stylua src` (CI runs `stylua --check src`)
- **Lint:** `selene src`
- **Tests:** `lune run tests/run.luau` (logic tests; added in PR 2)
- **Toolchain:** pinned in `rokit.toml` (`rokit install`), or `brew install rojo stylua selene`

## Conventions

- Luau with `--!strict` at the top of every file.
- Tabs for indentation (see `stylua.toml`); always run StyLua before committing.
- `src/shared` → ReplicatedStorage.Shared, `src/server` → ServerScriptService.Server, `src/client` → StarterPlayerScripts.Client (see `default.project.json`).
- UI is built entirely in code — no binary `.rbxm` assets in the repo.
- Server-authoritative: clients submit guesses via remotes; the server validates against the dictionary and returns tile states. Never send the answer to the client mid-round.

## Release process

- Every change ships through the Builder Stack `/release` workflow: branch + PR, never direct to `main`.
- Tech plan path: `product-doc/04b-tech-plan.md` (each PR branch updates it for that PR's scope).
- Work ships as a stacked PR chain; each PR is based on the previous PR's branch and notes its stack position in the body.
