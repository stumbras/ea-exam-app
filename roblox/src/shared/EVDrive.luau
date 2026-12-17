-- EVDrive.luau
-- Simple EV Drive city rules.
-- Uses 1 ticket to start (via TicketGate). Score from distance + correct Brain Gates.

local EVDrive = {}

function EVDrive.startScore(): number
	return 0
end

function EVDrive.addDistance(score: number, meters: number): number
	return score + math.floor(meters / 10)
end

function EVDrive.brainGate(score: number, correct: boolean): number
	if correct then
		return score + 50
	end
	return score
end

function EVDrive.final(score: number, ticketsLeft: number): {score: number, tickets: number}
	return { score = score, tickets = ticketsLeft }
end

return EVDrive
