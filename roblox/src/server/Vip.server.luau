-- Vip.server.luau
-- Tomas and the owner get unlocked reels and 50 tickets once per UTC day.
-- Lookups happen once at server start. No admin powers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vip = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Vip"))

local REELS = {
	"r_botdance",
	"r_vacuum",
	"r_rap",
	"r_countdown",
	"r_bloopers",
	"r_dancebattle",
	"r_jokes",
	"r_cooking",
	"r_cookiecourt",
	"r_party",
}

local ids: { number } = {}
for _, name in Vip.names do
	local ok, id = pcall(function()
		return Players:GetUserIdFromNameAsync(name)
	end)
	if ok and type(id) == "number" then
		table.insert(ids, id)
	else
		warn("[Vip] could not look up " .. name)
	end
end

local function ticketsOf(plr: Player): IntValue
	local folder = plr:FindFirstChild("AppData")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "AppData"
		folder.Parent = plr
	end
	local tickets = folder:FindFirstChild("Tickets")
	if tickets and tickets:IsA("IntValue") then
		return tickets
	end
	local created = Instance.new("IntValue")
	created.Name = "Tickets"
	created.Parent = folder
	return created
end

local function grant(plr: Player)
	local started = os.clock()
	while plr.Parent and not plr:GetAttribute("ProfileLoaded") and os.clock() - started < 20 do
		task.wait(0.2)
	end
	if not plr.Parent or not Vip.has(plr.UserId, ids) then
		return
	end
	plr:SetAttribute("Vip", true)
	for _, reel in REELS do
		plr:SetAttribute("Unlocked_" .. reel, true)
	end
	local today = math.floor(os.time() / 86400)
	local last = plr:GetAttribute("VipTicketDay")
	if type(last) ~= "number" then
		last = 0
	end
	local gift = Vip.dailyTickets(last, today)
	if gift > 0 then
		local tickets = ticketsOf(plr)
		tickets.Value += gift
		plr:SetAttribute("Tickets", tickets.Value)
		plr:SetAttribute("VipTicketDay", today)
	end
end

local function watch(plr: Player)
	task.spawn(grant, plr)
end

Players.PlayerAdded:Connect(watch)
for _, plr in Players:GetPlayers() do
	watch(plr)
end
