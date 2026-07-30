--!strict
-- Title bar with the Daily/Practice mode toggle and a status line.

local Theme = require(script.Parent.Theme)

export type Header = {
	setMode: (mode: string) -> (),
	setStatus: (text: string) -> (),
}

export type Callbacks = {
	onModeSelected: (mode: string) -> (),
	onStatsClicked: () -> (),
}

local Header = {}

function Header.new(parent: GuiObject, callbacks: Callbacks): Header
	local root = Instance.new("Frame")
	root.Name = "Header"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = parent

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 0.5)
	title.Font = Theme.Font
	title.TextScaled = true
	title.RichText = true
	title.Text = '<font color="#E2231A">BLOX</font> WORDLE'
	title.TextColor3 = Theme.Colors.Text
	title.Parent = root

	local controls = Instance.new("Frame")
	controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.Position = UDim2.fromScale(0, 0.55)
	controls.Size = UDim2.fromScale(1, 0.24)
	controls.Parent = root

	local controlsLayout = Instance.new("UIListLayout")
	controlsLayout.FillDirection = Enum.FillDirection.Horizontal
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	controlsLayout.Padding = UDim.new(0.02, 0)
	controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	controlsLayout.Parent = controls

	local modeButtons: { [string]: TextButton } = {}

	local function makeModeButton(mode: string, text: string, order: number)
		local button = Instance.new("TextButton")
		button.Name = "Mode_" .. mode
		button.Size = UDim2.fromScale(0.24, 1)
		button.BackgroundColor3 = Theme.Colors.Absent
		button.Font = Theme.FontMedium
		button.Text = text
		button.TextColor3 = Theme.Colors.Text
		button.TextScaled = true
		button.BorderSizePixel = 0
		button.LayoutOrder = order
		button.Parent = controls

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.3, 0)
		corner.Parent = button

		local textPadding = Instance.new("UIPadding")
		textPadding.PaddingTop = UDim.new(0.18, 0)
		textPadding.PaddingBottom = UDim.new(0.18, 0)
		textPadding.Parent = button

		button.Activated:Connect(function()
			callbacks.onModeSelected(mode)
		end)

		modeButtons[mode] = button
	end

	makeModeButton("daily", "Daily", 1)
	makeModeButton("practice", "Practice", 2)

	local statsButton = Instance.new("TextButton")
	statsButton.Name = "StatsButton"
	statsButton.AnchorPoint = Vector2.new(1, 0)
	statsButton.Position = UDim2.fromScale(1, 0.02)
	statsButton.Size = UDim2.fromScale(0.1, 0.42)
	statsButton.BackgroundTransparency = 1
	statsButton.Font = Theme.Font
	statsButton.Text = "📊"
	statsButton.TextColor3 = Theme.Colors.Text
	statsButton.TextScaled = true
	statsButton.Parent = root

	statsButton.Activated:Connect(function()
		callbacks.onStatsClicked()
	end)

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.fromScale(0, 0.82)
	status.Size = UDim2.fromScale(1, 0.16)
	status.Font = Theme.FontMedium
	status.TextScaled = true
	status.Text = ""
	status.TextColor3 = Theme.Colors.TextDim
	status.Parent = root

	local function setMode(mode: string)
		for buttonMode, button in modeButtons do
			button.BackgroundColor3 = if buttonMode == mode
				then Theme.Colors.Accent
				else Theme.Colors.Absent
		end
	end

	local function setStatus(text: string)
		status.Text = text
	end

	return {
		setMode = setMode,
		setStatus = setStatus,
	}
end

return Header
