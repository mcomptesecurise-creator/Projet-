-- RarityConfig: ordre, poids et multiplicateurs des raretés.
local Rarity = {
	Order = { "COMMON", "UNCOMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC", "SECRET" },
	COMMON    = { Weight = 50,  Color = Color3.fromRGB(200, 200, 200), Multiplier = 1 },
	UNCOMMON  = { Weight = 25,  Color = Color3.fromRGB(90, 220, 90),   Multiplier = 1.5 },
	RARE      = { Weight = 12,  Color = Color3.fromRGB(70, 140, 255),  Multiplier = 2.5 },
	EPIC      = { Weight = 7,   Color = Color3.fromRGB(180, 80, 255),  Multiplier = 4 },
	LEGENDARY = { Weight = 4,   Color = Color3.fromRGB(255, 200, 40),  Multiplier = 8 },
	MYTHIC    = { Weight = 1.5, Color = Color3.fromRGB(255, 60, 90),   Multiplier = 15 },
	SECRET    = { Weight = 0.5, Color = Color3.fromRGB(30, 30, 45),    Multiplier = 40 },
}

function Rarity.Get(id)
	return Rarity[id] or Rarity.COMMON
end

function Rarity.Color(id)
	return Rarity.Get(id).Color
end

function Rarity.Multiplier(id)
	return Rarity.Get(id).Multiplier
end

-- Tirage pondéré dans une table { id = weight }
function Rarity.RollWeighted(weighted)
	local total = 0
	for _, w in pairs(weighted) do
		total += w
	end
	if total <= 0 then return nil end
	local r = math.random() * total
	local acc = 0
	for id, w in pairs(weighted) do
		acc += w
		if r <= acc then return id end
	end
	return nil
end

return Rarity
