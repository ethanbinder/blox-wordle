--!strict
-- Central game configuration. Everything gameplay-tunable lives here.

local GameConfig = {
	WORD_LENGTH = 5,
	MAX_GUESSES = 6,

	-- Seconds in a UTC day; the daily word index derives from os.time() // DAY_SECONDS.
	DAY_SECONDS = 86400,

	-- Deterministic shuffle seed for the daily answer order. Changing this
	-- reshuffles the entire daily schedule — never change it after launch.
	DAILY_SHUFFLE_SEED = 20260729,

	-- Remote names (created by the server under ReplicatedStorage/Remotes).
	REMOTES_FOLDER = "Remotes",
	REMOTE_SUBMIT_GUESS = "SubmitGuess",
	REMOTE_START_ROUND = "StartRound",
	REMOTE_GET_STATE = "GetState",
	REMOTE_GET_STATS = "GetStats",

	-- Tile / letter evaluation states.
	STATE_CORRECT = "correct", -- green: right letter, right spot
	STATE_PRESENT = "present", -- yellow: right letter, wrong spot
	STATE_ABSENT = "absent", -- gray: letter not in word

	-- Game modes.
	MODE_DAILY = "daily",
	MODE_PRACTICE = "practice",
}

return table.freeze(GameConfig)
