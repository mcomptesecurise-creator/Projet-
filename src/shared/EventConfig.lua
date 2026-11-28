-- EventConfig: événements aléatoires du zoo (durées en secondes, poids relatifs).
local Events = {
	{ Id = "GIANT_ESCAPE",  Name = "🚨 GIANT ESCAPE!",   Desc = "A giant animal broke loose! Feed it before it goes home.", Duration = 60, Weight = 20 },
	{ Id = "FOOD_STORM",    Name = "🌧️ FOOD STORM!",    Desc = "Food is falling from the sky! Grab it!",                  Duration = 45, Weight = 20 },
	{ Id = "MUTATION_NIGHT", Name = "🧬 MUTATION NIGHT!", Desc = "Mutations are 5x more likely!",                           Duration = 60, Weight = 15 },
	{ Id = "ZOO_BLACKOUT",  Name = "🔌 ZOO BLACKOUT!",   Desc = "The lights went out...",                                  Duration = 30, Weight = 15 },
	{ Id = "GOLDEN_ANIMAL", Name = "✨ GOLDEN ANIMAL!",  Desc = "A golden creature appeared in the secret zone!",           Duration = 60, Weight = 15 },
	{ Id = "MEGA_MONSTER",  Name = "👹 MEGA MONSTER!",   Desc = "A mega monster in the danger zone! Feed it together!",     Duration = 90, Weight = 10 },
}

local ById = {}
for _, e in ipairs(Events) do
	ById[e.Id] = e
end

return { All = Events, ById = ById }
