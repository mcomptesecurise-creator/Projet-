-- i18n: table de chaînes. 'en' complet, 'fr' en structure prête (fallback sur 'en').
local Strings = {
	en = {
		Welcome = "Welcome to DON'T FEED THE WRONG ANIMAL!",
		FeedHint = "Press E / tap FEED near an animal",
		EventStarting = "EVENT: ",
		EventEnded = "Event over!",
		MutationReveal = "MUTATION: ",
		QuestReady = "Quest complete! Claim it in the Quests panel.",
		NotEnough = "Not enough currency!",
		TooFar = "Too far away!",
		NoFood = "You don't have this food!",
		TutorialDone = "Tutorial complete! Have fun!",
		Shop = "Shop", Inventory = "Inventory", Collection = "Collection",
		Quests = "Quests", Upgrades = "Upgrades", Machine = "Mutation Machine",
		Feed = "FEED", Buy = "Buy", Claim = "Claim", Mutate = "MUTATE",
		Close = "X", Next = "Next", Skip = "Skip",
	},
	fr = {}, -- à remplir plus tard; fallback automatique vers 'en'
}

local function Get(lang, key)
	local pack = Strings[lang] or Strings.en
	return pack[key] or Strings.en[key] or key
end

return { Get = Get, Langs = { "en", "fr" } }
