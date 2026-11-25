-- Presentation layer: per-chapter grading, drifting mist and dust, proximity dread,
-- the catch jumpscare and chapter title cards. Game state stays in the director.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local chapters = require(RS:WaitForChild("Chapters"))
local signal = RS:WaitForChild("ChapterSignal")

local function create(class, parent, props)
	local inst = Instance.new(class)
	for key, value in props do inst[key] = value end
	inst.Parent = parent
	return inst
end
local function hex(code) return Color3.fromHex(code) end

-- Looks ------------------------------------------------------------------
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or create("Atmosphere", Lighting, {})
local grade = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or create("ColorCorrectionEffect", Lighting, {})
local dread = create("ColorCorrectionEffect", Lighting, {Name = "Dread grade"})
local blur = create("BlurEffect", Lighting, {Name = "Dread blur", Size = 0})
create("DepthOfFieldEffect", Lighting, {Name = "Lens", FarIntensity = .18, FocusDistance = 18, InFocusRadius = 26, NearIntensity = 0})

local looks = {
	[0] = {ambient = "3E4652", outdoor = "5E6B78", offset = .08, density = .34, haze = 1.6, fog = "9FB0BD", decay = "6E7886", tint = "E8EEF6", sat = -.18, contrast = .06, mist = true},
	[1] = {ambient = "3A443F", outdoor = "56645C", offset = .08, density = .4, haze = 1.7, fog = "A3ADA8", decay = "5E6863", tint = "E6EFE6", sat = -.28, contrast = .08, fogField = true},
	[2] = {ambient = "454C46", outdoor = "5C655E", offset = .08, density = .30, haze = 1.2, fog = "8C9686", decay = "5A6156", tint = "EEF2DF", sat = -.30, contrast = .10, dust = true},
	[3] = {ambient = "1C1F22", outdoor = "2E3439", offset = .05, density = .22, haze = .8, fog = "4E5A60", decay = "30383C", tint = "F2EBDC", sat = -.22, contrast = .12, dust = true},
}
local function applyLook(chapter)
	local look = looks[chapter] or looks[0]
	local info = TweenInfo.new(1.6, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, {Ambient = hex(look.ambient), OutdoorAmbient = hex(look.outdoor)}):Play()
	TweenService:Create(atmosphere, info, {Density = look.density, Offset = look.offset, Haze = look.haze, Color = hex(look.fog), Decay = hex(look.decay)}):Play()
	TweenService:Create(grade, info, {TintColor = hex(look.tint), Saturation = look.sat, Contrast = look.contrast}):Play()
end

-- Air: ground mist outdoors, dust motes indoors. The emitter box follows the player.
local airBox = create("Part", workspace, {Name = "Air volume", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(70, 1, 70)})
local mist = create("ParticleEmitter", airBox, {
	Name = "Ground mist", Texture = "rbxasset://textures/particles/smoke_main.dds", Enabled = false,
	Color = ColorSequence.new(hex("9AA4AA")), LightInfluence = .3, LightEmission = .1,
	Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 7), NumberSequenceKeypoint.new(1, 13)}),
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.35, .86), NumberSequenceKeypoint.new(1, 1)}),
	Lifetime = NumberRange.new(9, 14), Rate = 0, Speed = NumberRange.new(.4, 1.2), SpreadAngle = Vector2.new(180, 8),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-6, 6), Shape = Enum.ParticleEmitterShape.Box,
	ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
})
-- Chapter I only: a thick fog bank rolling low between the houses.
local fogBank = create("ParticleEmitter", airBox, {
	Name = "Fog bank", Texture = "rbxasset://textures/particles/smoke_main.dds", Enabled = false,
	Color = ColorSequence.new(hex("9FA9A4")), LightInfluence = .2, LightEmission = .22,
	Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 14), NumberSequenceKeypoint.new(1, 24)}),
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.3, .5), NumberSequenceKeypoint.new(.7, .55), NumberSequenceKeypoint.new(1, 1)}),
	Lifetime = NumberRange.new(14, 20), Rate = 18, Speed = NumberRange.new(.3, .9), SpreadAngle = Vector2.new(180, 4),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-4, 4), Shape = Enum.ParticleEmitterShape.Box,
	ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -.04, 0),
})
-- Chapter I fog field: emitters fixed across the village rather than glued to the camera,
-- so banks drift past, thicken in hollows and thin out, and walking through them has depth.
local fogField
local function fogEmitter(parent, sizes, alpha, rate, life, wind, colour)
	return create("ParticleEmitter", parent, {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Enabled = true,
		Color = ColorSequence.new(hex(colour or "A7B1AC")), LightInfluence = .7, LightEmission = .025,
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, sizes[1]), NumberSequenceKeypoint.new(1, sizes[2])}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.25, alpha), NumberSequenceKeypoint.new(.75, alpha + .04), NumberSequenceKeypoint.new(1, 1)}),
		Lifetime = NumberRange.new(life[1], life[2]), Rate = 0, Speed = NumberRange.new(.1, .45), SpreadAngle = Vector2.new(180, 12),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-3, 3), Acceleration = wind, Drag = .35,
		ZOffset = -1.5, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		EmissionDirection = Enum.NormalId.Top, Orientation = Enum.ParticleOrientation.FacingCamera,
	})
end
-- Rate-driven emission is scaled down by the player's graphics quality, which thinned the fog to nothing.
-- Emit() is not, so the field is fed by hand at a fixed rate.
local fogFeed = {}
local function feed(emitter, rate)
	table.insert(fogFeed, {emitter = emitter, rate = rate, carry = math.random()})
	return emitter
end
local function buildFogField()
	local folder = create("Folder", workspace, {Name = "Fog field"})
	local ox = chapters[1].offset
	local wind = Vector3.new(.22, .015, .07)
	local function holder(pos, size)
		return create("Part", folder, {Name = "Fog source", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = size, CFrame = CFrame.new(pos)})
	end
	-- Ground-hugging banks: a grid, each cell with its own density so the fog is patchy.
	for gx = -36, 36, 12 do
		for gz = -40, 40, 12 do
			local n = math.noise(gx * .07, gz * .07, 3.1) * .5 + .5
			local near = Vector3.new(gx + 23, 0, gz - 5).Magnitude < 14 -- thicker around the well
			-- Sharp contrast between cells: clear pockets next to thick banks.
			local rate = (if n < .38 then .03 else .08 + (n - .38) * 1.3) * (if near then 1.5 else 1)
			feed(fogEmitter(holder(Vector3.new(ox + gx, 1.1, gz), Vector3.new(12, 1.6, 12)), {7, 13}, .92 - n * .04, rate, {16, 26}, wind), rate)
		end
	end
	-- Thin wisps drifting at head height.
	for i = 1, 10 do
		local x, z = math.random(-34, 34), math.random(-38, 38)
		feed(fogEmitter(holder(Vector3.new(ox + x, 4.5, z), Vector3.new(10, 2, 10)), {9, 16}, .95, .25, {18, 28}, wind * 1.4), .25)
	end
	-- Distant banks beyond the walls, layering the dark treeline.
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		local pos = Vector3.new(ox + math.cos(a) * 58, 3, math.sin(a) * 60)
		feed(fogEmitter(holder(pos, Vector3.new(24, 4, 24)), {24, 38}, .84, .25, {22, 34}, wind, "A9B3AE"), .25)
	end
	return folder
