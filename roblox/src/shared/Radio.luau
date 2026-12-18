-- Radio.luau
-- Kids radio stations. Music ids are public APM tracks on the Creator Store
-- (any experience may play them). DJ lines are our own jokes. No outside streams.

local Radio = {}

export type Station = {
	name: string,
	dj: string,
	uri: string,
	lines: { string },
}

local stations: { Station } = {
	{
		name = "Sunny",
		dj = "DJ Nova",
		uri = "rbxassetid://1848354536",
		lines = {
			"DJ Nova on Sunny. If your brain was a muscle, that last question was a push-up.",
			"Why did the student bring a ladder? They heard about high scores.",
			"This song is for anyone who drank water today. I see you. I am proud.",
			"Caller says they forgot the homework. We do not do miracles. We do practice.",
			"Nova here. Your brain just asked for a snack. A fact is a snack. You're welcome.",
		},
	},
	{
		name = "Bounce",
		dj = "DJ Bolt",
		uri = "rbxassetid://1837879082",
		lines = {
			"DJ Bolt on Bounce. I tried to dance and the floor asked me to sit down.",
			"What do you call a robot who loves music? A boogie-bot. I will be here all day.",
			"This station is so bouncy the pause button hopped away. We never had one.",
			"Fun fact from Bolt: an octopus has three hearts. I have one, and this joke tired it.",
			"Eyes on the road if you are in the Volt Racer. The song can wait. I cannot.",
		},
	},
	{
		name = "Elevator",
		dj = "DJ Mochi",
		uri = "rbxassetid://1841647093",
		lines = {
			"Mochi here, between floors on purpose. Smoothest song in the building.",
			"Why was the elevator good at music? It had its ups and downs.",
			"Someone pressed every button. That is not a song request, friend.",
			"This track is calm enough to tuck in a thunderstorm. Good night, thunder.",
			"DJ Mochi reminder: you are doing great, and the doors are imaginary.",
		},
	},
}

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
	local station = Radio.get(index)
	local lines = station.lines
	local i = n % #lines
	if i < 1 then
		i += #lines
	end
	return lines[i]
end

return Radio
