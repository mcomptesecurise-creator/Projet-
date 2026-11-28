-- InteractionClient: détection de proximité avec les animaux + entrée clavier/tactile.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local UI = require(script.Parent.UICore)

local function nearestAnimal(maxDist)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, bestDist = nil, maxDist
	local zoo = Workspace:FindFirstChild("Zoo")
	if not zoo then return nil end
	for _, model in ipairs(zoo:GetChildren()) do
		if model:IsA("Model") and model.PrimaryPart then
			local d = (model.PrimaryPart.Position - root.Position).Magnitude
			if d < bestDist then
				best, bestDist = model:GetAttribute("AnimalId"), d
			end
		end
	end
	return best
end

task.spawn(function()
	while true do
		task.wait(0.25)
		UI.SetFeedTarget(nearestAnimal(11))
	end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.E then
		if UI.FeedTarget and UI.SelectedFood then
			game.ReplicatedStorage.Remotes.FeedAnimal:FireServer(UI.FeedTarget, UI.SelectedFood)
		end
	end
end)
