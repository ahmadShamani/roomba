local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Debris = game:GetService("Debris")
local shared = game.ReplicatedStorage.Shared
local audio = require(shared.AudioConfig)
local pitches = { Out = 0.55, Pop = 1.45, Bump = 0.72, Dash = 1.8, Click = 1.25, Win = 1.6 }
local function sound(key, parent)
	if audio[key] == "" or not audio[key] then
		return
	end
	local s = Instance.new("Sound", parent)
	s.SoundId, s.Volume = audio[key], if key == "Click" or key == "Bump" then 0.18 else 0.4
	s.PlaybackSpeed = pitches[key] or 1
	s:Play()
	Debris:AddItem(s, if key == "Win" then 4 else 3)
end
local function burst(pos, color, count)
	local a = Instance.new("Attachment", workspace.Terrain)
	a.WorldPosition = pos
	local e = Instance.new("ParticleEmitter", a)
	e.Enabled = false
	e.Color = ColorSequence.new(color, Color3.fromHex("FFE598"))
	e.Rate, e.SpreadAngle, e.Speed = 0, Vector2.new(180, 180), NumberRange.new(5, 14)
	e.Lifetime, e.Acceleration = NumberRange.new(0.25, 0.65), Vector3.new(0, -20, 0)
	e.Size = NumberSequence.new(0.36, 0)
	e.RotSpeed = NumberRange.new(-180, 180)
	e:Emit(count)
	if count >= 19 then
		local random = Random.new()
		for i = 1, (if count > 30 then 18 else 7) do
			local chip = Instance.new("Part")
			chip.Anchored, chip.CanCollide, chip.CanTouch, chip.CanQuery = true, false, false, false
			chip.Size = Vector3.new(0.18, 0.06, 0.42)
			chip.Color = if i % 2 == 0 then color else Color3.fromHSV(random:NextNumber(), 0.48, 1)
			chip.CFrame = CFrame.new(pos)
			chip.Parent = workspace
			local offset = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(1.5, 4), random:NextNumber(-3, 3))
			game:GetService("TweenService")
				:Create(
					chip,
					TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ CFrame = CFrame.new(pos + offset) * CFrame.Angles(i * 2, i, 0), Transparency = 1 }
				)
				:Play()
			Debris:AddItem(chip, 0.5)
		end
	end
	Debris:AddItem(a, 1)
