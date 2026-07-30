--!strict
-- Player statistics persisted to DataStore: games played, wins, guess
-- distribution, streaks, and daily-puzzle progress (for the replay lock and
-- board restore). Falls back to session-only storage when DataStores are
-- unavailable (e.g. unpublished place in Studio).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local GameConfig = require(game:GetService("ReplicatedStorage").Shared.GameConfig)

export type DailyProgress = {
	day: number,
	guesses: { string },
	finished: boolean,
	won: boolean,
}

export type PlayerStats = {
	played: number,
	wins: number,
	streak: number,
	maxStreak: number,
	distribution: { number }, -- wins by guess count, index 1..MAX_GUESSES
	lastCompletedDay: number?,
	daily: DailyProgress?,
}

local STORE_NAME = "PlayerStats_v1"
local SAVE_RETRIES = 3

local StatsService = {}

local store: DataStore? = nil
local cache: { [number]: PlayerStats } = {}

local function newStats(): PlayerStats
	return {
		played = 0,
		wins = 0,
		streak = 0,
		maxStreak = 0,
		distribution = table.create(GameConfig.MAX_GUESSES, 0),
		lastCompletedDay = nil,
		daily = nil,
	}
end

local function getStore(): DataStore?
	if store == nil then
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(STORE_NAME)
		end)
		if ok then
			store = result
		else
			warn("[BloxWordle] DataStore unavailable, stats are session-only:", result)
		end
	end
	return store
end

function StatsService.get(player: Player): PlayerStats
	local cached = cache[player.UserId]
	if cached ~= nil then
		return cached
	end

	local stats = newStats()
	local dataStore = getStore()
	if dataStore ~= nil then
		local ok, saved = pcall(function()
			return dataStore:GetAsync(tostring(player.UserId))
		end)
		if ok and type(saved) == "table" then
			for key, value in saved :: { [string]: any } do
				(stats :: any)[key] = value
			end
			-- Guard against older saves with a short distribution table.
			for i = 1, GameConfig.MAX_GUESSES do
				stats.distribution[i] = stats.distribution[i] or 0
			end
		elseif not ok then
			warn("[BloxWordle] Failed to load stats for", player.UserId, saved)
		end
	end

	cache[player.UserId] = stats
	return stats
end

function StatsService.save(player: Player)
	local stats = cache[player.UserId]
	local dataStore = getStore()
	if stats == nil or dataStore == nil then
		return
	end

	for attempt = 1, SAVE_RETRIES do
		local ok, err = pcall(function()
			dataStore:SetAsync(tostring(player.UserId), stats)
		end)
		if ok then
			return
		end
		warn(
			("[BloxWordle] Save attempt %d failed for %d: %s"):format(
				attempt,
				player.UserId,
				tostring(err)
			)
		)
		if attempt < SAVE_RETRIES then
			task.wait(2 ^ attempt)
		end
	end
end

-- Record a finished DAILY round. Practice rounds don't touch stats.
function StatsService.recordDailyResult(
	player: Player,
	day: number,
	guessCount: number,
	won: boolean
)
	local stats = StatsService.get(player)
	stats.played += 1
	if won then
		stats.wins += 1
		stats.distribution[guessCount] += 1
		if stats.lastCompletedDay ~= nil and stats.lastCompletedDay == day - 1 then
			stats.streak += 1
		else
			stats.streak = 1
		end
		stats.maxStreak = math.max(stats.maxStreak, stats.streak)
	else
		stats.streak = 0
	end
	stats.lastCompletedDay = day
end

function StatsService.getDailyProgress(player: Player, day: number): DailyProgress?
	local stats = StatsService.get(player)
	if stats.daily ~= nil and stats.daily.day == day then
		return stats.daily
	end
	return nil
end

function StatsService.setDailyProgress(player: Player, progress: DailyProgress)
	local stats = StatsService.get(player)
	stats.daily = progress
end

function StatsService.init()
	Players.PlayerRemoving:Connect(function(player)
		StatsService.save(player)
		cache[player.UserId] = nil
	end)

	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			StatsService.save(player)
		end
	end)
end

return StatsService
