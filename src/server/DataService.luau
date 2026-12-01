local DSS = game:GetService("DataStoreService")
local catalog = require(game.ReplicatedStorage.Shared.CosmeticConfig)
local weapons = require(game.ReplicatedStorage.Shared.WeaponConfig)
local D = { sessions = {} }
local Http = game:GetService("HttpService")
local ok, store = pcall(function()
	return DSS:GetDataStore("RoomBaProfiles_v1")
end)
local defaults = { Skin = "Mint", Balloon = "Coral", Finish = "Cream", Trail = "Aqua", Dance = "Hop" }
local function normalize(raw)
	raw = if type(raw) == "table" then raw else {}
	local d = { version = 1, owned = {}, equipped = {}, weapon = if weapons[raw.weapon] then raw.weapon else "Needle" }
	for _, key in { "Coins", "Wins", "Pops" } do
		d[key] = if type(raw[key]) == "number" then math.max(0, math.floor(raw[key])) else 0
	end
	for group, items in catalog do
		for name, item in items do
			d.owned[name] = item[1] == 0 or (type(raw.owned) == "table" and raw.owned[name] == true)
		end
		local saved = type(raw.equipped) == "table" and raw.equipped[group]
		d.equipped[group] = if items[saved] and d.owned[saved] then saved else defaults[group]
	end
	return d
end
local function retry(fn)
	for i = 1, 3 do
		local success, value = pcall(fn)
		if success then
			return true, value
		end
		if i < 3 then
			task.wait(i)
		end
	end
	return false, nil
end
function D.sync(p)
	local d = D.sessions[p].data
	for _, key in { "Coins", "Wins", "Pops" } do
		p:SetAttribute(key, d[key])
		local stat = p.leaderstats:FindFirstChild(key)
		if stat then
			stat.Value = d[key]
		end
	end
	for group, name in d.equipped do
		p:SetAttribute(group, name)
	end
	for name, owned in d.owned do
		p:SetAttribute("Own" .. name, owned)
	end
	p:SetAttribute("Weapon", d.weapon)
end
function D.prepare(p)
	D.sessions[p] = { data = normalize(nil), writable = false }
	local board = Instance.new("Folder", p)
	board.Name = "leaderstats"
	for _, key in { "Wins", "Pops" } do
		Instance.new("IntValue", board).Name = key
	end
	D.sync(p)
end
function D.load(p)
	local pending = D.sessions[p]
	local token = Http:GenerateGUID(false)
	local saved, raw = false, nil
	if ok then
		saved, raw = retry(function()
			return store:UpdateAsync(tostring(p.UserId), function(old)
				if
					old
					and (
						(old.version or 1) > 1 or (old.lock and old.lock ~= token and (old.untilTime or 0) > os.time())
					)
				then
					return nil
				end
				local d = normalize(old)
				d.lock, d.untilTime = token, os.time() + 180
				return d
			end)
		end)
	end
	local session = { token = token, data = normalize(raw), writable = saved and raw ~= nil }
	local departed = D.sessions[p] ~= pending or p.Parent ~= game.Players
	D.sessions[p] = session
	if departed then
		D.close(p)
		return false
	end
	p:SetAttribute("SessionOnly", not session.writable)

	D.sync(p)
	return true
end
function D.save(p, closing)
	local s = D.sessions[p]
	if not s or not s.writable then
		return
	end
	while s.busy do
		task.wait()
	end
	if D.sessions[p] ~= s then
		return
	end
	s.busy = true
	local copy = normalize(s.data)
	if not closing then
		copy.lock, copy.untilTime = s.token, os.time() + 180
	end
	local success, result = retry(function()
		return store:UpdateAsync(tostring(p.UserId), function(old)
			if old and old.lock == s.token then
				return copy
			end
			return nil
		end)
	end)
	if success and not result then
		s.writable = false
	end
	if p.Parent then
		p:SetAttribute("SessionOnly", not success or not s.writable)
	end
	s.busy = false
end
function D.close(p)
	D.save(p, true)
	D.sessions[p] = nil
end
function D.select(p, group, name)
	local s = D.sessions[p]
	if not s then
		return false
	end
	local d = s.data
	if group == "Weapon" and weapons[name] then
		d.weapon = name
	elseif catalog[group] and catalog[group][name] then
		local cost = catalog[group][name][1]
		if not d.owned[name] then
			if d.Coins < cost then
				return false
			end
			d.Coins -= cost
			d.owned[name] = true
		end
		d.equipped[group] = name
	else
		return false
	end
	D.sync(p)
	return true
end
return D
