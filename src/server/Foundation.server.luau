local Players = game:GetService("Players")
Players.CharacterAutoLoads = false
local Run = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local C = require(Shared.GameConfig)
local colors = require(Shared.CosmeticConfig)
local A = require(script.Parent.ArenaService)
local character = require(script.Parent.CharacterService)
local B = require(script.Parent.BalloonService)
local W = require(script.Parent.WeaponService)
local D = require(script.Parent.DataService)
local M = require(script.Parent.MovementController)
local combat = require(script.Parent.CombatService)
local rounds = require(script.Parent.RoundService)
local states = {}
local Network = require(Shared.Network)
local function channel(name)
	local r = Instance.new("RemoteEvent")
	r.Name, r.Parent = name, Shared
	return r
end
local input, menu, fx = channel(Network.Drive), channel(Network.Select), channel(Network.Effect)
A.build()
local function color(p, group)
	return Color3.fromHex(string.format("%06x", colors[group][p:GetAttribute(group)][2]))
end
local function dress(p, s)
	s.weapon = p:GetAttribute("Weapon")
	s.bot.Lid.Color = color(p, "Skin")
	s.bot.PrimaryPart.Trail.Color = ColorSequence.new(color(p, "Trail"))
	W.mount(s.bot, s.weapon, color(p, "Finish"))
	s.bot.PrimaryPart:SetNetworkOwner(nil)
end
local function place(p, active, i, n)
	local s = states[p]
	s.epoch += 1
	local epoch = s.epoch
	s.zone = if active then 0 else 200
	local frame = A.spawn(not active, i or p.UserId % 16, n or 16)
	s.bot = character(p, frame)
	s.yaw = math.atan2(-frame.LookVector.X, -frame.LookVector.Z)
	s.stick, s.active, s.frozen = Vector2.zero, active, true
	s.dashEnd, s.nextHit = 0, 0
	s.count = if active then C.StartingBalloons else 0
	if active then
		s.pops = 0
	end
	s.immune = 0
	p:SetAttribute("Active", active)
	p:SetAttribute("Balloons", s.count)
	p:SetAttribute("DashReady", 0)
	dress(p, s)
	local root = s.bot.PrimaryPart
	local lastBump = 0
	root.Touched:Connect(function(other)
		if
			other.CanCollide
			and other.Name ~= "Play mat"
			and (other.Size.Y > 1 or other.Name == "HumanoidRootPart")
			and time() - lastBump > 0.55
			and root.AssemblyLinearVelocity.Magnitude > 17
			and math.abs(other.Position.Y - root.Position.Y) < 3
		then
			lastBump = time()
			fx:FireAllClients("Bump", root.Position, s.bot.Lid.Color)
		end
	end)
	for index = 1, s.count do
		B.add(s.bot, index, color(p, "Balloon"))
	end
	root:SetNetworkOwner(nil)
	s.bot.Humanoid.Died:Once(function()
		if states[p] == s and s.epoch == epoch then
			place(p, false)
		end
	end)
	if not active then
		task.delay(0.35, function()
			if s.epoch == epoch then
				s.frozen = false
			end
		end)
	end
end
local function join(p)
	if p.Parent ~= Players or states[p] then
		return
	end
	D.prepare(p)
	states[p] = { epoch = 0, lastGame = 0, inputAt = 0, lastPacket = -1, lastMenu = -1, drift = false, pops = 0 }
	place(p, false)
	if D.load(p) and states[p] then
		dress(p, states[p])
		states[p].ready = true
	end
end
local function out(p, s)
	s.active, s.frozen = false, true
	p:SetAttribute("Active", false)
	fx:FireAllClients("Out", s.bot.PrimaryPart.Position, s.bot.Lid.Color, p.UserId)
	local epoch = s.epoch
	task.delay(1, function()
		if states[p] == s and s.epoch == epoch then
			place(p, false)
		end
	end)
end
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do
	task.spawn(join, p)
end
Players.PlayerRemoving:Connect(function(p)
	states[p] = nil
	D.close(p)
end)
input.OnServerEvent:Connect(function(p, stick, drift, dash)
	local s = states[p]
	local t = time()
	if not s or s.frozen or t - s.lastPacket < 0.025 then
		return
	end
	s.lastPacket = t
	if
		typeof(stick) ~= "Vector2"
		or not (stick.Magnitude <= 1.01)
		or type(drift) ~= "boolean"
		or type(dash) ~= "boolean"
	then
		return
	end
	s.stick, s.inputAt, s.drift = stick, t, drift
	local clock = workspace:GetServerTimeNow()
	if dash and clock >= p:GetAttribute("DashReady") then
		s.dashEnd = t + C.DashDuration
		p:SetAttribute("DashReady", clock + C.DashCooldown)
		fx:FireAllClients("Dash", s.bot.PrimaryPart.Position, s.bot.Lid.Color, p.UserId)
	end
end)
menu.OnServerEvent:Connect(function(p, group, name)
	local s = states[p]
	if not s or not s.ready or s.active or s.frozen or time() - s.lastMenu < 0.2 then
		return
	end
	s.lastMenu = time()
	if
		type(group) == "string"
		and type(name) == "string"
		and #group <= 16
		and #name <= 24
		and D.select(p, group, name)
	then
		dress(p, s)
	end
end)
Run.PreSimulation:Connect(function(dt)
	for p, s in states do
		local pos = s.bot.PrimaryPart.Position
		local center = s.zone
		if
			pos.Y < 5
			or pos.Y > 28
			or math.abs(pos.X - center) > (if center == 200 then 42 else 66)
			or math.abs(pos.Z) > (if center == 200 then 42 else 66)
		then
			local frame = A.spawn(center == 200, p.UserId % 12, 12)
			s.bot:PivotTo(frame)
			s.bot.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
		end
		M.step(s, math.min(dt, 0.08), time())
	end
end)
local elapsed = 0
Run.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1 / 30 then
		return
	end
	elapsed = 0
	for _, s in states do
		if s.active then
			B.animate(s.bot, time())
		end
	end
	combat.step(states, time(), fx, out)
end)
task.spawn(function()
	while task.wait(55) do
		for p in states do
			task.spawn(D.save, p, false)
		end
	end
end)
game:BindToClose(function()
	for p in D.sessions do
		task.spawn(D.close, p)
	end
	local untilTime = time() + 25
	while next(D.sessions) and time() < untilTime do
		task.wait(0.1)
	end
end)
rounds(states, place, fx)
