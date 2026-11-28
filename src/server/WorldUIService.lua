-- WorldUIService: construit côté serveur les pancartes 3D (BillboardGui) et les
-- panneaux de classement à partir des StringValue posées dans la map par le générateur.
return function(S)
	local Workspace = game:GetService("Workspace")

	local WorldUI = {}
	local boardLabels = {} -- [boardKey] = { TextLabel }

	local function addSignBillboard(part)
		local sv = part:FindFirstChild("SignText")
		if not sv then return end
		local gui = Instance.new("BillboardGui")
		gui.Name = "SignGui"
		gui.AlwaysOnTop = true
		gui.Size = UDim2.new(part.Size.X, 0, part.Size.Y, 0)
		gui.StudsOffset = Vector3.new(0, 0, 0)
		gui.Parent = part
		local label = Instance.new("TextLabel")
		label.Name = "SignLabel"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Font = Enum.Font.SourceSansBold
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextStrokeTransparency = 0.2
		label.Text = sv.Value
		label.Parent = gui
		local colorSv = part:FindFirstChild("SignColor")
		if colorSv then
			local hex = tonumber(colorSv.Value, 16)
			if hex then
				label.TextColor3 = Color3.fromRGB((hex >> 16) % 256, (hex >> 8) % 256, hex % 256)
			end
		end
		return label
	end

	function WorldUI.BuildSigns()
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("Part") and d:FindFirstChild("SignText") then
				addSignBillboard(d)
			end
		end
	end

	function WorldUI.BuildBoards()
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("Part") and d:FindFirstChild("Board") then
				local key = d.Board.Value
				local label = addSignBillboard(d)
				if label then
					label.TextScaled = false
					label.TextSize = 28
					table.insert(boardLabels, { Key = key, Label = label })
				end
			end
		end
	end

	function WorldUI.BuildNPC()
		local npc = Workspace.Map:FindFirstChild("GuideNPC")
		if not npc then return end
		local root = npc.PrimaryPart or npc:FindFirstChildWhichIsA("BasePart")
		if not root then return end
		local gui = Instance.new("BillboardGui")
		gui.Name = "NameGui"
		gui.AlwaysOnTop = true
		gui.Size = UDim2.new(4, 0, 1, 0)
		gui.StudsOffset = Vector3.new(0, 2.5, 0)
		gui.Parent = root
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 0.4
		label.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
		label.TextColor3 = Color3.fromRGB(255, 230, 100)
		label.Font = Enum.Font.SourceSansBold
		label.TextSize = 24
		local sv = npc:FindFirstChild("NPCText")
		label.Text = sv and sv.Value or "Guide"
		label.Parent = gui
	end

	function WorldUI.RefreshBoards()
		for _, b in ipairs(boardLabels) do
			local top = S.Leaderboard.GetTop(b.Key, 5)
			local lines = { "🏆 " .. b.Key .. " TOP" }
			for i, e in ipairs(top) do
				table.insert(lines, i .. ". " .. e.Name .. " - " .. e.Value)
			end
			b.Label.Text = table.concat(lines, "\n")
		end
	end

	function WorldUI.StartBoardLoop()
		task.spawn(function()
			while true do
				task.wait(S.GameConfig.BoardRefresh)
				WorldUI.RefreshBoards()
			end
		end)
	end

	function WorldUI.Init()
		WorldUI.BuildSigns()
		WorldUI.BuildBoards()
		WorldUI.BuildNPC()
		WorldUI.StartBoardLoop()
	end

	return WorldUI
end
