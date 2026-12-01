local C = require(game.ReplicatedStorage.Shared.GameConfig)
local M = {}
function M.step(s, dt, t)
	local root = s.bot.PrimaryPart
	local stick = if t - s.inputAt < 0.6 and not s.frozen then s.stick else Vector2.zero
	local throttle = math.min(stick.Magnitude, 1)
	local turn = 0
	if throttle > 0.08 then
		local desired = math.atan2(-stick.X, -stick.Y)
		local delta = math.atan2(math.sin(desired - s.yaw), math.cos(desired - s.yaw))
		turn = math.clamp(delta, -C.TurnRate * dt, C.TurnRate * dt)
		s.yaw += turn
	else
		throttle = 0
	end
	local heading = CFrame.Angles(0, s.yaw, 0)
	root.Steering.CFrame = heading
	local observed = root.AssemblyLinearVelocity
	local flat = Vector3.new(observed.X, 0, observed.Z)
	local forward = heading.LookVector
	if s.frozen then
		flat = Vector3.zero
	elseif t < s.dashEnd then
		flat = forward * C.DashSpeed
	elseif throttle > 0 then
		local along = flat:Dot(forward)
		local lateral = flat - forward * along
		local change = math.clamp(C.TopSpeed * throttle - along, -C.Acceleration * dt, C.Acceleration * dt)
		local grip = if s.drift then C.DriftGrip else C.Grip
		flat = forward * (along + change) + lateral * math.exp(-grip * dt)
	else
		flat *= math.exp(-(if s.drift then C.DriftGrip else C.CoastDrag) * dt)
	end
	root.AssemblyLinearVelocity = flat + Vector3.yAxis * math.clamp(observed.Y, -65, 12)
	root.Trail.Enabled = t < s.dashEnd
end
return M
