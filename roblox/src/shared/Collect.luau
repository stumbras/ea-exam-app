-- Collect.luau (build 93)
-- Pure helper for "find N things" missions (Gold Rush Creek, Dino Dig). No Roblox calls, so
-- tests/collect.luau can check it with lune. Each player can take each item once per round.

local Collect = {}
Collect.__index = Collect

export type Result = { new: boolean, count: number, total: number, done: boolean }

function Collect.new(total: number)
	return setmetatable({ total = total, got = {} :: { [any]: { [number]: boolean } } }, Collect)
end

-- who: any key for the player; id: 1..total
function Collect.take(self, who: any, id: number): Result
	local mine = self.got[who]
	if not mine then
		mine = {}
		self.got[who] = mine
	end
	local fresh = id >= 1 and id <= self.total and not mine[id]
	if fresh then
		mine[id] = true
	end
	local n = 0
	for _ in mine do
		n += 1
	end
	return { new = fresh, count = n, total = self.total, done = fresh and n == self.total }
end

function Collect.count(self, who: any): number
	local n = 0
	for _ in self.got[who] or {} do
		n += 1
	end
	return n
end

-- start over (after finishing, so the mission can be played again)
function Collect.reset(self, who: any)
	self.got[who] = nil
end

return Collect
