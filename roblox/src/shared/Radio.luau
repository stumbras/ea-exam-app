-- Radio.luau
-- Fake stations. Tracks are public APM catalog audio (any experience may play them).
-- Each station has a fallback if the first track does not load.

local Radio = {}

export type Station = {
	name: string,
	dj: string,
	uri: string,
	fallback: string,
	lines: { string },
}

local stations: { Station } = {
	{
		name = "Upbeat Pop",
		dj = "DJ Nova",
		uri = "rbxassetid://1843404009",
		fallback = "rbxassetid://9047876673",
		lines = {
			"DJ Nova on Upbeat Pop. Turn it up. Your brain just did a little dance.",
			"Why was the song so happy? It passed the quiz.",
			"This one is for fast feet and right answers. Let's go.",
		},
	},
	{
		name = "Game Beats",
		dj = "DJ Bolt",
		uri = "rbxassetid://9047876673",
		fallback = "rbxassetid://1843404009",
		lines = {
			"DJ Bolt, Game Beats. Boss music, but the boss is a math problem.",
			"If this song were a score, it would be extra points.",
			"Bolt here. Keep the streak. The beat is on your side.",
		},
	},
	{
		name = "Retro Arcade",
		dj = "DJ Pixel",
		uri = "rbxassetid://1837879082",
		fallback = "rbxassetid://1843404009",
		lines = {
			"Pixel on Retro Arcade. Insert curiosity. Press start.",
			"High score tip: read the question, then tap.",
			"This track is from the old cabinet in my head. It still works.",
		},
	},
	{
		name = "Chill Study",
		dj = "DJ Mochi",
		uri = "rbxassetid://1848354536",
		fallback = "rbxassetid://1841647093",
		lines = {
			"Mochi on Chill Study. Soft music, sharp thinking.",
			"Take a breath. The next question can wait one second.",
			"Study station rule: water, then wonder.",
		},
	},
	{
		name = "Calm Piano",
		dj = "DJ Luna",
		uri = "rbxassetid://9040016084",
		fallback = "rbxassetid://1837474332",
		lines = {
			"Luna at the piano. Quiet keys, loud ideas.",
			"This song walks. It does not run. You can still win.",
			"Calm Piano. Even the commas are taking a nap.",
		},
	},
}

local volumes = { 0.15, 0.3, 0.5 }

function Radio.count(): number
	return #stations
end

function Radio.wrap(index: number): number
	local n = #stations
	if n < 1 then
		return 1
	end
	local i = index % n
	if i < 1 then
		i += n
	end
	return i
end

function Radio.get(index: number): Station
	return stations[Radio.wrap(index)]
end

function Radio.line(index: number, n: number): string
	local lines = Radio.get(index).lines
	local i = n % #lines
	if i < 1 then
		i += #lines
	end
	return lines[i]
end

function Radio.volumeStep(step: number): number
	local n = #volumes
	local i = step % n
	if i < 1 then
		i += n
	end
	return i
end

function Radio.volume(step: number): number
	return volumes[Radio.volumeStep(step)]
end

return Radio
