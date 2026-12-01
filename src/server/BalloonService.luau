local part = require(script.Parent.ArenaService).part
local C = require(game.ReplicatedStorage.Shared.GameConfig)
local B = {}
function B.add(bot, index, color)
	local root = bot.PrimaryPart
	local x = (index - 2) * 1.6
	local offset = CFrame.new(x, 1.65, 3.7 - math.abs(x) * 0.35)
	local ball = part(bot, "Ball" .. index, Vector3.one * 1.65, root.CFrame * offset, color)
	ball.Shape, ball.CanCollide, ball.Massless = Enum.PartType.Ball, false, true
	local joint = Instance.new("Weld", ball)
	joint.Part0, joint.Part1, joint.C0 = root, ball, offset
	ball.Anchored = false
	local knot = Instance.new("Attachment", root)
	knot.Position = Vector3.new(x * 0.5, 0.4, 1.6)
	local beam = Instance.new("Beam", ball)
	beam.Attachment0, beam.Attachment1 = knot, Instance.new("Attachment", ball)
	beam.Width0, beam.Width1, beam.FaceCamera = 0.055, 0.055, true
	ball.Destroying:Once(function()
		knot:Destroy()
	end)
end
function B.animate(bot, t)
	local velocity = bot.PrimaryPart.CFrame:VectorToObjectSpace(bot.PrimaryPart.AssemblyLinearVelocity)
	for i = 1, C.StartingBalloons do
		local ball = bot:FindFirstChild("Ball" .. i)
		if ball then
			local x = (i - 2) * 1.6
			ball.Weld.C0 = CFrame.new(
				x + math.sin(t * 3 + i) * 0.12 - math.clamp(velocity.X * 0.012, -0.45, 0.45),
				1.65 + math.sin(t * 4 + i) * 0.12,
				3.7 - math.abs(x) * 0.35 - math.clamp(velocity.Z * 0.008, -0.3, 0.45)
			)
		end
	end
end
return B
