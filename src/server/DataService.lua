-- DataService: sauvegarde DataStoreService robuste (retry, schéma versionné, défauts).
-- Non testé en production ici : en test local Studio, DataStoreService peut échouer,
-- le jeu retombe alors sur un profil en mémoire (voir les pcall + fallback).
return function(S)
	local DataStoreService = game:GetService("DataStoreService")
	local Players = game:GetService("Players")
	local Config = S.GameConfig

	local DataService = {}
	local profiles = {} -- [Player] = data
	local store = nil
	local storeOk = pcall(function()
		store = DataStoreService:GetDataStore(Config.DataStoreName)
	end)
	if not storeOk then
		warn("[DataService] DataStore indisponible (test local ?). Profil en mémoire uniquement.")
	end

	function DataService.Defaults()
		return {
			SchemaVersion = Config.SchemaVersion,
			Coins = Config.StartingCoins,
			Gems = Config.StartingGems,
			Research = Config.StartingResearch,
			Inventory = table.clone(Config.StartingFood),
			Animals = {}, -- { { Id, Species, Mutation, Enclosure, Value } }
			Upgrades = {}, -- { [upgradeId] = level }
			Quests = { Daily = {}, LastDailyDate = "" },
			Collection = {}, -- { [speciesId] = { [mutationId|"BASE"] = true } }
			TutorialDone = false,
			Potions = {}, -- { [potionId] = expiryTick }
			Stats = { Feeds = 0, Mutations = 0, Events = 0, PlayTime = 0, SpeciesFound = 0 },
		}
	end

	-- Fusion avec les défauts + validation du schéma (migration douce).
	local function migrate(old)
		local d = DataService.Defaults()
		if type(old) == "table" then
			for k, v in pairs(old) do
				d[k] = v
			end
		end
		if type(d.Inventory) ~= "table" then d.Inventory = table.clone(Config.StartingFood) end
		if type(d.Animals) ~= "table" then d.Animals = {} end
		if type(d.Upgrades) ~= "table" then d.Upgrades = {} end
		if type(d.Quests) ~= "table" or type(d.Quests.Daily) ~= "table" then d.Quests = { Daily = {}, LastDailyDate = "" } end
		if type(d.Collection) ~= "table" then d.Collection = {} end
		if type(d.Potions) ~= "table" then d.Potions = {} end
		if type(d.Stats) ~= "table" then d.Stats = { Feeds = 0, Mutations = 0, Events = 0, PlayTime = 0, SpeciesFound = 0 } end
		d.SchemaVersion = Config.SchemaVersion
		return d
	end

	-- renvoie (true, résultat) en cas de succès, (false, nil) après épuisement des essais
	local function withRetry(fn)
		for i = 1, Config.MaxRetries do
			local ok, res = pcall(fn)
			if ok then
				return true, res
			end
			warn("[DataService] tentative " .. i .. " échouée: " .. tostring(res))
			task.wait(i) -- backoff 1s, 2s, 3s
		end
		return false, nil
	end

	local function key(player)
		return "player_" .. player.UserId
	end

	function DataService.Load(player)
		local data
		if store then
			local ok
			ok, data = withRetry(function()
				return store:GetAsync(key(player))
			end)
			if not ok then
				warn("[DataService] chargement échoué pour " .. player.Name .. ", profil neuf en mémoire.")
			end
		end
		profiles[player] = migrate(data)
		return profiles[player]
	end

	function DataService.Get(player)
		return profiles[player] or DataService.Defaults()
	end

	function DataService.Save(player)
		local data = profiles[player]
		if not data or not store then
			return false
		end
		local ok = withRetry(function()
			store:UpdateAsync(key(player), function(_old)
				return data
			end)
		end)
		return ok
	end

	function DataService.SaveAll()
		for _, p in ipairs(Players:GetPlayers()) do
			DataService.Save(p)
		end
	end

	function DataService.Remove(player)
		DataService.Save(player)
		profiles[player] = nil
	end

	return DataService
end