end
local fogOn = false
local function setFogField(on)
	if on and not fogField then fogField = buildFogField() end
	if on and not fogOn then
		-- Pre-fill so the village is already shrouded when you arrive, not filling up around you.
		for _, f in fogFeed do
			f.emitter:Emit(math.ceil(f.rate * (f.emitter.Lifetime.Min + f.emitter.Lifetime.Max) * .5))
		end
	end
	if not on and fogField then
		for _, f in fogFeed do f.emitter:Clear() end
	end
	fogOn = on
end
local airFeed = {}
RunService.Heartbeat:Connect(function(dt)
	-- Camera-following mist and dust are fed by hand too (Enabled marks them as active).
	for _, f in airFeed do
		if f.emitter.Enabled then
			f.carry += f.rate * dt
			if f.carry >= 1 then
				local n = math.floor(f.carry)
				f.carry -= n
				f.emitter:Emit(n)
			end
		end
	end
	if not fogOn then return end
	for _, f in fogFeed do
		f.carry += f.rate * dt
		if f.carry >= 1 then
			local n = math.floor(f.carry)
			f.carry -= n
			f.emitter:Emit(n)
		end
	end
end)
local dust = create("ParticleEmitter", airBox, {
	Name = "Dust motes", Texture = "rbxasset://textures/particles/sparkles_main.dds", Enabled = false,
	Color = ColorSequence.new(hex("E8DFC8")), LightInfluence = 1, LightEmission = .15,
	Size = NumberSequence.new(.06), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, .35), NumberSequenceKeypoint.new(1, 1)}),
	Lifetime = NumberRange.new(8, 12), Rate = 0, Speed = NumberRange.new(.05, .25), SpreadAngle = Vector2.new(180, 180),
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})

table.insert(airFeed, {emitter = mist, rate = 9, carry = 0})
table.insert(airFeed, {emitter = dust, rate = 26, carry = 0})

-- Screen: vignette edges, flash, letterbox and the title card ----------------
local gui = create("ScreenGui", player:WaitForChild("PlayerGui"), {Name = "Dread", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2})
local edges = {}
for _, spec in {
	{UDim2.fromScale(0, 0), UDim2.fromScale(1, .32), 90},
	{UDim2.fromScale(0, .68), UDim2.fromScale(1, .32), 270},
	{UDim2.fromScale(0, 0), UDim2.fromScale(.26, 1), 0},
	{UDim2.fromScale(.74, 0), UDim2.fromScale(.26, 1), 180},
} do
	local f = create("Frame", gui, {Position = spec[1], Size = spec[2], BackgroundColor3 = hex("050404"), BorderSizePixel = 0, BackgroundTransparency = 0})
	create("UIGradient", f, {Rotation = spec[3], Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .25), NumberSequenceKeypoint.new(1, 1)})})
	table.insert(edges, f)
end
local function setVignette(strength, tint)
	for _, f in edges do
		f.BackgroundTransparency = 1 - strength
		f.BackgroundColor3 = tint
	end
end
local flash = create("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("000000"), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20})
local bars = {}
for _, top in {true, false} do
	bars[top] = create("Frame", gui, {AnchorPoint = Vector2.new(0, if top then 1 else 0), Position = UDim2.fromScale(0, if top then 0 else 1), Size = UDim2.fromScale(1, .12), BackgroundColor3 = hex("000000"), BorderSizePixel = 0, ZIndex = 15})
end
local card = create("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 16})
local cardNumber = create("TextLabel", card, {AnchorPoint = Vector2.new(.5, 1), Position = UDim2.fromScale(.5, .4), Size = UDim2.fromScale(.6, .04), BackgroundTransparency = 1, Font = Enum.Font.SourceSansBold, TextScaled = true, TextColor3 = hex("B01E1E"), TextTransparency = 1, AutoLocalize = false, ZIndex = 16})
local cardTitle = create("TextLabel", card, {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, .42), Size = UDim2.fromScale(.8, .1), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextScaled = true, TextColor3 = hex("ECE5D6"), TextStrokeColor3 = hex("000000"), TextStrokeTransparency = 1, TextTransparency = 1, AutoLocalize = false, ZIndex = 16})
create("UITextSizeConstraint", cardTitle, {MaxTextSize = 64})
create("UITextSizeConstraint", cardNumber, {MaxTextSize = 22})
-- A red brush line under the title that draws itself out from the centre.
local cardRule = create("Frame", card, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .545), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = hex("B01E1E"), BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 16})
create("UIGradient", cardRule, {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, 0), NumberSequenceKeypoint.new(1, 1)})})
local function tween(obj, time, goal)
	local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Sine), goal)
	t:Play()
	return t
end
-- The first line of a chapter is spoken inside the lower bar, as in a film, while the HUD steps aside.
local caption = create("TextLabel", bars[false], {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .42), Size = UDim2.fromScale(.7, .5), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextScaled = true, TextWrapped = true, TextColor3 = hex("E6DFCF"), TextTransparency = 1, AutoLocalize = false, ZIndex = 16})
create("UITextSizeConstraint", caption, {MaxTextSize = 18})
local cardSerial = 0
local function titleCard(number, title, line)
	cardSerial += 1
	local mine = cardSerial
	flash.BackgroundTransparency = 0
	tween(flash, 2.2, {BackgroundTransparency = 1})
	for top, bar in bars do bar.Position = UDim2.fromScale(0, if top then .12 else .88) end
	cardNumber.Text, cardTitle.Text = number, title
	caption.Text = line or ""
	caption.TextTransparency = 1
	tween(caption, 1.4, {TextTransparency = .1})
	player:SetAttribute("Cinematic", true)
	tween(cardNumber, 1.4, {TextTransparency = .05})
	tween(cardTitle, 1.8, {TextTransparency = 0, TextStrokeTransparency = .6})
	cardRule.Size, cardRule.BackgroundTransparency = UDim2.new(0, 0, 0, 2), 0
	tween(cardRule, 2.2, {Size = UDim2.new(.42, 0, 0, 2)})
	task.delay(4.2, function()
		if mine ~= cardSerial then return end
		tween(cardNumber, 1.2, {TextTransparency = 1})
		tween(cardTitle, 1.2, {TextTransparency = 1, TextStrokeTransparency = 1})
		tween(cardRule, 1.2, {BackgroundTransparency = 1})
		tween(caption, 1, {TextTransparency = 1})
		for top, bar in bars do tween(bar, 1.4, {Position = UDim2.fromScale(0, if top then 0 else 1)}) end
		task.delay(1.2, function() if mine == cardSerial then player:SetAttribute("Cinematic", false) end end)
	end)
