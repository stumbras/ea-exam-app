-- CareerPaths.server.luau
-- Career Labs from the app: Doctor, Cyber, Lawyer, Business, Engineer, Computer Lab.
-- All parts must be used. Progression requires visiting each path.
-- Ties into the main learning loop.

local Players = game:GetService("Players")
local CareerPaths = {}

local CAREERS = {
	{ id = "doctor", name = "Genius Hospital", emoji = "🏥", tip = "Help patients. Learn the body." },
	{ id = "cyber", name = "Cyber Inbox", emoji = "🛡️", tip = "Catch scams and build strong passwords." },
	{ id = "lawyer", name = "Courtroom", emoji = "⚖️", tip = "Look at evidence and make a verdict." },
	{ id = "business", name = "Business Boss", emoji = "💼", tip = "Run a stand and read the profit." },
	{ id = "engineer", name = "Circuit Lab", emoji = "💡", tip = "Wire circuits until the bulb lights." },
	{ id = "computer", name = "Computer Lab", emoji = "💻", tip = "Practice typing, files, and safe computing." },
}

local function getVisited(plr)
	local d = plr:FindFirstChild("AppData")
	if not d then
		d = Instance.new("Folder")
		d.Name = "AppData"
		d.Parent = plr
	end
	local v = d:FindFirstChild("VisitedCareers")
	if not v then
		v = Instance.new("Folder")
		v.Name = "VisitedCareers"
		v.Parent = d
	end
	return v
end

function CareerPaths.markVisited(plr, id)
	local folder = getVisited(plr)
	if not folder:FindFirstChild(id) then
		local s = Instance.new("StringValue")
		s.Name = id
		s.Parent = folder
		plr:SetAttribute("CareerVisited", id)
		local count = #folder:GetChildren()
		if count >= #CAREERS then
			plr:SetAttribute("Coach", "You tried every career path. Great explorer!")
		else
			plr:SetAttribute("Coach", "Career done. " .. (#CAREERS - count) .. " more to try.")
		end
	end
end

function CareerPaths.build(parent)
	local zone = Instance.new("Folder")
	zone.Name = "CareerPaths"
	zone.Parent = parent

	for i, career in CAREERS do
		local pad = Instance.new("Part")
		pad.Name = "Career_" .. career.id
		pad.Size = Vector3.new(8, 1, 8)
		pad.Position = Vector3.new(-40 + (i - 1) * 16, 1.5, 60)
		pad.Anchored = true
		pad.Color = Color3.fromRGB(60, 100, 180)
		pad.Material = Enum.Material.Neon
		pad.Parent = zone

		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(120, 50)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.Parent = pad
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = career.emoji .. " " .. career.name
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Parent = gui

		pad.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			if plr then
				CareerPaths.markVisited(plr, career.id)
				plr:SetAttribute("Coach", career.tip)
			end
		end)
	end

	-- Progress board
	local board = Instance.new("Part")
	board.Name = "CareerBoard"
	board.Size = Vector3.new(12, 6, 1)
	board.Position = Vector3.new(0, 4, 50)
	board.Anchored = true
	board.Color = Color3.fromRGB(20, 30, 60)
	board.Parent = zone

	local sg = Instance.new("SurfaceGui")
	sg.Parent = board
	local title = Instance.new("TextLabel")
	title.Parent = sg
	title.Size = UDim2.new(1, 0, 0.3, 0)
	title.BackgroundTransparency = 1
	title.Text = "Career Paths"
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.TextColor3 = Color3.fromRGB(250, 204, 21)

	local body = Instance.new("TextLabel")
	body.Parent = sg
	body.Size = UDim2.new(1, 0, 0.7, 0)
	body.Position = UDim2.new(0, 0, 0.3, 0)
	body.BackgroundTransparency = 1
	body.Text = "Try every path.\nDoctor · Cyber · Lawyer\nBusiness · Engineer · Computer"
	body.TextScaled = true
	body.Font = Enum.Font.Gotham
	body.TextColor3 = Color3.new(1, 1, 1)

	return zone
end

CareerPaths.build(workspace)

return CareerPaths
