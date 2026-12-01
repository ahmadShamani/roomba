local rewards = require("../src/server/RewardService")
local states = {
	A = { count = 1, pops = 9 },
	B = { count = 2, pops = 2 },
	C = { count = 2, pops = 3 },
	D = {
		count = 2,
		pops = 3,
	},
}
assert(next(rewards.winners({}, states)) == nil)
assert(rewards.winners({ "A" }, states).A)
local first = rewards.winners({ "A", "B" }, states)
assert(first.B and not first.A)
local second = rewards.winners({ "A", "B", "C" }, states)
assert(second.C and not second.B and not second.A)
local tied = rewards.winners({ "D", "B", "C", "A" }, states)
assert(tied.C and tied.D and not tied.A and not tied.B)
local config = { Participation = 8, PopReward = 3, Victory = 20 }
assert(rewards.coins(config, 2, true) == 34)
assert(rewards.coins(config, 2, false) == 14)
print("Passed 7 reward and ranking checks")