end
for top, bar in bars do bar.Position = UDim2.fromScale(0, if top then 0 else 1) end

-- Sound -----------------------------------------------------------------
local function sound(id, speed, volume)
	local s = create("Sound", SoundService, {SoundId = id, PlaybackSpeed = speed, Volume = volume})
	s:Play()
	Debris:AddItem(s, 5)
	return s
end
-- Licensed sounds picked from the Creator Store arrive in ReplicatedStorage.SoundBank.
-- Each call names a sound in the bank and gives the built-in fallback used when it is missing.
local soundBank = RS:WaitForChild("SoundBank", 8)
local function banked(name)
	return soundBank and soundBank:FindFirstChild(name)
end
local function sfx(name, volume, speed, fallbackId, fallbackSpeed)
	local src = banked(name)
	if src then
		local s = src:Clone()
		s.Volume = volume
		s.PlaybackSpeed = speed or 1
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, math.max(6, (src:GetAttribute("Duration") or 5) + 1))
		return s
	end
	return sound(fallbackId, fallbackSpeed or 1, volume)
end
local function loop(name, fallbackId, fallbackSpeed)
	local src = banked(name)
	local s = if src then src:Clone() else create("Sound", nil, {SoundId = fallbackId, PlaybackSpeed = fallbackSpeed or 1})
	s.Name = name
	s.Looped = true
	s.Volume = 0
	s.Parent = SoundService
	s:Play()
	return s
end
local drone = loop("Drone", "rbxasset://sounds/action_falling.ogg", .32)
if not banked("Drone") then create("DistortionSoundEffect", drone, {Level = .35}) end
-- Chapter beds crossfade; the chase track swells only while it is hunting you.
local beds = {
	[0] = loop("AmbStation", "rbxasset://sounds/action_falling.ogg", .5),
	[1] = loop("AmbVillage", "rbxasset://sounds/action_falling.ogg", .45),
	[2] = loop("AmbSchool", "rbxasset://sounds/action_falling.ogg", .3),
	[3] = loop("AmbTrain", "rbxasset://sounds/action_falling.ogg", .25),
}
if not banked("AmbStation") and banked("AmbVillage") then beds[0]:Destroy() beds[0] = loop("AmbVillage", "", 1) end
local bedLevel = {[0] = .35, [1] = .45, [2] = .4, [3] = .45}
-- No chase music: the drone, heartbeat and breathing carry the chase.

-- State -----------------------------------------------------------------
local chapter, finished = 0, false
local enemyPos, chasing, lastShadow = nil, false, 0
local intensity, beatAt = 0, 0
local wasChasing, drumAt, drumBeat = false, 0, 0
local echoModel
local scaring = false

local function jumpscare()
	if scaring then return end
	scaring = true
	local source = echoModel or workspace:FindFirstChild("The Echo")
	local face = source and source:Clone()
	local cam = workspace.CurrentCamera
	sfx("Scream", 1, 1, "rbxasset://sounds/uuhhh.mp3", .42)
	sfx("Stinger", .9, 1, "rbxasset://sounds/action_jump_land.mp3", .3)
	flash.BackgroundColor3 = hex("3A0705")
	flash.BackgroundTransparency = .55
	local started = os.clock()
	-- Put the top of the head just above the eye line, whatever body the Echo has.
	local headDrop = 2.35
	if face then
		local box, size = face:GetBoundingBox()
		headDrop = (box.Y + size.Y / 2) - face:GetPivot().Y - .55
		face.Parent = workspace
		RunService:BindToRenderStep("EchoJumpscare", Enum.RenderPriority.Camera.Value + 5, function()
			local t = os.clock() - started
			local shake = CFrame.Angles((math.random() - .5) * .08, (math.random() - .5) * .08, (math.random() - .5) * .12)
			-- Head height of the scaled model is about 2.3 studs above its pivot.
			face:PivotTo(cam.CFrame * CFrame.new(0, -headDrop, -1.35 + t * .9) * CFrame.Angles(0, math.pi, 0) * shake)
		end)
	end
	task.delay(.5, function()
		RunService:UnbindFromRenderStep("EchoJumpscare")
		if face then face:Destroy() end
		flash.BackgroundColor3 = hex("000000")
		flash.BackgroundTransparency = 0
		tween(flash, 1.6, {BackgroundTransparency = 1})
		scaring = false
	end)
end

-- Set pieces ---------------------------------------------------------------
local step = 1
local blackoutUntil = 0
local hiding

-- A fresh copy of the Echo's body, standing on its own feet and facing -Z, for staged appearances.
local function makeEchoBody()
	local source = RS:FindFirstChild("ExternalEcho")
	if not source then
		local live = echoModel or workspace:FindFirstChild("The Echo")
		return live and live:Clone()
	end
	local body = source:Clone()
	for _, d in body:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
		elseif d:IsA("JointInstance") or d:IsA("Humanoid") then
			d:Destroy()
		end
	end
	local _, size = body:GetBoundingBox()
	body:ScaleTo(body:GetScale() * 7.4 / size.Y)
	local root = body:FindFirstChild("HumanoidRootPart") or body.PrimaryPart
	local facing = if root then root.CFrame.LookVector else Vector3.new(0, 0, -1)
	facing = Vector3.new(facing.X, 0, facing.Z)
	if facing.Magnitude < .01 then facing = Vector3.new(0, 0, -1) end
	local current = body:GetPivot()
	body:PivotTo(CFrame.lookAt(Vector3.zero, facing.Unit):Inverse() * current.Rotation + current.Position)
	local box, sz = body:GetBoundingBox()
	local feet = create("Part", body, {Name = "Feet", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * .1, CFrame = CFrame.new(box.X, box.Y - sz.Y / 2, box.Z)})
	body.PrimaryPart = feet
	return body
