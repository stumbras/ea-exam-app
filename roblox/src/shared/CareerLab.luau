-- CareerLab.luau
-- One short question per career. The server checks the answer.

local CareerLab = {}

export type Job = {
	id: string,
	title: string,
	prompt: string,
	choices: { string },
	answer: string,
}

local jobs: { Job } = {
	{
		id = "doctor",
		title = "Career Lab: Hospital",
		prompt = "A friend feels hot and tired. What should you do?",
		choices = { "Let them rest and tell a grown-up", "Tell them to run faster", "Ignore it" },
		answer = "Let them rest and tell a grown-up",
	},
	{
		id = "cyber",
		title = "Career Lab: Cyber",
		prompt = "A message says you won a prize and should click right now. What do you do?",
		choices = { "Don't click. Ask a grown-up.", "Click as fast as you can", "Send your password" },
		answer = "Don't click. Ask a grown-up.",
	},
	{
		id = "lawyer",
		title = "Career Lab: Court",
		prompt = "In a fair trial, a person starts out as…",
		choices = { "Innocent until proven guilty", "Guilty already", "Judged by their shoes" },
		answer = "Innocent until proven guilty",
	},
	{
		id = "business",
		title = "Career Lab: Lemonade",
		prompt = "You sell $10 of lemonade and spend $4 on cups. What is the profit?",
		choices = { "$6", "$14", "$10" },
		answer = "$6",
	},
	{
		id = "engineer",
		title = "Career Lab: Bridges",
		prompt = "Which shape keeps a bridge from wobbling?",
		choices = { "A triangle", "A loose string", "A puddle" },
		answer = "A triangle",
	},
	{
		id = "computer",
		title = "Career Lab: Computers",
		prompt = "Which password is strongest?",
		choices = { "a long silly phrase", "1234", "password" },
		answer = "a long silly phrase",
	},
}

function CareerLab.all(): { Job }
	return jobs
end

function CareerLab.get(id: string): Job?
	for _, job in jobs do
		if job.id == id then
			return job
		end
	end
	return nil
end

function CareerLab.grade(id: string, choice: string): boolean?
	local job = CareerLab.get(id)
	if not job then
		return nil
	end
	return choice == job.answer
end

return CareerLab
