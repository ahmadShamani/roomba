local p = game:GetService("Players").LocalPlayer
game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Effect")
local ui = require(script.Parent.UIController)(p)
local effects = require(script.Parent.EffectsController)(p, ui)
require(script.Parent.InputController)(p, ui)
require(script.Parent.CameraController)(p, ui, effects)
