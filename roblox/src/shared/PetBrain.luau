-- PetBrain.luau (build 107)
-- The thinking part of the pet dog and cat: how they learn tricks, when they obey, how happy they
-- are, and where they walk. Plain maths only (no Roblox calls), so tests/pet_brain.luau checks it.
-- Training works like real animal training: ask for a trick, and if the pet does it, give a treat
-- RIGHT AWAY. A quick reward teaches the most (positive reinforcement). Trying also teaches a little.
-- Dogs learn fast and love to please; cats learn slower and do things their own way, until a
-- trick is mastered.

local PetBrain = {}

export type Trick = { id: string, label: string, dog: boolean, cat: boolean }
PetBrain.TRICKS = {
	{ id = "sit", label = "Sit", dog = true, cat = true },
	{ id = "spin", label = "Spin", dog = true, cat = true },
	{ id = "jump", label = "Jump", dog = true, cat = true },
	{ id = "roll", label = "Roll over", dog = true, cat = false },
	{ id = "shake", label = "Shake paw", dog = true, cat = false },
	{ id = "highfive", label = "High five", dog = false, cat = true },
	{ id = "fetch", label = "Fetch", dog = true, cat = true },
	{ id = "agility", label = "Agility course", dog = true, cat = true },
} :: { Trick }

export type Species = { label: string, learn: number, obey: number, speed: number, heel: number }
PetBrain.SPECIES = {
	dog = { label = "dog", learn = 1, obey = 0.55, speed = 22, heel = 4 },
	cat = { label = "cat", learn = 0.65, obey = 0.3, speed = 20, heel = 5.5 },
} :: { [string]: Species }

PetBrain.NAMES = {
	-- build 110 (owner): Hero the labradoodle and Kobey the German Shepherd come first
	dog = { "Hero", "Kobey", "Buddy", "Max", "Biscuit", "Rocket", "Pepper", "Scout", "Daisy", "Ziggy" },
	cat = { "Whiskers", "Mochi", "Shadow", "Ginger", "Nala", "Pixel", "Luna", "Domino" },
}

-- What a dog looks like comes from its name (build 110). Others are friendly mixed-breed pups.
PetBrain.BREEDS = { Hero = "labradoodle", Kobey = "shepherd" }
PetBrain.BREED_TEXT = { labradoodle = "Labradoodle", shepherd = "German Shepherd", mix = "pup" }
function PetBrain.breed(kind: string, name: string): string
	if kind ~= "dog" then
		return "cat"
	end
	return PetBrain.BREEDS[name] or "mix"
end

function PetBrain.trick(id: string): Trick?
	for _, t in PetBrain.TRICKS do
		if t.id == id then
			return t
		end
	end
	return nil
end

function PetBrain.knows(kind: string, id: string): boolean
	local t = PetBrain.trick(id)
	return t ~= nil and ((kind == "dog" and t.dog) or (kind == "cat" and t.cat))
end

-- Chance the pet does what you asked. skill 0..100, happy 0..100. A mastered trick (100) always works.
function PetBrain.obeyChance(kind: string, skill: number, happy: number): number
	if skill >= 100 then
		return 1
	end
	local sp = PetBrain.SPECIES[kind] or PetBrain.SPECIES.dog
	local c = sp.obey + (1 - sp.obey) * (skill / 100) * 0.85
	c *= 0.75 + 0.25 * math.clamp(happy, 0, 100) / 100 -- a sad pet listens less
	return math.clamp(c, 0.05, 0.97)
end

-- New skill after one practice. rewardedFast: a treat came within 3 seconds of doing the trick.
function PetBrain.practice(kind: string, skill: number, didIt: boolean, rewardedFast: boolean): number
	local sp = PetBrain.SPECIES[kind] or PetBrain.SPECIES.dog
	local gain = if didIt and rewardedFast then 16 elseif didIt then 6 else 3
	return math.min(100, skill + gain * sp.learn)
end

-- Happiness: treats, petting and play make pets happy; it slowly drifts down over time, never below 30.
PetBrain.HAPPY_GAIN = { treat = 12, pet = 8, play = 10, task = 6 }
function PetBrain.cheer(happy: number, what: string): number
	return math.clamp(happy + (PetBrain.HAPPY_GAIN[what] or 0), 0, 100)
end
function PetBrain.drift(happy: number, minutes: number): number
	if happy <= 30 then
		return happy
	end
	return math.max(30, happy - minutes * 1.5)
end

-- How a pet feels, in words a kid understands
function PetBrain.mood(happy: number): string
	if happy >= 80 then
		return "super happy"
	elseif happy >= 55 then
		return "happy"
	elseif happy >= 35 then
		return "a bit bored"
	end
	return "lonely"
end

-- Where the pet wants to be when following: a little behind and to the right of you, further back
-- when you run, so it never trips you up.
function PetBrain.heelSpot(ox: number, oz: number, lookX: number, lookZ: number, ownerSpeed: number, kind: string): (number, number)
	local sp = PetBrain.SPECIES[kind] or PetBrain.SPECIES.dog
	local len = math.max(1e-6, math.sqrt(lookX * lookX + lookZ * lookZ))
	local fx, fz = lookX / len, lookZ / len
	local rx, rz = -fz, fx -- right of the look direction (y up, looking along +x gives right = -z... any side is fine)
	local back = sp.heel + math.clamp(ownerSpeed / 16, 0, 1) * 2
	return ox - fx * back + rx * 2.6, oz - fz * back + rz * 2.6
end

-- Move toward a goal with a top speed; slow down for the last few studs so it doesn't overshoot.
function PetBrain.approach(x: number, z: number, gx: number, gz: number, maxSpeed: number, dt: number): (number, number, number)
	local dx, dz = gx - x, gz - z
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 0.05 then
		return gx, gz, 0
	end
	local speed = math.min(maxSpeed, d * 3)
	local stepLen = math.min(d, speed * dt)
	return x + dx / d * stepLen, z + dz / d * stepLen, speed
end

-- What a pet does by itself while you stand still: dogs sit and look up at you, sometimes sniff;
-- cats sit, wash, or lie down for a nap. t: seconds you have been standing still, r: 0..1.
function PetBrain.idle(kind: string, t: number, r: number): string
	if t < 2 then
		return "stand"
	end
	if kind == "cat" then
		if t > 14 then
			return "nap"
		end
		return if r < 0.5 then "sit" else "groom"
	end
	if t > 20 then
		return "lie"
	end
	return if r < 0.75 then "sit" else "sniff"
end

-- Agility course time in seconds: practice makes it faster (dogs are a little quicker)
function PetBrain.agilityTime(kind: string, skill: number): number
	local base = if kind == "cat" then 24 else 21
	return math.floor((base - 9 * math.clamp(skill, 0, 100) / 100) * 10 + 0.5) / 10
end

return PetBrain
