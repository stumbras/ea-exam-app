-- Radio.client.luau
-- Station picker, DJ line, volume, mute. Shrinks to a corner while a panel is open.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")

local Radio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Radio"))
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))
local Hud = require(script.Parent:WaitForChild("Hud"))

local GOLD = Color3.fromRGB(250, 204, 21)
local NAVY = Color3.fromRGB(30, 27, 75)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "KidsRadio"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")

local bar = Instance.new("Frame")
bar.Name = "Bar"
-- Build 43: compact bar in the bottom left (was 94 percent wide and 78 tall)
bar.AnchorPoint = Vector2.new(0, 1)
bar.Position = UDim2.new(0, 8, 1, -6)
bar.Size = UDim2.new(0.5, 0, 0, 46)
bar.BackgroundColor3 = NAVY
bar.BackgroundTransparency = 0.08
bar.Parent = gui
-- build 99: never wider than 330 px, so the middle of the screen stays free for button prompts
local barMax = Instance.new("UISizeConstraint")
barMax.MaxSize = Vector2.new(330, math.huge)
barMax.Parent = bar
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = bar

local stationLabel = Instance.new("TextLabel")
stationLabel.Name = "Station"
stationLabel.BackgroundTransparency = 1
stationLabel.Position = UDim2.new(0, 72, 0, 2)
stationLabel.Size = UDim2.new(1, -146, 0, 16)
stationLabel.Font = Enum.Font.FredokaOne
stationLabel.TextSize = 13
stationLabel.TextColor3 = GOLD
stationLabel.TextXAlignment = Enum.TextXAlignment.Left
stationLabel.Text = "Upbeat Pop"
stationLabel.Parent = bar

local jokeLabel = Instance.new("TextLabel")
jokeLabel.Name = "Joke"
jokeLabel.BackgroundTransparency = 1
jokeLabel.Position = UDim2.new(0, 72, 0, 18)
jokeLabel.Size = UDim2.new(1, -146, 0, 26)
jokeLabel.Font = Enum.Font.Gotham
jokeLabel.TextSize = 11
jokeLabel.TextTruncate = Enum.TextTruncate.AtEnd
jokeLabel.TextColor3 = Color3.new(1, 1, 1)
jokeLabel.TextWrapped = true
jokeLabel.TextXAlignment = Enum.TextXAlignment.Left
jokeLabel.TextYAlignment = Enum.TextYAlignment.Top
jokeLabel.Text = ""
jokeLabel.Parent = bar

