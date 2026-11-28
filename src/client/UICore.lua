-- UICore: construit toute l'interface (HUD, panneaux, toasts, bannières) côté client.
-- Style: coins arrondis, ombres, boutons larges (mobile-friendly).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local AnimalConfig = require(ReplicatedStorage.Modules.AnimalConfig)
local MutationConfig = require(ReplicatedStorage.Modules.MutationConfig)
local EventConfig = require(ReplicatedStorage.Modules.EventConfig)
local FoodConfig = require(ReplicatedStorage.Modules.FoodConfig)
local UpgradeConfig = require(ReplicatedStorage.Modules.UpgradeConfig)
local RarityConfig = require(ReplicatedStorage.Modules.RarityConfig)
local i18n = require(ReplicatedStorage.Modules.i18n)

local UI = {
	State = nil,
	SelectedFood = "Carrot",
	FeedTarget = nil,
	Lang = "en",
	Panels = {},
}

local function T(key)
	return i18n.Get(UI.Lang, key)
end

-- ===== helpers de construction =====
local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function shadow(parent)
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(20, 20, 30)
	s.Transparency = 0.6
	s.Parent = parent
	return s
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	for k, v in pairs(props or {}) do f[k] = v end
	f.BackgroundColor3 = props and props.BackgroundColor3 or Color3.fromRGB(35, 40, 60)
	f.BorderSizePixel = 0
	f.Parent = parent
	corner(f, props and props.Corner or 10)
	if props and props.Stroke then shadow(f) end
	return f
end

local function label(parent, props)
	local l = Instance.new("TextLabel")
	for k, v in pairs(props or {}) do l[k] = v end
	l.BackgroundTransparency = 1
	l.TextColor3 = props and props.TextColor3 or Color3.fromRGB(255, 255, 255)
	l.Font = Enum.Font.SourceSansBold
	l.TextScaled = props and props.TextScaled ~= nil and props.TextScaled or false
	l.TextSize = props and props.TextSize or 18
	l.Parent = parent
	return l
end

local function button(parent, text, cb, props)
	local b = Instance.new("TextButton")
	b.Text = text
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = (props and props.TextSize) or 18
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.BackgroundColor3 = (props and props.Color) or Color3.fromRGB(70, 130, 230)
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	b.Size = (props and props.Size) or UDim2.new(0, 110, 0, 40)
	b.Position = (props and props.Position) or UDim2.new(0, 0, 0, 0)
	b.Parent = parent
	corner(b, 10)
	b.MouseButton1Click:Connect(function()
		pcall(cb)
	end)
	return b
end

-- ===== GUI racine =====
local gui = Instance.new("ScreenGui")
gui.Name = "DFTWA_UI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
UI.Gui = gui

-- ===== barre du haut =====
local topBar = frame(gui, {
	Size = UDim2.new(0, 560, 0, 46),
	Position = UDim2.new(0.5, -280, 0, 8),
	BackgroundColor3 = Color3.fromRGB(30, 34, 52),
	Stroke = true,
})
local coinsLabel = label(topBar, { Text = "🪙 0", Size = UDim2.fromScale(0.22, 1), Position = UDim2.fromScale(0.01, 0), TextSize = 20 })
local gemsLabel = label(topBar, { Text = "💎 0", Size = UDim2.fromScale(0.18, 1), Position = UDim2.fromScale(0.24, 0), TextSize = 20 })
local researchLabel = label(topBar, { Text = "🔬 0", Size = UDim2.fromScale(0.18, 1), Position = UDim2.fromScale(0.43, 0), TextSize = 20 })
UI.CoinsLabel, UI.GemsLabel, UI.ResearchLabel = coinsLabel, gemsLabel, researchLabel

local hudButtons = { "🛒|Shop", "🎒|Inventory", "📖|Collection", "📜|Quests", "⬆️|Upgrades" }
local bx = 0.62
for _, spec in ipairs(hudButtons) do
	local icon, name = spec:match("^(.-)%|(.*)$")
	button(topBar, icon, function()
		UI.TogglePanel(name)
	end, { Size = UDim2.fromScale(0.072, 1), Position = UDim2.fromScale(bx, 0.08), TextSize = 20 })
	bx += 0.078
end

