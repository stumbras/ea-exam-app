-- CareerSims.server.luau
-- Interactive career simulations.
-- Hospital, Cyber, Circuit, Business.
-- Each pad starts a short hands-on task.

local Players = game:GetService("Players")
local CareerSims = {}

local function getTickets(plr)
	local d = plr:FindFirstChild("AppData")
	if d then
		local t = d:FindFirstChild("Tickets")
		return t
	end
	return nil
end

function CareerSims.hospital(plr)
	plr:SetAttribute("Sim", "hospital")
	plr:SetAttribute("Coach", "Patient has a fever. Give medicine or rest?")
	-- Simple choice
	plr:SetAttribute("SimChoice", "medicine")
end

function CareerSims.cyber(plr)
	plr:SetAttribute("Sim", "cyber")
	plr:SetAttribute("Coach", "Email says 'Free iPhone! Click here'. Is it a scam?")
	plr:SetAttribute("SimChoice", "scam")
end

function CareerSims.circuit(plr)
	plr:SetAttribute("Sim", "circuit")
	plr:SetAttribute("Coach", "Connect the battery to the bulb. Step on the wire pad.")
end

function CareerSims.business(plr)
	plr:SetAttribute("Sim", "business")
	plr:SetAttribute("Coach", "Lemonade stand. Sell cups to earn cash.")
	local cash = plr:GetAttribute("BizCash") or 20
	plr:SetAttribute("BizCash", cash + 5)
end

function CareerSims.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "CareerSims"
	zone.Parent = parent

	local sims = {
		{ id = "hospital", pos = Vector3.new(-40, 1.5, 74), fn = CareerSims.hospital },
		{ id = "cyber", pos = Vector3.new(-24, 1.5, 74), fn = CareerSims.cyber },
		{ id = "circuit", pos = Vector3.new(-8, 1.5, 74), fn = CareerSims.circuit },
		{ id = "business", pos = Vector3.new(8, 1.5, 74), fn = CareerSims.business },
	}

	for _, sim in sims do
		local pad = Instance.new("Part")
		pad.Name = "Sim_" .. sim.id
		pad.Size = Vector3.new(6, 1, 6)
		pad.Position = sim.pos
		pad.Anchored = true
		pad.Color = Color3.fromRGB(80, 140, 220)
		pad.Material = Enum.Material.Neon
		pad.Parent = zone

		local last = {}
		pad.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			-- Touched fires many times per step: one sim (and one ticket) per 10s per player.
			if plr and not (last[plr] and os.clock() - last[plr] < 10) then
				last[plr] = os.clock()
				sim.fn(plr)
				local tickets = getTickets(plr)
				if tickets then
					tickets.Value += 1
				end
			end
		end)
	end

	return zone
end

CareerSims.build(workspace)

return CareerSims
