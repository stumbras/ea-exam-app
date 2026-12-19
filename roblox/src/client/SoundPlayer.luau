-- SoundPlayer.luau (ModuleScript, required by client scripts)
-- Plays a short cue from Audio.luau. Skips unknown names.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Audio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Audio"))

local SoundPlayer = {}

local VOL: { [string]: number } = {
	click = 0.35,
	correct = 0.7,
	wrong = 0.55,
	levelup = 0.75,
}

function SoundPlayer.play(name: string)
	local uri = Audio.get(name)
	if not uri then
		return
	end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = uri
	s.Volume = VOL[name] or 0.6
	s.Parent = SoundService
	s.Ended:Connect(function()
		s:Destroy()
	end)
	s:Play()
end

return SoundPlayer
