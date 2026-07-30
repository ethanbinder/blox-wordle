--!strict
-- Server bootstrap.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)

local StatsService = require(script.StatsService)
local GameService = require(script.GameService)

StatsService.init()
GameService.init()

print(
	("[BloxWordle] Server ready — %d-letter words, %d guesses"):format(
		GameConfig.WORD_LENGTH,
		GameConfig.MAX_GUESSES
	)
)