end

-- The Echo stands somewhere for a moment, turned toward you, then is gone.
local function glimpse(pos, duration, rise)
	local body = makeEchoBody()
	if not body then return end
	create("PointLight", body.PrimaryPart, {Color = hex("C8483C"), Brightness = 1.3, Range = 11})
	body.Parent = workspace
	local cam = workspace.CurrentCamera
	local started = os.clock()
	RunService:BindToRenderStep("EchoGlimpse", Enum.RenderPriority.Camera.Value + 4, function()
		local t = os.clock() - started
		local at = pos - Vector3.new(0, (rise or 0) * math.max(0, 1 - t / 1.3), 0)
		local toward = cam.CFrame.Position - at
		toward = Vector3.new(toward.X, 0, toward.Z)
		if toward.Magnitude < .1 then toward = Vector3.new(0, 0, 1) end
		body:PivotTo(CFrame.lookAt(at, at + toward.Unit) * CFrame.Angles(0, 0, .14 + math.sin(t * 11) * .04))
	end)
	sfx("Stinger", .7, 1, "rbxasset://sounds/uuhhh.mp3", .3)
	task.delay(duration, function()
		RunService:UnbindFromRenderStep("EchoGlimpse")
		body:Destroy()
		sound("rbxasset://sounds/action_jump_land.mp3", .22, .7)
	end)
end

-- Every passenger on the train turns its head to look at you.
local function turnHeads()
	local train = workspace:FindFirstChild("Train")
	local folder = train and train:FindFirstChild("Passengers")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not folder or not root then return end
	local headParts = {Head = true, ["Hat crown"] = true, ["Hat brim"] = true, ["Long hair"] = true, ["Hair crown"] = true}
	for _, rider in folder:GetChildren() do
		local head, torso = rider:FindFirstChild("Head"), rider:FindFirstChild("Torso")
		if not head or not torso then continue end
		local side = math.sign(torso.Position.X - chapters[3].offset)
		local facing = Vector3.new(-side, 0, 0)
		local toward = root.Position - head.Position
		local delta = math.atan2(toward.X, toward.Z) - math.atan2(facing.X, facing.Z)
		local parts = {}
		for _, part in rider:GetChildren() do
			if headParts[part.Name] then table.insert(parts, {part = part, start = part.CFrame}) end
		end
		local centre = head.Position
		task.delay(math.random() * .5, function()
			sound("rbxasset://sounds/action_jump_land.mp3", .6, .2)
			local t0 = os.clock()
			while os.clock() - t0 < 1.1 do
				local a = TweenService:GetValue(math.min(1, (os.clock() - t0) / 1.1), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
				local turn = CFrame.new(centre) * CFrame.Angles(0, delta * a, 0) * CFrame.new(-centre)
				for _, entry in parts do entry.part.CFrame = turn * entry.start end
				RunService.Heartbeat:Wait()
			end
		end)
	end
end

-- The phone booth in the station rings for no one; nearer, it is louder.
task.spawn(function()
	local station = workspace:WaitForChild("Station", 10)
	local booth = station and station:FindFirstChild("Telephone")
	if not booth then return end
	local phone = banked("Phone")
	if phone then
		local ring = phone:Clone()
		ring.Looped = true
		ring.Volume = .6
		ring.RollOffMinDistance = 4
		ring.RollOffMaxDistance = 45
		ring.Parent = booth
		while true do
			if chapter == 0 and not ring.IsPlaying then ring:Play() elseif chapter ~= 0 and ring.IsPlaying then ring:Stop() end
			task.wait(1)
		end
	end
	local ring = create("Sound", booth, {Name = "Ringing", SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = .55, PlaybackSpeed = 1.6, RollOffMinDistance = 4, RollOffMaxDistance = 45})
	while true do
		if chapter == 0 then
			for _ = 1, 2 do
				for _ = 1, 6 do ring:Play() task.wait(.06) end
				task.wait(.35)
			end
		end
		task.wait(3.2)
	end
end)

-- School and train set pieces ------------------------------------------------
-- Whispered subtitles: roll call in the school, the intercom on the train.
local subtitle = create("TextLabel", gui, {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .66), Size = UDim2.fromScale(.72, .05), BackgroundTransparency = 1, Font = Enum.Font.SourceSansSemibold, TextScaled = true, TextColor3 = hex("ECE5D6"), TextStrokeColor3 = hex("000000"), TextTransparency = 1, TextStrokeTransparency = 1, AutoLocalize = false, ZIndex = 12})
create("UITextSizeConstraint", subtitle, {MaxTextSize = 24})
local subtitleSerial = 0
local function whisper(text, hold, tint)
	subtitleSerial += 1
	local mine = subtitleSerial
	subtitle.Text = text
	subtitle.TextColor3 = hex(tint or "ECE5D6")
	tween(subtitle, .8, {TextTransparency = 0, TextStrokeTransparency = .45})
	task.delay(hold or 2.6, function()
		if mine == subtitleSerial then tween(subtitle, 1.2, {TextTransparency = 1, TextStrokeTransparency = 1}) end
	end)
end
local function intercom(text, hold)
	if banked("Chime") then sfx("Chime", .6, 1, "", 1) else
		for i = 1, 2 do task.delay((i - 1) * .32, function() sound("rbxasset://sounds/electronicpingshort.wav", if i == 1 then .9 else .72, .45) end) end
	end
	task.delay(.8, function() whisper("[안내 방송]  " .. text, hold or 4, "C9C2B2") end)
end

-- A body made of shadow: the Echo's shape, every surface pitch black.
local function shadowFigure(scale)
	local body = makeEchoBody()
	if not body then return end
	if scale and scale ~= 1 then body:ScaleTo(body:GetScale() * scale) end
	for _, d in body:GetDescendants() do
		if d:IsA("BasePart") and d ~= body.PrimaryPart then
			d.Color = hex("060606"); d.Material = Enum.Material.SmoothPlastic; d.CastShadow = false
			if d:IsA("MeshPart") then pcall(function() d.TextureID = "" end) end
		elseif d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance") then
			d:Destroy()
		elseif d:IsA("SpecialMesh") then
			d.TextureId = ""
		end
	end
	return body
end

