--!strict
-- On-screen QWERTY keyboard with per-letter state coloring. Physical keyboard
-- input is handled by GameController; this module is purely the visual keys.

local Theme = require(script.Parent.Theme)

export type Callbacks = {
	onLetter: (letter: string) -> (),
	onEnter: () -> (),
	onBackspace: () -> (),
}

export type Keyboard = {
	applyGuess: (guess: string, states: { string }) -> (),
	reset: () -> (),
}

local ROWS = { "qwertyuiop", "asdfghjkl", "zxcvbnm" }
local ENTER = "ENTER"
local BACKSPACE = "⌫"

-- Ranking so a key never downgrades (correct beats present beats absent).
local STATE_RANK: { [string]: number } = { absent = 1, present = 2, correct = 3 }

local Keyboard = {}

function Keyboard.new(parent: GuiObject, callbacks: Callbacks): Keyboard
	local root = Instance.new("Frame")
	root.Name = "Keyboard"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.02, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = root

	local keyButtons: { [string]: TextButton } = {}
	local keyStates: { [string]: string } = {}

	local function makeKey(rowFrame: Frame, text: string, widthScale: number, order: number)
		local button = Instance.new("TextButton")
		button.Name = "Key_" .. text
		button.Size = UDim2.fromScale(widthScale, 1)
		button.BackgroundColor3 = Theme.Colors.Key
		button.Text = string.upper(text)
		button.Font = Theme.Font
		button.TextColor3 = Theme.Colors.Text
		button.TextScaled = true
		button.AutoButtonColor = true
		button.BorderSizePixel = 0
		button.LayoutOrder = order
		button.Parent = rowFrame

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.12, 0)
		corner.Parent = button

		local textPadding = Instance.new("UIPadding")
		textPadding.PaddingTop = UDim.new(0.22, 0)
		textPadding.PaddingBottom = UDim.new(0.22, 0)
		textPadding.Parent = button

		button.Activated:Connect(function()
			if text == ENTER then
				callbacks.onEnter()
			elseif text == BACKSPACE then
				callbacks.onBackspace()
			else
				callbacks.onLetter(text)
			end
		end)

		if #text == 1 then
			keyButtons[text] = button
		end
	end

	for rowIndex, letters in ROWS do
		local rowFrame = Instance.new("Frame")
		rowFrame.Name = "Row" .. rowIndex
		rowFrame.BackgroundTransparency = 1
		rowFrame.Size = UDim2.fromScale(1, 0.3)
		rowFrame.LayoutOrder = rowIndex
		rowFrame.Parent = root

		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Padding = UDim.new(0.008, 0)
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.Parent = rowFrame

		local order = 0
		if rowIndex == 3 then
			order += 1
			makeKey(rowFrame, ENTER, 0.14, order)
		end
		for i = 1, #letters do
			order += 1
			makeKey(rowFrame, string.sub(letters, i, i), 0.088, order)
		end
		if rowIndex == 3 then
			order += 1
			makeKey(rowFrame, BACKSPACE, 0.14, order)
		end
	end

	local function applyGuess(guess: string, states: { string })
		for i = 1, #guess do
			local letter = string.sub(guess, i, i)
			local state = states[i]
			local current = keyStates[letter]
			if current == nil or STATE_RANK[state] > STATE_RANK[current] then
				keyStates[letter] = state
				local button = keyButtons[letter]
				if button ~= nil then
					button.BackgroundColor3 = Theme.colorForState(state)
				end
			end
		end
	end

	local function reset()
		table.clear(keyStates)
		for _, button in keyButtons do
			button.BackgroundColor3 = Theme.Colors.Key
		end
	end

	return {
		applyGuess = applyGuess,
		reset = reset,
	}
end

return Keyboard
