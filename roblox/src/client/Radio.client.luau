-- Radio.client.luau
-- Bottom radio: change station, hear a DJ joke, music on or off.
-- Songs are public catalog tracks. Jokes are text, because Roblox cannot play an outside radio stream.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")

local Radio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Radio"))
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local GOLD = Color3.fromRGB(250, 204, 21)
local NAVY = Color3.fromRGB(30, 27, 75)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "KidsRadio"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.AnchorPoint = Vector2.new(0.5, 1)
bar.Position = UDim2.new(0.5, 0, 1, -8)
bar.Size = UDim2.fromOffset(460, 86)
bar.BackgroundColor3 = NAVY
bar.BackgroundTransparency = 0.08
bar.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = bar

local stationLabel = Instance.new("TextLabel")
stationLabel.Name = "Station"
stationLabel.BackgroundTransparency = 1
stationLabel.Position = UDim2.new(0, 64, 0, 6)
stationLabel.Size = UDim2.new(1, -176, 0, 28)
stationLabel.Font = Enum.Font.FredokaOne
stationLabel.TextSize = 22
stationLabel.TextColor3 = GOLD
stationLabel.TextXAlignment = Enum.TextXAlignment.Left
stationLabel.Text = "Sunny"
stationLabel.Parent = bar

local jokeLabel = Instance.new("TextLabel")
jokeLabel.Name = "Joke"
jokeLabel.BackgroundTransparency = 1
jokeLabel.Position = UDim2.new(0, 64, 0, 34)
jokeLabel.Size = UDim2.new(1, -128, 0, 46)
jokeLabel.Font = Enum.Font.Gotham
jokeLabel.TextSize = 14
jokeLabel.TextColor3 = Color3.new(1, 1, 1)
jokeLabel.TextWrapped = true
jokeLabel.TextXAlignment = Enum.TextXAlignment.Left
jokeLabel.TextYAlignment = Enum.TextYAlignment.Top
jokeLabel.Text = ""
jokeLabel.Parent = bar

local function sideButton(name: string, text: string, x: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.fromOffset(48, 48)
	b.Position = UDim2.new(0, x, 0.5, -24)
	b.BackgroundColor3 = GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 22
	b.Text = text
	b.Parent = bar
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	return b
end

local prevBtn = sideButton("Prev", "<", 8)
local nextBtn = sideButton("Next", ">", 404)
local powerBtn = sideButton("Power", "On", 404)
powerBtn.Position = UDim2.new(1, -56, 0, 6)
powerBtn.Size = UDim2.fromOffset(48, 28)
powerBtn.TextSize = 14
nextBtn.Position = UDim2.new(1, -56, 1, -54)

local song = Instance.new("Sound")
song.Name = "RadioSong"
song.Looped = true
song.Volume = 0.28
song.Parent = SoundService

local index = 1
local jokeN = 1
local on = true

local function applySong(station)
	if song.SoundId ~= station.uri then
		song:Stop()
		song.TimePosition = 0
		song.SoundId = station.uri
	end
	if on then
		if not song.IsPlaying then
			song:Play()
		end
	else
		song:Stop()
	end
end

local function show()
	local station = Radio.get(index)
	stationLabel.Text = station.name .. "  ·  " .. station.dj
	if on then
		jokeLabel.Text = Radio.line(index, jokeN)
		powerBtn.Text = "On"
	else
		jokeLabel.Text = "Radio is quiet. Tap On for " .. station.dj .. "."
		powerBtn.Text = "Off"
	end
	applySong(station)
end

local function tune(dir: number)
	SoundPlayer.play("click")
	index = Radio.wrap(index + dir)
	jokeN = 1
	if on then
		song:Stop()
		song.TimePosition = 0
	end
	show()
end

prevBtn.Activated:Connect(function()
	tune(-1)
end)
nextBtn.Activated:Connect(function()
	tune(1)
end)
powerBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	on = not on
	show()
end)

task.spawn(function()
	while true do
		task.wait(22)
		if on then
			jokeN += 1
			show()
		end
	end
end)

show()
