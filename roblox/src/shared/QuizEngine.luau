--!strict
-- Becoming Genius quiz engine (pure Luau: no Roblox services, so it runs in Lune tests and in game).
-- Same rules as the web app: tiers 1-5 from the bank, plus endless levels so a finished topic never repeats.
local QuizEngine = {}

export type Question = { q: string, choices: { string }, answer: string, fact: string, tier: number }
export type Row = { any }

QuizEngine.QUESTIONS_PER_ROUND = 5
QuizEngine.PASS = 4 -- right answers needed to level up
QuizEngine.LEVELS_PER_TIER = 4

local function shuffle<T>(t: { T }, rng: () -> number): { T }
	for i = #t, 2, -1 do
		local j = math.floor(rng() * i) + 1
		t[i], t[j] = t[j], t[i]
	end
	return t
end

local function topTier(rows: { Row }): number
	local t = 1
	for _, r in rows do
		if (r[1] :: number) > t then
			t = r[1]
		end
	end
	return t
end

-- Level 0.. -> tier. Past the top tier the player is in "mastery": hardest tiers mixed, plus a time limit.
function QuizEngine.tierFor(rows: { Row }, level: number): (number, boolean)
	local top = topTier(rows)
	local tier = 1 + math.floor(level / QuizEngine.LEVELS_PER_TIER)
	if tier > top then return top, true end
	return tier, false
end

-- Seconds per question: none before mastery; then it shrinks every level, never below 8.
function QuizEngine.timeLimit(rows: { Row }, level: number): number?
	local _, mastery = QuizEngine.tierFor(rows, level)
	if not mastery then return nil end
	local over = level - topTier(rows) * QuizEngine.LEVELS_PER_TIER
	return math.max(8, 30 - over * 2)
end

local function toQuestion(r: Row, rng: () -> number): Question
	return {
		q = r[2], answer = r[3], fact = r[7] or "", tier = r[1],
		choices = shuffle({ r[3], r[4], r[5], r[6] }, rng),
	}
end

-- Endless math: difficulty grows with level forever (bigger numbers, more steps, then order of operations).
function QuizEngine.mathQuestion(level: number, rng: () -> number): Question
	local function int(a: number, b: number): number
		return a + math.floor(rng() * (b - a + 1))
	end
	local tier = 1 + math.floor(level / 3)
	local q: string, ans: number
	local kind = int(1, math.min(5, 1 + math.floor(tier / 2)))
	local hi = math.min(10 ^ math.min(6, 1 + math.floor(tier / 2)), 10 * tier * tier)
	if kind == 1 then
		local a, b = int(1, hi), int(1, hi)
		q, ans = string.format("%d + %d = ?", a, b), a + b
	elseif kind == 2 then
		local a, b = int(1, hi), int(1, hi)
		if b > a then
			a, b = b, a
		end
		q, ans = string.format("%d - %d = ?", a, b), a - b
	elseif kind == 3 then
		local m = math.min(12 + tier, 99)
		local a, b = int(2, m), int(2, m)
		q, ans = string.format("%d × %d = ?", a, b), a * b
	elseif kind == 4 then
		local m = math.min(12 + tier, 99)
		local b, c = int(2, m), int(2, m)
		q, ans = string.format("%d ÷ %d = ?", b * c, b), c
	else
		local a, b, c = int(2, 9 + tier), int(2, 9 + tier), int(2, 9 + tier)
		q, ans = string.format("%d + %d × %d = ?", a, b, c), a + b * c
	end
	local set, choices = { [ans] = true }, { tostring(ans) }
	while #choices < 4 do
		local d = ans + int(-10, 10) * (rng() < 0.5 and 1 or math.max(1, math.floor(math.abs(ans) / 20)))
		if d >= 0 and not set[d] then
			set[d] = true
			table.insert(choices, tostring(d))
		end
	end
	local fact = kind == 5 and "Multiply before you add: that's the order of operations." or ""
	return { q = q, answer = tostring(ans), fact = fact, tier = tier, choices = shuffle(choices, rng) }
end

-- Pick a round. `recent` holds question texts already seen (skipped while fresh ones remain).
function QuizEngine.pickRound(rows: { Row }?, subject: string, level: number, rng: () -> number, recent: { [string]: boolean }?): { Question }
	local out: { Question } = {}
	if subject == "math" or not rows then
		for _ = 1, QuizEngine.QUESTIONS_PER_ROUND do
			table.insert(out, QuizEngine.mathQuestion(level, rng))
		end
		return out
	end
	local tier, mastery = QuizEngine.tierFor(rows, level)
	local pool, used = {}, recent or {}
	for _, r in rows do
		local t = r[1] :: number
		local ok = if mastery then t >= tier - 1 else (t == tier or t == tier - 1)
		if ok and not used[r[2]] then
			table.insert(pool, r)
		end
	end
	if #pool < QuizEngine.QUESTIONS_PER_ROUND then -- everything seen: allow repeats from this tier band
		pool = {}
		for _, r in rows do
			local t = r[1] :: number
			if t >= tier - 1 and t <= tier then
				table.insert(pool, r)
			end
		end
	end
	shuffle(pool, rng)
	for i = 1, math.min(QuizEngine.QUESTIONS_PER_ROUND, #pool) do
		table.insert(out, toQuestion(pool[i], rng))
	end
	return out
end

function QuizEngine.passed(right: number): boolean
	return right >= QuizEngine.PASS
end

return QuizEngine
