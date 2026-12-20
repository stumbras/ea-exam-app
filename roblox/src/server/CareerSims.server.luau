-- CareerSims.server.luau
-- Interactive career simulations.
-- Hospital, Cyber, Circuit, Business.
-- Each pad starts a short hands-on task.

local CareerSims = {}

function CareerSims.hospital(plr)
	plr:SetAttribute("Sim", "hospital")
	plr:SetAttribute("Coach", "Patient has a fever. Give medicine or rest?")
	-- Simple choice
	plr:SetAttribute("SimChoice", "medicine")
end

function CareerSims.cyber(plr)
	plr:SetAttribute("Sim", "cyber")
	plr:SetAttribute("Coach", "A message says you won a prize. Is it a scam?")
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
		-- Build 59: each pad is on the floor inside its building in Genius Town (walk in the door).
		{ id = "hospital", pos = Vector3.new(-26, 1.75, 125.5) },
		{ id = "cyber", pos = Vector3.new(-12.5, 1.75, 125.5) },
		{ id = "circuit", pos = Vector3.new(12.5, 1.75, 125.5) },
		{ id = "business", pos = Vector3.new(26, 1.75, 125.5) },
	}

	for _, sim in sims do
		local pad = Instance.new("Part")
		pad.Name = "Sim_" .. sim.id
		pad.Size = Vector3.new(5, 1, 5)
		pad.Position = sim.pos
		pad.Anchored = true
		pad.Color = Color3.fromRGB(80, 140, 220)
		pad.Material = Enum.Material.Neon
		pad.Parent = zone

		local action = if sim.id == "hospital" then "doctor" elseif sim.id == "circuit" then "engineer" else sim.id
		pad:SetAttribute("ScreenButton", "Start " .. sim.id)
		pad:SetAttribute("ScreenAction", "career:" .. action)
	end

	return zone
end

CareerSims.build(workspace)

return CareerSims
