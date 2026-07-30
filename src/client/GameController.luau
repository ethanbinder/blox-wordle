--!strict
-- Client orchestrator: builds the screen, owns round state, routes input
-- (on-screen and physical keyboard) to the server, and animates results.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local Board = require(script.Parent.Ui.Board)
local Header = require(script.Parent.Ui.Header)
local Keyboard = require(script.Parent.Ui.Keyboard)
local Theme = require(script.Parent.Ui.Theme)
local Toast = require(script.Parent.Ui.Toast)

-- Day number of launch day (2026-07-29 UTC); makes the daily puzzle display as #1, #2, …
local LAUNCH_DAY = 20664

local WIN_MESSAGES = {
	"Hacker?!",
	"Bloxtastic!",
	"Epic win!",
	"Nice one!",
	"Clutch!",
	"Phew — barely!",
}

local GameController = {}

function GameController.start(playerGui: PlayerGui)
	local startRoundRemote = Remotes.getFunction(GameConfig.REMOTE_START_ROUND)
	local submitGuessRemote = Remotes.getFunction(GameConfig.REMOTE_SUBMIT_GUESS)

	-- Screen structure ------------------------------------------------------
	local screen = Instance.new("ScreenGui")
	screen.Name = "BloxWordle"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Theme.Colors.Background
	background.BorderSizePixel = 0
	background.Parent = screen

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.AnchorPoint = Vector2.new(0.5, 0.5)
	column.Position = UDim2.fromScale(0.5, 0.5)
	column.Size = UDim2.fromScale(0.94, 0.94)
	column.BackgroundTransparency = 1
	column.Parent = background

	local columnAspect = Instance.new("UIAspectRatioConstraint")
	columnAspect.AspectRatio = 0.62
	columnAspect.AspectType = Enum.AspectType.FitWithinMaxSize
	columnAspect.Parent = column

	local function makeSection(name: string, positionY: number, sizeY: number): Frame
		local section = Instance.new("Frame")
		section.Name = name
		section.BackgroundTransparency = 1
		section.Position = UDim2.fromScale(0, positionY)
		section.Size = UDim2.fromScale(1, sizeY)
		section.Parent = column
		return section
	end

	local headerArea = makeSection("HeaderArea", 0, 0.14)
	local boardArea = makeSection("BoardArea", 0.15, 0.55)
	local keyboardArea = makeSection("KeyboardArea", 0.73, 0.27)

	-- State -----------------------------------------------------------------
	local mode = GameConfig.MODE_DAILY
	local currentRow = 1
	local currentGuess = ""
	local finished = false
	local won = false
	local revealing = false

	local board = Board.new(boardArea)
	local toast = Toast.new(background)
	local header: Header.Header
	local keyboard: Keyboard.Keyboard

	local function statusText(day: number?): string
		if mode == GameConfig.MODE_DAILY and day ~= nil then
			return ("Daily #%d — everyone gets the same word"):format(
				math.max(day - LAUNCH_DAY + 1, 1)
			)
		end
		return "Practice — unlimited rounds"
	end

	local function finishMessages()
		if won then
			board.bounceRow(currentRow - 1)
			toast.show(WIN_MESSAGES[math.clamp(currentRow - 1, 1, #WIN_MESSAGES)], 3)
		else
			toast.show("So close! Better luck next time.", 3)
		end
		if mode == GameConfig.MODE_PRACTICE then
			task.delay(1.4, function()
				toast.show("Press Enter for a new round", 3)
			end)
		end
	end

	local function applySnapshot(snapshot: { [string]: any })
		mode = snapshot.mode
		finished = snapshot.finished
		won = snapshot.won
		currentGuess = ""
		currentRow = #snapshot.guesses + 1
		revealing = false

		board.reset()
		keyboard.reset()
		header.setMode(mode)
		header.setStatus(statusText(snapshot.day))

		for i, guess in snapshot.guesses :: { string } do
			board.setRowWord(i, guess)
			board.revealRow(i, snapshot.states[i], false)
			keyboard.applyGuess(guess, snapshot.states[i])
		end

		if finished then
			if snapshot.answer ~= nil and not won then
				toast.show(("The word was %s"):format(string.upper(snapshot.answer)), 4)
			elseif mode == GameConfig.MODE_DAILY then
				toast.show("Daily solved — come back tomorrow!", 3)
			end
		end
	end

	local function startRound(newMode: string)
		local ok, snapshot = pcall(function()
			return startRoundRemote:InvokeServer(newMode)
		end)
		if not ok or snapshot == nil then
			warn("[BloxWordle] StartRound failed:", snapshot)
			toast.show("Connection hiccup — try again", 2)
			return
		end
		applySnapshot(snapshot)
	end

	local function submitGuess()
		if #currentGuess < GameConfig.WORD_LENGTH then
			toast.show("Not enough letters")
			board.shakeRow(currentRow)
			return
		end

		revealing = true
		local guessRow = currentRow
		local ok, result = pcall(function()
			return submitGuessRemote:InvokeServer(currentGuess)
		end)

		if not ok or result == nil then
			revealing = false
			warn("[BloxWordle] SubmitGuess failed:", result)
			toast.show("Connection hiccup — try again", 2)
			return
		end

		if result.ok ~= true then
			revealing = false
			if result.error == "not-in-dictionary" then
				toast.show("Not in word list")
				board.shakeRow(guessRow)
			elseif result.error == "round-over" or result.error == "no-round" then
				toast.show("Round is over")
			end
			return
		end

		local submitted = result.guess :: string
		finished = result.finished
		won = result.won
		currentGuess = ""
		currentRow = guessRow + 1

		board.revealRow(guessRow, result.states, true, function()
			keyboard.applyGuess(submitted, result.states)
			revealing = false
			if finished then
				if not won and result.answer ~= nil then
					toast.show(("The word was %s"):format(string.upper(result.answer)), 4)
					if mode == GameConfig.MODE_PRACTICE then
						task.delay(1.4, function()
							toast.show("Press Enter for a new round", 3)
						end)
					end
				else
					finishMessages()
				end
			end
		end)
	end

	-- Input -----------------------------------------------------------------
	local function onLetter(letter: string)
		if finished or revealing or #currentGuess >= GameConfig.WORD_LENGTH then
			return
		end
		currentGuess ..= string.lower(letter)
		board.setLetter(currentRow, #currentGuess, letter)
	end

	local function onBackspace()
		if finished or revealing or #currentGuess == 0 then
			return
		end
		board.setLetter(currentRow, #currentGuess, "")
		currentGuess = string.sub(currentGuess, 1, #currentGuess - 1)
	end

	local function onEnter()
		if revealing then
			return
		end
		if finished then
			if mode == GameConfig.MODE_PRACTICE then
				task.spawn(startRound, GameConfig.MODE_PRACTICE)
			else
				toast.show("Daily solved — come back tomorrow!")
			end
			return
		end
		task.spawn(submitGuess)
	end

	header = Header.new(headerArea, {
		onModeSelected = function(selectedMode: string)
			if revealing then
				return
			end
			task.spawn(startRound, selectedMode)
		end,
	})

	keyboard = Keyboard.new(keyboardArea, {
		onLetter = onLetter,
		onEnter = onEnter,
		onBackspace = onBackspace,
	})

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		local keyCode = input.KeyCode
		if keyCode == Enum.KeyCode.Return then
			onEnter()
		elseif keyCode == Enum.KeyCode.Backspace then
			onBackspace()
		elseif keyCode.Value >= Enum.KeyCode.A.Value and keyCode.Value <= Enum.KeyCode.Z.Value then
			onLetter(keyCode.Name)
		end
	end)

	screen.Parent = playerGui
	startRound(GameConfig.MODE_DAILY)
end

return GameController
