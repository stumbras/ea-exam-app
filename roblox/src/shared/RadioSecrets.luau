-- RadioSecrets.luau (build 25)
-- Radio announcements that are real: the DJ names a place, and players who hear it and get there
-- in time earn tickets and a cool unlock. Pure rules here; the server script does the rest.

local RadioSecrets = {}

export type Secret = {
	id: string,
	text: string, -- what the DJ says
	x: number,
	z: number,
	radius: number,
	tickets: number,
	unlock: string, -- cosmetic unlocked for this visit
	unlockName: string,
}

local list: { Secret } = {
	{ id = "arena", text = "SECRET: The Fight Arena floor is handing out gold trails. Be standing on it in 90 seconds.", x = 0, z = 150, radius = 22, tickets = 3, unlock = "GoldTrail", unlockName = "Gold Trail" },
	{ id = "space", text = "SECRET: Mission control says the first explorers at the rocket get star sparkles. 90 seconds.", x = 120, z = 80, radius = 18, tickets = 3, unlock = "StarSparkles", unlockName = "Star Sparkles" },
	{ id = "world", text = "SECRET: World Explorer map, right now. Stand on the blue floor for a neon glow. 90 seconds.", x = 0, z = -85, radius = 26, tickets = 3, unlock = "NeonGlow", unlockName = "Neon Glow" },
	{ id = "charge", text = "SECRET: Free energy at the Volt Drive charge pad. Get there in 90 seconds for a lightning trail.", x = -160, z = 20, radius = 12, tickets = 4, unlock = "LightningTrail", unlockName = "Lightning Trail" },
	{ id = "park", text = "SECRET: Picnic in the City park. Everyone who shows up in 90 seconds gets a rainbow trail.", x = -55, z = 112, radius = 14, tickets = 3, unlock = "RainbowTrail", unlockName = "Rainbow Trail" },
	{ id = "tower", text = "SECRET: Word Tower is glowing. Touch the bottom floor in 90 seconds for speedy shoes.", x = 60, z = 100, radius = 12, tickets = 3, unlock = "SpeedyShoes", unlockName = "Speedy Shoes" },
	{ id = "track", text = "SECRET: The Math Arena start line is giving out high jumps. 90 seconds. Go go go.", x = 80, z = -30, radius = 12, tickets = 3, unlock = "HighJump", unlockName = "High Jump" },
}

RadioSecrets.WINDOW = 90 -- seconds a secret stays open
RadioSecrets.EVERY = 240 -- seconds between secrets

function RadioSecrets.count(): number
	return #list
end

function RadioSecrets.get(n: number): Secret
	local i = n % #list
	if i < 1 then
		i += #list
	end
	return list[i]
end

-- True when a player standing at (x, z) is inside the secret's spot.
function RadioSecrets.inRange(secret: Secret, x: number, z: number): boolean
	local dx, dz = x - secret.x, z - secret.z
	return dx * dx + dz * dz <= secret.radius * secret.radius
end

-- True while the secret that opened at `openedAt` can still be claimed.
function RadioSecrets.open(openedAt: number, now: number): boolean
	return now >= openedAt and now - openedAt <= RadioSecrets.WINDOW
end

return RadioSecrets
