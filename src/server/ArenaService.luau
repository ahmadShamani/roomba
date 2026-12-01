local Arena = {}
function Arena.part(parent, name, size, cf, color)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Parent = parent
	return p
end
local function block(model, name, x, y, z, w, h, d, color)
	return Arena.part(model, name, Vector3.new(w, h, d), CFrame.new(x, y, z), Color3.fromHex(color))
end
local function sign(p, text)
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	local gui = Instance.new("SurfaceGui", p)
	gui.Face = Enum.NormalId.Top
	local label = Instance.new("TextLabel", gui)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromHex("3A385D")
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.Text = text
end
function Arena.build()
	local light = game:GetService("Lighting")
	light.ClockTime, light.Brightness, light.Ambient = 14, 2, Color3.fromHex("BDBBD1")
	for _, center in { 0, 200 } do
		local lobby = center == 200
		local map = Instance.new("Model", workspace)
		map.Name = if lobby then "Clubhouse" else "The Playroom"
		local r = if lobby then 42 else 66
		block(map, "Play mat", center, 9, 0, r * 2, 2, r * 2, if lobby then "B3E3D4" else "FFE5BE")
		for _, s in { -1, 1 } do
			block(map, "Foam rail", center + s * r, 12, 0, 2, 4, r * 2, "A9A1E2")
			block(map, "Foam rail", center, 12, s * r, r * 2, 4, 2, "FFA5A6")
			for _, z in { -1, 1 } do
				local peg = block(map, "Stacking peg", center + s * r * 0.45, 11.5, z * r * 0.36, 3, 8, 8, "80CBC3")
				local cap = block(map, "Peg cap", peg.Position.X, 13.15, peg.Position.Z, 0.3, 6.8, 6.8, "FFE499")
				cap.Shape, cap.Orientation = Enum.PartType.Cylinder, Vector3.new(0, 0, 90)
				peg.Shape = Enum.PartType.Cylinder
				peg.Orientation = Vector3.new(0, 0, 90)
			end
		end
		for i = 0, 11 do
			local angle = i * math.pi / 6
			local pad = block(
				map,
				"Mat stitch",
				center + math.sin(angle) * r * 0.77,
				10.025,
				math.cos(angle) * r * 0.77,
				0.05,
				4,
				4,
				if i % 2 == 0 then "FFF1DA" else "F0BCBA"
			)
			pad.Shape, pad.Orientation = Enum.PartType.Cylinder, Vector3.new(0, 0, 90)
			pad.CanCollide, pad.CanQuery, pad.CanTouch = false, false, false
		end
		sign(block(map, "Mat label", center, 10.015, 0, 34, 0.025, 8, "FFF0D6"), map.Name:upper())
	end
	for i, page in { "Weapon", "Skin", "Leaderboard" } do
		local x = 200 + (i - 2) * 18
		local tile = block(workspace, page .. " station", x, 10.06, 27, 15, 0.12, 8, "FFF0D6")
		sign(tile, if page == "Skin" then "PAINT" else page:upper())
		local prompt = Instance.new("ProximityPrompt", tile)
		prompt.Name = "ClubhouseStation"
		prompt.ActionText = "Browse"
		prompt.ObjectText = page
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 10
	end
	Arena.targets = {}
	for i = -1, 1 do
		local p = block(workspace, "Practice balloon", 200 + i * 9, 12, -27, 2, 2, 2, "FF819A")
		p.Shape, p.CanCollide = Enum.PartType.Ball, false
		table.insert(Arena.targets, p)
	end
end
function Arena.spawn(lobby, index, count)
	local angle = index / count * math.pi * 2
	local center = Vector3.new(if lobby then 200 else 0, 12.4, 0)
	local pos = center + Vector3.new(math.sin(angle), 0, math.cos(angle)) * (if lobby then 18 else 50)
	return CFrame.lookAt(pos, center)
end
return Arena
