local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local C = require(game.ReplicatedStorage.Shared.GameConfig)
return function(p, ui, effects)
	local focus
	Run:BindToRenderStep("VacuumCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local subject = ui.watch or p
		if ui.watch and (not ui.watch.Parent or not ui.watch:GetAttribute("Active") or p:GetAttribute("Active")) then
			ui.watch = nil
			subject = p
		end
		local winner = workspace:GetAttribute("Winner")
		if workspace:GetAttribute("Phase") == "Results" and winner and winner ~= 0 then
			subject = Players:GetPlayerByUserId(winner) or p
		end
		local root = subject.Character and subject.Character.PrimaryPart
		local camera = workspace.CurrentCamera
		if not root or not camera then
			return
		end
		camera.CameraType = Enum.CameraType.Scriptable
		local target = root.Position
		local nearest, dist = nil, 22
		if subject:GetAttribute("Active") then
			for _, other in Players:GetPlayers() do
				local r = other.Character and other.Character.PrimaryPart
				if other ~= subject and other:GetAttribute("Active") and r then
					local d = (r.Position - target).Magnitude
					if d < dist then
						nearest, dist = r, d
					end
				end
			end
		end
		if nearest then
			target = target:Lerp(nearest.Position, 0.16)
		end
		local alpha = 1 - math.exp(-C.CameraFollow * dt)
		focus = if focus and (focus - target).Magnitude < 90 then focus:Lerp(target, alpha) else target
		camera.CFrame = CFrame.lookAt(focus + C.CameraOffset, focus)
		camera.Focus = CFrame.new(focus)
		local zoom = if not ui.reduced and effects.zoom > time() then 75 else 69
		camera.FieldOfView += (zoom - camera.FieldOfView) * alpha
	end)
end
