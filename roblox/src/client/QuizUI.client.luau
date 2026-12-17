-- Simple quiz screen: pick a subject, answer 5 questions, pass 4 of 5 to level up. The 3D world (portals per subject) comes next.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui"); gui.Name = "BecomingGenius"; gui.ResetOnSpawn = false; gui.Parent = player:WaitForChild("PlayerGui")
local frame = Instance.new("Frame"); frame.Size = UDim2.fromScale(0.9, 0.8); frame.Position = UDim2.fromScale(0.05, 0.1)
frame.BackgroundColor3 = Color3.fromRGB(30, 27, 75); frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 18)
local layout = Instance.new("UIListLayout", frame); layout.Padding = UDim.new(0, 10); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", frame).PaddingTop = UDim.new(0, 16)

local function clear() for _, c in ipairs(frame:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
local function label(text, size)
	local t = Instance.new("TextLabel"); t.Size = UDim2.new(0.92, 0, 0, size or 60); t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1); t.Font = Enum.Font.FredokaOne; t.TextScaled = true; t.TextWrapped = true; t.Text = text; t.Parent = frame
end
local function button(text, color, onClick)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(0.92, 0, 0, 56); b.BackgroundColor3 = color or Color3.fromRGB(250, 204, 21)
	b.TextColor3 = Color3.fromRGB(15, 23, 42); b.Font = Enum.Font.FredokaOne; b.TextScaled = true; b.Text = text; b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	b.Activated:Connect(onClick)
end

local menu
local function showQ(q, n, total)
	clear(); label(("Question %d of %d"):format(n, total), 30); label(q.q, 110)
	for _, c in ipairs(q.choices) do
		button(c, nil, function()
			local r = remotes.Answer:InvokeServer(c)
			if not r then return menu() end
			clear(); label(r.ok and "✅ Correct!" or ("❌ It was: " .. r.correct), 60)
			if r.fact and r.fact ~= "" then label("💡 " .. r.fact, 90) end
			if r.done then
				label(("You got %d of %d"):format(r.right, total), 50)
				if r.levelUp then label(("⬆️ Level %d unlocked!"):format(r.levelUp), 50) end
				button("Back to subjects", nil, menu)
			else
				button("Next ▶", nil, function() showQ(r.nextQ, n + 1, total) end)
			end
		end)
	end
end

menu = function()
	clear(); label("🧠 Becoming Genius", 70)
	for _, s in ipairs(Config.Subjects) do
		button(s.name, s.color, function()
			local r = remotes.StartRound:InvokeServer(s.key)
			if r and r.first then label("", 1); showQ(r.first, 1, r.total) end
		end)
	end
end
menu()
