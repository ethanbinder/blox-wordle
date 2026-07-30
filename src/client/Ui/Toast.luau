--!strict
-- Transient center-top messages ("Not in word list", win/lose lines).

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

export type Toast = {
	show: (text: string, duration: number?) -> (),
}

local Toast = {}

function Toast.new(parent: GuiObject): Toast
	local label = Instance.new("TextLabel")
	label.Name = "Toast"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, 0.02)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Size = UDim2.fromScale(0, 0)
	label.BackgroundColor3 = Theme.Colors.ToastBackground
	label.TextColor3 = Theme.Colors.ToastText
	label.Font = Theme.Font
	label.TextSize = 18
	label.Text = ""
	label.Visible = false
	label.ZIndex = 10
	label.BorderSizePixel = 0
	label.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = label

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.PaddingLeft = UDim.new(0, 14)
	padding.PaddingRight = UDim.new(0, 14)
	padding.Parent = label

	local generation = 0

	local function show(text: string, duration: number?)
		generation += 1
		local myGeneration = generation
		label.Text = text
		label.TextTransparency = 0
		label.BackgroundTransparency = 0
		label.Visible = true

		task.delay(duration or 1.6, function()
			if generation ~= myGeneration then
				return
			end
			local fade = TweenService:Create(
				label,
				TweenInfo.new(0.25),
				{ TextTransparency = 1, BackgroundTransparency = 1 }
			)
			fade:Play()
			fade.Completed:Wait()
			if generation == myGeneration then
				label.Visible = false
			end
		end)
	end

	return { show = show }
end

return Toast
