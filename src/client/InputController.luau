local Run = game:GetService("RunService")
local Actions = game:GetService("ContextActionService")
local shared = game.ReplicatedStorage.Shared
return function(p, ui)
	local input = shared:WaitForChild(require(shared.Network).Drive)
	-- Roblox inserts PlayerModule into PlayerScripts at runtime.
	local function getControls(module: ModuleScript)
		return require(module):GetControls()
	end
	local controls = getControls(p.PlayerScripts:WaitForChild("PlayerModule"))
	local drifting, dash = false, false
	Actions:BindAction("VacuumDrift", function(_, state)
		drifting = state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
	Actions:BindAction("VacuumDash", function(_, state)
		if state == Enum.UserInputState.Begin then
			dash = true
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonR1)
	Actions:SetTitle("VacuumDash", "Dash")
	Actions:SetPosition("VacuumDash", UDim2.new(1, -95, 1, -160))
	local elapsed = 0
	Run.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.05 then
			return
		end
		elapsed = 0
		local stick = controls:GetMoveVector()
		local xy = Vector2.new(stick.X, stick.Z)
		if xy.Magnitude > 1 then
			xy = xy.Unit
		end
		input:FireServer(
			if ui.open or ui.watch then Vector2.zero else xy,
			drifting,
			dash and not ui.open and not ui.watch
		)
		dash = false
	end)
end
