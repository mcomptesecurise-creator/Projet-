-- LeaderboardService: classements via OrderedDataStore avec repli en mémoire.
-- En test local Studio, OrderedDataStore peut être indisponible: le repli est silencieux.
return function(S)
	local DataStoreService = game:GetService("DataStoreService")
	local Players = game:GetService("Players")
	local Config = S.GameConfig

	local Leaderboard = {}
	local stores = {}
	local memory = { Coins = {}, Animals = {}, Mutations = {} } -- repli
	local boards = { Coins = "Coins", Animals = "Animals", Mutations = "Mutations" }

	for key, name in pairs(boards) do
		local ok, st = pcall(function()
			return DataStoreService:GetOrderedDataStore(Config.LeaderboardPrefix .. key)
		end)
		if ok then
			stores[key] = st
		else
			warn("[Leaderboard] OrderedDataStore indisponible pour " .. key .. " (repli mémoire).")
		end
	end

	local function valueOf(player, key)
		local data = S.Data.Get(player)
		if key == "Coins" then return data.Coins end
		if key == "Animals" then return #data.Animals end
		if key == "Mutations" then return data.Stats.Mutations end
		return 0
	end

	function Leaderboard.Update(player)
		local key = "p_" .. player.UserId
		for k in pairs(boards) do
			local v = valueOf(player, k)
			memory[k][player.UserId] = { Name = player.Name, Value = v }
			local st = stores[k]
			if st then
				pcall(function()
					st:SetAsync(key, v)
				end)
			end
		end
	end

	function Leaderboard.GetTop(board, count)
		count = count or 10
		local st = stores[board]
		if st then
			local ok, pages = pcall(function()
				return st:GetSortedAsync(false, count)
			end)
			if ok and pages then
				local ok2, entries = pcall(function()
					return pages:GetCurrentPage()
				end)
				if ok2 then
					local out = {}
					for _, e in ipairs(entries) do
						local uid = tonumber((e.key or ""):gsub("^p_", ""))
						local name = e.key
						if uid then
							local p = Players:GetPlayerByUserId(uid)
							name = p and p.Name or (memory[board][uid] and memory[board][uid].Name) or tostring(uid)
						end
						table.insert(out, { Name = name, Value = e.value })
					end
					return out
				end
			end
		end
		-- repli mémoire
		local list = {}
		for _, e in pairs(memory[board] or {}) do
			table.insert(list, e)
		end
		table.sort(list, function(a, b) return a.Value > b.Value end)
		local out = {}
		for i = 1, math.min(count, #list) do
			table.insert(out, list[i])
		end
		return out
	end

	return Leaderboard
end
