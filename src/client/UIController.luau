local Players = game:GetService("Players")
local Tween = game:GetService("TweenService")
local Gui = game:GetService("GuiService")
local shared = game.ReplicatedStorage.Shared
local Types = require(shared.SharedTypes)
local Network = require(shared.Network)
local config = require(shared.GameConfig)
local catalog = require(shared.CosmeticConfig)
local weapons = require(shared.WeaponConfig)
local selectItem = shared:WaitForChild(Network.Select)
local function color(s)
	return Color3.fromHex(s)
end
local function box(class, parent, name, w, h)
	local v = Instance.new(class)
	v.Name, v.Size, v.BorderSizePixel = name, UDim2.fromOffset(w, h), 0
	v.BackgroundColor3 = color("353453")
	v.Parent = parent
	if class == "Frame" or class == "TextButton" then
		local outline = Instance.new("UIStroke", v)
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Color = color("292842")
		outline.Transparency = 0.48
		outline.Thickness = 2
	end
	Instance.new("UICorner", v).CornerRadius = UDim.new(0, 12)
	if v:IsA("TextLabel") or v:IsA("TextButton") then
		v.Font, v.TextSize, v.TextColor3 = Enum.Font.FredokaOne, 17, color("FFF7EE")
		v.TextWrapped = true
	end
	return v
