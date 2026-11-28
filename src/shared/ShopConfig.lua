-- ShopConfig: articles de la boutique. Type: food | potion | egg.
-- Les prix sont re-vérifiés côté serveur (EconomyService), jamais trustés du client.
local FoodConfig = require(script.Parent.FoodConfig)

local Items = {}

for _, f in ipairs(FoodConfig.All) do
	table.insert(Items, {
		Id = "food_" .. f.Id, Type = "food", FoodId = f.Id,
		Name = f.Name, Icon = f.Icon, Desc = f.Desc,
		Price = f.Price, Currency = f.Currency, Category = "Food",
	})
end

table.insert(Items, { Id = "potion_luck", Type = "potion", PotionId = "LuckPotion", Name = "Luck Potion", Icon = "🍀", Desc = "x2 mutation chance for 60s.", Price = 150, Currency = "Coins", Category = "Potions" })
table.insert(Items, { Id = "egg_common", Type = "egg", EggTier = "common", Name = "Common Egg", Icon = "🥚", Desc = "Hatches a random common-to-epic animal.", Price = 800, Currency = "Coins", Category = "Eggs" })
table.insert(Items, { Id = "egg_rare",   Type = "egg", EggTier = "rare",   Name = "Rare Egg",   Icon = "🐣", Desc = "Hatches a random rare-to-legendary animal.", Price = 3000, Currency = "Coins", Category = "Eggs" })
table.insert(Items, { Id = "egg_mythic", Type = "egg", EggTier = "mythic", Name = "Mythic Egg", Icon = "🌟", Desc = "Hatches a random animal, high chance of mythic+.", Price = 25, Currency = "Gems", Category = "Eggs" })

local ById = {}
for _, it in ipairs(Items) do
	ById[it.Id] = it
end

return { All = Items, ById = ById }
