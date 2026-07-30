--!strict
-- Server bootstrap. Game services land in the next PRs of the stack.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)

print(
	("[BloxWordle] Server booted — %d-letter words, %d guesses"):format(
		GameConfig.WORD_LENGTH,
		GameConfig.MAX_GUESSES
	)
)
