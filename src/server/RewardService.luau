local Reward = {}
function Reward.winners(survivors, states)
	local winners = {}
	local balloons, pops = -1, -1
	for _, player in survivors do
		local s = states[player]
		if s.count > balloons or (s.count == balloons and s.pops > pops) then
			table.clear(winners)
			balloons, pops = s.count, s.pops
		end
		if s.count == balloons and s.pops == pops then
			winners[player] = true
		end
	end
	return winners
end
function Reward.coins(config, pops, won)
	return config.Participation + pops * config.PopReward + (if won then config.Victory else 0)
end
return Reward
