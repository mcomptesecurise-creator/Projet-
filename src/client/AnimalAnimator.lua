-- AnimalAnimator: animations procédurales côté client (oreilles, queue, mâchoire)
-- via les Weld des parts nommés Anim*. Le hop de déplacement est géré serveur.
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local animParts = {} -- { {Part, Weld, BaseC1, Phase, Kind} }
local reactBoost = {} -- [animalId] = tick de fin de réaction
local registered = {} -- modèles déjà enregistrés

local ANIM_NAMES = { AnimTail = "tail", AnimEarL = "ear", AnimEarR = "ear", AnimJaw = "jaw" }

local function register(model)
	if not model:IsA("Model") or not model.PrimaryPart or registered[model] then return end
	registered[model] = true
	for _, part in ipairs(model:GetDescendants()) do
		local kind = ANIM_NAMES[part.Name]
		if kind then
			local weld = part:FindFirstChildWhichIsA("Weld")
			if weld then
				table.insert(animParts, {
					Part = part, Weld = weld, BaseC1 = weld.C1,
					Phase = math.random() * 6.28, Kind = kind,
					AnimalId = model:GetAttribute("AnimalId"),
				})
			end
		end
	end
end

local function scan()
	local zoo = Workspace:FindFirstChild("Zoo")
	if zoo then
		for _, m in ipairs(zoo:GetChildren()) do
			register(m)
		end
	end
end

ReplicatedStorage.Remotes.AnimalSpawned.OnClientEvent:Connect(function()
	task.wait(0.1)
	scan()
end)

ReplicatedStorage.Remotes.AnimalReact.OnClientEvent:Connect(function(animalId, kind)
	reactBoost[animalId] = tick() + (kind == "mutate" and 2.5 or 1.0)
end)

-- effet spectaculaire de la machine à mutations (lumière + particules côté client)
ReplicatedStorage.Remotes.MachineFx.OnClientEvent:Connect(function(pos, dur)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.Position = pos
	p.Parent = workspace
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(200, 120, 255)
	light.Brightness = 8
	light.Range = 40
	light.Parent = p
	local em = Instance.new("ParticleEmitter")
	em.Color = ColorSequence.new(Color3.fromRGB(200, 120, 255), Color3.fromRGB(255, 255, 255))
	em.Rate = 60
	em.Lifetime = NumberRange.new(0.5, 1.5)
	em.Speed = NumberRange.new(6, 14)
	em.SpreadAngle = Vector2.new(60, 60)
	em.Parent = p
	task.delay(dur or 3, function()
		p:Destroy()
	end)
end)

scan()

RunService.RenderStepped:Connect(function(_dt)
	local t = tick()
	for _, a in ipairs(animParts) do
		if not a.Part or not a.Part.Parent then continue end
		local boost = 1
		if a.AnimalId and reactBoost[a.AnimalId] and reactBoost[a.AnimalId] > t then
			boost = 3
		end
		local s = math.sin(t * (4 * boost) + a.Phase)
		if a.Kind == "tail" then
			a.Weld.C1 = a.BaseC1 * CFrame.Angles(0, s * 0.5, 0)
		elseif a.Kind == "ear" then
			a.Weld.C1 = a.BaseC1 * CFrame.Angles(s * 0.18, 0, s * 0.12)
		elseif a.Kind == "jaw" then
			a.Weld.C1 = a.BaseC1 * CFrame.Angles(math.abs(s) * 0.35 * boost, 0, 0)
		end
	end
end)
