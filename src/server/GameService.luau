--!strict
-- Server-authoritative round lifecycle. The answer never leaves the server
-- until the round is finished; all validation and evaluation happens here.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.GameConfig)
local WordleLogic = require(Shared.WordleLogic)
local DailySchedule = require(Shared.DailySchedule)
local Remotes = require(Shared.Remotes)
local Answers = require(Shared.Words.Answers)
local ValidGuesses = require(Shared.Words.ValidGuesses)

local StatsService = require(script.Parent.StatsService)

local MIN_GUESS_INTERVAL = 0.2 -- seconds; light anti-spam on the remote

type Round = {
	mode: string,
	answer: string,
	guesses: { string },
	states: { { WordleLogic.TileState } },
	finished: boolean,
	won: boolean,
	day: number?,
	lastGuessAt: number,
}

local GameService = {}

local rounds: { [Player]: Round } = {}
local practiceRng = Random.new()

local function currentDay(): number
	return DailySchedule.dayNumber(os.time(), GameConfig.DAY_SECONDS)
end

local function dailyAnswer(day: number): string
	return DailySchedule.wordForDay(Answers, GameConfig.DAILY_SHUFFLE_SEED, day)
end

-- The state snapshot sent to the client. Includes the answer only once the
-- round is over.
local function snapshot(round: Round): { [string]: any }
	return {
		mode = round.mode,
		guesses = round.guesses,
		states = round.states,
		finished = round.finished,
		won = round.won,
		answer = if round.finished then round.answer else nil,
		day = round.day,
		guessesRemaining = GameConfig.MAX_GUESSES - #round.guesses,
	}
end

local function startDailyRound(player: Player): Round
	local day = currentDay()
	local answer = dailyAnswer(day)
	local round: Round = {
		mode = GameConfig.MODE_DAILY,
		answer = answer,
		guesses = {},
		states = {},
		finished = false,
		won = false,
		day = day,
		lastGuessAt = 0,
	}

	-- Restore today's progress (and the completion lock) from persistence.
	local progress = StatsService.getDailyProgress(player, day)
	if progress ~= nil then
		for _, guess in progress.guesses do
			table.insert(round.guesses, guess)
			table.insert(round.states, WordleLogic.evaluate(guess, answer))
		end
		round.finished = progress.finished
		round.won = progress.won
	end

	return round
end

local function startPracticeRound(): Round
	return {
		mode = GameConfig.MODE_PRACTICE,
		answer = Answers[practiceRng:NextInteger(1, #Answers)],
		guesses = {},
		states = {},
		finished = false,
		won = false,
		day = nil,
		lastGuessAt = 0,
	}
end

local function onStartRound(player: Player, mode: unknown): { [string]: any }
	local round: Round
	if mode == GameConfig.MODE_PRACTICE then
		round = startPracticeRound()
	else
		round = startDailyRound(player)
	end
	rounds[player] = round
	return snapshot(round)
end

local function persistDaily(player: Player, round: Round)
	StatsService.setDailyProgress(player, {
		day = round.day :: number,
		guesses = round.guesses,
		finished = round.finished,
		won = round.won,
	})
	if round.finished then
		StatsService.recordDailyResult(player, round.day :: number, #round.guesses, round.won)
	end
	-- Save right away so the daily lock survives crashes/rejoins.
	task.spawn(StatsService.save, player)
end

local function onSubmitGuess(player: Player, rawGuess: unknown): { [string]: any }
	local round = rounds[player]
	if round == nil then
		return { ok = false, error = "no-round" }
	end
	if round.finished then
		return { ok = false, error = "round-over" }
	end

	local now = os.clock()
	if now - round.lastGuessAt < MIN_GUESS_INTERVAL then
		return { ok = false, error = "too-fast" }
	end
	round.lastGuessAt = now

	if type(rawGuess) ~= "string" then
		return { ok = false, error = "bad-guess" }
	end
	local guess = string.lower(rawGuess)
	if #guess ~= GameConfig.WORD_LENGTH or string.match(guess, "^%l+$") == nil then
		return { ok = false, error = "bad-guess" }
	end
	if ValidGuesses[guess] ~= true then
		return { ok = false, error = "not-in-dictionary" }
	end

	local states = WordleLogic.evaluate(guess, round.answer)
	table.insert(round.guesses, guess)
	table.insert(round.states, states)

	round.won = WordleLogic.isWin(states)
	round.finished = round.won or #round.guesses >= GameConfig.MAX_GUESSES

	if round.mode == GameConfig.MODE_DAILY then
		persistDaily(player, round)
	end

	return {
		ok = true,
		guess = guess,
		states = states,
		finished = round.finished,
		won = round.won,
		answer = if round.finished then round.answer else nil,
		guessesRemaining = GameConfig.MAX_GUESSES - #round.guesses,
	}
end

local function onGetStats(player: Player): { [string]: any }
	local stats = StatsService.get(player)
	return {
		played = stats.played,
		wins = stats.wins,
		streak = stats.streak,
		maxStreak = stats.maxStreak,
		distribution = stats.distribution,
	}
end

function GameService.init()
	Remotes.getFunction(GameConfig.REMOTE_START_ROUND).OnServerInvoke = onStartRound
	Remotes.getFunction(GameConfig.REMOTE_SUBMIT_GUESS).OnServerInvoke = onSubmitGuess
	Remotes.getFunction(GameConfig.REMOTE_GET_STATS).OnServerInvoke = onGetStats

	Players.PlayerRemoving:Connect(function(player)
		rounds[player] = nil
	end)
end

return GameService
