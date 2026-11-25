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

-- Palace props made in Meshy replace the block-built ones in the station court, which stay
-- in the build as a fallback when the meshes are missing.
local palace = assets:FindFirstChild("Palace")
local station = workspace:FindFirstChild("Station")
if palace and station then
	local function removeNear(names, pos, radius)
		for _, part in station:GetChildren() do
			if names[part.Name] and part:IsA("BasePart") and (part.Position - pos).Magnitude < radius then
				part:Destroy()
			end
		end
	end
	-- Scale a copy to a height (or width), stand it on the ground and turn it.
	local function place(name, x, ground, z, yaw, height, width)
		local source = palace:FindFirstChild(name)
		if not source then return nil end
		local model = clean(source:Clone())
		local _, size = model:GetBoundingBox()
		local scale = if width then width / math.max(size.X, size.Z) else height / size.Y
		model:ScaleTo(model:GetScale() * scale)
		stand(model, x, ground, z, yaw)
		model.Parent = dressing
		return model
	end
	local T1, T2, fy, hz = 1.2, 2.4, 2.4, 77
	-- Meshy models come in facing -Z, so turn them half round to put their fronts toward +Z.
	local face = math.rad(palace:GetAttribute("FrontYaw") or 180)

	-- Haechi guard the inside of the gate, looking up the royal way toward the hall.
	local haechiParts = {["Haechi plinth"] = true, ["Haechi body"] = true, ["Haechi chest"] = true, ["Haechi head"] = true, ["Haechi mane"] = true, ["Haechi horn"] = true}
	for _, x in {-17, 17} do
		removeNear(haechiParts, Vector3.new(x, 3, 188), 6)
		place("haechi", x, 0, 188, face + math.pi, 7.5)
	end

	-- The empty throne on its dais, facing the doors.
	removeNear({["Throne"] = true, ["Throne back"] = true}, Vector3.new(0, fy + 3, 65), 4)
	place("throne", 0, fy + 1.6, 65.6, face, 5.4)

	-- Bronze vessels on the terrace.
	for _, x in {-46, 46} do
		removeNear({["Deumeu"] = true}, Vector3.new(x, T2 + .8, 96), 3)
		place("deumeu", x, T2, 96, face + rng:NextNumber(-.3, .3), 2.8)
	end
	for _, x in {-54, 54} do
		removeNear({["Cauldron"] = true, ["Cauldron leg"] = true}, Vector3.new(x, T1 + 1, 106), 3)
		place("cauldron", x, T1, 106, face + rng:NextNumber(-.3, .3), 3)
	end

	-- Silk lanterns: two inside the hall (their lights stay), and one under each front bay of the eaves.
	for _, x in {-24, 24} do
		local pos = Vector3.new(x, fy + 10.2, hz + 2)
		for _, part in station:GetChildren() do
			if part:IsA("BasePart") and (part.Position - pos).Magnitude < 2.5 then
				if part.Name == "Paper lantern" then
					part.Transparency = 1
				elseif part.Name == "Lantern trim" then
					part:Destroy()
				end
			end
		end
		place("lantern", x, fy + 8, hz + 2, face, 4.4)
	end
	for x = -36, 36, 12 do
		local pos = Vector3.new(x, fy + 15 - 2.9, 91.3)
		removeNear({["Eave lantern"] = true}, pos, 1.5)
		local lantern = place("lantern", x, pos.Y - 1.3, 91.3, face, 2.6)
		if lantern then
			local glow = Instance.new("PointLight")
			glow.Color, glow.Range, glow.Brightness = Color3.fromRGB(255, 180, 110), 9, .7
			glow.Parent = lantern:FindFirstChildWhichIsA("BasePart", true)
		end
	end

	-- Old pines outside the cloisters, where the court gives way to the hill.
	for _, spot in {{-96, 60}, {-104, 92}, {-92, 128}, {-108, 160}, {-95, 192}, {96, 70}, {106, 104}, {92, 140}, {104, 176}, {-40, 222}, {44, 226}, {-60, -70}, {58, -74}} do
		place("pine", spot[1] + rng:NextNumber(-3, 3), -.4, spot[2] + rng:NextNumber(-3, 3), rng:NextNumber(0, math.pi * 2), rng:NextNumber(22, 30))
	end

	-- What was left behind: fallen stone lanterns in the court, one where a fourth gate might have stood.
	place("brokenlantern", 46, 0, 168, rng:NextNumber(0, math.pi * 2), nil, 5)
	place("brokenlantern", -27, 0, 146, rng:NextNumber(0, math.pi * 2), nil, 4)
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
