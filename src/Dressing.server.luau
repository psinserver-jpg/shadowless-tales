-- Places Creator Store assets kept in ServerStorage.ExternalAssets.
-- Every asset is cleaned again here: no scripts, no cameras, no working seats, all anchored.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local assets = ServerStorage:FindFirstChild("ExternalAssets")
if not assets then return end
local rng = Random.new(1209)
local dressing = Instance.new("Folder")
dressing.Name = "Dressing"
dressing.Parent = workspace

local function clean(model)
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Camera") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("Seat") or d:IsA("VehicleSeat") then
			d.Disabled = true
			d.Anchored = true
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return model
end

-- Stand a model on the ground at (x, ground, z), turned by yaw, with its footprint centred there.
local function stand(model, x, ground, z, yaw)
	model:PivotTo(CFrame.Angles(0, yaw, 0) * model:GetPivot().Rotation + model:GetPivot().Position)
	local box, size = model:GetBoundingBox()
	local shift = Vector3.new(x - box.X, ground - (box.Y - size.Y / 2), z - box.Z)
	model:PivotTo(model:GetPivot() + shift)
end

-- Licensed sounds go to clients as a bank they pick from by name.
local sounds = assets:FindFirstChild("Sounds")
if sounds then
	local bank = sounds:Clone()
	bank.Name = "SoundBank"
	for _, s in bank:GetChildren() do
		if not s:IsA("Sound") then s:Destroy() end
	end
	bank.Parent = ReplicatedStorage
end

-- The Echo's body is handed to clients, which animate it themselves.
local echo = assets:FindFirstChild("Echo")
if echo then
	local body = clean(echo:Clone())
	body.Name = "ExternalEcho"
	body.Parent = ReplicatedStorage
end

-- Dead trees: a ring outside each outdoor area, and a few seen through the school windows.
local trees = assets:FindFirstChild("DeadTrees")
if trees and #trees:GetChildren() > 0 then
	local kinds = trees:GetChildren()
	local function ring(offset, halfX, halfZ, count, maxX, maxZ, centerZ)
		centerZ = centerZ or 0
		local placed = 0
		while placed < count do
			local x = rng:NextNumber(-maxX, maxX)
			local z = rng:NextNumber(-maxZ, maxZ)
			if math.abs(x) > halfX or math.abs(z) > halfZ then
				local tree = clean(kinds[rng:NextInteger(1, #kinds)]:Clone())
				local _, size = tree:GetBoundingBox()
				tree:ScaleTo(tree:GetScale() * rng:NextNumber(15, 27) / size.Y)
				stand(tree, offset + x, -.4, centerZ + z, rng:NextNumber(0, math.pi * 2))
				tree.Parent = dressing
				placed += 1
			end
		end
	end
	-- The station grounds run from the platforms (z -55) to the forecourt gate (z 200).
	ring(0, 86, 132, 22, 125, 165, 72)
	ring(420, 46, 50, 16, 84, 76)
	ring(840, 40, 48, 10, 76, 72)
end

-- Classroom desks replace the block desks, keeping their positions and facing the board.
local desk = assets:FindFirstChild("SchoolDesk")
local school = workspace:FindFirstChild("School")
if desk and school then
	local template = clean(desk:Clone())
	-- Find which way the chair sits relative to the desk, then turn that side to +Z.
	local seat
	for _, d in template:GetDescendants() do
		if d:IsA("Seat") or (d:IsA("BasePart") and string.find(string.lower(d.Name), "seat")) then seat = d break end
	end
	local box = template:GetBoundingBox()
	local away = if seat then seat.Position - box.Position else Vector3.new(0, 0, 1)
	local yaw = -math.atan2(away.X, away.Z)
	local _, size = template:GetBoundingBox()
	template:ScaleTo(template:GetScale() * 3.7 / size.Y)

	local blockParts = {["Desktop"] = true, ["Desk leg"] = true, ["Chair seat"] = true, ["Chair back"] = true, ["Front chair leg"] = true, ["Rear chair leg"] = true}
	local spots = {}
	for _, part in school:GetChildren() do
		if part.Name == "Desktop" then table.insert(spots, part.Position) end
	end
	for _, part in school:GetChildren() do
		if blockParts[part.Name] then
			for _, spot in spots do
				local d = part.Position - spot
				if math.abs(d.X) < 2.4 and d.Z > -1.6 and d.Z < 3.4 then part:Destroy() break end
			end
		end
	end
	for _, spot in spots do
		local copy = template:Clone()
		stand(copy, spot.X, .09, spot.Z + .9, yaw + rng:NextNumber(-.12, .12))
		copy.Parent = dressing
	end
	template:Destroy()
end
