-- Landmarks.luau (build 113)
-- Owner: "in cities and places put many realistic artifacts, special objects specific to those places,
-- so just exploring teaches about those real places" (main goal: Becoming Genius).
-- 8 real things per region. Walk up to one and you DISCOVER it: a true fact, +1 ticket, a stamp in
-- your Explorer book (saved as Stamp_lm_<id>). All 8 in a region = region expert bonus.
-- Spots were picked on the simulator map: on open land, off roads, near a road so you see them.
-- Pure data (tested in tests/landmarks.luau). Server/Landmarks.server.luau builds and runs them.

local Landmarks = {}

export type Landmark = { id: string, region: string, title: string, fact: string, kind: string, x: number, z: number, face: number? }

Landmarks.REGIONS = {
	florida = { name = "Florida", box = { -210, 210, -690, -430 } },
	california = { name = "California", box = { -295, 125, 430, 690 } },
	colorado = { name = "Colorado", box = { -760, -200, -150, 270 } },
	newyork = { name = "New York", box = { -760, -400, 300, 770 } },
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
	{ id = "redrocks", region = "colorado", kind = "redrocks", x = -320, z = 80, title = "Red Rocks",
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
} :: { Landmark }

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
