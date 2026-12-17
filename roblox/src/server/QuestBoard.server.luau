-- QuestBoard.server.luau
-- Simple quest board on the plaza.
-- Shows the smart suggested next subject from GameLogic.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function build()
	local board = Instance.new("Part")
	board.Name = "QuestBoard"
	board.Size = Vector3.new(10, 6, 1)
	board.Position = Vector3.new(-20, 4, 15)
	board.Anchored = true
	board.Color = Color3.fromRGB(30, 27, 75)
	board.Material = Enum.Material.SmoothPlastic
	board.Parent = Workspace

	local sg = Instance.new("SurfaceGui", board)
	sg.Face = Enum.NormalId.Front
	local title = Instance.new("TextLabel", sg)
	title.Size = UDim2.new(1, 0, 0.25, 0)
	title.BackgroundTransparency = 1
	title.Text = "📜 Today's Quest"
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.TextColor3 = Color3.fromRGB(250, 204, 21)

	local body = Instance.new("TextLabel", sg)
	body.Name = "Body"
	body.Size = UDim2.new(1, -10, 0.7, 0)
	body.Position = UDim2.new(0, 5, 0.28, 0)
	body.BackgroundTransparency = 1
	body.Text = "Practice your weakest subject.\nStep on a portal or open Study."
	body.TextScaled = true
	body.Font = Enum.Font.Gotham
	body.TextColor3 = Color3.new(1, 1, 1)
	body.TextWrapped = true

	return board
end

local board = build()

-- Update suggestion every 15s if GameLogic is available
task.spawn(function()
	while true do
		task.wait(15)
		local ok, GameLogic = pcall(function()
			return require(script.Parent.GameLogic)
		end)
		if ok and GameLogic and GameLogic.suggestNext then
			local plrs = game.Players:GetPlayers()
			if #plrs > 0 then
				local sug = GameLogic.suggestNext(plrs[1])
				local body = board:FindFirstChild("Body", true)
				if body then
					body.Text = "Suggested next:\n" .. tostring(sug or "math") .. "\nKeep your streak!"
				end
			end
		end
	end
end)

return {}
