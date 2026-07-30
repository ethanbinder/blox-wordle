--!strict
-- Pure Wordle evaluation logic. Zero dependencies so it runs both in Roblox
-- (require the ModuleScript) and under Lune for tests (require by path).

local WordleLogic = {}

export type TileState = "correct" | "present" | "absent"

WordleLogic.States = table.freeze({
	Correct = "correct" :: TileState, -- green: right letter, right spot
	Present = "present" :: TileState, -- yellow: right letter, wrong spot
	Absent = "absent" :: TileState, -- gray: letter not in the word
})

-- Evaluate a guess against the answer using NYT Wordle rules, including the
-- duplicate-letter rule: greens are marked first, then yellows are awarded
-- left-to-right only while unmatched copies of that letter remain.
function WordleLogic.evaluate(guess: string, answer: string): { TileState }
	guess = string.lower(guess)
	answer = string.lower(answer)
	assert(#guess == #answer, "guess and answer must be the same length")

	local states: { TileState } = table.create(#guess, WordleLogic.States.Absent)
	local remaining: { [string]: number } = {}

	-- First pass: greens; tally the answer's non-green letters.
	for i = 1, #answer do
		local answerLetter = string.sub(answer, i, i)
		if string.sub(guess, i, i) == answerLetter then
			states[i] = WordleLogic.States.Correct
		else
			remaining[answerLetter] = (remaining[answerLetter] or 0) + 1
		end
	end

	-- Second pass: yellows, consuming remaining counts left to right.
	for i = 1, #guess do
		if states[i] ~= WordleLogic.States.Correct then
			local guessLetter = string.sub(guess, i, i)
			local count = remaining[guessLetter]
			if count ~= nil and count > 0 then
				states[i] = WordleLogic.States.Present
				remaining[guessLetter] = count - 1
			end
		end
	end

	return states
end

function WordleLogic.isWin(states: { TileState }): boolean
	for _, state in states do
		if state ~= WordleLogic.States.Correct then
			return false
		end
	end
	return #states > 0
end

return WordleLogic
