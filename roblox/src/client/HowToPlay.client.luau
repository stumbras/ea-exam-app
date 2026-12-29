-- HowToPlay.client.luau (build 77)
-- Tomas was confused about how to play (owner, Dec 20). A HELP button, always on screen, opens one
-- simple page: what to do first, how to drive, what the rings and gems are, how to go inside
-- places. The page opens by itself the first time you join. Short lines, big text, no scrolling
-- needed on a phone held sideways.

local Players = game:GetService("Players")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "HowToPlay"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local GOLD = Color3.fromRGB(250, 204, 21)
local NAVY = Color3.fromRGB(20, 20, 40)
local WHITE = Color3.new(1, 1, 1)

local function round(parent: Instance, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

-- The button: under the Study button on the left
local open = Instance.new("TextButton")
open.Name = "HelpButton"
open.Position = UDim2.fromOffset(12, 196)
open.Size = UDim2.fromOffset(92, 32)
open.BackgroundColor3 = WHITE
open.Font = Enum.Font.FredokaOne
open.TextSize = 18
open.TextColor3 = NAVY
open.Text = "❓ Help"
open.Parent = gui
round(open, 10)

local page = Instance.new("Frame")
page.Name = "Page"
page.AnchorPoint = Vector2.new(0.5, 0.5)
page.Position = UDim2.fromScale(0.5, 0.5)
page.Size = UDim2.fromScale(0.86, 0.86)
page.BackgroundColor3 = NAVY
page.BackgroundTransparency = 0.04
page.Visible = false
page.Parent = gui
round(page, 16)
local stroke = Instance.new("UIStroke")
stroke.Color = GOLD
stroke.Thickness = 3
stroke.Parent = page

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0.12, 0)
title.Position = UDim2.new(0, 12, 0.02, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.FredokaOne
title.TextScaled = true
title.TextColor3 = GOLD
title.Text = "HOW TO PLAY"
title.Parent = page

local LINES = {
	{ "📱", "TAP 📱 MISSIONS (top right) and pick a place. Follow the glowing GPS line and its arrows. The minimap shows everything." },
	{ "🚗", "GET A CAR at the Car Park and tap Drive. 🚀 BOOST button = rocket thrusters. Jump to get out." },
	{ "⭕", "RINGS ARE JOBS: Pizza, Taxi, Bank, Balloons, Police (police car!), Race. The top line says what to do." },
	{ "🗺️", "BIG MAP: Florida (airboat, shells), California (gold, quake drill), Colorado (dino dig, chairlift), New York. Bridges or 🚇 subway." },
	{ "🎯", "LASER TAG: orange pad = battle the bots with a blaster. Green pad = tag the right answer." },
	-- Build 103: the newer places
	{ "🏖️", "BEACHES: tap PLAY on the score post. NEW Ocean Explorer: 8 sea creatures by the water. In the sea? Tap 🏝️ Swim to land." },
	{ "🚌", "GET AROUND: bus shelters, scooter stands, train stations, World Airport (Manila, London, Cape Town). Arcade in New York. Pets: P key." },
	{ "🚀", "RIDE the rocket, fly a plane at the airport, take the ferry, climb the Sky Tower quiz elevator." },
	{ "🛍️", "SPEND TICKETS at the Ticket Shop (by the plaza): car paint, pets, trail. 🛂 Passport = stamps." },
	{ "🧠", "BATTLE button = quiz fight. STUDY button = quiz. Right answers = tickets and XP." },
}

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -24, 0.7, 0)
list.Position = UDim2.new(0, 12, 0.15, 0)
list.BackgroundTransparency = 1
list.Parent = page
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.Padding = UDim.new(0.012, 0)
layout.Parent = list

for _, line in LINES do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 1 / #LINES - 0.012, 0)
	row.BackgroundColor3 = Color3.fromRGB(38, 38, 72)
	row.Parent = list
	round(row, 8)
	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0.08, 0, 1, 0)
	icon.BackgroundTransparency = 1
	icon.Font = Enum.Font.FredokaOne
	icon.TextScaled = true
	icon.Text = line[1]
	icon.Parent = row
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(0.9, 0, 0.86, 0)
	text.Position = UDim2.new(0.09, 0, 0.07, 0)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextColor3 = WHITE
	text.Text = line[2]
	text.Parent = row
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 22
	cap.Parent = text
end

local close = Instance.new("TextButton")
close.AnchorPoint = Vector2.new(0.5, 1)
close.Position = UDim2.new(0.5, 0, 0.98, 0)
close.Size = UDim2.new(0.4, 0, 0.1, 0)
close.BackgroundColor3 = GOLD
close.Font = Enum.Font.FredokaOne
close.TextScaled = true
close.TextColor3 = NAVY
close.Text = "GOT IT, LET'S PLAY!"
close.Parent = page
round(close, 12)

open.Activated:Connect(function()
	page.Visible = not page.Visible
end)
close.Activated:Connect(function()
	page.Visible = false
end)

-- Open by itself once, a moment after joining, so a new player knows what to do
task.delay(4, function()
	page.Visible = true
end)
