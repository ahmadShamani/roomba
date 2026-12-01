local part = require(script.Parent.ArenaService).part
local floor, rail = Color3.fromHex("373950"), Color3.fromHex("70DFBA")
return function(player, origin)
	if player.Character then
		player.Character:Destroy()
	end
	local bot = Instance.new("Model")
	bot.Name = player.Name
	local root = part(bot, "HumanoidRootPart", Vector3.new(4, 1, 4), origin, floor)
	root.Shape = Enum.PartType.Ball
	root.Transparency = 1
	root.RootPriority = 127
	root.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100)
	bot.PrimaryPart = root
	local function shell(name, size, offset, color, cylinder)
		local p = part(bot, name, size, origin * offset, color)
		if cylinder then
			p.Shape = Enum.PartType.Cylinder
		end
		p.CanCollide = false
		p.Massless = true
		local weld = Instance.new("Motor6D")
		weld.Part0, weld.Part1 = root, p
		weld.C0 = offset
		weld.Parent = p
		p.Anchored = false
	end
	local disc = CFrame.Angles(0, 0, math.pi / 2)
	shell("Bumper", Vector3.new(1, 4.8, 4.8), disc, floor, true)
	shell("Lid", Vector3.new(0.3, 4.5, 4.5), CFrame.new(0, 0.6, 0) * disc, rail, true)
	shell("Scanner", Vector3.new(0.4, 1.4, 1.4), CFrame.new(0, 0.9, 0.5) * disc, floor, true)
	shell("Headlight", Vector3.new(1.6, 0.25, 0.4), CFrame.new(0, 0.62, -1.95), Color3.fromRGB(99, 255, 210))
	local motor = Instance.new("AlignOrientation")
	motor.Name = "Steering"
	motor.Mode = Enum.OrientationAlignmentMode.OneAttachment
	motor.Attachment0 = Instance.new("Attachment", root)
	motor.MaxTorque = 1000000
	motor.Responsiveness = 35
	motor.Parent = root
	local human = Instance.new("Humanoid")
	human.RequiresNeck = false
	human.EvaluateStateMachine = false
	human.AutoRotate = false
	human.WalkSpeed = 0
	human.JumpPower, human.JumpHeight = 0, 0
	human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	human.Parent = bot
	for _, side in { -1, 1 } do
		shell("Eye", Vector3.new(0.42, 0.55, 0.28), CFrame.new(side * 0.62, 0.85, -1.68), floor)
	end
	local a = Instance.new("Attachment", root)
	local b = Instance.new("Attachment", root)
	a.Position, b.Position = Vector3.new(-1.3, 0.1, 1.8), Vector3.new(1.3, 0.1, 1.8)
	local trail = Instance.new("Trail", root)
	trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.Enabled = a, b, 0.28, false
	bot.Parent = workspace
	root.Anchored = false
	player.Character = bot
	root:SetNetworkOwner(nil)
	return bot
end
