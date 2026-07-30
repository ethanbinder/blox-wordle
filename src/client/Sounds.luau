--!strict
-- Tiny sound layer built entirely on a guaranteed built-in asset
-- (rbxasset ping) pitched to fit: clicks, invalid buzz, win arpeggio.

local SoundService = game:GetService("SoundService")

local PING = "rbxasset://sounds/electronicpingshort.wav"

local Sounds = {}

local rng = Random.new()

local function play(pitch: number, volume: number)
	local sound = Instance.new("Sound")
	sound.SoundId = PING
	sound.Volume = volume
	sound.PlaybackSpeed = pitch
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(3, function()
		if sound.Parent ~= nil then
			sound:Destroy()
		end
	end)
end

function Sounds.keyClick()
	play(1.3 + rng:NextNumber() * 0.15, 0.12)
end

function Sounds.invalid()
	play(0.45, 0.25)
end

function Sounds.reveal()
	play(0.95, 0.08)
end

function Sounds.win()
	task.spawn(function()
		for _, pitch in { 1.0, 1.26, 1.5, 2.0 } do
			play(pitch, 0.3)
			task.wait(0.09)
		end
	end)
end

function Sounds.lose()
	task.spawn(function()
		for _, pitch in { 0.8, 0.6 } do
			play(pitch, 0.3)
			task.wait(0.16)
		end
	end)
end

return Sounds
