-- EventService: événements aléatoires annoncés, temporisés, avec récompenses.
return function(S)
	local Workspace = game:GetService("Workspace")
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	local Config = S.GameConfig
	local EventConfig = S.EventConfig
	local RarityConfig = S.RarityConfig

	local Event = { Active = nil, MutationBoost = 1 }
	local Remotes = game.ReplicatedStorage.Remotes
	local savedLighting = nil
	local mega = nil

	function Event.GetMutationBoost()
		return Event.MutationBoost
	end

	local function pickEvent()
		local weighted = {}
		for _, e in ipairs(EventConfig.All) do
			weighted[e.Id] = e.Weight
		end
		return RarityConfig.RollWeighted(weighted)
	end

	local function randomFoodId()
		local foods = S.FoodConfig.All
		return foods[math.random(1, #foods)].Id
	end

	local function spawnFoodPickup(pos, foodId)
		local part = Instance.new("Part")
		part.Name = "FoodPickup"
		part.Size = Vector3.new(1.2, 1.2, 1.2)
		part.Shape = Enum.PartType.Ball
		part.Anchored = true
		part.CanCollide = false
		part.Color = S.FoodConfig.ById[foodId].Rarity and RarityConfig.Color(S.FoodConfig.ById[foodId].Rarity) or Color3.fromRGB(255, 200, 60)
		part.Position = pos
		local sv = Instance.new("StringValue")
		sv.Name = "FoodId"
		sv.Value = foodId
		sv.Parent = part
		local cd = Instance.new("ClickDetector")
		cd.MaxActivationDistance = 12
		cd.Parent = part
		local used = false
		cd.MouseClick:Connect(function(player)
			if used then return end
			if not S.Security.CheckDistance(player, part, 12) then return end
			used = true
			local data = S.Data.Get(player)
			data.Inventory[foodId] = (data.Inventory[foodId] or 0) + 1
			Remotes.Toast:FireClient(player, "Picked up " .. S.FoodConfig.ById[foodId].Name .. "!")
			S.MainServer.SyncState(player)
			part:Destroy()
		end)
		part.Parent = Workspace.EventDrops
	end

	local function startFoodStorm(duration)
		local plaza = Workspace.Map.Plaza.Bounds
		for i = 1, 14 do
			local pos = Vector3.new(
				plaza.Position.X + (math.random() * 2 - 1) * plaza.Size.X * 0.4,
				math.random(4, 12),
				plaza.Position.Z + (math.random() * 2 - 1) * plaza.Size.Z * 0.4
			)
			spawnFoodPickup(pos, randomFoodId())
		end
		task.delay(duration, function()
			for _, d in ipairs(Workspace.EventDrops:GetChildren()) do
				d:Destroy()
			end
		end)
	end

	local function startGiantEscape(duration)
		-- choisit un animal (évite les joueurs avec clôtures renforcées niveau 3+)
		local candidates = {}
		for id, a in pairs(S.Animal.ById) do
			local p = Players:GetPlayerByUserId(a.Data.Owner)
			if p and S.Economy.GetUpgradeLevel(p, "fences") < 3 and a.Data.Mutation ~= "GIANT" then
				table.insert(candidates, a)
			end
		end
		if #candidates == 0 then return false end
		local a = candidates[math.random(1, #candidates)]
		S.Animal.SetEscaped(a, true)
		a.Model:ScaleTo(3)
		a.Scale = 3
		a.Data.Value = math.floor(a.Data.Value * 3)
		a.Waypoint = nil
		local owner = Players:GetPlayerByUserId(a.Data.Owner)
		if owner then
			Remotes.Toast:FireClient(owner, "🚨 Your " .. a.Data.Species .. " ESCAPED and became GIANT!")
		end
		task.delay(duration, function()
			if a.Model and a.Model.Parent then
				S.Animal.SetEscaped(a, false)
				a.Model:ScaleTo(1)
				a.Scale = 1
				a.Data.Value = S.Animal.ComputeValue(a.Data.Species, a.Data.Mutation)
				a.Waypoint = nil
			end
		end)
		return true
	end

	local function startBlackout(duration)
		savedLighting = {
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			ClockTime = Lighting.ClockTime,
		}
		Lighting.Brightness = 0.15
		Lighting.Ambient = Color3.fromRGB(20, 20, 35)
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("PointLight") and d.Name == "LampLight" then
				d.Enabled = false
			end
		end
		task.delay(duration, function()
			if savedLighting then
				Lighting.Brightness = savedLighting.Brightness
				Lighting.Ambient = savedLighting.Ambient
				Lighting.ClockTime = savedLighting.ClockTime
			end
			for _, d in ipairs(Workspace:GetDescendants()) do
				if d:IsA("PointLight") and d.Name == "LampLight" then
					d.Enabled = true
				end
			end
		end)
	end

	local function startGolden(duration)
		local enc = S.Animal.Enclosures[Config.SecretZone]
		if not enc then return false end
		local species = S.AnimalConfig.All[math.random(1, #S.AnimalConfig.All)]
		local tpl = game.ReplicatedStorage.Templates.Animals:FindFirstChild(species.Template)
		if not tpl then return false end
		local model = tpl:Clone()
		model.Name = "GoldenAnimal"
		local id = "GOLDEN_" .. tostring(tick())
		model:SetAttribute("AnimalId", id)
		model:SetAttribute("Species", species.Id)
		model:SetAttribute("Owner", 0)
		model:SetAttribute("Mutation", "GOLDEN")
		model:ScaleTo(1.4)
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				p.Color = Color3.fromRGB(255, 210, 50)
			end
		end
		local light = Instance.new("PointLight")
		light.Name = "MutationLight"
		light.Color = Color3.fromRGB(255, 220, 80)
		light.Brightness = 5
		light.Range = 20
		light.Parent = model.PrimaryPart
		local b = enc.Bounds
		model.PrimaryPart.CFrame = CFrame.new(b.Position.X, tpl.PrimaryPart.Position.Y * 1.4, b.Position.Z)
		model.Parent = Workspace.Zoo
		S.Animal.ById[id] = {
			Model = model, Scale = 1.4, Escaped = false, Phase = 0,
			Data = { Id = id, Species = species.Id, Mutation = "GOLDEN", Enclosure = Config.SecretZone, Owner = 0, Value = 500, Golden = true },
		}
		task.delay(duration, function()
			S.Animal.Remove(id)
		end)
		return true
	end

	function Event.EndMega(a)
		if mega == a then
			mega = nil
		end
		S.Animal.Remove(a.Data.Id)
	end

	local function startMega(duration)
		local enc = S.Animal.Enclosures[Config.DangerZone]
		if not enc then return false end
		local tpl = game.ReplicatedStorage.Templates.Animals:FindFirstChild("Fluffzilla")
		if not tpl then return false end
		local model = tpl:Clone()
		model.Name = "MegaMonster"
		local id = "MEGA_" .. tostring(tick())
		model:SetAttribute("AnimalId", id)
		model:SetAttribute("Species", "Fluffzilla")
		model:SetAttribute("Owner", 0)
		model:SetAttribute("Mutation", "GIANT")
		model:ScaleTo(6)
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				p.Color = Color3.fromRGB(200, 40, 60)
			end
		end
		local light = Instance.new("PointLight")
		light.Name = "MutationLight"
		light.Color = Color3.fromRGB(255, 40, 60)
		light.Brightness = 6
		light.Range = 30
		light.Parent = model.PrimaryPart
		local b = enc.Bounds
		model.PrimaryPart.CFrame = CFrame.new(b.Position.X, tpl.PrimaryPart.Position.Y * 6, b.Position.Z)
		model.Parent = Workspace.Zoo
		mega = {
			Model = model, Scale = 6, Escaped = false, Phase = 0, Feeds = 0, Feeders = {},
			Data = { Id = id, Species = "Fluffzilla", Mutation = "GIANT", Enclosure = Config.DangerZone, Owner = 0, Value = 2000, Mega = true },
		}
		S.Animal.ById[id] = mega
		task.delay(duration, function()
			if mega then
				Event.EndMega(mega)
			end
		end)
		return true
	end

	function Event.Start(eventId)
		if Event.Active then return end
		local cfg = EventConfig.ById[eventId]
		if not cfg then return end
		Event.Active = cfg
		Remotes.EventAnnounce:FireAllClients(cfg.Id, cfg.Duration)
		for _, p in ipairs(Players:GetPlayers()) do
			local data = S.Data.Get(p)
			data.Stats.Events += 1
			S.Quest.Progress(p, "event", 1)
		end
		local started = true
		if eventId == "GIANT_ESCAPE" then
			started = startGiantEscape(cfg.Duration)
		elseif eventId == "FOOD_STORM" then
			startFoodStorm(cfg.Duration)
		elseif eventId == "MUTATION_NIGHT" then
			Event.MutationBoost = 5
			task.delay(cfg.Duration, function() Event.MutationBoost = 1 end)
		elseif eventId == "ZOO_BLACKOUT" then
			startBlackout(cfg.Duration)
		elseif eventId == "GOLDEN_ANIMAL" then
			started = startGolden(cfg.Duration)
		elseif eventId == "MEGA_MONSTER" then
			started = startMega(cfg.Duration)
		end
		if not started then
			Event.Active = nil
			return
		end
		task.delay(cfg.Duration, function()
			Event.Active = nil
			Remotes.EventEnd:FireAllClients(cfg.Id)
		end)
	end

	function Event.StartLoop()
		task.spawn(function()
			while true do
				task.wait(math.random(Config.EventMinInterval, Config.EventMaxInterval))
				if not Event.Active then
					Event.Start(pickEvent())
				end
			end
		end)
	end

	return Event
end
