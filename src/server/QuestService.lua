-- QuestService: quêtes quotidiennes (réassignées chaque jour UTC).
return function(S)
	local QuestConfig = S.QuestConfig
	local Remotes = game.ReplicatedStorage.Remotes

	local Quest = {}

	local function dailySeed(player)
		return tonumber(os.date("!%Y%m%d")) + player.UserId
	end

	function Quest.AssignDaily(player)
		local data = S.Data.Get(player)
		local date = os.date("!%Y-%m-%d")
		if data.Quests.LastDailyDate == date and #data.Quests.Daily > 0 then
			return
		end
		data.Quests.LastDailyDate = date
		data.Quests.Daily = {}
		local pool = table.clone(QuestConfig.All)
		math.randomseed(dailySeed(player))
		for i = 1, QuestConfig.DailyCount do
			if #pool == 0 then break end
			local idx = math.random(1, #pool)
			local q = table.remove(pool, idx)
			table.insert(data.Quests.Daily, { Id = q.Id, Progress = 0, Claimed = false })
		end
		math.randomseed(tick() * 1000)
	end

	function Quest.Progress(player, qtype, amount)
		local data = S.Data.Get(player)
		for _, dq in ipairs(data.Quests.Daily or {}) do
			local q = QuestConfig.ById[dq.Id]
			if q and q.Type == qtype and not dq.Claimed then
				dq.Progress = math.min(q.Target, dq.Progress + amount)
				if dq.Progress >= q.Target then
					Remotes.Toast:FireClient(player, "✅ Quest ready: " .. q.Name)
				end
			end
		end
	end

	function Quest.HandleClaim(player, questId)
		questId = S.Security.SanitizeId(questId)
		local data = S.Data.Get(player)
		for _, dq in ipairs(data.Quests.Daily or {}) do
			if dq.Id == questId and not dq.Claimed then
				local q = QuestConfig.ById[questId]
				if q and dq.Progress >= q.Target then
					dq.Claimed = true
					if q.Coins > 0 then S.Economy.Add(player, "Coins", q.Coins) end
					if q.Gems > 0 then S.Economy.Add(player, "Gems", q.Gems) end
					if q.Research > 0 then S.Economy.Add(player, "Research", q.Research) end
					Remotes.Toast:FireClient(player, "✅ " .. q.Name .. " — reward claimed!")
					S.MainServer.SyncState(player)
					return
				end
			end
		end
	end

	return Quest
end