-- Chalk that writes itself on the board in Room 3-1.
local chalk
local function chalkboard(text)
	if not chalk then
		local school = workspace:FindFirstChild("School")
		if not school then return end
		local target = Vector3.new(chapters[2].offset - 22, 5.1, 1)
		local best, bestDist
		for _, part in school:GetChildren() do
			if part.Name == "Chalkboard" then
				local d = (part.Position - target).Magnitude
				if not bestDist or d < bestDist then best, bestDist = part, d end
			end
		end
		if not best then return end
		local surface = create("SurfaceGui", best, {Name = "Chalk", Face = Enum.NormalId.Back, CanvasSize = Vector2.new(780, 270), LightInfluence = 1})
		chalk = create("TextLabel", surface, {Size = UDim2.fromScale(.9, .8), Position = UDim2.fromScale(.05, .1), BackgroundTransparency = 1, Font = Enum.Font.IndieFlower, TextScaled = true, TextColor3 = hex("ECEADF"), TextTransparency = 1, AutoLocalize = false})
	end
	chalk.Text = text
	chalk.TextTransparency = 1
	tween(chalk, 2.6, {TextTransparency = .08})
	if banked("Chalk") then sfx("Chalk", .7, 1, "", 1) else
		for i = 0, 7 do task.delay(i * .3, function() sound("rbxasset://sounds/action_jump_land.mp3", 2.4 + math.random() * .6, .08) end) end
	end
end

-- State for the proximity-driven scares.
local bangedLockers, dashed = {}, false
local creepStage, creepNext, creepFig = 0, 0, nil
local shakeUntil = 0
-- Chapter I state.
local knocked, wellCalled, songSung = {}, false, false
local fogFig, fogFigNext, fogFigSeen = nil, 0, 0
local stillSince, lastPos, stepsNext = 0, nil, 0
local lanternNext, villageLanterns = 0, nil
local function clearFogFig()
	if fogFig then fogFig:Destroy() end
	fogFig, fogFigSeen = nil, 0
end
local function lanternsOf()
	if villageLanterns then return villageLanterns end
	villageLanterns = {}
	local village = workspace:FindFirstChild("Village")
	if village then
		for _, d in village:GetDescendants() do
			if d:IsA("PointLight") and d.Parent.Name == "Paper lantern" then table.insert(villageLanterns, d) end
		end
	end
	return villageLanterns
end
-- A figure stands at the edge of the fog, watching. Walk toward it and it is gone.
local function spawnFogFigure(root)
	local cam = workspace.CurrentCamera
	local look = cam.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < .1 then return end
	local side = Vector3.new(-look.Z, 0, look.X) * (math.random() - .5) * 14
	local at = root.Position + look.Unit * 24 + side
	local ox = chapters[1].offset
	at = Vector3.new(math.clamp(at.X, ox - 34, ox + 34), 0, math.clamp(at.Z, -40, 40))
	fogFig = shadowFigure(1)
	if not fogFig then return end
	local toward = Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z)
	fogFig:PivotTo(CFrame.lookAt(at, at + toward.Unit) * CFrame.Angles(0, 0, .1))
	fogFig.Parent = workspace
end
local function clearCreep()
	if creepFig then creepFig:Destroy() end
	creepFig, creepStage = nil, 0
end

