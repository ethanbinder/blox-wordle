--!strict
-- Client bootstrap. UI lands in PR 4 of the stack.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

print(
	("[BloxWordle] Client booted — grid %dx%d"):format(
		GameConfig.MAX_GUESSES,
		GameConfig.WORD_LENGTH
	)
)
