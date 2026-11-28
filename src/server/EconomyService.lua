-- EconomyService: monnaies (Coins, Gems, Research), achats vérifiés serveur, revenus passifs.
return function(S)
	local Players = game:GetService("Players")
	local Config = S.GameConfig
	local ShopConfig = S.ShopConfig
	local UpgradeConfig = S.UpgradeConfig
	local FoodConfig = S.FoodConfig
	local RarityConfig = S.RarityConfig

	local Economy = {}
	local Remotes = game.ReplicatedStorage.Remotes

	local function sync(player)
		if S.MainServer then
			S.MainServer.SyncState(player)
		end
	end

	function Economy.Add(player, kind, amount)
		if type(amount) ~= "number" or amount ~= amount or amount <= 0 then
			return false
		end
		local data = S.Data.Get(player)
		if kind == "Coins" then
			data.Coins += math.floor(amount)
		elseif kind == "Gems" then
			data.Gems += math.floor(amount)
		elseif kind == "Research" then
			data.Research += math.floor(amount)
		else
			return false
		end
		Remotes.CurrencyChanged:FireClient(player, kind, data[kind])
		return true
	end

	function Economy.Spend(player, kind, amount)
		local data = S.Data.Get(player)
		if type(amount) ~= "number" or amount < 0 then
			return false
		end
		if (data[kind] or 0) < amount then
			Remotes.Toast:FireClient(player, "Not enough " .. kind .. "!")
			return false
		end
		data[kind] -= amount
		Remotes.CurrencyChanged:FireClient(player, kind, data[kind])
		return true
	end

	function Economy.GetUpgradeLevel(player, upgradeId)
		return S.Data.Get(player).Upgrades[upgradeId] or 0
	end

	function Economy.IncomeMultiplier(player)
		return 1 + 0.25 * Economy.GetUpgradeLevel(player, "income")
	end

	function Economy.FoodQualityMultiplier(player)
		return 1 + 0.10 * Economy.GetUpgradeLevel(player, "foodquality")
	end

	function Economy.InventoryCap(player)
		return 20 + 10 * Economy.GetUpgradeLevel(player, "inventory")
	end

	function Economy.InventoryCount(player)
		local n = 0
		for _, c in pairs(S.Data.Get(player).Inventory) do
			n += c
		end
		return n
	end

	-- Boucle de revenus passifs (appelée par MainServer).
	function Economy.StartIncomeLoop()
		task.spawn(function()
			while true do
				task.wait(Config.IncomeTick)
				for _, p in ipairs(Players:GetPlayers()) do
					local data = S.Data.Get(p)
					local total = 0
					for _, a in ipairs(data.Animals) do
						total += a.Value or 0
					end
					if total > 0 then
						local gain = math.max(1, math.floor(total * 0.05 * Economy.IncomeMultiplier(p)))
						data.Coins += gain
						Remotes.CurrencyChanged:FireClient(p, "Coins", data.Coins)
					end
					data.Stats.PlayTime += Config.IncomeTick
				end
			end
		end)
	end

	-- Achat boutique: prix et monnaie re-lus depuis ShopConfig côté serveur.
	function Economy.HandleBuy(player, itemId)
		itemId = S.Security.SanitizeId(itemId)
		local item = itemId and ShopConfig.ById[itemId]
		if not item then return end
		local data = S.Data.Get(player)

		if item.Type == "food" then
			if Economy.InventoryCount(player) >= Economy.InventoryCap(player) then
				Remotes.Toast:FireClient(player, "Inventory full! Upgrade your backpack.")
				return
			end
			if not Economy.Spend(player, item.Currency, item.Price) then return end
			data.Inventory[item.FoodId] = (data.Inventory[item.FoodId] or 0) + 1
			S.Quest.Progress(player, "buy", 1)
			Remotes.Toast:FireClient(player, "Bought " .. item.Name .. " " .. item.Icon)
		elseif item.Type == "potion" then
			if not Economy.Spend(player, item.Currency, item.Price) then return end
			if item.PotionId == "LuckPotion" then
				data.Potions.LuckPotion = tick() + 60
			end
			Remotes.Toast:FireClient(player, "Bought " .. item.Name .. " " .. item.Icon)
		elseif item.Type == "egg" then
			if not Economy.Spend(player, item.Currency, item.Price) then return end
			S.Animal.SpawnEgg(player, item.EggTier)
			S.Quest.Progress(player, "buy", 1)
		end
		sync(player)
	end

	function Economy.HandleBuyUpgrade(player, upgradeId)
		upgradeId = S.Security.SanitizeId(upgradeId)
		local u = upgradeId and UpgradeConfig.ById[upgradeId]
		if not u then return end
		local data = S.Data.Get(player)
		local level = data.Upgrades[upgradeId] or 0
		if level >= u.MaxLevel then
			Remotes.Toast:FireClient(player, "Already max level!")
			return
		end
		local cost = UpgradeConfig.Cost(u, level)
		if not Economy.Spend(player, u.Currency, cost) then return end
		data.Upgrades[upgradeId] = level + 1
		Remotes.Toast:FireClient(player, u.Name .. " → level " .. (level + 1) .. "!")
		sync(player)
	end

	return Economy
end
