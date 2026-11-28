-- MutationConfig: mutations modulaires. Tint: nom de palette ou couleur spéciale.
-- Toutes les chances sont des poids relatifs, configurables ici.
local Mutations = {
	{ Id = "TINY",    Name = "Tiny",     Rarity = "COMMON",    Weight = 20, Scale = 0.4, Tint = "NONE",    Glow = nil,                          Particles = nil,       Accessory = nil,     Multiplier = 0.5,  Desc = "Smaller, cuter, less threatening." },
	{ Id = "TOXIC",   Name = "Toxic",    Rarity = "RARE",      Weight = 14, Scale = 1.0, Tint = "TOXIC",   Glow = Color3.fromRGB(80, 255, 60),  Particles = "toxic",   Accessory = nil,     Multiplier = 3,    Desc = "Oozing green poison." },
	{ Id = "ICE",     Name = "Ice",      Rarity = "RARE",      Weight = 12, Scale = 1.0, Tint = "ICE",     Glow = Color3.fromRGB(150, 220, 255), Particles = "ice",   Accessory = nil,     Multiplier = 3,    Desc = "Frozen solid." },
	{ Id = "RAINBOW", Name = "Rainbow",  Rarity = "EPIC",      Weight = 10, Scale = 1.0, Tint = "RAINBOW", Glow = nil,                          Particles = "sparkle", Accessory = nil,     Multiplier = 4,    Desc = "Every color at once." },
	{ Id = "FIRE",    Name = "Fire",     Rarity = "EPIC",      Weight = 10, Scale = 1.0, Tint = "FIRE",    Glow = Color3.fromRGB(255, 120, 20), Particles = "fire",    Accessory = nil,     Multiplier = 4,    Desc = "Burning hot." },
	{ Id = "SHADOW",  Name = "Shadow",   Rarity = "EPIC",      Weight = 8,  Scale = 1.1, Tint = "SHADOW",  Glow = Color3.fromRGB(90, 40, 160),  Particles = "shadow",  Accessory = nil,     Multiplier = 6,    Desc = "A creature of darkness." },
	{ Id = "GIANT",   Name = "Giant",    Rarity = "LEGENDARY", Weight = 10, Scale = 3.0, Tint = "NONE",    Glow = nil,                          Particles = "burst",   Accessory = nil,     Multiplier = 5,    Desc = "GIGANTIC. May break out of its pen." },
	{ Id = "DIAMOND", Name = "Diamond",  Rarity = "LEGENDARY", Weight = 5,  Scale = 1.0, Tint = "DIAMOND", Glow = Color3.fromRGB(220, 245, 255), Particles = "sparkle", Accessory = "Crown", Multiplier = 10, Desc = "Crystalline and royal." },
	{ Id = "GOLDEN",  Name = "Golden",   Rarity = "LEGENDARY", Weight = 6,  Scale = 1.1, Tint = "GOLD",    Glow = Color3.fromRGB(255, 215, 60), Particles = "sparkle", Accessory = "Halo",  Multiplier = 8,    Desc = "Pure gold." },
	{ Id = "COSMIC",  Name = "Cosmic",   Rarity = "MYTHIC",    Weight = 4,  Scale = 1.2, Tint = "COSMIC",  Glow = Color3.fromRGB(150, 80, 255), Particles = "cosmic",  Accessory = "Horns", Multiplier = 12,   Desc = "From another dimension." },
}

local ById = {}
for _, m in ipairs(Mutations) do
	ById[m.Id] = m
end

return { All = Mutations, ById = ById, Count = #Mutations }
