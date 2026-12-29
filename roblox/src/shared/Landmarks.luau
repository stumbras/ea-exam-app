-- Landmarks.luau (build 113)
-- Owner: "in cities and places put many realistic artifacts, special objects specific to those places,
-- so just exploring teaches about those real places" (main goal: Becoming Genius).
-- 8 real things per region. Walk up to one and you DISCOVER it: a true fact, +1 ticket, a stamp in
-- your Explorer book (saved as Stamp_lm_<id>). All 8 in a region = region expert bonus.
-- Spots were picked on the simulator map: on open land, off roads, near a road so you see them.
-- Pure data (tested in tests/landmarks.luau). Server/Landmarks.server.luau builds and runs them.

local Landmarks = {}
local WorldCities = if script then require((script :: any).Parent.WorldCities) else (require :: any)("./WorldCities")
local BeachShape = if script then require((script :: any).Parent.BeachShape) else (require :: any)("./BeachShape")

export type Landmark = { id: string, region: string, title: string, fact: string, kind: string, x: number?, z: number?, y: number?, face: number?, beach: string?, d: number?, s: number? }

Landmarks.REGIONS = {
	florida = { name = "Florida", box = { -210, 210, -690, -430 } },
	california = { name = "California", box = { -295, 125, 430, 690 } },
	colorado = { name = "Colorado", box = { -760, -200, -150, 270 } },
	newyork = { name = "New York", box = { -760, -400, 300, 770 } },
	-- build 116: world cities (boxes from shared/WorldCities)
	manila = { name = "Manila", box = { 530, 770, 285, 475 } },
	london = { name = "London", box = { 740, 980, -95, 95 } },
	capetown = { name = "Cape Town", box = { 600, 840, -695, -505 } },
	-- build 126 (owner: "more stuff"): Ocean Explorer, sea creatures down at the water's edge of both beaches
	ocean = { name = "Ocean Explorer", box = { -300, 470, -700, 320 } },
}

