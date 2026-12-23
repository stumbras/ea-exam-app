-- Moves.server.luau (build 48)
-- Punch, kick and wave for every player. The server swings the arm or leg joint so everyone
-- sees it. Kid-safe: moves only ever bump the helper robots, never other players.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Chat = game:GetService("Chat")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local moveEv = Instance.new("RemoteEvent")
moveEv.Name = "Move"
moveEv.Parent = remotes

local lastMove: { [Player]: number } = {}
local busy: { [Motor6D]: boolean } = {}

local OUCH = {
	"Whoa! Nice one!",
	"Bonk! My circuits felt that.",
	"Good hit! Now try a quiz.",
	"Hey! I am a helper, not a punching bag. Okay, one more.",
	"Beep! That tickles.",
}

-- Finds a limb joint on R15 (joint inside the limb) or R6 (joint inside the torso).
local function joint(char: Model, limb: string, r15: string, r6: string): (Motor6D?, boolean)
	local part = char:FindFirstChild(limb)
	local j = part and part:FindFirstChild(r15)
	if j and j:IsA("Motor6D") then
		return j, false
	end
	local torso = char:FindFirstChild("Torso")
	local old = torso and torso:FindFirstChild(r6)
	if old and old:IsA("Motor6D") then
		return old, true
	end
	return nil, false
end

local function swing(j: Motor6D, turn: CFrame, out: number, back: number)
	if busy[j] then
		return
	end
	busy[j] = true
	local rest = j.C0
	local go = TweenService:Create(j, TweenInfo.new(out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { C0 = rest * turn })
	go:Play()
	task.delay(out + 0.05, function()
		if j.Parent then
			TweenService:Create(j, TweenInfo.new(back, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { C0 = rest }):Play()
		end
		task.delay(back + 0.02, function()
			if j.Parent then
				j.C0 = rest
			end
			busy[j] = nil
		end)
	end)
end

-- A helper robot standing right in front of the player hops and says something.
local function bump(root: BasePart)
	local reach = root.Position + root.CFrame.LookVector * 3.5
	for _, thing in workspace:GetChildren() do
		if thing:IsA("Model") and not Players:GetPlayerFromCharacter(thing) then
			local hum = thing:FindFirstChildOfClass("Humanoid")
			local other = thing:FindFirstChild("HumanoidRootPart")
			local head = thing:FindFirstChild("Head")
			if hum and other and other:IsA("BasePart") and (other.Position - reach).Magnitude < 5 then
				other.AssemblyLinearVelocity = Vector3.new(0, 26, 0) + root.CFrame.LookVector * 8
				if head then
					pcall(function()
						Chat:Chat(head, OUCH[math.random(#OUCH)], Enum.ChatColor.White)
					end)
				end
				return
			end
		end
	end
end

moveEv.OnServerEvent:Connect(function(plr, move)
	if type(move) ~= "string" then
		return
	end
	local now = os.clock()
	if now - (lastMove[plr] or 0) < 0.35 then
		return
	end
	lastMove[plr] = now
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and root and root:IsA("BasePart") and hum and hum.Health > 0) then
		return
	end
	if plr:GetAttribute("Flying") or plr:GetAttribute("InBattle") then
		return
	end
	if move == "punch" then
		local j, old = joint(char, "RightUpperArm", "RightShoulder", "Right Shoulder")
		if j then
			swing(j, if old then CFrame.Angles(0, 0, math.rad(95)) else CFrame.Angles(math.rad(95), 0, 0), 0.1, 0.18)
			bump(root)
		end
	elseif move == "kick" then
		local j, old = joint(char, "RightUpperLeg", "RightHip", "Right Hip")
		if j then
			swing(j, if old then CFrame.Angles(0, 0, math.rad(80)) else CFrame.Angles(math.rad(80), 0, 0), 0.12, 0.22)
			bump(root)
		end
	elseif move == "wave" then
		local j = joint(char, "LeftUpperArm", "LeftShoulder", "Left Shoulder")
		if j then
			swing(j, CFrame.Angles(0, 0, math.rad(-150)), 0.25, 0.5)
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	lastMove[plr] = nil
end)
