local defs = require(game.ReplicatedStorage.Shared.WeaponConfig)
local part = require(script.Parent.ArenaService).part
local W = {}
function W.mount(bot, name, color)
	local old = bot:FindFirstChild("Toolhead")
	if old then
		old:Destroy()
	end
	local group = Instance.new("Model", bot)
	group.Name = "Toolhead"
	local root = bot.PrimaryPart
	local def = defs[name]
	local function piece(label, x, z, w, h, d, tint, ball)
		local p = part(group, label, Vector3.new(w, h, d), root.CFrame * CFrame.new(x, 0.95, -z), tint)
		p.CanCollide, p.Massless = false, true
		if ball then
			p.Shape = Enum.PartType.Ball
		end
		local joint = Instance.new("Motor6D", p)
		joint.C0 = root.CFrame:ToObjectSpace(p.CFrame)
		joint.Part0, joint.Part1 = root, p
		p.Anchored = false
		return p
	end
	piece("Stem", 0, 2 + def.reach / 2, 0.42, 0.45, def.reach, color)
	if name == "Fork" then
		piece("Bridge", 0, 3, 2.8, 0.42, 0.38, color)
		for _, x in { -1.3, 1.3 } do
			piece("Tine", x, 3.75, 0.32, 0.38, 1.5, color)
		end
	elseif name == "Glove" then
		piece("Mittens", 0, 3.2, 2.1, 1.65, 1.8, Color3.fromHex("FF697C"), true)
	elseif name == "Swordfish" then
		piece("Fish", 0, 3, 1.15, 0.95, 2, Color3.fromHex("78CEE6"), true)
		for _, side in { -1, 1 } do
			piece("Fin", side * 0.62, 2.9, 0.58, 0.17, 0.68, Color3.fromHex("5295AC"), true)
			piece("Fish eye", side * 0.42, 3.42, 0.25, 0.32, 0.3, Color3.fromHex("333950"), true)
		end
	else
		piece("Tip", 0, 2 + def.reach - 0.14, 0.26, 0.29, 0.52, color, true)
		piece("Collar", 0, 2.5, 0.9, 0.7, 0.7, color, true)
	end
end
return W
