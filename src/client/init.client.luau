--!strict
-- Client bootstrap.

local Players = game:GetService("Players")

local GameController = require(script.GameController)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui

GameController.start(playerGui)
