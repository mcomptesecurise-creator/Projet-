-- MutationService: tirage, application visuelle et machine à mutations.
-- Toutes les probabilités viennent des configs (jamais du client).
return function(S)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local Config = S.GameConfig
	local MutationConfig = S.MutationConfig
	local RarityConfig = S.RarityConfig

	local Mutation = {}
	local Remotes = ReplicatedStorage.Remotes

	local TINTS = {
		GOLD = Color3.fromRGB(255, 205, 40),
		TOXIC = Color3.fromRGB(90, 230, 70),
		ICE = Color3.fromRGB(160, 215, 255),
		FIRE = Color3.fromRGB(255, 110, 30),
		SHADOW = Color3.fromRGB(35, 25, 55),
		DIAMOND = Color3.fromRGB(200, 240, 255),
		COSMIC = Color3.fromRGB(120, 60, 220),
		RAINBOW = "RAINBOW",
	}

	function Mutation.LuckMultiplier(player)
		local luck = 1 + 0.20 * S.Economy.GetUpgradeLevel(player, "luck")
		local data = S.Data.Get(player)
		if data.Potions.LuckPotion and data.Potions.LuckPotion > tick() then
			luck *= 2
		end
		return luck
	end

	function Mutation.EventBoost()
		if S.Event and S.Event.GetMutationBoost then
			return S.Event.GetMutationBoost()
		end
		return 1
	end

	-- Tirage pondéré d'une mutation (poids des configs).
	function Mutation.Roll()
		local weighted = {}
		for _, m in ipairs(MutationConfig.All) do
			weighted[m.Id] = m.Weight
		end
		return RarityConfig.RollWeighted(weighted)
	end

	local function applyTint(model, tint)
		if tint == "NONE" or tint == nil then return end
		if tint == "RAINBOW" then
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					p.Color = Color3.fromHSV(math.random(), 0.8, 1)
				end
			end
			return
		end
		local c = TINTS[tint]
		if not c then return end
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				p.Color = c
			end
		end
	end

	local function addParticles(model, kind, color)
		if not kind then return end
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "MutationFx_" .. kind
		emitter.Rate = 20
		emitter.Lifetime = NumberRange.new(0.6, 1.2)
		emitter.Speed = NumberRange.new(2, 5)
		emitter.SpreadAngle = Vector2.new(40, 40)
		emitter.Transparency = NumberSequence.new(0, 0.7)
		if kind == "fire" then
			emitter.Color = ColorSequence.new(Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 60, 10))
			emitter.Acceleration = Vector3.new(0, 8, 0)
		elseif kind == "toxic" then
			emitter.Color = ColorSequence.new(Color3.fromRGB(90, 255, 60))
		elseif kind == "ice" or kind == "sparkle" then
			emitter.Color = ColorSequence.new(color or Color3.fromRGB(180, 230, 255))
		elseif kind == "cosmic" then
			emitter.Color = ColorSequence.new(Color3.fromRGB(150, 80, 255), Color3.fromRGB(60, 220, 255))
		elseif kind == "shadow" then
			emitter.Color = ColorSequence.new(Color3.fromRGB(20, 10, 40))
			emitter.Acceleration = Vector3.new(0, 5, 0)
		else -- burst
			emitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		end
		emitter.Parent = model.PrimaryPart
	end

	local function addAccessory(model, accName, headHeight)
		local tpl = ReplicatedStorage.Templates.Accessories:FindFirstChild(accName)
		if not tpl then return end
		local acc = tpl:Clone()
		acc.Name = "Accessory_" .. accName
		local weld = Instance.new("Weld")
		weld.Part0 = model.PrimaryPart
		weld.Part1 = acc.PrimaryPart
		weld.C0 = CFrame.new(0, headHeight - (model.PrimaryPart.Position.Y), 0.3)
		weld.Parent = acc.PrimaryPart
		acc.Parent = model
	end

	-- Applique une mutation à un animal (a = entrée AnimalService.ById).
	function Mutation.Apply(a, mutationId)
		local cfg = MutationConfig.ById[mutationId]
		if not cfg or not a or not a.Model or not a.Model.Parent then
			return false
		end
		-- ancien accessory / particules / lumière
		for _, d in ipairs(a.Model:GetDescendants()) do
			if d:IsA("ParticleEmitter") and d.Name:find("^MutationFx_") then d:Destroy() end
			if d:IsA("PointLight") and d.Name == "MutationLight" then d:Destroy() end
			if d.Name:find("^Accessory_") and d:IsA("Model") then d:Destroy() end
		end
		-- échelle absolue (ScaleTo est relatif à la taille d'origine du modèle)
		a.Model:ScaleTo(cfg.Scale)
		a.Scale = cfg.Scale
		applyTint(a.Model, cfg.Tint)
		if cfg.Glow then
			local light = Instance.new("PointLight")
			light.Name = "MutationLight"
			light.Color = cfg.Glow
			light.Brightness = 3
			light.Range = 12 * cfg.Scale
			light.Parent = a.Model.PrimaryPart
		end
		addParticles(a.Model, cfg.Particles, cfg.Glow)
		local speciesCfg = S.AnimalConfig.ById[a.Data.Species]
		addAccessory(a.Model, cfg.Accessory, (speciesCfg and speciesCfg.HeadHeight or 1.5) * cfg.Scale)
		a.Data.Mutation = mutationId
		-- recalcule la valeur
		a.Data.Value = S.Animal.ComputeValue(a.Data.Species, mutationId)
		a.Model:SetAttribute("Mutation", mutationId)
		return true
	end

	-- Machine du labo: mutation garantie contre des Research Points.
	function Mutation.HandleMachine(player, animalId)
		animalId = S.Security.SanitizeId(animalId)
		local a = animalId and S.Animal.ById[animalId]
		if not a or not a.Model or not a.Model.Parent then return end
		if a.Data.Owner ~= player.UserId then
			Remotes.Toast:FireClient(player, "Not your animal!")
			return
		end
		local machine = Workspace.Map.Laboratory:FindFirstChild("MachineCore")
		if not machine or not S.Security.CheckDistance(player, machine, Config.MachineDistance) then
			Remotes.Toast:FireClient(player, "Too far from the machine!")
			return
		end
		local cost = 25
		if not S.Economy.Spend(player, "Research", cost) then return end
		local mid = Mutation.Roll()
		if not mid then return end
		-- effets spectaculaires côté clients proches
		Remotes.MachineFx:FireAllClients(machine.Position, 3)
		S.MainServer.SyncState(player)
		task.delay(3, function()
			if Mutation.Apply(a, mid) then
				local data = S.Data.Get(player)
				data.Stats.Mutations += 1
				S.Quest.Progress(player, "mutate", 1)
				S.Animal.RecordCollection(player, a.Data.Species, mid)
				Remotes.AnimalMutated:FireAllClients(animalId, mid)
				Remotes.Toast:FireClient(player, "🧬 Mutation: " .. MutationConfig.ById[mid].Name .. "!")
				S.MainServer.SyncState(player)
			end
		end)
	end

	return Mutation
end
