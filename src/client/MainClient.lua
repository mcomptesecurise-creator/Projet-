-- MainClient: point d'entrée client. Charge l'UI et synchronise l'état initial.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local UI = require(script.Parent.UICore)

local state = Remotes.GetState:InvokeServer()
if state then
	UI.ApplyState({
		Coins = state.Coins,
		Gems = state.Gems,
		Research = state.Research,
		Inventory = state.Inventory,
		Animals = {},
		TutorialDone = state.TutorialDone,
	})
end

print("[MainClient] UI prête.")
