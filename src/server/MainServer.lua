-- MainServer: point d'entrée serveur. Câble les services, les remotes et les joueurs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Modules = ReplicatedStorage.Modules
local S = {
	GameConfig = require(Modules.GameConfig),
	RarityConfig = require(Modules.RarityConfig),
	AnimalConfig = require(Modules.AnimalConfig),
	FoodConfig = require(Modules.FoodConfig),
	MutationConfig = require(Modules.MutationConfig),
	EventConfig = require(Modules.EventConfig),
	QuestConfig = require(Modules.QuestConfig),
	UpgradeConfig = require(Modules.UpgradeConfig),
	ShopConfig = require(Modules.ShopConfig),
}

local Services = script.Services
S.Security = require(Services.SecurityService)(S)
S.Data = require(Services.DataService)(S)
S.Economy = require(Services.EconomyService)(S)
S.Animal = require(Services.AnimalService)(S)
S.Mutation = require(Services.MutationService)(S)
S.Event = require(Services.EventService)(S)
S.Quest = require(Services.QuestService)(S)
S.Leaderboard = require(Services.LeaderboardService)(S)
S.WorldUI = require(Services.WorldUIService)(S)

local Remotes = ReplicatedStorage.Remotes

-- État complet envoyé au client (jamais l'inverse).
function S.MainServerSync(player)
	local data = S.Data.Get(player)
	local animals = {}
	for _, a in ipairs(data.Animals) do
		table.insert(animals, {
			Id = a.Id, Species = a.Species, Mutation = a.Mutation,
			Enclosure = a.Enclosure, Value = a.Value,
		})
	end
	Remotes.StateSync:FireClient(player, {
		Coins = data.Coins,
		Gems = data.Gems,
		Research = data.Research,
		Inventory = data.Inventory,
		Animals = animals,
		Upgrades = data.Upgrades,
		Quests = data.Quests.Daily,
		Collection = data.Collection,
		TutorialDone = data.TutorialDone,
		Stats = data.Stats,
	})
end
S.MainServer = { SyncState = S.MainServerSync }

local function onPlayerAdded(player)
	S.Data.Load(player)
	S.Animal.InitEnclosures()
	S.Animal.EnsureStarter(player)
	S.Quest.AssignDaily(player)
	S.Leaderboard.Update(player)
	S.MainServerSync(player)
	player.CharacterAdded:Connect(function()
		S.MainServerSync(player)
	end)
end

local function onPlayerRemoving(player)
	S.Leaderboard.Update(player)
	S.Animal.RemovePlayerAnimals(player.UserId)
	S.Data.Remove(player)
end

-- ===== Remotes =====
Remotes.FeedAnimal.OnServerEvent:Connect(function(p, animalId, foodId)
	S.Animal.HandleFeed(p, animalId, foodId)
end)

Remotes.BuyItem.OnServerEvent:Connect(function(p, itemId)
	S.Economy.HandleBuy(p, itemId)
end)

Remotes.BuyUpgrade.OnServerEvent:Connect(function(p, upgradeId)
	S.Economy.HandleBuyUpgrade(p, upgradeId)
end)

Remotes.MachineMutate.OnServerEvent:Connect(function(p, animalId)
	S.Mutation.HandleMachine(p, animalId)
end)

Remotes.ClaimQuest.OnServerEvent:Connect(function(p, questId)
	S.Quest.HandleClaim(p, questId)
end)

Remotes.TutorialDone.OnServerEvent:Connect(function(p)
	local data = S.Data.Get(p)
	data.TutorialDone = true
	S.MainServerSync(p)
end)

-- ===== RemoteFunctions =====
Remotes.GetState.OnServerInvoke = function(p)
	return S.Data.Get(p) and {
		Coins = S.Data.Get(p).Coins, Gems = S.Data.Get(p).Gems, Research = S.Data.Get(p).Research,
		Inventory = S.Data.Get(p).Inventory, TutorialDone = S.Data.Get(p).TutorialDone,
	}
end
Remotes.GetShop.OnServerInvoke = function()
	return S.ShopConfig.All
end
Remotes.GetInventory.OnServerInvoke = function(p)
	return S.Data.Get(p).Inventory
end
Remotes.GetCollection.OnServerInvoke = function(p)
	return S.Data.Get(p).Collection
end
Remotes.GetQuests.OnServerInvoke = function(p)
	return S.Data.Get(p).Quests.Daily
end
Remotes.GetUpgrades.OnServerInvoke = function(p)
	return S.Data.Get(p).Upgrades
end
Remotes.GetLeaderboard.OnServerInvoke = function(_p, board)
	board = S.Security.SanitizeId(board)
	if board == "Coins" or board == "Animals" or board == "Mutations" then
		return S.Leaderboard.GetTop(board, 10)
	end
	return {}
end

-- ===== ProximityPrompts de la map =====
local function bindPrompt(objName, callback)
	local obj = Workspace.Map:FindFirstChild(objName, true)
	if obj then
		local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt then
			prompt.Triggered:Connect(function(player)
				callback(player)
			end)
		end
	end
end

bindPrompt("MachineConsole", function(player)
	Remotes.OpenMachine:FireClient(player)
end)
bindPrompt("ShopCounter", function(player)
	Remotes.OpenShop:FireClient(player)
end)
bindPrompt("GuideNPC", function(player)
	local data = S.Data.Get(player)
	if not data.TutorialDone then
		Remotes.Toast:FireClient(player, "👋 Welcome! Follow the tutorial to learn the zoo!")
	else
		Remotes.Toast:FireClient(player, "👋 Welcome back to DON'T FEED THE WRONG ANIMAL!")
	end
end)

-- ===== Boucles =====
S.Animal.InitEnclosures()
S.WorldUI.Init()
S.Animal.StartMovementLoop()
S.Economy.StartIncomeLoop()
S.Event.StartLoop()

task.spawn(function()
	while true do
		task.wait(S.GameConfig.SaveInterval)
		S.Data.SaveAll()
		for _, p in ipairs(Players:GetPlayers()) do
			S.Leaderboard.Update(p)
		end
	end
end)

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

game:BindToClose(function()
	S.Data.SaveAll()
end)

print("[MainServer] DON'T FEED THE WRONG ANIMAL démarré. Services chargés:", 10)
