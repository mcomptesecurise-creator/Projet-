-- FoodConfig: chaque aliment = prix, rareté, effet, probabilité de mutation.
-- MutationChance est une probabilité réelle (0..1), configurable ici.
local Foods = {
	{ Id = "Carrot",           Name = "Carrot",            Icon = "🥕", Price = 10,   Currency = "Coins", Rarity = "COMMON",    MutationChance = 0.00, CoinMultiplier = 1,  Desc = "A simple carrot. Safe... probably." },
	{ Id = "Apple",            Name = "Apple",             Icon = "🍎", Price = 25,   Currency = "Coins", Rarity = "COMMON",    MutationChance = 0.00, CoinMultiplier = 1.2, Desc = "Crunchy apple." },
	{ Id = "Banana",           Name = "Banana",            Icon = "🍌", Price = 60,   Currency = "Coins", Rarity = "UNCOMMON",  MutationChance = 0.02, CoinMultiplier = 1.5, Desc = "Monkeys love it. Gorillas too." },
	{ Id = "Meat",             Name = "Meat",              Icon = "🍖", Price = 120,  Currency = "Coins", Rarity = "UNCOMMON",  MutationChance = 0.05, CoinMultiplier = 2,   Desc = "Raw meat. Carnivores go wild." },
	{ Id = "Candy",            Name = "Candy",             Icon = "🍬", Price = 200,  Currency = "Coins", Rarity = "RARE",      MutationChance = 0.12, CoinMultiplier = 2.5, Desc = "Sweet... suspiciously sweet." },
	{ Id = "RadioactiveCandy", Name = "Radioactive Candy", Icon = "☢️", Price = 500,  Currency = "Coins", Rarity = "RARE",      MutationChance = 0.25, CoinMultiplier = 3,   Desc = "Glows in the dark. Do not lick." },
	{ Id = "MysteryPotion",    Name = "Mystery Potion",    Icon = "🧪", Price = 1200, Currency = "Coins", Rarity = "EPIC",      MutationChance = 0.40, CoinMultiplier = 4,   Desc = "Nobody knows what's inside." },
	{ Id = "GoldenFood",       Name = "Golden Food",       Icon = "✨", Price = 300,  Currency = "Gems",  Rarity = "LEGENDARY", MutationChance = 0.60, CoinMultiplier = 8,   Desc = "Shiny and powerful." },
	{ Id = "CosmicFood",       Name = "Cosmic Food",       Icon = "🌌", Price = 800,  Currency = "Gems",  Rarity = "MYTHIC",    MutationChance = 0.80, CoinMultiplier = 12,  Desc = "Straight from the stars." },
	{ Id = "MutantBurger",     Name = "Mutant Burger",     Icon = "🍔", Price = 2000, Currency = "Gems",  Rarity = "SECRET",    MutationChance = 1.00, CoinMultiplier = 20,  Desc = "100% mutation. Guaranteed. Probably." },
}

local ById = {}
for _, f in ipairs(Foods) do
	ById[f.Id] = f
end

return { All = Foods, ById = ById, Count = #Foods }