-- ===== bannière d'événement =====
local eventBanner = frame(gui, {
	Size = UDim2.new(0, 460, 0, 44),
	Position = UDim2.new(0.5, -230, 0, 60),
	BackgroundColor3 = Color3.fromRGB(200, 50, 70),
	Stroke = true,
})
eventBanner.Visible = false
local eventLabel = label(eventBanner, { Size = UDim2.fromScale(1, 1), TextSize = 22 })
UI.EventBanner, UI.EventLabel = eventBanner, eventLabel
local eventEndsAt = 0
RunService.RenderStepped:Connect(function()
	if eventBanner.Visible and eventEndsAt > 0 then
		local left = math.max(0, eventEndsAt - tick())
		local cfg = UI.ActiveEvent and EventConfig.ById[UI.ActiveEvent]
		eventLabel.Text = (cfg and cfg.Name or "EVENT") .. "  ⏱ " .. math.ceil(left) .. "s"
		if left <= 0 then
			eventBanner.Visible = false
		end
	end
end)

-- ===== barre de nourriture (bas) =====
local foodBar = frame(gui, {
	Size = UDim2.new(0, 480, 0, 56),
	Position = UDim2.new(0.5, -240, 1, -64),
	BackgroundColor3 = Color3.fromRGB(30, 34, 52),
	Stroke = true,
})
UI.FoodBar = foodBar
UI.FoodSlots = {}

function UI.RefreshFoodBar()
	for _, s in pairs(UI.FoodSlots) do s:Destroy() end
	UI.FoodSlots = {}
	local inv = UI.State and UI.State.Inventory or {}
	local x = 6
	for _, f in ipairs(FoodConfig.All) do
		local count = inv[f.Id] or 0
		local slot = frame(foodBar, {
			Size = UDim2.new(0, 44, 0, 44),
			Position = UDim2.new(0, x, 0, 6),
			BackgroundColor3 = UI.SelectedFood == f.Id and Color3.fromRGB(255, 200, 60) or Color3.fromRGB(50, 56, 80),
			Stroke = true, Corner = 8,
		})
		x += 48
		label(slot, { Text = f.Icon, Size = UDim2.fromScale(1, 0.65), Position = UDim2.fromScale(0, 0), TextSize = 22 })
		label(slot, { Text = tostring(count), Size = UDim2.fromScale(1, 0.35), Position = UDim2.fromScale(0, 0.65), TextSize = 14 })
		slot.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				UI.SelectedFood = f.Id
				UI.RefreshFoodBar()
			end
		end)
		table.insert(UI.FoodSlots, slot)
	end
end

-- ===== bouton FEED (mobile + PC) =====
local feedButton = button(gui, "🍽️ " .. T("Feed"), function()
	if UI.FeedTarget and UI.SelectedFood then
		Remotes.FeedAnimal:FireServer(UI.FeedTarget, UI.SelectedFood)
	end
end, { Size = UDim2.new(0, 150, 0, 56), Position = UDim2.new(1, -160, 1, -140), Color = Color3.fromRGB(90, 200, 90), TextSize = 22 })
feedButton.Visible = false
UI.FeedButton = feedButton

function UI.SetFeedTarget(id)
	UI.FeedTarget = id
	feedButton.Visible = id ~= nil
end

-- ===== toast =====
function UI.Toast(msg)
	local t = frame(gui, {
		Size = UDim2.new(0, 380, 0, 40),
		Position = UDim2.new(0.5, -190, 1, -190),
		BackgroundColor3 = Color3.fromRGB(40, 45, 65),
		Stroke = true,
	})
	label(t, { Text = msg, Size = UDim2.fromScale(1, 1), TextSize = 17 })
	task.delay(3, function()
		t:Destroy()
	end)
end

-- ===== panneaux génériques =====
local function makePanel(name, title, w, h)
	local p = frame(gui, {
		Size = UDim2.new(0, w or 520, 0, h or 400),
		Position = UDim2.new(0.5, -(w or 520) / 2, 0.5, -(h or 400) / 2),
		BackgroundColor3 = Color3.fromRGB(28, 32, 50),
		Stroke = true,
	})
	p.Visible = false
	label(p, { Text = title, Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 0, 0), TextSize = 24 })
	button(p, T("Close"), function() p.Visible = false end, { Size = UDim2.new(0, 44, 0, 36), Position = UDim2.new(1, -50, 0, 4), Color = Color3.fromRGB(200, 60, 70) })
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -16, 1, -56)
	scroll.Position = UDim2.new(0, 8, 0, 48)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 6
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Parent = p
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = scroll
	UI.Panels[name] = { Frame = p, Scroll = scroll }
	return p, scroll
