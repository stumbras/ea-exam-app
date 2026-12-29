-- MapPoints.luau (build 79)
-- Places shown on the minimap and in the Phone mission list (GTA style).
-- Positions copy the start rings in CityMissions.server.luau and the places in Guidance.server.luau:
-- move a ring, move it here too. mission = true puts it at the top of the Phone list.

local MapPoints = {}

export type Point = { name: string, icon: string, x: number, z: number, color: Color3?, mission: boolean, tip: string }

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

MapPoints.list = {
	{ name = "Pizza Rush", icon = "🍕", x = -61, z = -49.5, color = rgb(251, 146, 60), mission = true, tip = "Deliver a hot pizza fast" },
	{ name = "Balloon Grab", icon = "🎈", x = -28, z = -49.5, color = rgb(244, 114, 182), mission = true, tip = "Crashes pop balloons!" },
	{ name = "Taxi Driver", icon = "🚕", x = 56, z = 80.5, color = rgb(250, 204, 21), mission = true, tip = "Work out where the passenger wants to go" },
	{ name = "Bank Run", icon = "💰", x = 82, z = 78.5, color = rgb(74, 222, 128), mission = true, tip = "Carry the pay, don't crash" },
	{ name = "Police Chase", icon = "🚓", x = -104, z = -52, color = rgb(96, 165, 250), mission = true, tip = "Catch the Cake Bandit (police car across the street)" },
	{ name = "Genius Raceway", icon = "🏁", x = 108, z = -50, color = rgb(239, 68, 68), mission = true, tip = "One timed lap (needs a car)" },
	{ name = "Airport", icon = "✈️", x = 148, z = -14.5, color = rgb(14, 165, 233), mission = true, tip = "Fly a plane" },
	{ name = "Rocket Ride", icon = "🚀", x = 120, z = 66, color = rgb(226, 232, 240), mission = true, tip = "Ride a rocket into space" },
	{ name = "Stunt Park", icon = "🎳", x = 156, z = 29, color = rgb(250, 204, 21), mission = true, tip = "Jump ramps, crates, bowling" },
	{ name = "Laser Arena", icon = "⚡", x = 120, z = -552, color = rgb(249, 115, 22), mission = true, tip = "Big battle vs 6 bots (Florida)" },
	{ name = "Laser Tag", icon = "🎯", x = 70, z = 122, color = rgb(167, 139, 250), mission = true, tip = "Tag the drone with the right answer" },
	{ name = "Florida", icon = "🌴", x = 0, z = -450, color = rgb(14, 165, 233), mission = true, tip = "Sea bridge, beach, lighthouse, swamp" },
	{ name = "California", icon = "🌉", x = -85, z = 450, color = rgb(234, 179, 8), mission = true, tip = "Red bridge, redwoods, pier, big wheel" },
	{ name = "Colorado", icon = "⛰️", x = -230, z = 60, color = rgb(22, 101, 52), mission = true, tip = "Snowy mountains, pine forest, lake" },
	{ name = "New York", icon = "🗽", x = -450, z = 330, color = rgb(250, 204, 21), mission = true, tip = "Skyscrapers, Big Square facts, City Park" },
	{ name = "Sky Tower", icon = "🛗", x = -535, z = 456, color = rgb(59, 130, 246), mission = true, tip = "Quiz elevator to the top" },
	{ name = "Ticket Shop", icon = "🛍️", x = 22, z = -22, color = rgb(236, 72, 153), mission = true, tip = "Spend tickets: car paint, pets, trail" },
	{ name = "Subway", icon = "🚇", x = -20, z = -22, color = rgb(74, 222, 128), mission = true, tip = "Fast travel to every region" },
	{ name = "Seashell Hunt", icon = "🐚", x = -20, z = -660, color = rgb(251, 207, 232), mission = true, tip = "Florida beach: find 10 shells" },
	{ name = "Tree Ring Lab", icon = "🌲", x = 0, z = 600, color = rgb(222, 184, 135), mission = true, tip = "California: how old is the tree?" },
	{ name = "Earthquake Drill", icon = "🌎", x = 46, z = 519, color = rgb(239, 68, 68), mission = true, tip = "California: drop, cover, hold on" },
	{ name = "Summit Chairlift", icon = "🚡", x = -464, z = 180, color = rgb(37, 99, 235), mission = true, tip = "Colorado: ride to the top" },
	{ name = "Gold Rush Creek", icon = "⛏️", x = -230, z = 480, color = rgb(250, 204, 21), mission = true, tip = "California: pan for 8 gold nuggets" },
	{ name = "Dino Dig", icon = "🦕", x = -507, z = -118, color = rgb(190, 242, 100), mission = true, tip = "Colorado: dig up a Stegosaurus" },
	{ name = "Airboat Tour", icon = "🐊", x = -166, z = -622, color = rgb(132, 204, 22), mission = true, tip = "Florida: ride around the swamp" },
	{ name = "World Airport", icon = "✈️", x = -24, z = -4, color = rgb(90, 150, 220), mission = false, tip = "Fly to Manila, London and Cape Town" },
	{ name = "Genius Arcade", icon = "🕹️", x = -722, z = 392, color = rgb(236, 120, 200), mission = false, tip = "New York: 5 classic-style arcade games" },
	{ name = "Statue of Liberty", icon = "🗽", x = -745, z = 316, color = rgb(118, 183, 155), mission = true, tip = "New York: answer Lady Liberty's questions" },
	{ name = "Chess Park", icon = "♟️", x = -595, z = 594, color = rgb(238, 238, 210), mission = true, tip = "New York: checkmate in 1 puzzles" },
	{ name = "Planet Walk", icon = "🪐", x = -191, z = -480, color = rgb(253, 224, 71), mission = true, tip = "Florida: visit the planets in order" },
	{ name = "Train: Genius Town", icon = "🚆", x = 114, z = 46, color = rgb(37, 99, 235), mission = true, tip = "Genius Express station" },
	{ name = "Train: Florida", icon = "🚆", x = 40, z = -480, color = rgb(37, 99, 235), mission = true, tip = "Genius Express station" },
	{ name = "Train: California", icon = "🚆", x = -10, z = 480, color = rgb(37, 99, 235), mission = true, tip = "Genius Express station" },
	{ name = "Train: New York", icon = "🚆", x = -390, z = 366, color = rgb(37, 99, 235), mission = true, tip = "Genius Express station" },
	{ name = "Train: Colorado", icon = "🚆", x = -390, z = 16, color = rgb(37, 99, 235), mission = true, tip = "Genius Express station" },
	{ name = "Pet Park", icon = "🐾", x = 111, z = -58, color = rgb(180, 120, 60), mission = true, tip = "Adopt a dog or a cat for free" },
	{ name = "Miami Beach", icon = "🌴", x = 212, z = -555, color = rgb(244, 114, 182), mission = true, tip = "Florida: beach safety quiz, Ocean Explorer sea creatures" },
	{ name = "California Beach", icon = "🏄", x = -200, z = 428, color = rgb(56, 189, 248), mission = true, tip = "California: tide pool creatures" },
	{ name = "Ferry", icon = "⛴️", x = 243, z = -30, color = rgb(37, 99, 235), mission = true, tip = "Boat to Tropical Island (at the airport)" },
	{ name = "Tropical Island", icon = "🏝️", x = 560, z = 38, color = rgb(74, 222, 128), mission = false, tip = "Volcano and treasure chest" },
	{ name = "Car Park", icon = "🚗", x = -36, z = -36, mission = false, tip = "Get a car" },
	{ name = "Police Car", icon = "🚔", x = -100, z = -72, mission = false, tip = "Chase the Cake Bandit" },
	{ name = "Brain Battle", icon = "🧠", x = -36, z = 26, mission = false, tip = "Quiz battle vs bots" },
	{ name = "Sky Pilot pad", icon = "🛩️", x = 36, z = -26, mission = false, tip = "Fly a plane from town" },
	{ name = "Math Arena", icon = "➗", x = 55, z = 0, mission = false, tip = "Race with maths" },
	{ name = "Science Lab", icon = "🧪", x = -82, z = -55, mission = false, tip = "Be a scientist" },
	{ name = "Hospital", icon = "🏥", x = -100, z = -109, mission = false, tip = "Be a doctor" },
	{ name = "Cyber Lab", icon = "💻", x = -68, z = -109, mission = false, tip = "Stop the hackers" },
	{ name = "Business Tower", icon = "🏢", x = 70, z = -109, mission = false, tip = "Run a company" },
	{ name = "Courthouse", icon = "⚖️", x = 122, z = -109, mission = false, tip = "Judge and jury" },
	{ name = "Super Builds", icon = "💎", x = -45, z = 64, mission = false, tip = "Spend gems on landmarks" },
} :: { Point }

return MapPoints
