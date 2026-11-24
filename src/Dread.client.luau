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
	[1] = {ambient = "3A443F", outdoor = "56645C", offset = .42, density = .74, haze = 4.5, fog = "A6B1AB", decay = "6E7872", tint = "E6EFE6", sat = -.28, contrast = .08, mist = true, fogBank = true},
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
	Lifetime = NumberRange.new(9, 14), Rate = 9, Speed = NumberRange.new(.4, 1.2), SpreadAngle = Vector2.new(180, 8),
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
local dust = create("ParticleEmitter", airBox, {
	Name = "Dust motes", Texture = "rbxasset://textures/particles/sparkles_main.dds", Enabled = false,
	Color = ColorSequence.new(hex("E8DFC8")), LightInfluence = 1, LightEmission = .15,
	Size = NumberSequence.new(.06), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, .35), NumberSequenceKeypoint.new(1, 1)}),
	Lifetime = NumberRange.new(8, 12), Rate = 26, Speed = NumberRange.new(.05, .25), SpreadAngle = Vector2.new(180, 180),
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})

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
local cardNumber = create("TextLabel", card, {AnchorPoint = Vector2.new(.5, 1), Position = UDim2.fromScale(.5, .31), Size = UDim2.fromScale(.8, .05), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextScaled = true, TextColor3 = hex("C9A56E"), TextTransparency = 1, AutoLocalize = false, ZIndex = 16})
local cardTitle = create("TextLabel", card, {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, .33), Size = UDim2.fromScale(.8, .09), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextScaled = true, TextColor3 = hex("EFE6D2"), TextTransparency = 1, AutoLocalize = false, ZIndex = 16})
create("UITextSizeConstraint", cardTitle, {MaxTextSize = 64})
create("UITextSizeConstraint", cardNumber, {MaxTextSize = 26})

local function tween(obj, time, goal)
	local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Sine), goal)
	t:Play()
	return t
end
local cardSerial = 0
local function titleCard(number, title)
	cardSerial += 1
	local mine = cardSerial
	flash.BackgroundTransparency = 0
	tween(flash, 2.2, {BackgroundTransparency = 1})
	for top, bar in bars do bar.Position = UDim2.fromScale(0, if top then .12 else .88) end
	cardNumber.Text, cardTitle.Text = number, title
	tween(cardNumber, 1.4, {TextTransparency = .1})
	tween(cardTitle, 1.8, {TextTransparency = 0})
	task.delay(4.2, function()
		if mine ~= cardSerial then return end
		tween(cardNumber, 1.2, {TextTransparency = 1})
		tween(cardTitle, 1.2, {TextTransparency = 1})
		for top, bar in bars do tween(bar, 1.4, {Position = UDim2.fromScale(0, if top then 0 else 1)}) end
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
local drone = create("Sound", SoundService, {Name = "Low drone", SoundId = "rbxasset://sounds/action_falling.ogg", Looped = true, Volume = 0, PlaybackSpeed = .32})
drone:Play()
create("DistortionSoundEffect", drone, {Level = .35})

-- State -----------------------------------------------------------------
local chapter, finished = 0, false
local enemyPos, chasing, lastShadow = nil, false, 0
local intensity, beatAt = 0, 0
local echoModel
local scaring = false

local function jumpscare()
	if scaring then return end
	scaring = true
	local source = echoModel or workspace:FindFirstChild("The Echo")
	local face = source and source:Clone()
	local cam = workspace.CurrentCamera
	sound("rbxasset://sounds/uuhhh.mp3", .42, 1)
	sound("rbxasset://sounds/action_jump_land.mp3", .3, 1)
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

signal.OnClientEvent:Connect(function(kind, a, b, c, d, e, f)
	if kind == "shadow" then
		enemyPos, chasing, lastShadow = a, b, os.clock()
		echoModel = workspace:FindFirstChild("The Echo") or echoModel
		return
	elseif kind ~= "page" then
		return
	end
	local newChapter = a
	finished = f
	if newChapter ~= chapter or e == "open" or e == "resume" then applyLook(newChapter) end
	chapter = newChapter
	local look = looks[chapter] or looks[0]
	mist.Enabled = look.mist == true
	fogBank.Enabled = look.fogBank == true
	dust.Enabled = look.dust == true
	if e == "open" then
		local book = chapters[chapter]
		titleCard(book.number, book.title)
	elseif e == "resume" and chapter == 0 and cardSerial == 0 then
		titleCard("무영야담", "Shadowless Tales")
	elseif e == "caught" then
		jumpscare()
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
	drone.PlaybackSpeed = .32 + intensity * .1
	if not scaring then
		cam.FieldOfView = baseFov - intensity * 9
		if chasing and intensity > .25 then
			local k = intensity * .006
			cam.CFrame *= CFrame.Angles((math.random() - .5) * k, (math.random() - .5) * k, 0)
		end
	end

	local now = os.clock()
	if intensity > .12 and now > beatAt then
		beatAt = now + (1.15 - intensity * .7)
		sound("rbxasset://sounds/action_jump_land.mp3", .26, .25 + intensity * .5)
		task.delay(.16, function() sound("rbxasset://sounds/action_jump_land.mp3", .24, .18 + intensity * .4) end)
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
			local lit = now > tube.off
			tube.light.Enabled = lit
			tube.part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end)

-- The director may have sent the first page before this script connected.
signal:FireServer("ready")
