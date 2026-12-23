-- Shorts.luau
-- Genius Shorts you can play inside Roblox: three facts, then a check.
-- No outside video links.

local Shorts = {}

export type Short = {
	id: string,
	emoji: string,
	title: string,
	facts: { string },
	question: string,
	choices: { string },
	answer: string,
}

local list: { Short } = {
	{
		id = "venus",
		emoji = "🪐",
		title = "Venus breaks the rules",
		facts = { "One Venus day is 243 Earth days.", "One Venus year is 225 Earth days.", "On Venus, the Sun rises in the west." },
		question = "On Venus, which is longer?",
		choices = { "A day", "A year", "They are equal" },
		answer = "A day",
	},
	{
		id = "bones",
		emoji = "🦴",
		title = "Your amazing skeleton",
		facts = { "Babies have about 300 bones.", "Some bones join as you grow.", "Adults have 206 bones." },
		question = "How many bones does an adult have?",
		choices = { "206", "300", "50" },
		answer = "206",
	},
	{
		id = "ice",
		emoji = "🧊",
		title = "Why ice floats",
		facts = { "Water spreads out when it freezes.", "Ice is less dense than liquid water.", "Fish can stay safe in the water below." },
		question = "Why does ice float on water?",
		choices = { "Ice is less dense than liquid water", "Ice is only air bubbles", "Cold things always float" },
		answer = "Ice is less dense than liquid water",
	},
	{
		id = "sky",
		emoji = "🌤️",
		title = "Why the sky is blue",
		facts = { "Sunlight is made of many colors.", "Air scatters blue light the most.", "That blue light comes from every direction." },
		question = "Why is the sky blue?",
		choices = { "Air scatters blue light the most", "The ocean paints it", "Space is blue" },
		answer = "Air scatters blue light the most",
	},
	{
		id = "prime",
		emoji = "🔢",
		title = "Prime numbers",
		facts = { "A prime number divides evenly only by 1 and itself.", "2 is the only even prime.", "9 is 3 times 3, so it is not prime." },
		question = "Which of these is a prime number?",
		choices = { "7", "9", "15" },
		answer = "7",
	},
	{
		id = "soap",
		emoji = "🧼",
		title = "Why soap beats germs",
		facts = { "Germs hide in oil on your skin.", "Soap grabs oil and water.", "Scrub for 20 seconds." },
		question = "How long should you scrub with soap?",
		choices = { "At least 20 seconds", "1 second", "5 minutes" },
		answer = "At least 20 seconds",
	},
}

function Shorts.all(): { Short }
	return list
end

function Shorts.get(id: string): Short?
	for _, short in list do
		if short.id == id then
			return short
		end
	end
	return nil
end

-- One fact at a time. The check comes only after the last fact.
function Shorts.page(id: string, step: number): { [string]: any }?
	local short = Shorts.get(id)
	if not short then
		return nil
	end
	local total = #short.facts
	if step < 1 then
		step = 1
	end
	if step > total then
		return { kind = "check", id = id }
	end
	local last = step == total
	return {
		kind = "fact",
		id = id,
		step = step,
		total = total,
		title = short.emoji .. " " .. short.title .. "  ·  " .. tostring(step) .. "/" .. tostring(total),
		body = short.facts[step],
		button = if last then "Quick check" else "Next fact",
		action = if last then "shortq:" .. id else "short:" .. id .. ":" .. tostring(step + 1),
	}
end

function Shorts.grade(id: string, choice: string): boolean?
	local short = Shorts.get(id)
	if not short then
		return nil
	end
	return choice == short.answer
end

return Shorts
