-- Teleport.luau (build 110)
-- Puts a player's character somewhere so that it sticks. Mac's test: after riding the train the server
-- set root.CFrame right after removing the weld, but the client owns the character again and kept its
-- own spot, so the kid was left 45 studs up on the track. So: move the whole character on the server,
-- repeat shortly after, and also ask the client to move itself (client/MoveMe.client.luau watches MoveMeTo).

local Teleport = {}

function Teleport.place(plr: Player, cf: CFrame)
	local char = plr.Character
	if not char then
		return
	end
	local function go()
		if char.Parent then
			char:PivotTo(cf)
			local root = char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end
	end
	go()
	plr:SetAttribute("MoveMeTo", nil)
	plr:SetAttribute("MoveMeTo", cf)
	task.delay(0.25, go)
	task.delay(0.7, go)
	task.delay(1.5, function()
		if plr:GetAttribute("MoveMeTo") == cf then
			plr:SetAttribute("MoveMeTo", nil)
		end
	end)
end

return Teleport
