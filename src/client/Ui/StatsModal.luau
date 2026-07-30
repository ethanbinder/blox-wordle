--!strict
-- Statistics modal: played/win%/streaks, guess distribution bars, countdown
-- to the next daily, and a selectable share-grid TextBox (Roblox scripts
-- can't write the clipboard, so players copy from the box).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local Theme = require(script.Parent.Theme)

export type StatsData = {
	played: number,
	wins: number,
	streak: number,
	maxStreak: number,
	distribution: { number },
}

export type OpenOptions = {
	shareText: string?,
	showCountdown: boolean,
}

export type StatsModal = {
	open: (stats: StatsData, options: OpenOptions) -> (),
	close: () -> (),
}

local StatsModal = {}

local function makeLabel(parent: GuiObject, text: string, font: Enum.Font): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = font
	label.Text = text
	label.TextColor3 = Theme.Colors.Text
	label.TextScaled = true
	label.Parent = parent
	return label
end

function StatsModal.new(parent: GuiObject): StatsModal
	local overlay = Instance.new("TextButton") -- button so clicks outside close it
	overlay.Name = "StatsOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.45
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.Visible = false
	overlay.ZIndex = 20
	overlay.Parent = parent

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromScale(0.86, 0.78)
	panel.BackgroundColor3 = Color3.fromRGB(30, 30, 32)
	panel.BorderSizePixel = 0
	panel.ZIndex = 21
	panel.Parent = overlay

	local panelAspect = Instance.new("UIAspectRatioConstraint")
	panelAspect.AspectRatio = 0.72
	panelAspect.AspectType = Enum.AspectType.FitWithinMaxSize
	panelAspect.Parent = panel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.02, 0)
	corner.Parent = panel

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.03, 0)
	padding.PaddingBottom = UDim.new(0.03, 0)
	padding.PaddingLeft = UDim.new(0.06, 0)
	padding.PaddingRight = UDim.new(0.06, 0)
	padding.Parent = panel

	local title = makeLabel(panel, "STATISTICS", Theme.Font)
	title.Size = UDim2.fromScale(1, 0.06)
	title.ZIndex = 22

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "Close"
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.fromScale(1, 0)
	closeButton.Size = UDim2.fromScale(0.08, 0.05)
	closeButton.BackgroundTransparency = 1
	closeButton.Font = Theme.Font
	closeButton.Text = "✕"
	closeButton.TextColor3 = Theme.Colors.TextDim
	closeButton.TextScaled = true
	closeButton.ZIndex = 23
	closeButton.Parent = panel

	-- Four headline stats -----------------------------------------------------
	local statsRow = Instance.new("Frame")
	statsRow.Name = "StatsRow"
	statsRow.BackgroundTransparency = 1
	statsRow.Position = UDim2.fromScale(0, 0.08)
	statsRow.Size = UDim2.fromScale(1, 0.13)
	statsRow.ZIndex = 22
	statsRow.Parent = panel

	local statsLayout = Instance.new("UIListLayout")
	statsLayout.FillDirection = Enum.FillDirection.Horizontal
	statsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	statsLayout.Padding = UDim.new(0.02, 0)
	statsLayout.Parent = statsRow

	local statValueLabels: { [string]: TextLabel } = {}
	for _, statName in { "Played", "Win %", "Streak", "Max" } do
		local cell = Instance.new("Frame")
		cell.Name = statName
		cell.BackgroundTransparency = 1
		cell.Size = UDim2.fromScale(0.23, 1)
		cell.ZIndex = 22
		cell.Parent = statsRow

		local value = makeLabel(cell, "0", Theme.Font)
		value.Size = UDim2.fromScale(1, 0.62)
		value.ZIndex = 22

		local caption = makeLabel(cell, statName, Theme.FontMedium)
		caption.Position = UDim2.fromScale(0, 0.66)
		caption.Size = UDim2.fromScale(1, 0.3)
		caption.TextColor3 = Theme.Colors.TextDim
		caption.ZIndex = 22

		statValueLabels[statName] = value
	end

	-- Guess distribution -------------------------------------------------------
	local distTitle = makeLabel(panel, "GUESS DISTRIBUTION", Theme.Font)
	distTitle.Position = UDim2.fromScale(0, 0.23)
	distTitle.Size = UDim2.fromScale(1, 0.045)
	distTitle.ZIndex = 22

	local distFrame = Instance.new("Frame")
	distFrame.Name = "Distribution"
	distFrame.BackgroundTransparency = 1
	distFrame.Position = UDim2.fromScale(0, 0.29)
	distFrame.Size = UDim2.fromScale(1, 0.3)
	distFrame.ZIndex = 22
	distFrame.Parent = panel

	local bars: { { bar: Frame, count: TextLabel } } = {}
	for i = 1, GameConfig.MAX_GUESSES do
		local row = Instance.new("Frame")
		row.Name = "Bar" .. i
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromScale(0, (i - 1) / GameConfig.MAX_GUESSES)
		row.Size = UDim2.fromScale(1, 1 / GameConfig.MAX_GUESSES - 0.02)
		row.ZIndex = 22
		row.Parent = distFrame

		local index = makeLabel(row, tostring(i), Theme.FontMedium)
		index.Size = UDim2.fromScale(0.06, 1)
		index.ZIndex = 22

		local bar = Instance.new("Frame")
		bar.Name = "Fill"
		bar.Position = UDim2.fromScale(0.08, 0.08)
		bar.Size = UDim2.fromScale(0.1, 0.84)
		bar.BackgroundColor3 = Theme.Colors.Absent
		bar.BorderSizePixel = 0
		bar.ZIndex = 22
		bar.Parent = row

		local count = makeLabel(bar, "0", Theme.FontMedium)
		count.AnchorPoint = Vector2.new(1, 0)
		count.Position = UDim2.fromScale(0.96, 0.1)
		count.Size = UDim2.fromScale(0.5, 0.8)
		count.TextXAlignment = Enum.TextXAlignment.Right
		count.ZIndex = 22

		bars[i] = { bar = bar, count = count }
	end

	-- Countdown + share --------------------------------------------------------
	local countdownTitle = makeLabel(panel, "NEXT DAILY IN", Theme.Font)
	countdownTitle.Position = UDim2.fromScale(0, 0.63)
	countdownTitle.Size = UDim2.fromScale(1, 0.04)
	countdownTitle.ZIndex = 22

	local countdownValue = makeLabel(panel, "--:--:--", Theme.Font)
	countdownValue.Position = UDim2.fromScale(0, 0.68)
	countdownValue.Size = UDim2.fromScale(1, 0.07)
	countdownValue.ZIndex = 22

	local shareBox = Instance.new("TextBox")
	shareBox.Name = "ShareBox"
	shareBox.Position = UDim2.fromScale(0, 0.78)
	shareBox.Size = UDim2.fromScale(1, 0.16)
	shareBox.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
	shareBox.TextColor3 = Theme.Colors.Text
	shareBox.Font = Theme.FontMedium
	shareBox.TextSize = 16
	shareBox.TextWrapped = true
	shareBox.MultiLine = true
	shareBox.ClearTextOnFocus = false
	shareBox.TextEditable = false
	shareBox.Text = ""
	shareBox.ZIndex = 22
	shareBox.Parent = panel

	local shareCorner = Instance.new("UICorner")
	shareCorner.CornerRadius = UDim.new(0.06, 0)
	shareCorner.Parent = shareBox

	local shareHint = makeLabel(panel, "Select the grid above to copy & share!", Theme.FontMedium)
	shareHint.Position = UDim2.fromScale(0, 0.95)
	shareHint.Size = UDim2.fromScale(1, 0.035)
	shareHint.TextColor3 = Theme.Colors.TextDim
	shareHint.ZIndex = 22

	-- Behavior -------------------------------------------------------------
	local countdownRunning = false

	local function close()
		overlay.Visible = false
		countdownRunning = false
	end

	local function runCountdown()
		if countdownRunning then
			return
		end
		countdownRunning = true
		task.spawn(function()
			while countdownRunning and overlay.Visible do
				local remaining = GameConfig.DAY_SECONDS - (os.time() % GameConfig.DAY_SECONDS)
				countdownValue.Text = ("%02d:%02d:%02d"):format(
					remaining // 3600,
					(remaining % 3600) // 60,
					remaining % 60
				)
				task.wait(1)
			end
		end)
	end

	local function open(stats: StatsData, options: OpenOptions)
		statValueLabels.Played.Text = tostring(stats.played)
		statValueLabels["Win %"].Text = if stats.played > 0
			then tostring(math.floor(stats.wins / stats.played * 100 + 0.5))
			else "0"
		statValueLabels.Streak.Text = tostring(stats.streak)
		statValueLabels.Max.Text = tostring(stats.maxStreak)

		local maxCount = 1
		for i = 1, GameConfig.MAX_GUESSES do
			maxCount = math.max(maxCount, stats.distribution[i] or 0)
		end
		for i = 1, GameConfig.MAX_GUESSES do
			local count = stats.distribution[i] or 0
			bars[i].count.Text = tostring(count)
			bars[i].bar.Size = UDim2.fromScale(0.1 + 0.82 * (count / maxCount), 0.84)
			bars[i].bar.BackgroundColor3 = if count > 0
				then Theme.Colors.Correct
				else Theme.Colors.Absent
		end

		local showShare = options.shareText ~= nil and options.shareText ~= ""
		shareBox.Visible = showShare
		shareHint.Visible = showShare
		if showShare then
			shareBox.Text = options.shareText :: string
		end

		countdownTitle.Visible = options.showCountdown
		countdownValue.Visible = options.showCountdown

		overlay.Visible = true
		if options.showCountdown then
			runCountdown()
		end
	end

	closeButton.Activated:Connect(close)
	overlay.Activated:Connect(close)
	-- Swallow clicks on the panel so they don't hit the overlay close.
	panel.InputBegan:Connect(function() end)

	return {
		open = open,
		close = close,
	}
end

return StatsModal
