-- SkyPilot.client.luau
-- Throttle, pitch, and roll for the local plane. On-screen buttons plus keys.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Flight = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Flight"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local player = Players.LocalPlayer
local exitEv = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SkyExit") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "SkyPilot"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 80
gui.Parent = player:WaitForChild("PlayerGui")

local hud = Instance.new("TextLabel")
hud.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
hud.BackgroundTransparency = 0.2
hud.Position = UDim2.new(0.5, 0, 0, 28)
hud.AnchorPoint = Vector2.new(0.5, 0)
hud.Size = UDim2.new(0.92, 0, 0, 52)
hud.Font = Enum.Font.GothamBold
hud.TextSize = 16
hud.TextColor3 = Color3.new(1, 1, 1)
hud.TextWrapped = true
hud.Text = ""
hud.Parent = gui
local hudCorner = Instance.new("UICorner")
hudCorner.CornerRadius = UDim.new(0, 10)
hudCorner.Parent = hud

local stick = { thr = 0, pitch = 0, roll = 0 }
local gear = true
local flaps = false
local keys: { [Enum.KeyCode]: boolean } = {}
local state: any = nil
local riding: Model? = nil

local function tap(control: string)
	stick.thr, stick.pitch, stick.roll = Flight.nudge(stick.thr, stick.pitch, stick.roll, control)
end

local function chip(text: string, x: number, y: number, control: string)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(0.22, 0.07)
	b.Position = UDim2.fromScale(x, y)
	b.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
	b.TextColor3 = Color3.fromRGB(30, 27, 75)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.ZIndex = 5
	b.Parent = gui
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	b.Activated:Connect(function()
		SoundPlayer.play("click")
		tap(control)
	end)
end

chip("Throttle +", 0.02, 0.72, "throttle+")
chip("Throttle -", 0.26, 0.72, "throttle-")
chip("Nose up", 0.52, 0.72, "nose+")
chip("Nose down", 0.76, 0.72, "nose-")
chip("Left", 0.02, 0.81, "left")
chip("Right", 0.26, 0.81, "right")

local function toggle(text: string, x: number, apply: () -> ())
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromScale(0.22, 0.07)
	b.Position = UDim2.fromScale(x, 0.81)
	b.BackgroundColor3 = Color3.fromRGB(224, 242, 254)
	b.TextColor3 = Color3.fromRGB(30, 27, 75)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.Parent = gui
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = b
	b.Activated:Connect(function()
		SoundPlayer.play("click")
		apply()
	end)
end

toggle("Gear", 0.52, function()
	gear = not gear
end)
toggle("Flaps", 0.76, function()
	flaps = not flaps
end)

local exitBtn = Instance.new("TextButton")
exitBtn.Size = UDim2.fromScale(0.3, 0.06)
exitBtn.Position = UDim2.fromScale(0.35, 0.9)
exitBtn.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
exitBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
exitBtn.Font = Enum.Font.FredokaOne
exitBtn.TextScaled = true
exitBtn.Text = "Exit to hangar"
exitBtn.Parent = gui
local exitCorner = Instance.new("UICorner")
exitCorner.CornerRadius = UDim.new(0, 10)
exitCorner.Parent = exitBtn
exitBtn.Activated:Connect(function()
	SoundPlayer.play("click")
	exitEv:FireServer()
	gui.Enabled = false
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	keys[input.KeyCode] = true
	if input.KeyCode == Enum.KeyCode.G then
		gear = not gear
	elseif input.KeyCode == Enum.KeyCode.F then
		flaps = not flaps
	end
end)
UserInputService.InputEnded:Connect(function(input)
	keys[input.KeyCode] = nil
end)

local function planeOf(): (Model?, BasePart?)
	local folder = workspace:FindFirstChild("SkyPlanes")
	if not folder then
		return nil, nil
	end
	for _, model in folder:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Pilot") == player.UserId then
			local root = model.PrimaryPart
			if root then
				return model, root
			end
		end
	end
	return nil, nil
end

