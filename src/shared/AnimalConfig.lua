-- AnimalConfig: les 12 espèces. Template = nom du modèle dans ReplicatedStorage.Templates.Animals.
local Animals = {
	{
		Id = "Blobcat", Name = "Blobcat", Template = "Blobcat",
		Desc = "A gelatinous little cat. It bounces everywhere.",
		Enclosure = "meadow", BaseValue = 10, Rarity = "COMMON",
		PreferredFood = "Carrot", HeadHeight = 1.6,
	},
	{
		Id = "Chompanda", Name = "Chompanda", Template = "Chompanda",
		Desc = "A round panda that never stops chewing.",
		Enclosure = "bamboo", BaseValue = 25, Rarity = "UNCOMMON",
		PreferredFood = "Apple", HeadHeight = 1.8,
	},
	{
		Id = "Crocoboom", Name = "Crocoboom", Template = "Crocoboom",
		Desc = "An explosive crocodile. Handle with care.",
		Enclosure = "swamp", BaseValue = 40, Rarity = "RARE",
		PreferredFood = "Meat", HeadHeight = 1.2,
	},
	{
		Id = "Fluffzilla", Name = "Fluffzilla", Template = "Fluffzilla",
		Desc = "A giant fluffy creature with cute eyes. Can grow enormous.",
		Enclosure = "hills", BaseValue = 60, Rarity = "RARE",
		PreferredFood = "Candy", HeadHeight = 2.6,
	},
	{
		Id = "ToxicBunny", Name = "Toxic Bunny", Template = "ToxicBunny",
		Desc = "A mutant rabbit with glowing eyes and toxic aura.",
		Enclosure = "wasteland", BaseValue = 80, Rarity = "EPIC",
		PreferredFood = "RadioactiveCandy", HeadHeight = 1.6,
	},
	{
		Id = "Sharkdog", Name = "Sharkdog", Template = "Sharkdog",
		Desc = "Half shark, half dog. Loves the pool.",
		Enclosure = "pool", BaseValue = 100, Rarity = "EPIC",
		PreferredFood = "Meat", HeadHeight = 1.4,
	},
	{
		Id = "BananaGorilla", Name = "Banana Gorilla", Template = "BananaGorilla",
		Desc = "A yellow-and-brown gorilla obsessed with bananas.",
		Enclosure = "jungle", BaseValue = 140, Rarity = "LEGENDARY",
		PreferredFood = "Banana", HeadHeight = 2.8,
	},
	{
		Id = "NightmareDuck", Name = "Nightmare Duck", Template = "NightmareDuck",
		Desc = "A slightly creepy duck with glowing eyes.",
		Enclosure = "pond", BaseValue = 200, Rarity = "LEGENDARY",
		PreferredFood = "MysteryPotion", HeadHeight = 1.8,
	},
	{
		Id = "PuddingTurtle", Name = "Pudding Turtle", Template = "PuddingTurtle",
		Desc = "A tiny jelly turtle with a colorful shell.",
		Enclosure = "swamp", BaseValue = 30, Rarity = "UNCOMMON",
		PreferredFood = "Apple", HeadHeight = 0.9,
	},
	{
		Id = "LavaPug", Name = "Lava Pug", Template = "LavaPug",
		Desc = "A small volcanic dog with lava cracks.",
		Enclosure = "hills", BaseValue = 120, Rarity = "EPIC",
		PreferredFood = "Meat", HeadHeight = 1.0,
	},
	{
		Id = "SpaceChicken", Name = "Space Chicken", Template = "SpaceChicken",
		Desc = "An alien chicken with cosmic eyes and a star antenna.",
		Enclosure = "meadow", BaseValue = 250, Rarity = "MYTHIC",
		PreferredFood = "CosmicFood", HeadHeight = 1.4,
	},
	{
		Id = "KingSlime", Name = "King Slime", Template = "KingSlime",
		Desc = "The royal slime. Only found in the secret zone.",
		Enclosure = "secret", BaseValue = 500, Rarity = "SECRET",
		PreferredFood = "GoldenFood", HeadHeight = 2.2,
	},
}

local ById = {}
for _, a in ipairs(Animals) do
	ById[a.Id] = a
end

return {
	All = Animals,
	ById = ById,
	Count = #Animals,
}
