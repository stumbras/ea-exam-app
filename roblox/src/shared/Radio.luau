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
			"Nova with the arena report: three robots are warming up in Brain Battle. They look nervous.",
			"Time check: it is exactly right now. Perfect time for one more question.",
			"Shout-out to whoever just got three right in a row. Mega beam energy.",
			"If you can hear this, you are officially the coolest person on the island.",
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
			"Bolt with a pro tip: right answers hit harder than wrong ones. Science.",
			"Arena update: Atlas the robot says he is unbeatable. Atlas has been beaten.",
			"Time check: game o'clock. Same as always.",
			"This beat was made for charging lanes and brave answers.",
		},
	},
	-- build 120 (owner: "add techno radio station"): APM catalog techno (Kosinus, TEK DANCE; Soho, RETRO GROOVES)
	{
		name = "Techno Drive",
		dj = "DJ Volt",
		uri = "rbxassetid://1839246774",
		fallback = "rbxassetid://1845397575",
		lines = {
			"DJ Volt on Techno Drive. Four beats to the bar, foot off the brake.",
			"Techno was born in Detroit in the 1980s. Machines making music: very genius.",
			"Volt here. A drum machine counts beats perfectly. Can you count with it? One, two, three, four.",
			"Most techno runs at about 120 to 150 beats per minute. Your heart at rest: about 70 to 100.",
			"Drive safe, drift smart, and keep the bass low near the library.",
			"Time check: beat o'clock. The robots are dancing in the arcade.",
			"Synthesizers make sound from electricity: waves you can shape like clay.",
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
			"Pixel here. Back in my day a mega beam cost one coin. Now it costs three right answers.",
			"Arcade rule number one: the scoreboard never lies.",
			"Time check: eight bits past level two.",
			"Player one, you are doing great. Player two is a robot.",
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
			"Mochi says: one question at a time. Even robots do it that way.",
			"Gentle reminder: wrong answers are just right answers that are still loading.",
			"Time check: a calm minute. Use it well.",
			"Soft beats for strong brains. You are both.",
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
			"Luna here. The arena is loud. This station is not. Welcome.",
			"A slow song for a fast thinker.",
			"Time check: almost peaceful.",
			"Tonight on Calm Piano: you, breathing, and one good idea.",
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

-- Radio breaks shared by every station (build 24): silly commercials for things on the island,
-- true fun facts, and lame jokes. Like real radio, but nothing is for sale.
local breaks: { string } = {
	"AD: Tired of walking? Try the Volt Drive. Zero gas. Zero noise. One hundred percent vroom. Quietly.",
	"FACT: An octopus has three hearts. Two pump blood to the gills and one to the rest of the body.",
	"JOKE: Why did the math book look sad? It had too many problems.",
	"AD: Genius Academy plaza. Now with paths! Walk on stone like a fancy person.",
	"FACT: Light from the Sun takes about 8 minutes to reach Earth.",
	"JOKE: What do you call a sleeping dinosaur? A dino-snore.",
	"AD: Sky Pilot Airlines. We board in groups. Group one is you. There are no other groups.",
	"FACT: Bananas are berries. Strawberries are not. Science is wild.",
	"JOKE: Why can you never trust an atom? They make up everything.",
	"AD: Brain Battle Arena. Bring your brain. Helmets not needed. Answers are.",
	"FACT: A bolt of lightning is hotter than the surface of the Sun.",
	"JOKE: What did zero say to eight? Nice belt.",
	"AD: Daily Chest. It is a chest. It is daily. Open it. That is the whole ad.",
	"FACT: Sound travels faster in water than in air.",
	"JOKE: Why did the robot go on vacation? To recharge its batteries.",
	"AD: Word Tower. Every right answer is a new floor. Elevators sold never.",
	"FACT: Sharks have been around longer than trees.",
	"JOKE: What is a computer's favorite snack? Microchips.",
	"AD: Space Explorer rockets. Now leaving for the Moon. Please keep your arms inside the gravity.",
	"FACT: Your heart beats about 100,000 times every day.",
	"JOKE: Why was six afraid of seven? Because seven eight nine.",
	"AD: Circuit Lab. Connect the wires. Light the bulb. Feel like a genius. Results typical.",
	"FACT: Saturn is less dense than water. In a big enough bathtub, it would float.",
	"JOKE: How does the Moon cut its hair? Eclipse it.",
	"AD: Reward Theater. Two tickets. Ten reels. Popcorn not included because it does not exist here.",
	"FACT: A group of flamingos is called a flamboyance.",
	"JOKE: What do you call a fish with no eyes? A fsh.",
	"WEATHER: Genius Island today. Sunny, with a one hundred percent chance of learning.",
	"TRAFFIC: Heavy brain traffic near the Math Arena. Expect delays of zero seconds if you know your times tables.",
	"FACT: Honey never spoils. Jars found in ancient tombs were still good to eat.",
	-- Inside jokes: only people who play here get them.
	"INSIDE: Bolt is still learning to dance. Please stop asking. He is trying his best.",
	"INSIDE: Mochi has been banned from the cooking show. Again. The vacuum knows why.",
	"INSIDE: Lost and found has one cookie. Zuri says it was not her. The court will decide.",
	"INSIDE: To the player who drove a car into the Fight Arena: the bots were impressed.",
	"INSIDE: DJ Pixel has never missed a beat. DJ Bolt has missed several. We love them both.",
	"INSIDE: Reminder. The gold arrow is not lost. It is thinking.",
	"INSIDE: Whoever keeps landing the plane on the Math Arena track, the runway is the grey one.",
	-- Genius facts: harder ones, all true.
	"GENIUS: There are more ways to shuffle a deck of 52 cards than there are atoms on Earth.",
	"GENIUS: Chess has more possible games than there are atoms in the universe we can see.",
	"GENIUS: A teaspoon of a neutron star would weigh billions of tons on Earth.",
	"GENIUS: Zero was written as a number in India more than 1,500 years ago. Math was never the same.",
	"GENIUS: Computers count in binary. Just ones and zeros. This whole island is made of them.",
	"GENIUS: The Moon moves away from Earth about 3.8 centimeters every year.",
	"GENIUS: Electric motors are over 85 percent efficient. Gas engines waste most of their fuel as heat.",
	"ARENA: Brain Battle is open. Three robots, four podiums, one winner. Tap Battle and bring your brain.",
	"ARENA: Coach says three right answers in a row fire a mega beam. Coach also says drink water.",
	"ARENA: Pixel the robot lost again and blames the lighting. The lighting is fine, Pixel.",
	"ARENA: First place wins 5 tickets. Second wins 3. Everyone who finishes wins something.",
	"TIME: At the tone it will be time to answer a question. Beep. That was the tone.",
	"TIME: Traffic and time together: the road is clear and the time is now.",
	"NEWS: Local robot Nova says she studied all night. She is a robot. She does not sleep.",
	"NEWS: Scientists on the island confirm that reading the question first really does help.",
	"FACT: A day on Venus is longer than its year. It spins that slowly.",
	"FACT: Bananas are berries. Strawberries are not. Botany is strange.",
	"FACT: Honey can last for thousands of years without spoiling.",
	"GENIUS: Sound travels about four times faster in water than in air.",
	"GENIUS: Your brain uses about a fifth of your body's energy, even when you rest.",
	"JOKE: Why did the robot go back to school? Its skills were getting rusty.",
	"JOKE: What is a pilot's favorite kind of math? Plane geometry.",
	"AD: Podium polish! Makes your podium shine so the brain beams look extra good. Not for sale anywhere.",
}

function Radio.breakCount(): number
	return #breaks
end

function Radio.breakLine(n: number): string
	local i = n % #breaks
	if i < 1 then
		i += #breaks
	end
	return breaks[i]
end

-- Odd turns: the station's own DJ line. Even turns: a shared break (ad, fact, joke, weather).
function Radio.line(index: number, n: number): string
	if n % 2 == 0 then
		return Radio.breakLine((n // 2) + index * 7)
	end
	local lines = Radio.get(index).lines
	local k = (n + 1) // 2
	local i = k % #lines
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