end

local function row(parent, h)
	local r = frame(parent, { Size = UDim2.new(1, -8, 0, h or 48), BackgroundColor3 = Color3.fromRGB(45, 50, 75), Stroke = true, Corner = 8 })
	return r
end

-- ===== Shop =====
local shopPanel, shopScroll = makePanel("Shop", "🛒 " .. T("Shop"))
function UI.RefreshShop()
	for _, c in ipairs(shopScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local items = Remotes.GetShop:InvokeServer()
	local categories = {}
	for _, it in ipairs(items) do
		categories[it.Category] = categories[it.Category] or {}
		table.insert(categories[it.Category], it)
	end
	for cat, list in pairs(categories) do
		local h = label(shopScroll, { Text = "— " .. cat .. " —", Size = UDim2.new(1, 0, 0, 26), TextSize = 18, TextColor3 = Color3.fromRGB(255, 210, 90) })
		for _, it in ipairs(list) do
			local r = row(shopScroll, 52)
			label(r, { Text = it.Icon .. " " .. it.Name, Size = UDim2.new(0.55, 0, 1, 0), Position = UDim2.fromScale(0.02, 0), TextSize = 17 })
			label(r, { Text = it.Price .. " " .. (it.Currency == "Gems" and "💎" or "🪙"), Size = UDim2.new(0.25, 0, 1, 0), Position = UDim2.fromScale(0.58, 0), TextSize = 16, TextColor3 = Color3.fromRGB(255, 220, 120) })
			button(r, T("Buy"), function()
				Remotes.BuyItem:FireServer(it.Id)
			end, { Size = UDim2.new(0, 80, 0, 38), Position = UDim2.new(1, -88, 0, 7), Color = Color3.fromRGB(90, 180, 90) })
		end
	end
end

-- ===== Inventaire =====
local invPanel, invScroll = makePanel("Inventory", "🎒 " .. T("Inventory"))
function UI.RefreshInventory()
	for _, c in ipairs(invScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local inv = Remotes.GetInventory:InvokeServer()
	for _, f in ipairs(FoodConfig.All) do
		local count = inv[f.Id] or 0
		if count > 0 then
			local r = row(invScroll, 44)
			label(r, { Text = f.Icon .. " " .. f.Name .. "  x" .. count .. (UI.SelectedFood == f.Id and "  (selected)" or ""), Size = UDim2.fromScale(0.7, 1), Position = UDim2.fromScale(0.02, 0), TextSize = 17 })
			button(r, "Select", function()
				UI.SelectedFood = f.Id
				UI.RefreshFoodBar()
				UI.RefreshInventory()
			end, { Size = UDim2.new(0, 90, 0, 34), Position = UDim2.new(1, -98, 0, 5) })
		end
	end
end

-- ===== Collection (Animal Index) =====
local colPanel, colScroll = makePanel("Collection", "📖 Animal Index", 560, 420)
function UI.RefreshCollection()
	for _, c in ipairs(colScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local col = Remotes.GetCollection:InvokeServer()
	local found, total = 0, 0
	for _, a in ipairs(AnimalConfig.All) do
		total += 1
		local c = col[a.Id]
		local r = row(colScroll, 52)
		if c then
			found += 1
			local muts = {}
			for m in pairs(c) do table.insert(muts, m) end
			table.sort(muts)
			label(r, { Text = "❓→ " .. a.Name, Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.fromScale(0.02, 0), TextSize = 17 })
			label(r, { Text = "🧬 " .. table.concat(muts, ", "), Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromScale(0.48, 0), TextSize = 14, TextColor3 = Color3.fromRGB(190, 150, 255) })
		else
			label(r, { Text = "❓ ??? (silhouette)", Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(0.02, 0), TextSize = 17, TextColor3 = Color3.fromRGB(120, 120, 140) })
		end
	end
	label(colScroll, { Text = "Discovered: " .. found .. "/" .. total, Size = UDim2.new(1, 0, 0, 30), TextSize = 18, TextColor3 = Color3.fromRGB(140, 230, 140) })
end

-- ===== Quêtes =====
local questPanel, questScroll = makePanel("Quests", "📜 Daily Quests")
local QuestConfig = require(ReplicatedStorage.Modules.QuestConfig)
function UI.RefreshQuests()
	for _, c in ipairs(questScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local quests = Remotes.GetQuests:InvokeServer()
	for _, dq in ipairs(quests) do
		local q = QuestConfig.ById[dq.Id]
		if q then
			local r = row(questScroll, 56)
			label(r, { Text = q.Name .. "  (" .. dq.Progress .. "/" .. q.Target .. ")", Size = UDim2.new(0.6, 0, 0.5, 0), Position = UDim2.fromScale(0.02, 0.05), TextSize = 16 })
			label(r, { Text = "🪙" .. q.Coins .. " 💎" .. q.Gems .. " 🔬" .. q.Research, Size = UDim2.new(0.6, 0, 0.5, 0), Position = UDim2.fromScale(0.02, 0.5), TextSize = 14, TextColor3 = Color3.fromRGB(255, 220, 120) })
			if dq.Claimed then
				label(r, { Text = "✅", Size = UDim2.new(0, 80, 1, 0), Position = UDim2.new(1, -90, 0, 0), TextSize = 24 })
			elseif dq.Progress >= q.Target then
				button(r, T("Claim"), function()
					Remotes.ClaimQuest:FireServer(dq.Id)
				end, { Size = UDim2.new(0, 80, 0, 40), Position = UDim2.new(1, -90, 0, 8), Color = Color3.fromRGB(255, 190, 50) })
			else
				label(r, { Text = "...", Size = UDim2.new(0, 80, 1, 0), Position = UDim2.new(1, -90, 0, 0), TextSize = 24 })
			end
		end
	end
end

-- ===== Upgrades =====
local upgPanel, upgScroll = makePanel("Upgrades", "⬆️ Zoo Upgrades")
function UI.RefreshUpgrades()
	for _, c in ipairs(upgScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local ups = Remotes.GetUpgrades:InvokeServer()
	for _, u in ipairs(UpgradeConfig.All) do
		local level = ups[u.Id] or 0
		local r = row(upgScroll, 56)
		label(r, { Text = u.Name .. "  Lv." .. level .. "/" .. u.MaxLevel, Size = UDim2.new(0.5, 0, 0.5, 0), Position = UDim2.fromScale(0.02, 0.05), TextSize = 16 })
		label(r, { Text = u.Desc, Size = UDim2.new(0.5, 0, 0.5, 0), Position = UDim2.fromScale(0.02, 0.5), TextSize = 13, TextColor3 = Color3.fromRGB(180, 190, 210) })
		if level >= u.MaxLevel then
			label(r, { Text = "MAX", Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(1, -100, 0, 0), TextSize = 20, TextColor3 = Color3.fromRGB(140, 230, 140) })
		else
			local cost = UpgradeConfig.Cost(u, level)
			button(r, cost .. " 🪙", function()
				Remotes.BuyUpgrade:FireServer(u.Id)
			end, { Size = UDim2.new(0, 100, 0, 40), Position = UDim2.new(1, -110, 0, 8), Color = Color3.fromRGB(90, 180, 90) })
		end
	end
end

-- ===== Machine à mutations =====
local machinePanel, machineScroll = makePanel("Machine", "🧬 " .. T("Machine"), 520, 400)
UI.MachineSelected = nil
function UI.RefreshMachine()
	for _, c in ipairs(machineScroll:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	label(machineScroll, { Text = "Select one of your animals (cost: 25 🔬):", Size = UDim2.new(1, 0, 0, 28), TextSize = 16 })
	for _, a in ipairs((UI.State and UI.State.Animals) or {}) do
		local r = row(machineScroll, 48)
		local sp = AnimalConfig.ById[a.Species]
		label(r, { Text = (sp and sp.Name or a.Species) .. "  [" .. a.Mutation .. "]", Size = UDim2.new(0.65, 0, 1, 0), Position = UDim2.fromScale(0.02, 0), TextSize = 16 })
		button(r, UI.MachineSelected == a.Id and "✓" or "Select", function()
			UI.MachineSelected = a.Id
			UI.RefreshMachine()
		end, { Size = UDim2.new(0, 90, 0, 36), Position = UDim2.new(1, -98, 0, 6) })
	end
	local go = button(machineScroll, "🧬 " .. T("Mutate"), function()
		if UI.MachineSelected then
			Remotes.MachineMutate:FireServer(UI.MachineSelected)
			UI.MachineSelected = nil
			machinePanel.Visible = false
		end
	end, { Size = UDim2.new(0, 200, 0, 44), Position = UDim2.new(0, 8, 0, 8), Color = Color3.fromRGB(170, 80, 230) })
end

-- ===== popup mutation =====
function UI.MutationPopup(mutationId)
	local m = MutationConfig.ById[mutationId]
	if not m then return end
	local p = frame(gui, {
		Size = UDim2.new(0, 420, 0, 120),
		Position = UDim2.new(0.5, -210, 0.5, -60),
		BackgroundColor3 = RarityConfig.Color(m.Rarity),
		Stroke = true,
	})
	label(p, { Text = "🧬 " .. T("MutationReveal") .. m.Name, Size = UDim2.new(1, 0, 0.6, 0), Position = UDim2.fromScale(0, 0.1), TextSize = 26 })
	label(p, { Text = m.Rarity .. " — " .. m.Desc, Size = UDim2.new(1, 0, 0.4, 0), Position = UDim2.fromScale(0, 0.6), TextSize = 15, TextColor3 = Color3.fromRGB(255, 255, 255) })
	task.delay(4, function() p:Destroy() end)
end

function UI.ShowEvent(eventId, duration)
	UI.ActiveEvent = eventId
	eventBanner.Visible = true
	eventEndsAt = tick() + duration
end

function UI.HideEvent()
	eventBanner.Visible = false
	UI.ActiveEvent = nil
end

function UI.TogglePanel(name)
	local entry = UI.Panels[name]
	if not entry then return end
	if name == "Shop" then UI.RefreshShop() end
	if name == "Inventory" then UI.RefreshInventory() end
	if name == "Collection" then UI.RefreshCollection() end
	if name == "Quests" then UI.RefreshQuests() end
	if name == "Upgrades" then UI.RefreshUpgrades() end
	local willShow = not entry.Frame.Visible
	for _, e in pairs(UI.Panels) do e.Frame.Visible = false end
	entry.Frame.Visible = willShow
end

function UI.OpenMachinePanel()
	UI.RefreshMachine()
	UI.Panels.Machine.Frame.Visible = true
end

-- ===== synchro état =====
function UI.ApplyState(state)
	UI.State = state
	coinsLabel.Text = "🪙 " .. state.Coins
	gemsLabel.Text = "💎 " .. state.Gems
	researchLabel.Text = "🔬 " .. state.Research
	UI.RefreshFoodBar()
end

Remotes.StateSync.OnClientEvent:Connect(function(state)
	UI.ApplyState(state)
end)
Remotes.CurrencyChanged.OnClientEvent:Connect(function(kind, value)
	if UI.State then
		UI.State[kind] = value
		if kind == "Coins" then coinsLabel.Text = "🪙 " .. value end
		if kind == "Gems" then gemsLabel.Text = "💎 " .. value end
		if kind == "Research" then researchLabel.Text = "🔬 " .. value end
	end
end)
Remotes.Toast.OnClientEvent:Connect(function(msg)
	UI.Toast(msg)
end)
Remotes.EventAnnounce.OnClientEvent:Connect(function(eventId, duration)
	UI.ShowEvent(eventId, duration)
end)
Remotes.EventEnd.OnClientEvent:Connect(function(_eventId)
	UI.HideEvent()
	UI.Toast(T("EventEnded"))
end)
Remotes.AnimalMutated.OnClientEvent:Connect(function(_animalId, mutationId)
	UI.MutationPopup(mutationId)
end)
Remotes.OpenShop.OnClientEvent:Connect(function()
	UI.TogglePanel("Shop")
	if UI.Panels.Shop.Frame.Visible then UI.RefreshShop() end
end)
Remotes.OpenMachine.OnClientEvent:Connect(function()
	UI.OpenMachinePanel()
end)

-- init
UI.RefreshFoodBar()

return UI
