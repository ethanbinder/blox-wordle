--!strict
-- Deterministic daily-word scheduling. Pure and dependency-free (own PRNG, no
-- Roblox Random) so the schedule is stable forever across platforms and the
-- module is testable under Lune.

local DailySchedule = {}

-- Park–Miller style LCG; good enough for a stable shuffle, never change it.
local function makeRng(seed: number): () -> number
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function(): number
		state = (state * 16807) % 2147483647
		return state
	end
end

-- Deterministic Fisher–Yates permutation of 1..n for a given seed.
function DailySchedule.permutation(n: number, seed: number): { number }
	local order = table.create(n)
	for i = 1, n do
		order[i] = i
	end
	local nextInt = makeRng(seed)
	for i = n, 2, -1 do
		local j = (nextInt() % i) + 1
		order[i], order[j] = order[j], order[i]
	end
	return order
end

-- The UTC day number for a unix timestamp.
function DailySchedule.dayNumber(unixTime: number, daySeconds: number): number
	return math.floor(unixTime / daySeconds)
end

-- The answer for a given UTC day. Cycles through the whole pool in shuffled
-- order before repeating.
function DailySchedule.wordForDay(answers: { string }, seed: number, day: number): string
	local order = DailySchedule.permutation(#answers, seed)
	local index = order[(day % #answers) + 1]
	return answers[index]
end

return DailySchedule
