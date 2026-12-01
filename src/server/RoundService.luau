local C = require(game.ReplicatedStorage.Shared.GameConfig)
local D = require(script.Parent.DataService)
local Rewards = require(script.Parent.RewardService)
return function(states, place, fx)
	local serial = 0
	local function phase(name, seconds)
		workspace:SetAttribute("Phase", name)
		workspace:SetAttribute("Ends", workspace:GetServerTimeNow() + seconds)
	end
	local function ready()
		local list = {}
		for p, s in states do
			if p.Parent == game.Players and s.ready and not s.frozen then
				table.insert(list, p)
			end
		end
		table.sort(list, function(a, b)
			local x, y = states[a].lastGame, states[b].lastGame
			return if x == y then a.UserId < b.UserId else x < y
		end)
		return list
	end
	while true do
		phase("Waiting", 0)
		for p in states do
			p:SetAttribute("Reward", nil)
		end
		repeat
			task.wait(0.3)
		until #ready() >= C.MinPlayers
		phase("Intermission", C.Intermission)
		local interrupted = false
		for _ = 1, C.Intermission do
			task.wait(1)
			if #ready() < C.MinPlayers then
				interrupted = true
				break
			end
		end
		if interrupted then
			continue
		end
		serial += 1
		local list = ready()
		while #list > C.MaxPlayers do
			table.remove(list)
		end
		for i, p in list do
			states[p].lastGame = serial
			place(p, true, i, #list)
		end
		phase("Countdown", 3.5)
		task.wait(3.5)
		local function survivors()
			local live = {}
			for _, p in list do
				if states[p] and states[p].active then
					table.insert(live, p)
				end
			end
			workspace:SetAttribute("Remaining", #live)
			return live
		end
		local live = survivors()
		if #live < C.MinPlayers then
			for _, p in live do
				place(p, false)
			end
			continue
		end
		for _, p in live do
			states[p].frozen = false
		end
		phase("POP!", C.RoundDuration)
		local deadline = time() + C.RoundDuration
		repeat
			task.wait(0.1)
			live = survivors()
		until #live <= 1 or time() >= deadline
		local winners = Rewards.winners(live, states)
		local names = {}
		local first = 0
		for _, p in list do
			local s = states[p]
			if not s then
				continue
			end
			local won = winners[p] == true
			local d = D.sessions[p].data
			local coins = Rewards.coins(C, s.pops, won)
			d.Coins += coins
			d.Pops += s.pops
			if won then
				d.Wins += 1
				table.insert(names, p.DisplayName)
				if first == 0 then
					first = p.UserId
				end
				fx:FireAllClients("Win", s.bot.PrimaryPart.Position, s.bot.Lid.Color, p.UserId)
			end
			D.sync(p)
			p:SetAttribute("Reward", coins)
			if s.active then
				s.frozen = true
			end
		end
		workspace:SetAttribute("Winner", first)
		workspace:SetAttribute("Result", if #names == 0 then "Draw!" else table.concat(names, " & ") .. " win!")
		phase("Results", 4)
		task.wait(4)
		for _, p in list do
			if states[p] then
				place(p, false)
			end
		end
		workspace:SetAttribute("Winner", 0)
		workspace:SetAttribute("Remaining", 0)
	end
end