end
return function(p)
	local ui: Types.HUD = { open = false, reduced = false, watch = nil, message = function() end }
	local gui = Instance.new("ScreenGui", p:WaitForChild("PlayerGui"))
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "PlayroomHUD", false, 4
	local hud = box("Frame", gui, "RaceHUD", 540, 46)
	hud.AnchorPoint, hud.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.015)
	hud.Size = UDim2.new(0.96, 0, 0, 44)
	Instance.new("UISizeConstraint", hud).MaxSize = Vector2.new(580, 44)
	local function meter(name, x, width, tint)
		local label = box("TextLabel", hud, name, 0, 44)
		label.Position, label.Size = UDim2.fromScale(x, 0), UDim2.fromScale(width, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.TextColor3 = color(tint)
		local constraint = Instance.new("UITextSizeConstraint", label)
		constraint.MinTextSize, constraint.MaxTextSize = 10, 19
		return label
	end
	local timer = meter("Round", 0, 0.39, "FFF7EE")
	local coins = meter("Coins", 0.39, 0.21, "FFDB84")
	local balloons = meter("Balloons", 0.60, 0.20, "FFA3BF")
	local dashMeter = meter("Dash", 0.80, 0.20, "85EBD7")
	local charge = box("Frame", dashMeter, "Charge", 0, 3)
	charge.AnchorPoint, charge.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.94)
	charge.BackgroundColor3 = color("85EBD7")
	local banner = box("TextLabel", gui, "Announcement", 290, 80)
	banner.AnchorPoint, banner.Position, banner.Visible = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.31), false
	banner.TextSize, banner.ZIndex = 27, 5
	local function button(parent, title, w, h, action)
		local b = box("TextButton", parent, title, w, h)
		b.Text, b.BackgroundColor3 = title, color("514B7D")
		b.MouseEnter:Connect(function()
			Tween:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = color("666094") }):Play()
		end)
		b.MouseLeave:Connect(function()
			Tween:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = color("514B7D") }):Play()
		end)
		b.Activated:Connect(function()
			if ui.click then
				ui.click()
			end
			action()
		end)
		return b
	end
	local spectator = box("Frame", gui, "Spectator", 272, 42)
	spectator.AnchorPoint, spectator.Position, spectator.Visible =
		Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.95), false
	local nameplate = box("TextLabel", spectator, "Watching", 170, 40)
	nameplate.Position, nameplate.BackgroundTransparency = UDim2.fromOffset(50, 0), 1
	local function cycle(direction)
		if not ui.watch then
			return
		end
		local live = {}
		for _, other in Players:GetPlayers() do
			if other:GetAttribute("Active") then
				table.insert(live, other)
			end
		end
		table.sort(live, function(a, b)
			return a.UserId < b.UserId
		end)
		if #live > 0 then
			ui.watch = live[((table.find(live, ui.watch) or 1) - 1 + direction) % #live + 1]
		else
			ui.watch = nil
		end
	end
	button(spectator, "‹", 44, 42, function()
		cycle(-1)
	end)
	local nextButton = button(spectator, "›", 44, 42, function()
		cycle(1)
	end)
	nextButton.Position = UDim2.new(1, -44, 0, 0)
	game:GetService("ContextActionService"):BindAction("CycleSpectator", function(_, state, key)
		if not ui.watch or ui.open then
			return Enum.ContextActionResult.Pass
		end
		if state == Enum.UserInputState.Begin then
			cycle(if key.KeyCode == Enum.KeyCode.DPadLeft then -1 else 1)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight)
	local panel = box("Frame", gui, "Clubhouse", 310, 320)
	panel.AnchorPoint, panel.Position, panel.Visible = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.54), false
	panel.Size = UDim2.fromScale(0.87, 0.7)
	Instance.new("UISizeConstraint", panel).MaxSize = Vector2.new(380, 400)
	local list = Instance.new("ScrollingFrame", panel)
	list.Position, list.Size = UDim2.fromOffset(12, 54), UDim2.new(1, -24, 1, -66)
	list.BackgroundTransparency, list.BorderSizePixel, list.ScrollBarThickness = 1, 0, 4
	list.AutomaticCanvasSize, list.CanvasSize = Enum.AutomaticSize.Y, UDim2.new()
	local layout = Instance.new("UIListLayout", list)
	layout.Padding, layout.SortOrder = UDim.new(0, 5), Enum.SortOrder.LayoutOrder
	local page = "Clubhouse"
	local render
	local launch
	local function toggle(open)
		ui.open, panel.Visible = open, open
		page = "Clubhouse"
		if not open and game:GetService("UserInputService").GamepadEnabled then
			Gui.SelectedObject = nil
		end
		if open then
			render()
		end
	end
	launch = button(gui, "Clubhouse", 108, 38, function()
		toggle(not ui.open)
	end)
	launch.Position = UDim2.new(0.03, 0, 0.015, 52)
	local close = button(panel, "Close", 80, 34, function()
		toggle(false)
	end)
	close.Position = UDim2.new(1, -90, 0, 10)
	local title = box("TextLabel", panel, "Title", 148, 34)
	title.Position, title.BackgroundTransparency = UDim2.fromOffset(12, 10), 1
	render = function()
		for _, v in list:GetChildren() do
			if v:IsA("GuiObject") then
				v:Destroy()
			end
		end
		title.Text = page
		list.CanvasPosition = Vector2.zero
		local first
		local function row(label, fn)
			local b = button(list, label, 200, 38, fn)
			b.Size = UDim2.new(1, -6, 0, 38)
			first = first or b
			return b
		end
		if page == "Clubhouse" then
			if not p:GetAttribute("Active") then
				for _, group in { "Weapon", "Skin", "Balloon", "Finish", "Trail", "Dance" } do
					row(group, function()
						page = group
						render()
					end)
				end
				row(if ui.watch then "Stop spectating" else "Spectate", function()
					if ui.watch then
						ui.watch = nil
						toggle(false)
					else
						page = "Spectate"
						render()
					end
				end)
			end
			if p:GetAttribute("SessionOnly") then
				row("Session only · progress unsaved", function() end)
			end
			row("Leaderboard", function()
				page = "Leaderboard"
				render()
			end)
			row("Reduced motion · " .. (if ui.reduced then "On" else "Off"), function()
				ui.reduced = not ui.reduced
				render()
			end)
		else
			row("‹ Back", function()
				page = "Clubhouse"
				render()
			end)
			if page == "Leaderboard" or page == "Spectate" then
				local people = Players:GetPlayers()
				table.sort(people, function(a, b)
					return (a:GetAttribute("Wins") or 0) > (b:GetAttribute("Wins") or 0)
				end)
				for _, q in people do
					if page == "Leaderboard" then
						row(q.DisplayName .. " · " .. (q:GetAttribute("Wins") or 0) .. " wins", function() end)
					elseif q:GetAttribute("Active") then
						row(q.DisplayName, function()
							ui.watch = q
							toggle(false)
						end)
					end
				end
			else
				local choices = if page == "Weapon" then weapons else catalog[page]
				local keys = {}
				for k in choices do
					table.insert(keys, k)
				end
				table.sort(keys)
				for _, name in keys do
					local owned = page == "Weapon" or p:GetAttribute("Own" .. name)
					local suffix = if p:GetAttribute(page) == name
						then "Equipped"
						elseif owned then "Equip"
						else choices[name][1] .. " coins"
					local itemButton = row(name .. "   ·   " .. suffix, function()
						if owned or (p:GetAttribute("Coins") or 0) >= choices[name][1] then
							selectItem:FireServer(page, name)
						else
							ui.message(
								"Earn " .. (choices[name][1] - (p:GetAttribute("Coins") or 0)) .. " more coins",
								1
							)
						end
					end)
					if catalog[page] and choices[name][2] then
						local chip = box("Frame", itemButton, "Color", 19, 19)
						chip.Position = UDim2.new(0, 10, 0.5, -9)
						chip.BackgroundColor3 = Color3.fromHex(string.format("%06x", choices[name][2]))
					end
				end
			end
		end
		if game:GetService("UserInputService").GamepadEnabled then
			Gui.SelectedObject = first
		end
	end
	game:GetService("ContextActionService"):BindAction("ClubhouseMenu", function(_, state)
		if state == Enum.UserInputState.Begin then
			toggle(not ui.open)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonY, Enum.KeyCode.M)
	game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
		if prompt.Name == "ClubhouseStation" and not p:GetAttribute("Active") then
			toggle(true)
			page = prompt.ObjectText
			render()
		end
	end)
	local token = 0
	function ui.message(text, duration)
		token += 1
		local id = token
		banner.Text, banner.Visible = text, true
		banner.TextTransparency = if ui.reduced then 0 else 0.7
		Tween:Create(banner, TweenInfo.new(0.12), { TextTransparency = 0 }):Play()
		task.delay(duration, function()
			if id == token then
				banner.Visible = false
			end
		end)
	end
	p.AttributeChanged:Connect(function(key)
		if key == "Active" and p:GetAttribute("Active") then
			toggle(false)
			ui.watch = nil
		end
		if ui.open and key ~= "DashReady" then
			render()
		end
	end)
	local previous = ""
	task.spawn(function()
		while gui.Parent do
			local phase = workspace:GetAttribute("Phase") or "Waiting"
			local now = workspace:GetServerTimeNow()
			local secs = math.max(0, math.ceil((workspace:GetAttribute("Ends") or 0) - now))
			local cd = math.max(0, math.ceil((p:GetAttribute("DashReady") or 0) - now))
			local playing = phase == "POP!"
			local status = if playing
				then string.format(
					"%d:%02d · %d left",
					secs // 60,
					secs % 60,
					workspace:GetAttribute("Remaining") or 0
				)
				elseif phase == "Intermission" then "Start in " .. secs
				elseif phase == "Waiting" then "Waiting for " .. config.MinPlayers
				else phase
			spectator.Visible = ui.watch ~= nil and not ui.open
			if ui.watch then
				nameplate.Text = ui.watch.DisplayName
			end
			timer.Text = status
			coins.Text = (p:GetAttribute("Coins") or 0) .. " coins"
			balloons.Text = if p:GetAttribute("Active")
				then string.rep("●", p:GetAttribute("Balloons") or 0)
				else "Lobby"
			dashMeter.Text = if cd > 0 then "Dash " .. cd else "Dash ✓"
			charge.Size = UDim2.new(
				0.78 * math.clamp(1 - ((p:GetAttribute("DashReady") or 0) - now) / config.DashCooldown, 0, 1),
				0,
				0,
				3
			)
			local key = if phase == "Countdown" then phase .. math.clamp(secs, 1, 3) else phase
			if key ~= previous then
				if phase == "Countdown" then
					ui.message(tostring(math.clamp(secs, 1, 3)), 1)
					if ui.count then
						ui.count()
					end
				elseif playing then
					ui.message("POP!", 0.75)
				elseif phase == "Results" then
					ui.message(
						(workspace:GetAttribute("Result") or "Results")
							.. (if p:GetAttribute("Reward") then "\n+" .. p:GetAttribute("Reward") .. " coins" else ""),
						3.8
					)
				end
				previous = key
			end
			task.wait(0.1)
		end
	end)
	return ui
end
