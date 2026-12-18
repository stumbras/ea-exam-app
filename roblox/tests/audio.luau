-- tests/audio.luau
local Audio = require("../src/shared/Audio")

local function check(cond, msg)
	if not cond then
		error(msg or "fail")
	end
end

local correct = Audio.get("correct")
local wrong = Audio.get("wrong")
local click = Audio.get("click")
local levelup = Audio.get("levelup")

check(type(correct) == "string", "correct cue exists")
check(string.sub(correct :: string, 1, 18) == "rbxasset://sounds/", "correct is a built-in sound")
check(wrong ~= correct, "wrong differs from correct")
check(click ~= correct, "click differs from correct")
check(levelup ~= correct, "levelup differs from correct")
check(Audio.get("missing") == nil, "unknown cue is skipped")
check(Audio.get("theme") == nil, "no theme id means stay silent")

print("audio tests passed")