local function sideButton(name: string, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.fromOffset(30, 30)
	b.BackgroundColor3 = GOLD
	b.TextColor3 = NAVY
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 13
	b.Text = text
	b.Parent = bar
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	return b
end

local prevBtn = sideButton("Prev", "<")
prevBtn.Position = UDim2.new(0, 4, 0, 8)
local nextBtn = sideButton("Next", ">")
nextBtn.AnchorPoint = Vector2.new(1, 0)
nextBtn.Position = UDim2.new(1, -4, 0, 8)
local powerBtn = sideButton("Power", "On")
powerBtn.AnchorPoint = Vector2.new(1, 0)
powerBtn.Position = UDim2.new(1, -38, 0, 8)
local volBtn = sideButton("Volume", "Med")
volBtn.Position = UDim2.new(0, 38, 0, 8)

local song = Instance.new("Sound")
song.Name = "RadioSong"
song.Looped = true
song.Volume = 0.3
song.Parent = SoundService

local index = 1
local jokeN = 1
local volStep = 2
local on = true
local collapsed = false
local playingUri = ""

local function layout(blocked: boolean)
	collapsed = blocked
	jokeLabel.Visible = not blocked
	prevBtn.Visible = not blocked
	nextBtn.Visible = not blocked
	powerBtn.Visible = not blocked
	volBtn.Visible = not blocked
	if blocked then
		bar.AnchorPoint = Vector2.new(1, 0)
		bar.Position = UDim2.new(1, -8, 0, 8)
		bar.Size = UDim2.fromOffset(168, 36)
		stationLabel.Position = UDim2.new(0, 8, 0, 0)
		stationLabel.Size = UDim2.new(1, -12, 1, 0)
	else
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.new(0, 8, 1, -6)
		bar.Size = UDim2.new(0.5, 0, 0, 46)
		stationLabel.Position = UDim2.new(0, 72, 0, 2)
		stationLabel.Size = UDim2.new(1, -146, 0, 16)
	end
end

local function applySong(force: boolean)
	local station = Radio.get(index)
	song.Volume = if on then Radio.volume(volStep) else 0
	if not on then
		song:Stop()
		return
	end
	if not force and playingUri == station.uri and song.IsPlaying then
		return
	end
	playingUri = station.uri
	song:Stop()
	song.TimePosition = 0
	song.SoundId = station.uri
	song:Play()
	local wanted = station.uri
	local backup = station.fallback
	task.spawn(function()
		local t0 = os.clock()
		while playingUri == wanted and os.clock() - t0 < 2.5 do
			if song.IsLoaded and song.TimeLength > 0 then
				return
			end
			task.wait(0.1)
		end
		if playingUri ~= wanted or not on then
			return
		end
		if song.TimeLength > 0 then
			return
		end
		warn("[Radio] " .. station.name .. " did not load. Using the backup track.")
		playingUri = backup
		song.SoundId = backup
		song:Play()
	end)
end

-- Build 45: DJ voices. Roblox's own text-to-speech reads each new DJ line out loud, a different
-- voice per station. If the service is not available the radio simply stays text only.
local DJ_VOICE = { "1", "2", "9", "3", "4" }
local DJ_STYLE = {
	{ pitch = 2, speed = 1.15 }, -- Nova: bright and bouncy
	{ pitch = -3, speed = 1.2 }, -- Bolt: deep, fast sports-caster
	{ pitch = 0, speed = 1 }, -- Pixel: retro robot voice
	{ pitch = 3, speed = 0.9 }, -- Mochi: soft and slow
	{ pitch = -1, speed = 0.85 }, -- Luna: calm late-night host
}
local voice: any = nil
local lastSpoken = ""
local function say(stationIndex: number, text: string)
	if text == lastSpoken then
		return
	end
	lastSpoken = text
	local spoken = string.sub((string.gsub(text, "^%u+: ", "")), 1, 280)
	pcall(function()
		if not voice then
			local tts = Instance.new("AudioTextToSpeech")
			tts.Name = "DJVoice"
			tts.Parent = script
			local out = Instance.new("AudioDeviceOutput")
			out.Parent = tts
			local wire = Instance.new("Wire")
			wire.SourceInstance = tts
			wire.TargetInstance = out
			wire.Parent = tts
			voice = tts
		end
		voice.VoiceId = DJ_VOICE[stationIndex] or "1"
		voice.Volume = math.clamp(Radio.volume(volStep) * 3, 0.3, 1.5)
		-- Each DJ gets a character: pitch and pace. Set one at a time so an unknown
		-- setting can never stop the voice from playing.
		local style = DJ_STYLE[stationIndex] or DJ_STYLE[1]
		pcall(function()
			voice.Pitch = style.pitch
		end)
		pcall(function()
			voice.Speed = style.speed
		end)
		voice.Text = spoken
		voice:Play()
	end)
end

local function show(forceSong: boolean)
	local station = Radio.get(index)
	stationLabel.Text = station.name
	if on then
		-- A live secret announcement from the server beats the normal DJ line (build 25).
		local secret = game:GetService("ReplicatedStorage"):GetAttribute("RadioSecretText")
		if type(secret) == "string" and secret ~= "" then
			jokeLabel.Text = station.dj .. ": " .. secret
			say(index, secret)
		else
			local djLine = Radio.line(index, jokeN)
			jokeLabel.Text = station.dj .. ": " .. djLine
			say(index, djLine)
		end
		powerBtn.Text = "On"
	else
		jokeLabel.Text = "Muted. Tap On."
		lastSpoken = ""
		pcall(function()
			if voice then
				voice:Pause()
			end
		end)
		powerBtn.Text = "Off"
	end
	local loud = Radio.volume(volStep)
	volBtn.Text = if loud < 0.2 then "Low" elseif loud < 0.4 then "Med" else "High"
	applySong(forceSong)
end

prevBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	index = Radio.wrap(index - 1)
	jokeN = 1
	show(true)
end)
nextBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	index = Radio.wrap(index + 1)
	jokeN = 1
	show(true)
end)
powerBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	on = not on
	show(true)
end)
volBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	volStep = Radio.volumeStep(volStep + 1)
	show(false)
end)

task.spawn(function()
	while true do
		task.wait(22)
		if on and not collapsed then
			jokeN += 1
			show(false)
		end
	end
end)

game:GetService("ReplicatedStorage"):GetAttributeChangedSignal("RadioSecretText"):Connect(function()
	local secret = game:GetService("ReplicatedStorage"):GetAttribute("RadioSecretText")
	if type(secret) == "string" and secret ~= "" then
		SoundPlayer.play("levelup")
	end
	show(false)
end)

Hud.listen(layout)
show(true)

-- build 99: while a "press E" prompt shows low on the screen, the radio bar steps aside (it hides;
-- the music keeps playing). Mac play test: Sky Tower and Chess Park prompts sat half under the
-- bar, so on a phone a kid could tap the radio instead. Moving the prompt itself (UIOffset every
-- frame) made Roblox redraw it in a loop and it never showed, so the bar moves instead.
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local shownPrompts: { [ProximityPrompt]: boolean } = {}
ProximityPromptService.PromptShown:Connect(function(p)
	shownPrompts[p] = true
end)
ProximityPromptService.PromptHidden:Connect(function(p)
	shownPrompts[p] = nil
end)
local function promptPoint(p: ProximityPrompt): Vector3?
	local parent = p.Parent
	if parent and parent:IsA("BasePart") then
		return parent.Position
	elseif parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position
	end
	return nil
end
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	local low = false
	if cam and not collapsed then
		local limit = cam.ViewportSize.Y - 200
		for p in shownPrompts do
			local world = if p.Parent then promptPoint(p) else nil
			if world then
				local v, onScreen = cam:WorldToViewportPoint(world)
				if onScreen and v.Y > limit then
					low = true
					break
				end
			else
				shownPrompts[p] = nil
			end
		end
	end
	if bar.Visible == low then
		bar.Visible = not low
	end
end)
