-- SoundPlayer.luau (ModuleScript, required by QuizUI.client.luau)
-- Plays SFX and looping theme. Skips if asset id is 0.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Audio = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Audio"))

local SoundPlayer = {}

local function make(id: number, looped: boolean?): Sound?
	if id == 0 then return nil end
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. tostring(id)
	s.Looped = looped or false
	s.Parent = SoundService
	return s
end

function SoundPlayer.play(name: string)
	local id = Audio.get(name)
	local s = make(id, false)
	if s then
		s:Play()
		s.Ended:Connect(function()
			s:Destroy()
		end)
	end
end

local theme: Sound? = nil
function SoundPlayer.playTheme()
	if theme then
		return
	end
	theme = make(Audio.get("theme"), true)
	if theme then
		theme:Play()
	end
end

function SoundPlayer.stopTheme()
	if theme then
		theme:Stop()
		theme:Destroy()
		theme = nil
	end
end

return SoundPlayer