-- Roll call, whispered from empty classrooms at random.
task.spawn(function()
	local names = {"강이솔.", "윤새봄.", "…한여울?", "한여울.", "네.", "누가 없지?"}
	while true do
		task.wait(20 + math.random() * 16)
		if chapter == 2 and not finished and step < 4 then
			whisper(names[math.random(#names)], 2.4, "BFC7C4")
			sfx("Whisper", .35, 1, "rbxasset://sounds/uuhhh.mp3", .75)
		end
	end
end)

local scareClock = 0
RunService.Heartbeat:Connect(function(dt)
	scareClock += dt
	if scareClock < .25 then return end
	scareClock = 0
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or finished then return end
	local now = os.clock()
	if chapter == 2 and step >= 2 then
		local school = workspace:FindFirstChild("School")
		-- Cleaning lockers: about a third of them slam as you pass.
		if school and not hiding then
			for _, spot in school:GetChildren() do
				if spot.Name == "Hiding place" and not bangedLockers[spot] and (spot.Position - root.Position).Magnitude < 7 then
					bangedLockers[spot] = true
					if math.random() < .38 then
						sfx("Slam", .9, .9 + math.random() * .2, "rbxasset://sounds/action_jump_land.mp3", .42)
						shakeUntil = now + .45
					end
				end
			end
		end
		-- A small shadow runs across the end of the hall, once.
		local ox = chapters[2].offset
		if not dashed and math.abs(root.Position.X - ox) < 7 and root.Position.Z < 12 then
			dashed = true
			local kid = shadowFigure(.6)
			if kid then
				local z = root.Position.Z - 17
				kid.Parent = workspace
				local t0 = os.clock()
				if banked("Footstep") then
					local run = sfx("Footstep", 1.6, 1.8, "", 1)
					task.delay(.85, function() run:Stop() end)
				else
					for i = 0, 5 do task.delay(i * .13, function() sfx("Footstep", .3, 1.4, "rbxasset://sounds/action_jump_land.mp3", 1.1) end) end
				end
				task.delay(.5, function() sfx("ChildLaugh", .45, 1, "rbxasset://sounds/uuhhh.mp3", 1.6) end)
				task.spawn(function()
					while os.clock() - t0 < .8 do
						local a = (os.clock() - t0) / .8
						local at = Vector3.new(ox - 7 + 14 * a, .2, z)
						kid:PivotTo(CFrame.lookAt(at, at + Vector3.new(1, 0, 0)))
						RunService.Heartbeat:Wait()
					end
					kid:Destroy()
				end)
			end
		end
	end
	if chapter == 1 then
		local ox = chapters[1].offset
		local village = workspace:FindFirstChild("Village")
		-- Wardrobes knock from the inside as you pass, about one in three.
		if village and step >= 2 and not hiding then
			for _, spot in village:GetChildren() do
				if spot.Name == "Hiding place" and not knocked[spot] and (spot.Position - root.Position).Magnitude < 6.5 then
					knocked[spot] = true
					if math.random() < .4 then
						if banked("Knock") then sfx("Knock", .8, .85, "", 1) else
							for i = 0, 2 do task.delay(i * .22, function() sound("rbxasset://sounds/action_jump_land.mp3", .55, .45) end) end
						end
						whisper("…꺼내 줘.", 1.8, "BFC7C4")
					end
				end
			end
		end
		-- The well calls when you come close, once: your sister's voice.
		local well = Vector3.new(ox - 23, root.Position.Y, 5)
		if not wellCalled and (well - root.Position).Magnitude < 11 then
			wellCalled = true
			sfx("Whisper", .45, .9, "rbxasset://sounds/uuhhh.mp3", .9)
			whisper("언니…? 나 여기 아래 있어.", 3.2, "C9D6DA")
		end
		-- After the bells, a children's song drifts out of the fog.
		if step >= 3 and not songSung then
			songSung = true
			task.delay(3, function() whisper("♪ 새가 물을 마시러 내려와… ♪", 4, "C9D6DA") end)
		end
		-- Stand still too long and wet footsteps stop right behind you.
		if lastPos and (root.Position - lastPos).Magnitude > .3 then stillSince = now end
		lastPos = root.Position
		if step >= 2 and not chasing and not hiding and now - stillSince > 4.5 and now > stepsNext then
			stepsNext = now + 40
			if banked("Footstep") then
				-- One recorded approach, swelling as it comes closer.
				local steps = sfx("Footstep", .6, .85, "", 1)
				TweenService:Create(steps, TweenInfo.new(1.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Volume = 3}):Play()
				task.delay(2.1, function() steps:Stop() end)
			else
				for i = 0, 3 do task.delay(i * .45, function() sfx("Footstep", .15 + i * .15, .85, "rbxasset://sounds/action_jump_land.mp3", .7) end) end
			end
			task.delay(1.9, function() shakeUntil = os.clock() + .3 end)
		end
		-- The figure in the fog.
		if fogFig then
			local d = (fogFig:GetPivot().Position - root.Position)
			d = Vector3.new(d.X, 0, d.Z).Magnitude
			local look = workspace.CurrentCamera.CFrame.LookVector
			local to = (fogFig:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Unit
			if look:Dot(to) > .85 then fogFigSeen += .25 end
			if d < 13 or fogFigSeen > 2.5 then
				clearFogFig()
				sfx("Whisper", .3, .7, "rbxasset://sounds/uuhhh.mp3", .45)
				fogFigNext = now + 35 + math.random() * 20
			end
		elseif now > fogFigNext and not chasing and not hiding then
			fogFigNext = now + 30
			spawnFogFigure(root)
		end
		-- Once the gate opens, the lanterns behind you go out one by one.
		if step >= 3 and now > lanternNext then
			lanternNext = now + 1.6
			local gate = Vector3.new(ox, root.Position.Y, 38)
			local mine = (gate - root.Position).Magnitude
			for _, light in lanternsOf() do
				local pos = light.Parent.Position
				if light.Enabled and (gate - pos).Magnitude > mine + 6 then
					light.Enabled = false
					light.Parent.Material = Enum.Material.SmoothPlastic
					sound("rbxasset://sounds/action_jump_land.mp3", 1.8, .12)
					break
				end
			end
		end
	elseif fogFig then
		clearFogFig()
	end
	-- The train: each time the carriage goes dark, a shadow stands a little closer.
	if chapter == 3 and step >= 3 and not hiding and now > creepNext then
		local train = workspace:FindFirstChild("Train")
		if not train then return end
		creepStage += 1
		if creepStage <= 3 then
			train:SetAttribute("BlackoutUntil", now + .9)
			sound("rbxasset://sounds/action_jump_land.mp3", .3, .5)
			local stage = creepStage
			task.delay(.45, function()
				if chapter ~= 3 or finished then return end
				local cam = workspace.CurrentCamera
				local look = cam.CFrame.LookVector
				look = Vector3.new(look.X, 0, look.Z)
				if look.Magnitude < .1 then look = Vector3.new(0, 0, -1) end
				local ahead = root.Position + look.Unit * ({13, 8.5, 4.5})[stage]
				local x = math.clamp(ahead.X, chapters[3].offset - 2.2, chapters[3].offset + 2.2)
				local at = Vector3.new(x, 0, ahead.Z)
				if not creepFig then
					creepFig = shadowFigure(1.05)
					if creepFig then creepFig.Parent = workspace end
				end
				if creepFig then
					local toward = Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z)
					creepFig:PivotTo(CFrame.lookAt(at, at + (if toward.Magnitude > .1 then toward.Unit else Vector3.new(0, 0, 1))) * CFrame.Angles(0, 0, .12))
				end
			end)
			creepNext = now + (if stage < 3 then 5.5 else 2.6)
		else
			-- Too close: it lunges, and is gone.
			sfx("Scream", 1, .9, "rbxasset://sounds/uuhhh.mp3", .34)
			flash.BackgroundColor3 = hex("3A0705")
			flash.BackgroundTransparency = .35
			tween(flash, 1.2, {BackgroundTransparency = 1})
			shakeUntil = now + .6
			clearCreep()
			creepNext = now + 22
		end
	end
end)

-- Studio-only hook so staged scares can be checked on demand during a playtest.
if RunService:IsStudio() then
	local hook = Instance.new("BindableEvent")
	hook.Name = "DreadDebug"
	hook.Event:Connect(function(name)
		if name == "well" then glimpse(Vector3.new(chapters[1].offset - 23, .3, 5), 2.4, 4)
		elseif name == "blackout" then
			blackoutUntil = os.clock() + 3.2
			task.delay(1.3, function() glimpse(Vector3.new(chapters[2].offset, .2, -30), 1.6) end)
		elseif name == "heads" then turnHeads()
		elseif name == "chalk" then chalkboard("누가 없지?")
		elseif name == "fogfig" then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then clearFogFig() spawnFogFigure(root) end
		elseif name == "intercom" then intercom("…다음 역은… 무영. …무영. …무영.", 4.5)
		elseif name == "shadow" then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local fig = root and shadowFigure(1.05)
			if fig then
				local look = workspace.CurrentCamera.CFrame.LookVector
				local at = Vector3.new(root.Position.X + look.X * 7, root.Position.Y - 3, root.Position.Z + look.Z * 7)
				fig:PivotTo(CFrame.lookAt(at, Vector3.new(root.Position.X, at.Y, root.Position.Z)))
				fig.Parent = workspace
				task.delay(4, function() fig:Destroy() end)
			end
		end
	end)
	hook.Parent = RS
end

-- A slow establishing shot as each chapter opens, before control returns.
local shots = {
	-- First arrival: over the barred gate, down the royal way, to the hall where the line ends.
	[0] = {CFrame.lookAt(Vector3.new(0, 48, 232), Vector3.new(0, 16, 77)), CFrame.lookAt(Vector3.new(0, 8, 182), Vector3.new(0, 10, 130)), 7.5},
	[1] = {CFrame.lookAt(Vector3.new(420, 24, 22), Vector3.new(420, 0, -28)), CFrame.lookAt(Vector3.new(420, 6, 27), Vector3.new(420, 4.5, 14))},
	[2] = {CFrame.lookAt(Vector3.new(840, 10, 40), Vector3.new(840, 4, -40)), CFrame.lookAt(Vector3.new(840, 5.5, 35), Vector3.new(840, 4.5, 20))},
	[3] = {CFrame.lookAt(Vector3.new(1263.5, 7.6, 43.5), Vector3.new(1258, 2.5, 0)), CFrame.lookAt(Vector3.new(1260, 5.2, 41), Vector3.new(1260, 4.5, 30))},
}
local function establish(ch)
	local shot = shots[ch]
	if not shot then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = shot[1]
	local move = TweenService:Create(cam, TweenInfo.new(shot[3] or 4.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {CFrame = shot[2]})
	move:Play()
	move.Completed:Once(function()
		if not hiding then cam.CameraType = Enum.CameraType.Custom end
	end)
end

-- Hiding: a view through wardrobe slats or a gap in a curtain, and a way back out.
local slats = create("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 8})
for i = 0, 9 do
	create("Frame", slats, {Position = UDim2.fromScale(0, i / 10 - .02), Size = UDim2.fromScale(1, .072), BackgroundColor3 = hex("0B0806"), BorderSizePixel = 0, ZIndex = 8})
end
local drapes = create("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 8})
for _, left in {true, false} do
	local panel = create("Frame", drapes, {Position = UDim2.fromScale(if left then 0 else .6, 0), Size = UDim2.fromScale(.4, 1), BackgroundColor3 = hex("2A1E1E"), BorderSizePixel = 0, ZIndex = 8})
	create("UIGradient", panel, {Rotation = if left then 0 else 180, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.75, .1), NumberSequenceKeypoint.new(1, .9)})})
end
local leave = create("TextButton", gui, {AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -40), Size = UDim2.fromOffset(160, 34), Text = "", AutoLocalize = false, BackgroundTransparency = 1, AutoButtonColor = false, Visible = false, ZIndex = 9})
do
	local cap = create("Frame", leave, {Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = hex("0C0A09"), BackgroundTransparency = .3, BorderSizePixel = 0, ZIndex = 9})
	create("UICorner", cap, {CornerRadius = UDim.new(0, 3)})
	create("UIStroke", cap, {Color = hex("ECE5D6"), Transparency = .35, Thickness = 1})
	create("TextLabel", cap, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "E", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = hex("ECE5D6"), AutoLocalize = false, ZIndex = 9})
	create("TextLabel", leave, {Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36, 1, 0), BackgroundTransparency = 1, Text = "나오기", Font = Enum.Font.SourceSansSemibold, TextSize = 18, TextColor3 = hex("ECE5D6"), TextStrokeTransparency = .5, TextXAlignment = Enum.TextXAlignment.Left, AutoLocalize = false, ZIndex = 9})
