-- TutorialClient: tutoriel guidé pour les nouveaux joueurs (skippable, non rejoué ensuite).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local UI = require(script.Parent.UICore)
local Remotes = ReplicatedStorage.Remotes

local STEPS = {
	"👋 Welcome to DON'T FEED THE WRONG ANIMAL! A strange zoo full of weird creatures.",
	"🐱 Your first animal (Blobcat) is in the MEADOW pen (east). Walk over there!",
	"🍎 Select a food at the bottom bar, get close to an animal, then press E or tap FEED.",
	"🧬 Wrong food can trigger MUTATIONS — your animal may change size, color or power!",
	"🪙 Animals earn you coins over time. Spend them in the SHOP (east) on food and eggs!",
	"📖 Check the Animal Index to track discovered species and mutations.",
	"🎉 That's it! Feed, mutate, collect, survive the events. Have fun!",
}

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 460, 0, 150)
panel.Position = UDim2.new(0.5, -230, 0, 120)
panel.BackgroundColor3 = Color3.fromRGB(28, 32, 50)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = UI.Gui
local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = panel
local stroke = Instance.new("UIStroke"); stroke.Thickness = 2; stroke.Color = Color3.fromRGB(255, 210, 80); stroke.Parent = panel
local text = Instance.new("TextLabel")
text.Size = UDim2.new(1, -20, 1, -50)
text.Position = UDim2.new(0, 10, 0, 8)
text.BackgroundTransparency = 1
text.TextColor3 = Color3.fromRGB(255, 255, 255)
text.Font = Enum.Font.SourceSans
text.TextSize = 17
text.TextWrapped = true
text.Text = ""
text.Parent = panel
local nextBtn = Instance.new("TextButton")
nextBtn.Text = "Next ▶"
nextBtn.Size = UDim2.new(0, 100, 0, 36)
nextBtn.Position = UDim2.new(1, -110, 1, -44)
nextBtn.BackgroundColor3 = Color3.fromRGB(90, 180, 90)
nextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nextBtn.Font = Enum.Font.SourceSansBold
nextBtn.TextSize = 16
nextBtn.BorderSizePixel = 0
nextBtn.Parent = panel
local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(0, 8); nc.Parent = nextBtn
local skipBtn = Instance.new("TextButton")
skipBtn.Text = "Skip"
skipBtn.Size = UDim2.new(0, 80, 0, 36)
skipBtn.Position = UDim2.new(0, 10, 1, -44)
skipBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
skipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
skipBtn.Font = Enum.Font.SourceSansBold
skipBtn.TextSize = 16
skipBtn.BorderSizePixel = 0
skipBtn.Parent = panel
local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 8); sc.Parent = skipBtn

local step = 1
local waitingForFeed = false
local done = false

local function finish()
	if done then return end
	done = true
	panel.Visible = false
	Remotes.TutorialDone:FireServer()
end

local function advance()
	step += 1
	if step > #STEPS then
		finish()
		return
	end
	text.Text = STEPS[step]
	waitingForFeed = (step == 3)
end

nextBtn.MouseButton1Click:Connect(function()
	if waitingForFeed then return end -- l'étape 3 avance quand le joueur nourrit réellement
	advance()
end)
skipBtn.MouseButton1Click:Connect(finish)

-- démarrage différé: attendre l'état serveur
task.spawn(function()
	local state
	for i = 1, 40 do
		state = Remotes.GetState:InvokeServer()
		if state then break end
		task.wait(0.25)
	end
	if state and state.TutorialDone then return end
	task.wait(2)
	panel.Visible = true
	text.Text = STEPS[1]
	-- poll: l'étape 3 se termine quand le joueur a nourri au moins 1 animal
	while not done do
		task.wait(0.5)
		if waitingForFeed and UI.State and UI.State.Stats and UI.State.Stats.Feeds > 0 then
			advance()
		end
	end
end)
