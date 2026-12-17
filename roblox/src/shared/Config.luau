-- Becoming Genius on Roblox: shared settings. Same rules as the web app: learning first, games are the reward.
return {
	Subjects = {
		{ key = "sci", name = "Science Lab", color = Color3.fromRGB(34, 197, 94) },
		{ key = "code", name = "Computer Academy", color = Color3.fromRGB(59, 130, 246) },
		{ key = "eng", name = "Word Tower", color = Color3.fromRGB(236, 72, 153) },
		{ key = "geo", name = "World Explorer", color = Color3.fromRGB(245, 158, 11) },
	},
	QuestionsPerRound = 5,
	XpPerCorrect = 10,
	CoinsPerRound = 5,
	-- tier = 1 + floor(level / 4), capped at the bank's top tier; past the top tier rounds mix the hardest questions
	LevelsPerTier = 4,
}