end
leave.Activated:Connect(function() signal:FireServer("unhide") end)
game:GetService("UserInputService").InputBegan:Connect(function(key, handled)
	if hiding and not handled and key.KeyCode == Enum.KeyCode.E then signal:FireServer("unhide") end
end)
local function setHiding(spot)
	local cam = workspace.CurrentCamera
	if hiding and hiding:IsA("BasePart") then hiding.LocalTransparencyModifier = 0 end
	hiding = spot
	RunService:UnbindFromRenderStep("MuyeongHide")
	if not spot then
		slats.Visible, drapes.Visible, leave.Visible = false, false, false
		cam.CameraType = Enum.CameraType.Custom
		sound("rbxasset://sounds/action_jump_land.mp3", .55, .3)
		return
	end
	local curtain = spot.Size.Z < .5
	slats.Visible, drapes.Visible, leave.Visible = not curtain, curtain, true
	if curtain then spot.LocalTransparencyModifier = .7 end
	sound("rbxasset://sounds/action_jump_land.mp3", .5, .35)
	cam.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("MuyeongHide", Enum.RenderPriority.Camera.Value + 3, function()
		local look = spot.CFrame.LookVector
		local eye = if curtain
			then spot.Position - look * .45 + Vector3.new(0, 1.5, 0)
			else spot.Position + look * (spot.Size.Z / 2 + .12) + Vector3.new(0, 4.9 - spot.Position.Y, 0)
		local breathe = CFrame.Angles(math.sin(os.clock() * 1.4) * .012, 0, 0)
		local k = intensity * .012
		local shake = CFrame.Angles((math.random() - .5) * k, (math.random() - .5) * k, 0)
		cam.CFrame = CFrame.lookAt(eye, eye + Vector3.new(look.X, -.06, look.Z)) * breathe * shake
	end)
end

signal.OnClientEvent:Connect(function(kind, a, b, c, d, e, f)
	if kind == "hide" then
		setHiding(a)
		return
	elseif kind == "shadow" then
		enemyPos, chasing, lastShadow = a, b, os.clock()
		echoModel = workspace:FindFirstChild("The Echo") or echoModel
		return
	elseif kind ~= "page" then
		return
	end
	local newChapter = a
	finished = f
	if newChapter ~= chapter or e == "open" or e == "resume" then applyLook(newChapter) end
	local previous = if newChapter == chapter then step else 0
	chapter, step = newChapter, b
	local look = looks[chapter] or looks[0]
	mist.Enabled = look.mist == true
	fogBank.Enabled = false
	setFogField(look.fogField == true)
	dust.Enabled = look.dust == true
	if e == "open" then
		local book = chapters[chapter]
		titleCard(book.number, book.title, d)
		if chapter >= 1 then establish(chapter) end
	elseif e == "resume" and chapter == 0 and cardSerial == 0 and player:GetAttribute("TitleSeen") then
		titleCard("무영야담", "無影夜譚", d)
		establish(0)
	elseif e == "caught" then
		jumpscare()
	end
	if e == "open" then
		bangedLockers, dashed = {}, false
		knocked, wellCalled, songSung = {}, false, false
		clearFogFig()
		fogFigNext = os.clock() + 14
		for _, light in lanternsOf() do
			light.Enabled = true
			light.Parent.Material = Enum.Material.Neon
		end
		clearCreep()
		creepNext = 0
		if chalk then chalk.Text = "" end
		if chapter == 3 then task.delay(7, function() intercom("…다음 역은… 무영. …무영. …무영.", 4.5) end) end
	end
	if finished or chapter ~= 3 then clearCreep() end
	if chapter == 2 and step == 2 and previous == 1 then task.delay(1.5, function() chalkboard("누가 없지?") end) end
	if chapter == 2 and step == 3 and previous == 2 then task.delay(4, function() chalkboard("한  ○  울") end) end
	if chapter == 2 and step == 4 and previous == 3 then
		chalkboard("네.")
		whisper("네.", 2.6, "BFC7C4")
	end
	if chapter == 3 and step == 3 and previous == 2 then task.delay(3, function() intercom("그림자가 없는 승객께서는 자리에 그대로 앉아 계십시오.") end) end
	if chapter == 3 and step == 4 and previous == 3 then intercom("이 열차는 이 역에 서지 않습니다.", 3.5) end
	-- Staged scares, once per chapter, at the moment the story turns.
	if chapter == 1 and step == 2 and previous == 1 then
		task.delay(1, function() glimpse(Vector3.new(chapters[1].offset - 23, .3, 5), 2.4, 4) end)
	elseif chapter == 2 and step == 3 and previous == 2 then
		blackoutUntil = os.clock() + 3.2
		sound("rbxasset://sounds/action_jump_land.mp3", .2, .9)
		task.delay(1.3, function() glimpse(Vector3.new(chapters[2].offset, .2, -30), 1.6) end)
	elseif chapter == 3 and step == 3 and previous == 2 then
		task.delay(.8, turnHeads)
	end
	if e == "open" or e == "caught" or finished or chapter == 0 then
		enemyPos, chasing = nil, false
	end
end)

