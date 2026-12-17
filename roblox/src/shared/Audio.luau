-- Audio.luau
-- Sound and music asset map for Becoming Genius on Roblox.
-- 0 = not uploaded yet (play is skipped). Replace with real rbxassetid after Linas uploads.

local Audio = {
	portal = 0,
	correct = 0,
	wrong = 0,
	levelup = 0,
	click = 0,
	theme = 0,
}

function Audio.get(name: string): number
	return (Audio :: any)[name] or 0
end

return Audio
