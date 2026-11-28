-- AnimalService: enclos, spawn, déplacement autonome, nourriture, évasions, collection.
return function(S)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")
	local Config = S.GameConfig
	local AnimalConfig = S.AnimalConfig
	local FoodConfig = S.FoodConfig
	local RarityConfig = S.RarityConfig
	local MutationConfig = S.MutationConfig

	local Animal = { ById = {}, Enclosures = {} }
	local Remotes = ReplicatedStorage.Remotes
	local lastFeed = {} -- [UserId] = tick

	function Animal.ComputeValue(speciesId, mutationId)
		local cfg = AnimalConfig.ById[speciesId]
		if not cfg then return 10 end
		local v = cfg.BaseValue * RarityConfig.Multiplier(cfg.Rarity)
		if mutationId and mutationId ~= "NONE" then
			local m = MutationConfig.ById[mutationId]
			if m then
				v *= m.Multiplier
			end
		end
		return math.floor(v)
	end

	function Animal.InitEnclosures()
		local encFolder = Workspace.Map.Enclosures
		for _, enc in ipairs(encFolder:GetChildren()) do
			local idVal = enc:FindFirstChild("EnclosureId")
			local bounds = enc:FindFirstChild("Bounds")
			if idVal and bounds then
				Animal.Enclosures[idVal.Value] = { Model = enc, Bounds = bounds }
			end
		end
	end

	function Animal.MaxAnimals(player)
		return Config.MaxAnimalsBase + 2 * S.Economy.GetUpgradeLevel(player, "capacity")
	end

	local function randomPointIn(bounds, margin)
		margin = margin or 0.35
		local p = bounds.Position
		local s = bounds.Size
		return Vector3.new(
			p.X + (math.random() * 2 - 1) * s.X * 0.5 * (1 - margin),
			0,
			p.Z + (math.random() * 2 - 1) * s.Z * 0.5 * (1 - margin)
		)
	end

	function Animal.Spawn(player, speciesId, enclosureId, mutationId)
		local cfg = AnimalConfig.ById[speciesId]
		if not cfg then return nil end
		enclosureId = enclosureId or cfg.Enclosure
		local enc = Animal.Enclosures[enclosureId]
		if not enc then return nil end
		local data = S.Data.Get(player)
		if #data.Animals >= Animal.MaxAnimals(player) then
			Remotes.Toast:FireClient(player, "Zoo full! Upgrade Pen Capacity.")
			return nil
		end
		local tpl = ReplicatedStorage.Templates.Animals:FindFirstChild(cfg.Template)
		if not tpl then return nil end
		local model = tpl:Clone()
		local id = HttpService:GenerateGUID(false)
		model.Name = "Animal_" .. id
		model:SetAttribute("AnimalId", id)
		model:SetAttribute("Species", speciesId)
		model:SetAttribute("Owner", player.UserId)
		model:SetAttribute("Mutation", mutationId or "NONE")
		local baseY = tpl.PrimaryPart.Position.Y
		local pos = randomPointIn(enc.Bounds, 0.3)
		model.PrimaryPart.CFrame = CFrame.new(pos.X, baseY, pos.Z)
		model.Parent = Workspace.Zoo

		local rec = {
			Model = model, Data = {
				Id = id, Species = speciesId, Mutation = mutationId or "NONE",
				Enclosure = enclosureId, Owner = player.UserId,
				Value = Animal.ComputeValue(speciesId, mutationId),
			},
			Scale = 1, Escaped = false, Waypoint = nil, Phase = math.random() * 10,
		}
		Animal.ById[id] = rec
		table.insert(data.Animals, rec.Data)
		Animal.RecordCollection(player, speciesId, mutationId or "NONE")
		Remotes.AnimalSpawned:FireAllClients(id, speciesId, mutationId or "NONE", player.UserId, enclosureId)
		return model, rec
	end

	function Animal.SpawnEgg(player, tier)
		local pool = {}
		for _, a in ipairs(AnimalConfig.All) do
			local r = a.Rarity
			local w = RarityConfig.Get(r).Weight
			if tier == "common" and (r == "MYTHIC" or r == "SECRET") then
				w = 0
			elseif tier == "rare" then
				if r == "COMMON" then w = w * 0.3 elseif r == "UNCOMMON" then w = w * 0.6 else w = w * 2 end
			elseif tier == "mythic" then
				if r == "COMMON" or r == "UNCOMMON" then w = w * 0.2 elseif r == "RARE" then w = w * 0.5 else w = w * 3 end
			end
			pool[a.Id] = w
		end
		local speciesId = RarityConfig.RollWeighted(pool)
		if not speciesId then speciesId = "Blobcat" end
		local model = Animal.Spawn(player, speciesId)
		if model then
			Remotes.Toast:FireClient(player, "🥚 Hatched: " .. AnimalConfig.ById[speciesId].Name .. "!")
			S.Quest.Progress(player, "species", 1)
			S.MainServer.SyncState(player)
		end
	end

	function Animal.EnsureStarter(player)
		local data = S.Data.Get(player)
		if #data.Animals == 0 then
			Animal.Spawn(player, "Blobcat", "meadow")
		end
	end

	function Animal.RecordCollection(player, speciesId, mutationId)
		local data = S.Data.Get(player)
		local col = data.Collection[speciesId]
		if not col then
			col = {}
			data.Collection[speciesId] = col
			data.Stats.SpeciesFound += 1
			S.Quest.Progress(player, "species", 1)
			-- récompenses de collection
			local milestones = { [5] = { Coins = 500, Gems = 10 }, [10] = { Coins = 2000, Gems = 30 }, [12] = { Coins = 10000, Gems = 100 } }
			local m = milestones[data.Stats.SpeciesFound]
			if m then
				S.Economy.Add(player, "Coins", m.Coins)
				S.Economy.Add(player, "Gems", m.Gems)
				Remotes.Toast:FireClient(player, "📖 Collection milestone: " .. data.Stats.SpeciesFound .. " species!")
			end
		end
		col[mutationId or "BASE"] = true
	end

	-- Boucle de déplacement autonome (waypoints aléatoires, clampés dans l'enclos).
	function Animal.StartMovementLoop()
		task.spawn(function()
			while true do
				task.wait(0.3)
				for id, a in pairs(Animal.ById) do
					local root = a.Model and a.Model.PrimaryPart
					if root and a.Model.Parent then
						local bounds
						if a.Escaped then
							bounds = Workspace.Map:FindFirstChild("MapBounds")
						else
							local enc = Animal.Enclosures[a.Data.Enclosure]
							bounds = enc and enc.Bounds
						end
						if bounds then
							if not a.Waypoint or (Vector3.new(root.Position.X, 0, root.Position.Z) - a.Waypoint).Magnitude < 2.5 then
								a.Waypoint = randomPointIn(bounds, a.Escaped and 0.05 or 0.35)
							end
							local dir = a.Waypoint - Vector3.new(root.Position.X, 0, root.Position.Z)
							local speed = (a.Escaped and 10 or 5) * (a.Data.Mutation == "GIANT" and 0.6 or 1)
							if dir.Magnitude > 0.5 then
								local step = dir.Unit * math.min(speed * 0.3, dir.Magnitude)
								local newPos = root.Position + step
								local hop = math.abs(math.sin(tick() * 6 + a.Phase)) * 0.35
								local baseY = a.BaseY or root.Position.Y
								a.BaseY = baseY
								root.CFrame = CFrame.new(newPos.X, baseY + hop, newPos.Z) * CFrame.Angles(0, math.atan2(-step.X, -step.Z), 0)
							end
						end
					end
				end
			end
		end)
	end

	function Animal.HandleFeed(player, animalId, foodId)
		animalId = S.Security.SanitizeId(animalId)
		foodId = S.Security.SanitizeId(foodId)
		local a = animalId and Animal.ById[animalId]
		local food = foodId and FoodConfig.ById[foodId]
		if not a or not food or not a.Model or not a.Model.Parent then return end
		if not S.Security.CheckDistance(player, a.Model.PrimaryPart, Config.InteractDistance) then
			Remotes.Toast:FireClient(player, "Too far away!")
			return
		end
		local now = tick()
		local cooldown = Config.FeedCooldownBase * (1 - 0.10 * S.Economy.GetUpgradeLevel(player, "feedspeed"))
		if (lastFeed[player.UserId] or 0) + math.max(0.2, cooldown) > now then return end
		lastFeed[player.UserId] = now

		local data = S.Data.Get(player)
		if (data.Inventory[foodId] or 0) <= 0 then
			Remotes.Toast:FireClient(player, "You don't have this food!")
			return
		end
		data.Inventory[foodId] -= 1

		-- probabilité de mutation: config * luck * événement (jamais envoyée par le client)
		local mutChance = food.MutationChance * S.Mutation.LuckMultiplier(player) * S.Mutation.EventBoost()
		local mutated = false
		if math.random() < mutChance then
			local mid = S.Mutation.Roll()
			if mid and S.Mutation.Apply(a, mid) then
				mutated = true
				data.Stats.Mutations += 1
				S.Quest.Progress(player, "mutate", 1)
				Animal.RecordCollection(player, a.Data.Species, mid)
			end
		end

		local own = a.Data.Owner == player.UserId
		local reward = math.floor(a.Data.Value * food.CoinMultiplier * S.Economy.FoodQualityMultiplier(player) * (own and 1 or 0.25) * (mutated and 2 or 1))
		S.Economy.Add(player, "Coins", reward)
		data.Stats.Feeds += 1
		S.Quest.Progress(player, "feed", 1)
		if a.Escaped then
			S.Quest.Progress(player, "giant", 1)
		end
		if a.Data.Golden then
			S.Economy.Add(player, "Coins", 2000)
			S.Economy.Add(player, "Gems", 20)
			Remotes.Toast:FireClient(player, "✨ You fed the GOLDEN animal! +2000 coins +20 gems!")
		end
		if a.Data.Mega then
			a.Feeds = (a.Feeds or 0) + 1
			a.Feeders = a.Feeders or {}
			a.Feeders[player.UserId] = true
			if a.Feeds >= 5 then
				for uid in pairs(a.Feeders) do
					local p = Players:GetPlayerByUserId(uid)
					if p then
						S.Economy.Add(p, "Coins", 1500)
						S.Economy.Add(p, "Gems", 15)
						Remotes.Toast:FireClient(p, "👹 MEGA MONSTER fed! +1500 coins +15 gems!")
					end
				end
				S.Event.EndMega(a)
			end
		end
		Remotes.AnimalReact:FireAllClients(animalId, mutated and "mutate" or "happy")
		if mutated then
			Remotes.AnimalMutated:FireAllClients(animalId, a.Data.Mutation)
		end
		S.MainServer.SyncState(player)
	end

	function Animal.SetEscaped(a, escaped)
		a.Escaped = escaped
	end

	function Animal.Remove(id)
		local a = Animal.ById[id]
		if a and a.Model then
			a.Model:Destroy()
		end
		Animal.ById[id] = nil
	end

	function Animal.RemovePlayerAnimals(userId)
		for id, a in pairs(Animal.ById) do
			if a.Data.Owner == userId then
				Animal.Remove(id)
			end
		end
	end

	return Animal
end