-- Proximity dread: heartbeat, vignette, a tighter lens and a nervous camera.
local baseFov = 70
RunService:BindToRenderStep("MuyeongDread", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local cam = workspace.CurrentCamera
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not cam then return end
	airBox.CFrame = CFrame.new(cam.CFrame.Position - Vector3.new(0, if mist.Enabled then 3 else -1, 0))
	airBox.Size = if mist.Enabled then Vector3.new(80, 1, 80) else Vector3.new(30, 9, 30)

	local target = 0
	if enemyPos and root and not finished and os.clock() - lastShadow < 1 then
		local dist = (enemyPos - root.Position).Magnitude
		target = math.clamp(1 - (dist - 4) / 34, 0, 1) * (if chasing then 1 else .45)
	end
	intensity += (target - intensity) * (1 - math.exp(-4 * dt))

	setVignette(.5 + intensity * .45, hex("050404"):Lerp(hex("2A0605"), intensity))
	dread.Saturation = -.35 * intensity
	dread.Contrast = .12 * intensity
	dread.TintColor = Color3.new(1, 1 - .08 * intensity, 1 - .1 * intensity)
	blur.Size = if chasing then intensity * 3 else 0
	drone.Volume = .02 + intensity * .5
	if not banked("Drone") then drone.PlaybackSpeed = .32 + intensity * .1 end
	local fade = 1 - math.exp(-1.5 * dt)
	for index, bed in beds do
		local want = if index == chapter and not finished then bedLevel[index] * (1 - intensity * .6) else 0
		bed.Volume += (want - bed.Volume) * fade
	end
	local now0 = os.clock()
	if not scaring then
		cam.FieldOfView = baseFov - intensity * 9
		if now0 < shakeUntil then
			local k = .012
			cam.CFrame *= CFrame.Angles((math.random() - .5) * k, (math.random() - .5) * k, (math.random() - .5) * k)
		end
		if chasing and intensity > .25 then
			local k = intensity * .006
			cam.CFrame *= CFrame.Angles((math.random() - .5) * k, (math.random() - .5) * k, 0)
		end
	end

	local now = os.clock()
	-- Chase: a stinger when it starts hunting; drums only stand in for a missing heartbeat.
	if chasing and not wasChasing then
		sfx("Stinger", .9, 1, "rbxasset://sounds/electronicpingshort.wav", .3)
	end
	wasChasing = chasing
	if chasing and not banked("Heartbeat") and now > drumAt then
		drumAt = now + .33
		drumBeat += 1
		sound("rbxasset://sounds/action_jump_land.mp3", if drumBeat % 4 == 0 then .3 elseif drumBeat % 2 == 0 then .38 else .5, .5)
	end
	if intensity > .12 and now > beatAt then
		beatAt = now + (1.15 - intensity * .7)
		if banked("Heartbeat") then
			local hb = banked("Heartbeat")
			beatAt = now + math.max(.35, (hb:GetAttribute("Duration") or 1) / (1 + intensity * .5))
			sfx("Heartbeat", .3 + intensity * .6, 1 + intensity * .5, "", 1)
		else
			sound("rbxasset://sounds/action_jump_land.mp3", .26, .25 + intensity * .5)
			task.delay(.16, function() sound("rbxasset://sounds/action_jump_land.mp3", .24, .18 + intensity * .4) end)
		end
	end
end)
applyLook(0)
-- Living light: paper lanterns breathe like flames; school tubes stutter and drop out.
local flames, tubes = {}, {}
for _, zoneName in {"Station", "Village", "School"} do
	local zone = workspace:FindFirstChild(zoneName)
	if not zone then continue end
	for _, light in zone:GetDescendants() do
		if not light:IsA("PointLight") then continue end
		local holder = light.Parent
		if holder.Name == "Paper lantern" then
			table.insert(flames, {light = light, base = light.Brightness, seed = math.random() * 100})
		elseif holder.Name == "Fluorescent light" or holder.Name == "Emergency light" then
			table.insert(tubes, {light = light, part = holder, base = light.Brightness, off = 0})
		end
	end
end
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	for _, f in flames do
		local n = math.noise(now * 2.3, f.seed) * .5 + math.noise(now * 7.1, f.seed + 9) * .25
		f.light.Brightness = f.base * (1 + n * .45)
	end
	if chapter == 2 then
		local rate = .25 + intensity * 3
		for _, tube in tubes do
			if now > tube.off and math.random() < dt * rate * .2 then
				tube.off = now + .04 + math.random() * (.12 + intensity * .5)
			end
			local lit = now > tube.off and now > blackoutUntil
			tube.light.Enabled = lit
			tube.part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end)

-- The director may have sent the first page before this script connected. Wait for the title
-- and prologue first, so the opening shot of the court plays where it can be seen.
if not player:GetAttribute("TitleSeen") then player:GetAttributeChangedSignal("TitleSeen"):Wait() end
signal:FireServer("ready")