Landmarks.LIST = {
	-- FLORIDA
	{ id = "rocket", region = "florida", kind = "rocket", x = 170, z = -520, title = "Rocket on the launch pad",
		fact = "Rockets launch from Florida's Space Coast at Cape Canaveral. Launching east over the ocean helps: Earth's spin gives an extra push, and used rocket parts fall into the sea, not on towns." },
	{ id = "buoy", region = "florida", kind = "buoy", x = 8, z = -670, title = "Southernmost Point buoy",
		fact = "In Key West a giant striped buoy marks the southernmost point of the continental USA. Cuba is only about 90 miles away!" },
	{ id = "manatee", region = "florida", kind = "manatee", x = -82, z = -574, title = "Manatee spring",
		fact = "Manatees, also called sea cows, are gentle giants that eat sea grass. They can weigh over 1,000 pounds and are Florida's state marine mammal." },
	{ id = "flamingo", region = "florida", kind = "flamingo", x = -154, z = -574, title = "Flamingos",
		fact = "Flamingos are pink because of the pink shrimp and algae they eat! They often rest standing on one leg." },
	{ id = "reef", region = "florida", kind = "reef", x = -28, z = -634, title = "Coral reef tank",
		fact = "The Florida Keys have the only living coral barrier reef in the continental USA. Coral is an animal, not a rock: tiny polyps build it over hundreds of years." },
	{ id = "hurricane", region = "florida", kind = "hurricane", x = 98, z = -520, title = "Hurricane center",
		fact = "Hurricane season runs from June 1 to November 30. In the Northern Hemisphere hurricanes spin counter-clockwise, and the calm middle is called the eye." },
	{ id = "fort", region = "florida", kind = "fort", x = -118, z = -574, title = "Old Spanish fort",
		fact = "St. Augustine, Florida, founded by Spain in 1565, is the oldest city in the USA started by Europeans. Its stone fort is built from coquina, a rock made of tiny shells." },
	{ id = "keylime", region = "florida", kind = "pie", x = 134, z = -520, title = "Key lime pie stand",
		fact = "Key lime pie is Florida's official state pie. It is made with small, sour Key limes from the Florida Keys." },
	-- CALIFORNIA
	{ id = "cablecar", region = "california", kind = "cablecar", x = 37, z = 528, title = "Cable car",
		fact = "San Francisco's cable cars hold on to a steel cable that runs under the street and never stops moving. They have climbed the city's steep hills since 1873." },
	{ id = "missionbell", region = "california", kind = "bell", x = -65, z = 522, title = "Mission bell",
		fact = "Bells like this mark El Camino Real, the old road that joined 21 Spanish missions, from San Diego in the south to Sonoma in the north." },
	{ id = "joshua", region = "california", kind = "joshua", x = -239, z = 582, title = "Joshua tree",
		fact = "Joshua trees grow in the Mojave Desert. They are not really trees but a giant kind of yucca, and some live for hundreds of years." },
	{ id = "halfdome", region = "california", kind = "dome", x = -275, z = 498, title = "Half Dome",
		fact = "Half Dome in Yosemite National Park is a granite rock that rises about 4,700 feet above the valley. Glaciers helped carve its steep flat side." },
	{ id = "deathvalley", region = "california", kind = "thermo", x = -203, z = 528, title = "Death Valley thermometer",
		fact = "Death Valley holds the record for the hottest air ever measured on Earth: 134 degrees F in 1913. Its Badwater Basin is the lowest place in North America, 282 feet below sea level." },
	{ id = "grizzly", region = "california", kind = "bear", x = -131, z = 582, title = "Grizzly bear statue",
		fact = "A grizzly bear is on California's state flag, and it is the state animal, even though wild grizzlies no longer live in California." },
	{ id = "otter", region = "california", kind = "otter", x = 79, z = 582, title = "Sea otter rock",
		fact = "Sea otters float on their backs, sometimes hold paws while they sleep so they don't drift apart, and use rocks as tools to crack open shells." },
	{ id = "movie", region = "california", kind = "camera", x = -29, z = 582, title = "Movie camera",
		fact = "Movies have been made in Hollywood, Los Angeles, for over 100 years. A movie is many still pictures shown very fast: usually 24 every second!" },
	-- COLORADO
	{ id = "milehigh", region = "colorado", kind = "capitol", x = -392, z = 32, title = "Mile High step",
		fact = "One step of the State Capitol in Denver is marked ONE MILE ABOVE SEA LEVEL: 5,280 feet. The Capitol dome is covered in real gold leaf." },
	{ id = "mesaverde", region = "colorado", kind = "cliff", x = -716, z = 26, title = "Cliff dwellings",
		fact = "About 800 years ago Ancestral Pueblo people built homes in the cliffs at Mesa Verde. Cliff Palace has about 150 rooms!" },
	{ id = "sanddunes", region = "colorado", kind = "dunes", x = -704, z = 98, title = "Great Sand Dunes",
		fact = "Great Sand Dunes National Park has the tallest sand dunes in North America, about 750 feet high, right next to snowy mountains." },
	{ id = "bighorn", region = "colorado", kind = "sheep", x = -596, z = 32, title = "Bighorn sheep",
		fact = "The Rocky Mountain bighorn sheep is Colorado's state animal. A male's curled horns can weigh about 30 pounds." },
	{ id = "columbine", region = "colorado", kind = "flowers", x = -554, z = 32, title = "Columbine flowers",
		fact = "The white and lavender Rocky Mountain columbine is Colorado's state flower. It grows high in the mountains." },
	{ id = "redrocks", region = "colorado", kind = "redrocks", x = -346, z = 94, title = "Red Rocks",
		fact = "Near Denver, Red Rocks is a concert stage built between giant red sandstone rocks. The rocks are about 300 million years old." },
	{ id = "pikespeak", region = "colorado", kind = "summit", x = -428, z = -46, title = "Pikes Peak marker",
		fact = "Pikes Peak is 14,115 feet high. The view from the top inspired Katharine Lee Bates to write America the Beautiful in 1893." },
	{ id = "river", region = "colorado", kind = "river", x = -476, z = 134, title = "Colorado River source",
		fact = "The Colorado River starts high in Colorado's Rocky Mountains. Over millions of years it carved the Grand Canyon in Arizona." },
	-- NEW YORK
	{ id = "taxi", region = "newyork", kind = "taxi", x = -494, z = 374, title = "Yellow taxi",
		fact = "New York City has about 13,000 yellow taxis. Yellow was picked because it is easy to see from far away." },
	{ id = "subway", region = "newyork", kind = "subway", x = -566, z = 374, title = "Subway entrance",
		fact = "The New York City subway has 472 stations, more than any other subway in the world, and it runs 24 hours a day." },
	{ id = "pretzel", region = "newyork", kind = "cart", x = -434, z = 320, title = "Pretzel cart",
		fact = "Street carts have sold hot soft pretzels on New York sidewalks for over 100 years." },
	{ id = "ellis", region = "newyork", kind = "suitcases", x = -716, z = 536, title = "Ellis Island suitcases",
		fact = "About 12 million immigrants arrived through Ellis Island from 1892 to 1954. Many Americans today have a relative who came through it." },
	{ id = "brooklyn", region = "newyork", kind = "bridge", x = -716, z = 674, title = "Brooklyn Bridge model",
		fact = "The Brooklyn Bridge opened in 1883. It was the first suspension bridge hung on steel wire cables." },
	{ id = "balldrop", region = "newyork", kind = "ball", x = -602, z = 632, title = "Times Square ball",
		fact = "Every New Year's Eve a sparkling ball drops down a pole in Times Square at midnight. The tradition started in 1907." },
	{ id = "bigapple", region = "newyork", kind = "apple", x = -476, z = 596, title = "The Big Apple",
		fact = "New York City's nickname is the Big Apple, and the apple is New York State's official fruit." },
	{ id = "niagara", region = "newyork", kind = "falls", x = -680, z = 374, title = "Niagara Falls model",
		fact = "Niagara Falls is on the border of New York and Canada. Every second, about 750,000 gallons of water pour over the falls." },
	-- MANILA (build 116)
	{ id = "jeepney", region = "manila", kind = "jeepney", title = "Jeepney",
		fact = "Jeepneys are Manila's colourful shared buses. The first ones were made from US Army jeeps left after World War II, and each is painted in its own style." },
	{ id = "intramuros", region = "manila", kind = "intramuros", title = "Intramuros walls",
		fact = "Intramuros means 'within the walls'. It is the old walled city of Manila, built by Spain from the 1500s, with stone walls and gates." },
	{ id = "rizal", region = "manila", kind = "obelisk", title = "Rizal Monument",
		fact = "This monument honours Jose Rizal, the national hero of the Philippines: a doctor, artist and writer whose books helped Filipinos stand up for their country." },
	{ id = "bahaykubo", region = "manila", kind = "nipahut", title = "Bahay kubo",
		fact = "A bahay kubo is a traditional Filipino house on stilts, made of bamboo and nipa palm leaves. It stays cool in the heat and dry in floods." },
	{ id = "carabao", region = "manila", kind = "carabao", title = "Carabao",
		fact = "The carabao is a water buffalo, a national symbol of the Philippines. Carabaos help farmers plough muddy rice fields." },
	{ id = "sampaguita", region = "manila", kind = "jasmine", title = "Sampaguita",
		fact = "Sampaguita, a small white jasmine flower, is the national flower of the Philippines. People string it into sweet-smelling garlands." },
	{ id = "eagle", region = "manila", kind = "eagle", title = "Philippine eagle",
		fact = "The Philippine eagle is the national bird and one of the biggest eagles in the world. It lives only in the rainforests of the Philippines." },
	{ id = "riceterraces", region = "manila", kind = "terraces", title = "Rice terraces model",
		fact = "In the mountains north of Manila, the Ifugao people carved the Banaue Rice Terraces by hand, step by step. Farmers still grow rice on them today." },
	-- LONDON (build 116)
	{ id = "bigben", region = "london", kind = "clocktower", title = "Big Ben",
		fact = "Big Ben is really the name of the giant bell inside the clock tower at the Houses of Parliament. The tower is called the Elizabeth Tower, and the bell weighs about 13.7 tonnes." },
	{ id = "doubledecker", region = "london", kind = "doubledecker", title = "Double-decker bus",
		fact = "London's red double-decker buses carry people on two floors. The famous Routemaster design first ran in 1956." },
	{ id = "phonebox", region = "london", kind = "phonebox", title = "Red phone box",
		fact = "London's red telephone boxes were designed by architect Giles Gilbert Scott in the 1920s and 1930s. Today some are tiny libraries!" },
	{ id = "towerbridge", region = "london", kind = "towerbridge", title = "Tower Bridge model",
		fact = "Tower Bridge opened in 1894. The road in the middle splits and lifts up so tall ships can sail along the River Thames." },
	{ id = "eye", region = "london", kind = "bigwheel", title = "Giant observation wheel",
		fact = "The London Eye is a giant observation wheel 135 metres (443 feet) tall. One trip all the way round takes about 30 minutes." },
	{ id = "guard", region = "london", kind = "guard", title = "King's Guard",
		fact = "Soldiers of the King's Guard wear tall black bearskin hats and red tunics. They guard Buckingham Palace, the King's London home." },
	{ id = "blackcab", region = "london", kind = "blackcab", title = "Black cab",
		fact = "To drive a London black cab you must pass 'The Knowledge': learning about 25,000 streets by heart. It can take 3 or 4 years!" },
	{ id = "tube", region = "london", kind = "tube", title = "The Tube",
		fact = "The London Underground, called the Tube, opened in 1863. It was the first underground railway in the world." },
	-- CAPE TOWN (build 116)
	{ id = "tablemountain", region = "capetown", kind = "tablemtn", title = "Table Mountain",
		fact = "Table Mountain has a flat top about 3 km long and 1,085 metres high. A white cloud called the 'tablecloth' often pours over its edge." },
	{ id = "bokaap", region = "capetown", kind = "bokaap", title = "Bo-Kaap houses",
		fact = "The Bo-Kaap neighbourhood is famous for its brightly painted houses on steep cobbled streets. It is the home of Cape Town's Cape Malay community." },
	{ id = "penguins", region = "capetown", kind = "penguins", title = "African penguins",
		fact = "African penguins live on Boulders Beach near Cape Town. They bray like donkeys, so people once called them jackass penguins!" },
	{ id = "goodhope", region = "capetown", kind = "capesign", title = "Cape of Good Hope",
		fact = "The Cape of Good Hope is a rocky point south of Cape Town. For hundreds of years, ships sailing between Europe and Asia went round it." },
	{ id = "protea", region = "capetown", kind = "protea", title = "King protea",
		fact = "The king protea is South Africa's national flower. Its flower head can be as big as a dinner plate." },
	{ id = "springbok", region = "capetown", kind = "springbok", title = "Springbok",
		fact = "The springbok, a small antelope that leaps high in the air when it is excited, is South Africa's national animal." },
	{ id = "noongun", region = "capetown", kind = "noongun", title = "Noon Gun",
		fact = "Every day except Sunday, a cannon called the Noon Gun fires from Signal Hill at 12 o'clock. Ships used it to set their clocks, and it has fired since 1806." },
	{ id = "robben", region = "capetown", kind = "ferryboat", title = "Robben Island ferry",
		fact = "Nelson Mandela was kept in prison on Robben Island for 18 years. He later became South Africa's first president elected by all its people, in 1994." },
	-- OCEAN EXPLORER (build 126): on the sand near the water, 4 at Miami Beach, 4 at California Beach
	{ id = "dolphin", region = "ocean", kind = "dolphin", beach = "miami", d = 228, s = -100, title = "Bottlenose dolphin",
		fact = "Dolphins breathe air through a blowhole on top of their head. They rest one half of the brain at a time, so they can keep swimming and come up to breathe." },
	{ id = "seaturtle", region = "ocean", kind = "seaturtle", beach = "miami", d = 222, s = -40, title = "Sea turtle nest",
		fact = "Sea turtles have lived in the oceans for over 100 million years. A mother crawls onto the beach at night to lay about 100 eggs in the sand, often on the beach where she hatched." },
	{ id = "jelly", region = "ocean", kind = "jelly", beach = "miami", d = 232, s = 40, title = "Moon jellyfish",
		fact = "Jellyfish have no brain, heart or bones and are about 95% water. They lived in the sea long before the dinosaurs. Never touch one on the beach: it can still sting!" },
	{ id = "pelican", region = "ocean", kind = "pelican", beach = "miami", d = 216, s = 100, title = "Brown pelican",
		fact = "Brown pelicans dive head-first into the sea to catch fish. Their throat pouch scoops up fish and water, then they let the water drain out before swallowing." },
	{ id = "whale", region = "ocean", kind = "whale", beach = "california", d = 172, s = 60, title = "Gray whale tail",
		fact = "Gray whales swim about 10,000 miles every year between Alaska and Mexico, right past the California coast. It is one of the longest trips of any mammal." },
	{ id = "octopus", region = "ocean", kind = "octopus", beach = "california", d = 168, s = 22, title = "Octopus",
		fact = "An octopus has 8 arms, 3 hearts and blue blood. It can change colour in a flash to hide, squeeze through tiny gaps and squirt ink to escape." },
	{ id = "seastar", region = "ocean", kind = "seastar", beach = "california", d = 164, s = -12, title = "Sea star",
		fact = "Sea stars, or starfish, are not fish at all. Most have 5 arms, no brain and no blood, and many can grow back an arm that is lost." },
	{ id = "crab", region = "ocean", kind = "crab", beach = "california", d = 160, s = -66, title = "Hermit crab",
		fact = "Crabs walk sideways because of the way their legs bend. A hermit crab has a soft body, so it lives in an empty shell and moves to a bigger one as it grows." },
} :: { Landmark }

-- build 126: beach creatures stand on the sloping sand (BeachShape)
do
	local beaches = { miami = BeachShape.MIAMI, california = BeachShape.CALIFORNIA }
	for _, l in Landmarks.LIST do
		local b = l.beach and beaches[l.beach]
		if b then
			local g = BeachShape.ground(b, l.d :: number, l.s :: number)
			l.x, l.y, l.z = g.X, g.Y, g.Z
		end
	end
end

-- build 116: city landmarks stand on the city's landmark plots, in list order
do
	local slot: { [string]: number } = {}
	for _, l in Landmarks.LIST do
		if WorldCities.byId(l.region) then
			slot[l.region] = (slot[l.region] or 0) + 1
			l.x, l.z = WorldCities.plot(l.region, slot[l.region])
		end
	end
end

function Landmarks.inRegion(region: string): { Landmark }
	local out = {}
	for _, l in Landmarks.LIST do
		if l.region == region then
			table.insert(out, l)
		end
	end
	return out
end

return Landmarks