end
return function(player, ui)
	local state = { zoom = 0 }
	local rigs = {}
	local function track(p, bot)
		local rig = { bot = bot, start = time(), pose = "", poseAt = 0, parts = {}, tools = {}, balls = {} }
		rigs[p] = rig
		local function add(v)
			if v:IsA("Motor6D") then
				local group = v.Parent.Parent
				if group and group.Name == "Toolhead" then
					rig.tools[v] = true
				else
					rig.parts[v] = true
				end
			elseif v:IsA("BasePart") and v.Name:match("^Ball%d+$") then
				rig.balls[v] = time()
			end
		end
		for _, v in bot:GetDescendants() do
			add(v)
		end
		bot.DescendantAdded:Connect(add)
		bot.DescendantRemoving:Connect(function(v)
			rig.parts[v], rig.tools[v], rig.balls[v] = nil, nil, nil
		end)
		local root = bot:WaitForChild("HumanoidRootPart", 4)
		if not root or rigs[p] ~= rig then
			return
		end
		if p == player and audio.Drive ~= "" then
			local hum = Instance.new("Sound", root)
			hum.SoundId, hum.Looped, hum.Volume = audio.Drive, true, 0.12
			hum:Play()
			rig.hum = hum
		end
		if p == player then
			local fade = Instance.new("Frame", player.PlayerGui.PlayroomHUD)
			fade.Size, fade.BackgroundColor3, fade.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromHex("EEE2F4"), 0
			fade.BackgroundTransparency = if ui.reduced then 0.9 else 0.3
			game:GetService("TweenService"):Create(fade, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			Debris:AddItem(fade, 0.35)
		end
	end
	local function register(p)
		p.CharacterAdded:Connect(function(bot)
			track(p, bot)
		end)
		if p.Character then
			task.spawn(track, p, p.Character)
		end
	end
	Players.PlayerAdded:Connect(register)
	for _, p in Players:GetPlayers() do
		register(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		rigs[p] = nil
	end)
	ui.click = function()
		sound("Click", game.SoundService)
	end
	ui.count = function()
		sound("Count", game.SoundService)
	end
	shared:WaitForChild(require(shared.Network).Effect).OnClientEvent:Connect(function(key, pos, color, id, victimId)
		local p = id and Players:GetPlayerByUserId(id)
		if victimId then
			local victim = Players:GetPlayerByUserId(victimId)
			if victim and victim.Character then
				local flash = Instance.new("Highlight", victim.Character)
				flash.Adornee = victim.Character
				flash.DepthMode = Enum.HighlightDepthMode.Occluded
				flash.FillColor, flash.OutlineColor = color, Color3.new(1, 1, 1)
				flash.FillTransparency = 0.64
				local duration = require(shared.GameConfig).Immunity
				game:GetService("TweenService")
					:Create(flash, TweenInfo.new(duration), { FillTransparency = 1, OutlineTransparency = 1 })
					:Play()
				Debris:AddItem(flash, duration)
			end
		end
		local rig = p and rigs[p]
		if rig then
			rig.pose, rig.poseAt = key, time()
		end
		local camera = workspace.CurrentCamera
		if not camera or (camera.Focus.Position - pos).Magnitude < 105 then
			burst(pos, color, if ui.reduced then 4 elseif key == "Win" then 65 else 19)
			sound(key, game.SoundService)
		end
		if p == player and key == "Dash" then
			state.zoom = time() + 0.32
		end
		if p == player and key == "Out" then
			ui.message("Popped!\nBack to the clubhouse", 1.8)
		end
	end)
	Run.PreSimulation:Connect(function()
		local now = time()
		for p, r in rigs do
			local root = r.bot.PrimaryPart
			if not root or not root.Parent then
				continue
			end
			local age = now - r.start
			local elapsed = now - r.poseAt
			local speed = root.AssemblyLinearVelocity.Magnitude
			if r.hum then
				r.hum.PlaybackSpeed = 0.8 + math.min(speed / 55, 1)
			end
			local hop, spin, lean = 0, 0, 0
			if not ui.reduced then
				hop = 0.045 * math.sin(now * (if speed > 3 then 9 else 3))
				lean = math.clamp(root.AssemblyAngularVelocity.Y * 0.028, -0.12, 0.12)
				if r.pose == "Out" then
					spin = math.min(elapsed, 1) * math.pi * 4
				elseif r.pose == "Win" then
					hop = math.abs(math.sin(elapsed * 7)) * 0.9
					if p:GetAttribute("Dance") == "Twirl" then
						spin = elapsed * 5
					end
				end
			end
			local body = CFrame.new(0, hop, 0) * CFrame.Angles(0, spin, lean)
			for motor in r.parts do
				motor.Transform = motor.C0:Inverse() * body * motor.C0
				if motor.Parent.Name == "Lid" and not ui.reduced then
					local squash = if age < 0.48
						then math.sin(math.clamp((age - 0.22) / 0.26, 0, 1) * math.pi) * 0.12
						else 0
					motor.Parent.Size = Vector3.new(0.3 - squash, 4.5 + squash, 4.5 + squash)
				end
				if motor.Parent.Name == "Eye" then
					local blink = now % 3.7 < 0.1 or r.pose == "Out"
					motor.Parent.Size = Vector3.new(0.42, if blink then 0.16 else 0.55, 0.28)
				end
			end
			local retract = if ui.reduced then 0 else math.max(0, 1 - age * 2) * 1.6
			if r.pose == "Pop" and elapsed < 0.22 then
				retract -= math.sin(elapsed / 0.22 * math.pi) * 0.32
			end
			for motor in r.tools do
				motor.Transform = CFrame.new(0, hop, retract)
			end
			for ball, born in r.balls do
				local t = math.clamp((now - born) * 2, 0.1, 1)
				if t < 1 or ball.Size.X < 1.64 then
					ball.Size = Vector3.one * (1.65 * t)
				end
			end
		end
	end)
	return state
end
