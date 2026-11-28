-- QuestConfig: quêtes quotidiennes (types: feed, mutate, event, buy, giant).
local Quests = {
	{ Id = "feed_5",    Type = "feed",  Target = 5,   Coins = 150, Gems = 0,  Research = 0,  Name = "Feed 5 animals" },
	{ Id = "feed_15",   Type = "feed",  Target = 15,  Coins = 500, Gems = 10, Research = 0,  Name = "Feed 15 animals" },
	{ Id = "mutate_1",  Type = "mutate", Target = 1,  Coins = 200, Gems = 0,  Research = 10, Name = "Discover 1 mutation" },
	{ Id = "mutate_3",  Type = "mutate", Target = 3,  Coins = 800, Gems = 5,  Research = 25, Name = "Discover 3 mutations" },
	{ Id = "event_1",   Type = "event", Target = 1,   Coins = 300, Gems = 5,  Research = 0,  Name = "Participate in 1 event" },
	{ Id = "buy_3",     Type = "buy",   Target = 3,   Coins = 100, Gems = 0,  Research = 5,  Name = "Buy 3 items in the shop" },
	{ Id = "giant_1",   Type = "giant", Target = 1,   Coins = 1000, Gems = 15, Research = 20, Name = "Feed an escaped giant" },
	{ Id = "species_3", Type = "species", Target = 3, Coins = 400, Gems = 10, Research = 0,  Name = "Discover 3 new species" },
}

local ById = {}
for _, q in ipairs(Quests) do
	ById[q.Id] = q
end

return { All = Quests, ById = ById, DailyCount = 3 }
