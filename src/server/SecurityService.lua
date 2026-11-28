-- SecurityService: validations côté serveur. Le client n'est jamais cru.
return function(S)
	local Security = {}

	function Security.ClampNumber(v, minV, maxV, default)
		if type(v) ~= "number" or v ~= v then
			return default
		end
		return math.clamp(v, minV, maxV)
	end

	function Security.RootOf(player)
		local char = player and player.Character
		if char then
			return char:FindFirstChild("HumanoidRootPart")
		end
		return nil
	end

	-- Distance entre le joueur et une instance (son PrimaryPart ou la part elle-même).
	function Security.DistanceTo(player, target)
		local root = Security.RootOf(player)
		if not root or not target then
			return math.huge
		end
		local pos = target:IsA("BasePart") and target.Position or (target.PrimaryPart and target.PrimaryPart.Position)
		if not pos then
			return math.huge
		end
		return (root.Position - pos).Magnitude
	end

	function Security.CheckDistance(player, target, maxDist)
		return Security.DistanceTo(player, target) <= maxDist
	end

	-- Vérifie qu'une chaîne correspond à ^[A-Za-z0-9_]+$ (ids, noms de config).
	function Security.SanitizeId(v)
		if type(v) ~= "string" then
			return nil
		end
		return v:match("^[A-Za-z0-9_]+$")
	end

	return Security
end
