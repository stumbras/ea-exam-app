-- CrashSystem.luau (ModuleScript, required by EVCityZone.luau)
-- Detects high-speed impacts and creates crash debris + slowdown.
-- Works with any unanchored vehicle.

local CrashSystem = {}

local lastCrash = {}

local function onTouched(hit, vehicle)
	if not hit or not hit.Parent then return end
	-- Ignore our own debris and parts of the same car, and crash at most once a second.
	if hit.Name == "Debris" or hit:IsDescendantOf(vehicle.Parent) then return end
	if lastCrash[vehicle] and os.clock() - lastCrash[vehicle] < 1 then return end
	local speed = vehicle.AssemblyLinearVelocity.Magnitude
	if speed < 25 then return end

	-- Crash!
	lastCrash[vehicle] = os.clock()
	local PhysicsKit = require(script.Parent.PhysicsKit)
	PhysicsKit.debris(vehicle.Position, 8, vehicle.Parent)

	-- Slow the vehicle
	vehicle.AssemblyLinearVelocity = vehicle.AssemblyLinearVelocity * 0.3

	-- Notify player if seated
	local seat = vehicle:FindFirstChildOfClass("VehicleSeat")
	if seat and seat.Occupant then
		local plr = game.Players:GetPlayerFromCharacter(seat.Occupant.Parent)
		if plr then
			plr:SetAttribute("LastCrash", os.clock())
		end
	end
end

function CrashSystem.watch(vehicleModel)
	local body = vehicleModel.PrimaryPart or vehicleModel:FindFirstChild("Body")
	if not body then return end
	body.Touched:Connect(function(hit)
		onTouched(hit, body)
	end)
end

return CrashSystem
