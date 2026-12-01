local Players = game:GetService("Players")
Players.CharacterAutoLoads = false

local function part(parent, name, size, frame, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = frame
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Parent = parent
	return p
end

local arena = Instance.new("Model")
arena.Name = "TestArena"
arena.Parent = workspace
-- Elevated to clear the Baseplate template and its default spawn.
local floor = Color3.fromRGB(55, 65, 76)
local rail = Color3.fromRGB(83, 120, 127)
part(arena, "Deck", Vector3.new(144, 2, 144), CFrame.new(0, 9, 0), floor)
for _, sign in {-1, 1} do
	part(arena, "Rail", Vector3.new(146, 5, 2), CFrame.new(0, 12, sign*72), rail)
	part(arena, "Rail", Vector3.new(2, 5, 144), CFrame.new(sign*72, 12, 0), rail)
	for _, z in {-32, 0, 32} do
		part(arena, "Slalom", Vector3.new(5, 4, 5), CFrame.new(sign*24, 12, z), rail)
	end
end

local serial = 0
local function spawnBot(player)
	if player.Parent ~= Players then return end
	serial += 1
	local slot = (serial - 1) % 64
	local origin = CFrame.new(-52 + (slot % 8)*14, 12, -50 + math.floor(slot/8)*14)
	local bot = Instance.new("Model")
	bot.Name = player.Name
	local root = part(bot, "HumanoidRootPart", Vector3.new(4, 1, 4), origin, floor)
	root.Transparency = 1
	root.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100)
	bot.PrimaryPart = root
	local function shell(name, size, offset, color, cylinder)
		local p = part(bot, name, size, origin * offset, color)
		if cylinder then p.Shape = Enum.PartType.Cylinder end
		p.CanCollide = false
		p.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = root, p
		weld.Parent = p
		p.Anchored = false
	end
	local disc = CFrame.Angles(0, 0, math.pi/2)
	shell("Bumper", Vector3.new(1, 4.8, 4.8), disc, floor, true)
	shell("Lid", Vector3.new(0.3, 4.5, 4.5), CFrame.new(0, 0.6, 0)*disc, rail, true)
	shell("Scanner", Vector3.new(0.4, 1.4, 1.4), CFrame.new(0, 0.9, 0.5)*disc, floor, true)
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
	human.Parent = bot
	bot.Parent = workspace
	root.Anchored = false
	player.Character = bot
	root:SetNetworkOwner(player)
	human.Died:Once(function()
		task.wait(2)
		if player.Character == bot then
			bot:Destroy()
			spawnBot(player)
		end
	end)
end
Players.PlayerAdded:Connect(spawnBot)
for _, player in Players:GetPlayers() do
	if not player.Character then spawnBot(player) end
end
