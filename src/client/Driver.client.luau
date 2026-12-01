local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Actions = game:GetService("ContextActionService")
local config = require(game.ReplicatedStorage.Shared.GameConfig)
local player = Players.LocalPlayer
local controls = require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()

local drifting = false
local dashRequested = false
local nextDash, dashEnds = 0, 0
local yaw = 0
local lastRoot, focus

Actions:BindAction("VacuumDrift", function(_, state)
	drifting = state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
Actions:BindAction("VacuumDash", function(_, state)
	if state == Enum.UserInputState.Begin then dashRequested = true end
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonR1)
Actions:SetTitle("VacuumDrift", "Drift")
Actions:SetTitle("VacuumDash", "Dash")
Actions:SetPosition("VacuumDrift", UDim2.new(1, -165, 1, -150))
Actions:SetPosition("VacuumDash", UDim2.new(1, -85, 1, -180))

local function getRoot()
	local bot = player.Character
	return bot and bot:FindFirstChild("HumanoidRootPart")
end

RunService.PreSimulation:Connect(function(dt)
	local root = getRoot()
	local motor = root and root:FindFirstChild("Steering")
	if not motor then return end
	if root ~= lastRoot then
		yaw = 0
		lastRoot = root
		nextDash, dashEnds = 0, 0
		focus = nil
	end
	local raw = controls:GetMoveVector()
	local stick = Vector3.new(raw.X, 0, raw.Z)
	local throttle = math.min(stick.Magnitude, 1)
	if throttle > 0.08 then
		local desired = math.atan2(-stick.X, -stick.Z)
		local delta = math.atan2(math.sin(desired-yaw), math.cos(desired-yaw))
		yaw += math.clamp(delta, -config.TurnRate*dt, config.TurnRate*dt)
	else
		throttle = 0
	end
	local heading = CFrame.Angles(0, yaw, 0)
	motor.CFrame = heading
	local forward = heading.LookVector
	local observed = root.AssemblyLinearVelocity
	local flat = Vector3.new(observed.X, 0, observed.Z)
	local now = os.clock()
	if dashRequested and now >= nextDash then
		nextDash = now + config.DashCooldown
		dashEnds = now + config.DashDuration
	end
	dashRequested = false
	if now < dashEnds then
		flat = forward * config.DashSpeed
	elseif throttle > 0 then
		local along = flat:Dot(forward)
		local lateral = flat - forward*along
		local change = math.clamp(config.TopSpeed*throttle - along, -config.Acceleration*dt, config.Acceleration*dt)
		local grip = if drifting then config.DriftGrip else config.Grip
		flat = forward*(along + change) + lateral*math.exp(-grip*dt)
	else
		flat *= math.exp(-(if drifting then config.DriftGrip else config.CoastDrag)*dt)
	end
	root.AssemblyLinearVelocity = Vector3.new(flat.X, observed.Y, flat.Z)
end)

RunService:BindToRenderStep("VacuumCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local root = getRoot()
	local camera = workspace.CurrentCamera
	if not root or not camera then return end
	camera.CameraType = Enum.CameraType.Scriptable
	local target = root.Position
	focus = if focus then focus:Lerp(target, 1-math.exp(-config.CameraFollow*dt)) else target
	camera.CFrame = CFrame.lookAt(focus + config.CameraOffset, focus)
	camera.Focus = CFrame.new(focus)
end)