RunService.Heartbeat:Connect(function(dt)
	local model, root = planeOf()
	if not model or not root then
		if riding then
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local cam = workspace.CurrentCamera
			if cam and humanoid then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = humanoid
			end
			Hud.set("sky", false)
		end
		gui.Enabled = false
		riding = nil
		state = nil
		return
	end
	gui.Enabled = true
	if model ~= riding or not state then
		riding = model
		gear = true
		flaps = false
		stick = { thr = 0, pitch = 0, roll = 0 }
		state = Flight.blank(root.Position.X, root.Position.Y, root.Position.Z)
		state.altitude = math.max(0, root.Position.Y - Flight.field.ground)
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraSubject = root
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.new((root.CFrame * CFrame.new(0, 6, 18)).Position, root.Position)
		end
		Hud.set("sky", true) -- hides the radio bar and the Battle button while flying
	end
	local stepDt = math.clamp(dt, 0, 0.1)
	-- Build 38: chase camera. Sits behind and above the tail, looks a little ahead of the nose,
	-- and eases into place so turns feel smooth.
	local chaseCam = workspace.CurrentCamera
	if chaseCam and chaseCam.CameraType == Enum.CameraType.Scriptable then
		local eye = (root.CFrame * CFrame.new(0, 6, 18)).Position
		local look = (root.CFrame * CFrame.new(0, 1, -10)).Position
		chaseCam.CFrame = chaseCam.CFrame:Lerp(CFrame.new(eye, look), math.clamp(stepDt * 6, 0, 1))
	end
	if keys[Enum.KeyCode.W] then
		stick.thr = math.clamp(stick.thr + stepDt * 0.5, 0, 1)
	elseif keys[Enum.KeyCode.S] then
		stick.thr = math.clamp(stick.thr - stepDt * 0.5, 0, 1)
	end
	if keys[Enum.KeyCode.Up] then
		stick.pitch = math.clamp(stick.pitch + stepDt * 18, -20, 22)
	elseif keys[Enum.KeyCode.Down] then
		stick.pitch = math.clamp(stick.pitch - stepDt * 18, -20, 22)
	end
	if keys[Enum.KeyCode.Left] then
		stick.roll = math.clamp(stick.roll - stepDt * 24, -35, 35)
	elseif keys[Enum.KeyCode.Right] then
		stick.roll = math.clamp(stick.roll + stepDt * 24, -35, 35)
	end
	state.throttle = stick.thr
	state.pitch = stick.pitch
	state.roll = stick.roll
	state.gear = gear
	state.flaps = flaps
	state = Flight.step(state, stepDt, 0, 0, 0)
	state.throttle = stick.thr
	state.pitch = stick.pitch
	state.roll = stick.roll
	state.gear = gear
	state.flaps = flaps
	local pos = Vector3.new(state.x, Flight.field.ground + state.altitude, state.z)
	local cf = CFrame.new(pos)
		* CFrame.Angles(0, math.rad(state.heading), 0)
		* CFrame.Angles(math.rad(state.pitch), 0, math.rad(-state.roll))
	root.CFrame = cf
	root.AssemblyLinearVelocity = cf.LookVector * state.speed
	root:SetAttribute("Gear", gear)
	root:SetAttribute("Flaps", flaps)
	local velocity = root:FindFirstChild("FlightVelocity")
	if velocity and velocity:IsA("LinearVelocity") then
		velocity.VectorVelocity = cf.LookVector * state.speed
	end
	local align = root:FindFirstChild("FlightAlign")
	if align and align:IsA("AlignOrientation") then
		align.CFrame = cf
	end
	local stall = state.airborne and state.speed < Flight.stallSpeed(flaps)
	local warn = if stall then "  STALL — nose down" else ""
	hud.Text = string.format(
		"%.0f m/s   %.0f km/h   alt %.0f m   thr %.0f%%%s\n%s   %s",
		state.speed,
		state.speed * 3.6,
		state.altitude,
		state.throttle * 100,
		warn,
		if gear then "Gear down" else "Gear up",
		if flaps then "Flaps down" else "Flaps up"
	)
end)
