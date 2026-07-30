--!strict
-- Visual constants for the whole UI. Classic Wordle tile palette on a dark
-- board, with a Roblox-red accent.

local Theme = {}

Theme.Colors = {
	Background = Color3.fromRGB(18, 18, 19),
	TileEmpty = Color3.fromRGB(18, 18, 19),
	TileBorder = Color3.fromRGB(58, 58, 60),
	TileBorderActive = Color3.fromRGB(120, 121, 122),
	Correct = Color3.fromRGB(83, 141, 78),
	Present = Color3.fromRGB(181, 159, 59),
	Absent = Color3.fromRGB(44, 44, 46),
	Key = Color3.fromRGB(129, 131, 132),
	Text = Color3.fromRGB(255, 255, 255),
	TextDim = Color3.fromRGB(140, 141, 142),
	Accent = Color3.fromRGB(226, 35, 26), -- Roblox red
	ToastBackground = Color3.fromRGB(245, 245, 245),
	ToastText = Color3.fromRGB(18, 18, 19),
}

Theme.Font = Enum.Font.GothamBold
Theme.FontMedium = Enum.Font.GothamMedium

Theme.FlipDuration = 0.22
Theme.FlipStagger = 0.16

function Theme.colorForState(state: string): Color3
	if state == "correct" then
		return Theme.Colors.Correct
	elseif state == "present" then
		return Theme.Colors.Present
	end
	return Theme.Colors.Absent
end

return Theme
