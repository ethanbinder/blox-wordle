--!strict
-- Logic test suite, run with: lune run tests/run.luau
-- Fails the process (non-zero exit) on the first failed assertion.

local WordleLogic = require("../src/shared/WordleLogic")
local DailySchedule = require("../src/shared/DailySchedule")
local Answers = require("../src/shared/Words/Answers")
local ValidGuesses = require("../src/shared/Words/ValidGuesses")

local States = WordleLogic.States
local passed = 0

local function expectStates(guess: string, answer: string, expected: { string }, label: string)
	local actual = WordleLogic.evaluate(guess, answer)
	for i, state in expected do
		if actual[i] ~= state then
			error(
				("%s: %s vs %s — tile %d expected %s, got %s"):format(
					label,
					guess,
					answer,
					i,
					state,
					actual[i]
				)
			)
		end
	end
	passed += 1
end

local C, P, A = States.Correct, States.Present, States.Absent

-- Exact match: all green.
expectStates("robux", "robux", { C, C, C, C, C }, "all correct")

-- No overlap: all gray.
expectStates("jumpy", "torso", { A, A, A, A, A }, "all absent")

-- Simple present: right letters, wrong spots.
expectStates("bacon", "noobs", { P, A, A, P, P }, "present letters")

-- Duplicate rule: answer has one E — only the first unmatched E goes yellow.
expectStates("speed", "abide", { A, A, P, A, P }, "duplicate guess letters, single answer letter")

-- Duplicate rule: answer has two E's — both guess E's go yellow.
expectStates("speed", "erase", { P, A, P, P, A }, "duplicate guess letters, double answer letter")

-- Duplicate rule: green consumes a copy — extra E's before it stay gray.
expectStates("geese", "those", { A, A, A, C, C }, "green consumes duplicate")

-- Case-insensitive input.
expectStates("ROBUX", "robux", { C, C, C, C, C }, "uppercase guess")

-- isWin
assert(WordleLogic.isWin({ C, C, C, C, C }) == true, "isWin true on all correct")
assert(WordleLogic.isWin({ C, C, P, C, C }) == false, "isWin false with a present tile")
assert(WordleLogic.isWin({}) == false, "isWin false on empty states")
passed += 3

-- Answer-pool integrity.
local seen: { [string]: boolean } = {}
for _, answer in Answers do
	assert(#answer == 5, ("answer '%s' is not 5 letters"):format(answer))
	assert(answer == string.lower(answer), ("answer '%s' is not lowercase"):format(answer))
	assert(not seen[answer], ("answer '%s' is duplicated"):format(answer))
	assert(ValidGuesses[answer] == true, ("answer '%s' missing from ValidGuesses"):format(answer))
	seen[answer] = true
end
assert(#Answers >= 60, "answer pool suspiciously small")
passed += 1

-- Daily schedule: deterministic, valid permutation, full-pool coverage.
local SEED = 20260729
local perm = DailySchedule.permutation(#Answers, SEED)
local permSeen: { [number]: boolean } = {}
for _, index in perm do
	assert(index >= 1 and index <= #Answers, "permutation index out of range")
	assert(not permSeen[index], "permutation repeats an index")
	permSeen[index] = true
end
assert(#perm == #Answers, "permutation must cover the whole pool")
passed += 1

assert(
	DailySchedule.wordForDay(Answers, SEED, 20666) == DailySchedule.wordForDay(Answers, SEED, 20666),
	"same day must give the same word"
)
local cycleSeen: { [string]: boolean } = {}
for day = 0, #Answers - 1 do
	local word = DailySchedule.wordForDay(Answers, SEED, day)
	assert(ValidGuesses[word] == true, "daily word must be a valid guess")
	assert(not cycleSeen[word], ("word '%s' repeats within one cycle"):format(word))
	cycleSeen[word] = true
end
assert(
	DailySchedule.wordForDay(Answers, SEED, 0) == DailySchedule.wordForDay(Answers, SEED, #Answers),
	"schedule must cycle after exhausting the pool"
)
assert(DailySchedule.dayNumber(86400 * 3 + 5, 86400) == 3, "dayNumber must floor UTC days")
passed += 1

print(("All %d test groups passed — %d answers, dictionary OK"):format(passed, #Answers))
