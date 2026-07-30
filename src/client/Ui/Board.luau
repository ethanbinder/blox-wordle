--!strict
-- The 6x5 tile grid with typing pops, flip reveals, shakes, and win bounces.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local Theme = require(script.Parent.Theme)

export type Board = {
	setLetter: (row: number, col: number, letter: string) -> (),
	setRowWord: (row: number, word: string) -> (),
	revealRow: (row: number, states: { string }, animate: boolean, onDone: (() -> ())?) -> (),
	shakeRow: (row: number) -> (),
	bounceRow: (row: number) -> (),
	reset: () -> (),
}

local Board = {}

type Tile = {
	cell: Frame,
	inner: Frame,
	label: TextLabel,
	stroke: UIStroke,
}

function Board.new(parent: GuiObject): Board
	local rows = GameConfig.MAX_GUESSES
	local cols = GameConfig.WORD_LENGTH

	local grid = Instance.new("Frame")
	grid.Name = "Board"
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.fromScale(1, 1)
	grid.Parent = parent

	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = cols / rows
	aspect.Parent = grid

	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromScale(1 / cols - 0.012, 1 / rows - 0.012)
	layout.CellPadding = UDim2.fromScale(0.012, 0.012)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	local tiles: { { Tile } } = {}
	for row = 1, rows do
		tiles[row] = {}
		for col = 1, cols do
			local cell = Instance.new("Frame")
			cell.Name = ("Cell_%d_%d"):format(row, col)
			cell.BackgroundTransparency = 1
			cell.LayoutOrder = (row - 1) * cols + col
			cell.Parent = grid

			local inner = Instance.new("Frame")
			inner.Name = "Tile"
			inner.AnchorPoint = Vector2.new(0.5, 0.5)
			inner.Position = UDim2.fromScale(0.5, 0.5)
			inner.Size = UDim2.fromScale(1, 1)
			inner.BackgroundColor3 = Theme.Colors.TileEmpty
			inner.BorderSizePixel = 0
			inner.Parent = cell

			local stroke = Instance.new("UIStroke")
			stroke.Color = Theme.Colors.TileBorder
			stroke.Thickness = 2
			stroke.Parent = inner

			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.Font = Theme.Font
			label.Text = ""
			label.TextColor3 = Theme.Colors.Text
			label.TextScaled = true
			label.Parent = inner

			tiles[row][col] = { cell = cell, inner = inner, label = label, stroke = stroke }
		end
	end

	local function setLetter(row: number, col: number, letter: string)
		local tile = tiles[row][col]
		tile.label.Text = string.upper(letter)
		if letter ~= "" then
			tile.stroke.Color = Theme.Colors.TileBorderActive
			-- Typing pop: quick grow-and-settle.
			tile.inner.Size = UDim2.fromScale(1.08, 1.08)
			TweenService:Create(
				tile.inner,
				TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(1, 1) }
			):Play()
		else
			tile.stroke.Color = Theme.Colors.TileBorder
		end
	end

	local function setRowWord(row: number, word: string)
		for col = 1, cols do
			setLetter(row, col, string.sub(word, col, col))
		end
	end

	local function paintTile(tile: Tile, state: string)
		tile.inner.BackgroundColor3 = Theme.colorForState(state)
		tile.stroke.Color = Theme.colorForState(state)
	end

	local function revealRow(row: number, states: { string }, animate: boolean, onDone: (() -> ())?)
		if not animate then
			for col = 1, cols do
				paintTile(tiles[row][col], states[col])
			end
			if onDone ~= nil then
				onDone()
			end
			return
		end

		task.spawn(function()
			for col = 1, cols do
				local tile = tiles[row][col]
				local flipInfo = TweenInfo.new(
					Theme.FlipDuration / 2,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				)
				local shut =
					TweenService:Create(tile.inner, flipInfo, { Size = UDim2.fromScale(1, 0) })
				shut:Play()
				shut.Completed:Wait()

				paintTile(tile, states[col])

				local open = TweenService:Create(
					tile.inner,
					TweenInfo.new(
						Theme.FlipDuration / 2,
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.Out
					),
					{ Size = UDim2.fromScale(1, 1) }
				)
				open:Play()
				task.wait(math.max(Theme.FlipStagger - Theme.FlipDuration / 2, 0))
			end
			if onDone ~= nil then
				onDone()
			end
		end)
	end

	local function shakeRow(row: number)
		task.spawn(function()
			for _, offset in { 0.02, -0.02, 0.014, -0.014, 0 } do
				for col = 1, cols do
					local tile = tiles[row][col]
					tile.inner.Position = UDim2.fromScale(0.5 + offset, 0.5)
				end
				task.wait(0.05)
			end
			for col = 1, cols do
				tiles[row][col].inner.Position = UDim2.fromScale(0.5, 0.5)
			end
		end)
	end

	local function bounceRow(row: number)
		task.spawn(function()
			for col = 1, cols do
				local tile = tiles[row][col]
				task.spawn(function()
					TweenService:Create(
						tile.inner,
						TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Position = UDim2.fromScale(0.5, 0.32) }
					):Play()
					task.wait(0.12)
					TweenService:Create(
						tile.inner,
						TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
						{ Position = UDim2.fromScale(0.5, 0.5) }
					):Play()
				end)
				task.wait(0.08)
			end
		end)
	end

	local function reset()
		for row = 1, rows do
			for col = 1, cols do
				local tile = tiles[row][col]
				tile.label.Text = ""
				tile.inner.BackgroundColor3 = Theme.Colors.TileEmpty
				tile.inner.Size = UDim2.fromScale(1, 1)
				tile.inner.Position = UDim2.fromScale(0.5, 0.5)
				tile.stroke.Color = Theme.Colors.TileBorder
			end
		end
	end

	return {
		setLetter = setLetter,
		setRowWord = setRowWord,
		revealRow = revealRow,
		shakeRow = shakeRow,
		bounceRow = bounceRow,
		reset = reset,
	}
end

return Board
