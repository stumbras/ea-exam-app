-- Audio.luau
-- Cue name -> a sound that ships with the Roblox client (content/sounds).
-- These rbxasset:// paths play with no upload and no Creator Store permission.
-- An unknown name returns nil so the player stays silent instead of erroring.

local Audio = {
	click = "rbxasset://sounds/volume_slider.ogg",
	correct = "rbxasset://sounds/action_jump.mp3",
	wrong = "rbxasset://sounds/oof.ogg",
	levelup = "rbxasset://sounds/action_get_up.mp3",
}

function Audio.get(name: string): string?
	local id = (Audio :: any)[name]
	if type(id) ~= "string" or id == "" then
		return nil
	end
	return id
end

return Audio
