-- UpgradeConfig: améliorations du zoo. Cost = BaseCost * Growth^level.
local Upgrades = {
	{ Id = "capacity",    Name = "Pen Capacity",     Desc = "+2 animals per level",            MaxLevel = 5,  BaseCost = 300, Growth = 1.8, Currency = "Coins" },
	{ Id = "income",      Name = "Income Boost",     Desc = "+25% passive coins per level",    MaxLevel = 10, BaseCost = 200, Growth = 1.7, Currency = "Coins" },
	{ Id = "inventory",   Name = "Backpack",         Desc = "+10 food slots per level",        MaxLevel = 5,  BaseCost = 150, Growth = 1.8, Currency = "Coins" },
	{ Id = "luck",        Name = "Mutation Luck",    Desc = "+20% mutation chance per level",  MaxLevel = 10, BaseCost = 500, Growth = 2.0, Currency = "Coins" },
	{ Id = "foodquality", Name = "Food Quality",     Desc = "+10% feed coins per level",       MaxLevel = 10, BaseCost = 250, Growth = 1.8, Currency = "Coins" },
	{ Id = "feedspeed",   Name = "Feeding Speed",    Desc = "-10% feed cooldown per level",    MaxLevel = 5,  BaseCost = 400, Growth = 2.0, Currency = "Coins" },
	{ Id = "fences",      Name = "Reinforced Fences", Desc = "Level 3+: your animals never escape", MaxLevel = 5, BaseCost = 600, Growth = 2.2, Currency = "Coins" },
}

local ById = {}
for _, u in ipairs(Upgrades) do
	ById[u.Id] = u
end

local function Cost(u, level)
	return math.floor(u.BaseCost * (u.Growth ^ level))
end

return { All = Upgrades, ById = ById, Cost = Cost }
