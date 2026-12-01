local defs = require(game.ReplicatedStorage.Shared.WeaponConfig)
local config = require(game.ReplicatedStorage.Shared.GameConfig)
local arena = require(script.Parent.ArenaService)
local Combat = {}
local function contact(root, pos, d)
	local v = root.CFrame:PointToObjectSpace(pos)
	local closest = Vector3.new(math.clamp(v.X, -d.width, d.width), 0.95, math.clamp(v.Z, -2 - d.reach, -2))
	return (v - closest).Magnitude <= 0.88
end
function Combat.step(states, t, fx, out)
	for p, s in states do
		if not s.bot.Parent or s.frozen or t < s.nextHit then
			continue
		end
		local r = s.bot.PrimaryPart
		local d = defs[s.weapon]
		if not s.active then
			for _, target in arena.targets do
				if target.Transparency == 0 and contact(r, target.Position, d) then
					target.Transparency = 1
					fx:FireAllClients("Pop", target.Position, target.Color, p.UserId)
					task.delay(2, function()
						target.Transparency = 0
					end)
					s.nextHit = t + d.cooldown
					break
				end
			end
			continue
		end
		for enemy, v in states do
			if
				enemy == p
				or not v.active
				or t < v.immune
				or (v.bot.PrimaryPart.Position - r.Position).Magnitude > 13
			then
				continue
			end
			for i = 1, config.StartingBalloons do
				local ball = v.bot:FindFirstChild("Ball" .. i)
				if not ball or not contact(r, ball.Position, d) then
					continue
				end
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Include
				params.FilterDescendantsInstances = { workspace["The Playroom"] }
				if workspace:Raycast(r.Position, ball.Position - r.Position, params) then
					continue
				end
				fx:FireAllClients("Pop", ball.Position, ball.Color, p.UserId, enemy.UserId)
				ball:Destroy()
				v.immune, s.nextHit = t + config.Immunity, t + d.cooldown
				v.count -= 1
				s.pops += 1
				enemy:SetAttribute("Balloons", v.count)
				local target = v.bot.PrimaryPart
				target:ApplyImpulse(r.CFrame.LookVector * d.push * target.AssemblyMass)
				if v.count == 0 then
					out(enemy, v)
				end
				break
			end
			if t < s.nextHit then
				break
			end
		end
	end
end
return Combat
