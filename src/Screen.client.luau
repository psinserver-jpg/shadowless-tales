local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local chapters = require(RS:WaitForChild("Chapters"))
local signal = RS:WaitForChild("ChapterSignal")

local function create(class,parent,props)
	local inst=Instance.new(class)
	for key,value in props do inst[key]=value end
	inst.Parent=parent
	return inst
end
local ink=Color3.fromRGB(21,32,36)
local paper=Color3.fromRGB(241,229,204)
local brass=Color3.fromRGB(223,182,120)

local gui=create("ScreenGui",player:WaitForChild("PlayerGui"),{Name="Shadowless Tales",ResetOnSpawn=false,AutoLocalize=false,DisplayOrder=3,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local function box(parent,pos,size)
	return create("Frame",parent,{Position=pos,Size=size,BackgroundColor3=ink,BackgroundTransparency=.1,BorderSizePixel=0})
end
local function text(parent,value,pos,size,px,tint)
	return create("TextLabel",parent,{Text=value,AutoLocalize=false,Position=pos,Size=size,Font=Enum.Font.GothamMedium,TextSize=px,TextWrapped=true,TextColor3=tint or paper,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1})
end
local function button(parent,name,pos,size,fn)
	local b=create("TextButton",parent,{Text=name,AutoLocalize=false,TextColor3=paper,TextSize=14,Font=Enum.Font.GothamBold,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(63,76,75),BorderSizePixel=0})
	b.Activated:Connect(fn)
	return b
end
local head=box(gui,UDim2.new(0,12,1,-82),UDim2.new(.72,0,0,65))
create("UISizeConstraint",head,{MaxSize=Vector2.new(458,65)})
local chapterLabel=text(head,"Shadowless Tales",UDim2.fromOffset(15,4),UDim2.new(1,-26,0,22),14,brass)
local goal=text(head,"",UDim2.fromOffset(15,26),UDim2.new(1,-25,0,36),15)
head.BackgroundTransparency=.29
create("UIGradient",head,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.75,.10),NumberSequenceKeypoint.new(1,.83)})})
local stripe=box(head,UDim2.fromOffset(0,0),UDim2.new(0,3,1,0));stripe.BackgroundColor3=brass
local narrative=box(gui,UDim2.new(.5,0,.79,0),UDim2.new(.73,0,0,74));narrative.AnchorPoint=Vector2.new(.5,1)
create("UISizeConstraint",narrative,{MaxSize=Vector2.new(610,74)})
local narrator=text(narrative,"",UDim2.fromOffset(14,6),UDim2.new(1,-28,1,-12),17)
narrator.TextXAlignment=Enum.TextXAlignment.Center

local card=box(gui,UDim2.fromScale(.5,.48),UDim2.new(.86,0,.66,0))
card.AnchorPoint=Vector2.new(.5,.5);card.BackgroundTransparency=.015;card.Visible=false;card.ZIndex=5
create("UISizeConstraint",card,{MaxSize=Vector2.new(495,270)})
local crest=text(card,"SHADOWLESS TALES",UDim2.fromOffset(19,9),UDim2.new(1,-38,0,24),13,brass)
local title=text(card,"",UDim2.new(0,18,.15,0),UDim2.new(1,-36,.18,0),23)
local page=text(card,"",UDim2.new(0,18,.34,0),UDim2.new(1,-36,.39,0),16)
local chapter,step,bells,finished=0,1,0,false
local read1,read2,read3=false,false,false
local currentMessage=""
local main,back
local function close() card.Visible=false end
main=button(card,"Close",UDim2.new(0,18,1,-43),UDim2.new(.49,-22,0,32),function()
	if finished then signal:FireServer(if chapter<3 then "next" else "station") else close() end
end)
back=button(card,"Back to station",UDim2.new(.51,2,1,-43),UDim2.new(.49,-20,0,32),function() signal:FireServer("station") end)
local function showCard()
	local book=chapters[chapter]
	if finished then
		crest.Text=book.number.."   /   Case record"
		title.Text=book.title.." · Complete"
		page.Text=book.ending
		main.Text=if chapter<3 then "Next chapter" else "Back to station"
		back.Visible=chapter<3
	else
		crest.Text="Shadowless Tales   /   Field journal"
		title.Text=book.title
		main.Text="Close"
		back.Visible=chapter~=0
		if chapter==0 then
			page.Text="Chapter I  ·  The Moon in the Well"..(if read1 then "   ✓" else "").."\nChapter II  ·  Last Roll Call"..(if read2 then "   ✓" else "").."\nChapter III  ·  The Next Station"..(if read3 then "   ✓" else "").."\n\nWalk in under a red gate in the palace court to set out."
		elseif step==1 then page.Text=book.opening
		elseif chapter==2 and step==2 then page.Text="The last entry reads “Y__ul Han.” The missing scrap may be in the Duty Office."
		else page.Text=book.clue end
	end
	card.Visible=true
end
main.Modal=true
local function toggleJournal()
	if card.Visible and not finished then close() else showCard() end
end
local input=game:GetService("UserInputService")
if input.TouchEnabled then
	head.Position=UDim2.fromOffset(12,10)
end
local journalPosition=if input.TouchEnabled then UDim2.new(1,-104,0,10) else UDim2.new(1,-104,1,-56)
button(gui,if input.KeyboardEnabled then "Journal [N]" else "Journal",journalPosition,UDim2.fromOffset(94,36),toggleJournal)
input.InputBegan:Connect(function(key,handled)
	if not handled and key.KeyCode==Enum.KeyCode.N then toggleJournal() end
end)
local warning=text(gui,"",UDim2.new(.5,0,.19,0),UDim2.new(.82,0,0,28),17,Color3.fromRGB(255,202,176))
warning.AnchorPoint=Vector2.new(.5,0);warning.TextXAlignment=Enum.TextXAlignment.Center;warning.TextStrokeTransparency=.35

local function cue(pitch,volume)
	local s=create("Sound",SoundService,{SoundId="rbxasset://sounds/volume_slider.ogg",PlaybackSpeed=pitch,Volume=volume})
	s:Play();Debris:AddItem(s,4)
end
local air=create("Sound",SoundService,{Name="Night wind",SoundId="rbxasset://sounds/action_falling.ogg",Volume=.065,PlaybackSpeed=.54,Looped=true})
air:Play()

local ghost=Instance.new("Model")
ghost.Name="The Echo"
local cloth=Enum.Material.Fabric
local function shape(name,size,offset,tint,angles,material)
	local part=create("Part",ghost,{
		Name=name,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,
		CastShadow=true,Material=material or Enum.Material.SmoothPlastic,Shape=Enum.PartType.Ball,
		Size=size,Color=Color3.fromHex(tint),CFrame=CFrame.new(offset)*(angles or CFrame.identity),
	})
	return part
end
local function fold(name,top,bottom,width,depth,tint,material)
	local delta=bottom-top
	local center=top:Lerp(bottom,.5)
	local rotation=CFrame.lookAt(Vector3.zero,delta)*CFrame.Angles(math.pi/2,0,0)
	return shape(name,Vector3.new(width,delta.Magnitude+width*.25,depth),center,tint,rotation,material)
end
local pivot=shape("Root",Vector3.one*.1,Vector3.zero,"242629")
pivot.Transparency=1;ghost.PrimaryPart=pivot
local function v(x,y,z) return Vector3.new(x,y,z) end
shape("Neck",v(.37,.67,.35),v(.05,1.28,-.09),"9D9D90")
shape("Face",v(.8,1.05,.72),v(.07,1.93,-.17),"C7C5B3",CFrame.Angles(-.13,0,-.10))
shape("Wet hair",v(.97,.94,.89),v(.08,2.13,-.04),"282725")
shape("Back hair",v(1.09,2.08,.47),v(.03,1.42,.21),"252623")
shape("Nose",v(.135,.28,.15),v(.085,1.89,-.505),"B7B5A5")
shape("Lips",v(.23,.045,.052),v(.10,1.68,-.48),"80756C")
shape("Jacket",v(1.35,1.35,.82),v(0,.62,0),"B4B4A4",nil,cloth)
shape("Waist band",v(1.27,.61,.86),v(0,.16,0),"575855",nil,cloth)
shape("Layered skirt",v(1.92,3.15,1.26),v(0,-1.37,.02),"464947",nil,cloth)
for i=1,17 do
	local a=i*2*math.pi/17
	local upper=v(math.cos(a)*.49,.26,math.sin(a)*.29)
	local lower=v(math.cos(a)*1.04,-2.9+.09*math.sin(3*a),math.sin(a)*.69+.05)
	fold("Skirt pleat",upper,lower,.36,.26,({"4B4E49","444944","50514B","454844"})[i%4+1],cloth)
end
fold("Collar",v(-.47,1.17,-.21),v(.42,.59,-.4),.12,.095,"D3D0BF",cloth)
fold("Collar",v(.46,1.16,-.19),v(.02,.79,-.43),.12,.095,"C5C1B0",cloth)
fold("Ribbon tie",v(.31,.68,-.45),v(.48,-.21,-.53),.14,.085,"75594E",cloth)
local sleeves={}
for _,side in {-1,1} do
	local shoulder=v(.58*side,1.02,.02)
	local elbow=v(.85*side,.20,-.10)
	local wrist=v(.90*side,-.58,-.31)
	local parts={
		fold("Sleeve",shoulder,elbow,.48,.53,"ACAE9F",cloth),
		fold("Cuff",elbow,wrist,.48,.49,"BDBEB0",cloth),
		shape("Hand",v(.26,.35,.16),wrist+v(0,-.10,-.03),"A4A496"),
	}
	for j=1,4 do
		local top=wrist+v(side*(-.115+j*.05),-.2,-.055)
		table.insert(parts,fold("Finger",top,top+v(.015*side,-.19-math.sin(j*.8)*.06,-.06),.056,.06,"A0A194"))
	end
	for _,part in parts do table.insert(sleeves,{part=part,rest=part.CFrame,shoulder=shoulder,side=side}) end
	shape("Eyelid",v(.21,.095,.064),v(.07+.19*side,2.02,-.495),"74766C")
	shape("Eye",v(.14,.032,.047),v(.07+.19*side,2.01,-.524),"4D5049")
end
for i=1,24 do
	local a=i*math.pi*2/24
	local cx,cz=math.cos(a),math.sin(a)
	local front=math.max(0,-cz)
	local length=1.58+.3*math.sin(i*4)+front*.55
	if front>.9 and cx>.12 then length=.38 end
	local top=v(.07+cx*.39,2.47,cz*.31-.06)
	local mid=v(.07+cx*.48,2.11,cz*.47-.08)
	local tip=mid+v(cx*.07-.11,-length,cz*.05+.08)
	fold("Wet strand",top,mid,.19,.16,"292925")
	fold("Loose strand",mid,tip,.14,.11,if i%4==0 then "34352E" else "252722")
end
-- Taller than a person, lit by a cold glow so it reads in the dark before it is close.
ghost:ScaleTo(1.2)
for _,arm in sleeves do arm.rest=arm.part.CFrame;arm.shoulder*=1.2 end
create("PointLight",pivot,{Color=Color3.fromRGB(150,178,190),Brightness=.55,Range=8,Shadows=false})
-- When a Creator Store body is available, it replaces the procedural one; the motion stays the same.
local external=RS:WaitForChild("ExternalEcho",6)
if external then
	for _,child in ghost:GetChildren() do if child~=pivot then child:Destroy() end end
	table.clear(sleeves)
	local body=external:Clone()
	for _,d in body:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored=true;d.CanCollide=false;d.CanQuery=false;d.CanTouch=false;d.CastShadow=true
		elseif d:IsA("JointInstance") or d:IsA("Humanoid") then
			d:Destroy()
		end
	end
	local _,size=body:GetBoundingBox()
	body:ScaleTo(body:GetScale()*7.4/size.Y)
	local root=body:FindFirstChild("HumanoidRootPart") or body.PrimaryPart
	local facing=if root then root.CFrame.LookVector else Vector3.new(0,0,-1)
	facing=Vector3.new(facing.X,0,facing.Z)
	if facing.Magnitude<.01 then facing=Vector3.new(0,0,-1) end
	local turn=CFrame.lookAt(Vector3.zero,facing.Unit):Inverse()
	local current=body:GetPivot()
	body:PivotTo(turn*current.Rotation+current.Position)
	local bounds,sz=body:GetBoundingBox()
	body:PivotTo(body:GetPivot()+Vector3.new(-bounds.X,-3.48-(bounds.Y-sz.Y/2),-bounds.Z))
	for _,child in body:GetChildren() do child.Parent=ghost end
	body:Destroy()
end
-- Dressing that makes it worse: a red glow on the face, black water dripping from the hair,
-- a wet rattling breath you can hear before you can see it.
local face=create("Attachment",pivot,{Name="Face",Position=Vector3.new(0,3.15,-.75)})
local hair=create("Attachment",pivot,{Name="Hair",Position=Vector3.new(0,2.6,0)})
local eyeGlow=create("PointLight",face,{Color=Color3.fromRGB(255,40,30),Brightness=.9,Range=5,Shadows=false})
create("ParticleEmitter",hair,{
	Name="Black drip",Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(Color3.fromRGB(8,6,6)),
	LightEmission=0,LightInfluence=1,Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.16),NumberSequenceKeypoint.new(1,.05)}),
	Transparency=NumberSequence.new(.1),Lifetime=NumberRange.new(.5,.8),Rate=18,Speed=NumberRange.new(0,.4),
	SpreadAngle=Vector2.new(25,25),Acceleration=Vector3.new(0,-34,0),EmissionDirection=Enum.NormalId.Bottom,
	Shape=Enum.ParticleEmitterShape.Box,
})
local soundBank=RS:WaitForChild("SoundBank",8)
local function bankSound(name,parent,props)
	local src=soundBank and soundBank:FindFirstChild(name)
	if not src then return nil end
	local s=src:Clone()
	for k,val in props do s[k]=val end
	s.Parent=parent
	return s
end
local breath=bankSound("Breath",pivot,{Name="Breathing",Looped=true,Volume=.9,PlaybackSpeed=.8,RollOffMinDistance=3,RollOffMaxDistance=32})
	or create("Sound",pivot,{Name="Breathing",SoundId="rbxasset://sounds/action_falling.ogg",Looped=true,Volume=.75,PlaybackSpeed=.22,RollOffMinDistance=3,RollOffMaxDistance=32})
create("DistortionSoundEffect",breath,{Level=.45})
local breathBase=breath.PlaybackSpeed
breath:Play()
local shriek=bankSound("Scream",pivot,{Name="Shriek",Volume=1,PlaybackSpeed=.8,RollOffMinDistance=6,RollOffMaxDistance=70})
	or create("Sound",pivot,{Name="Shriek",SoundId="rbxasset://sounds/uuhhh.mp3",Volume=1,PlaybackSpeed=.55,RollOffMinDistance=6,RollOffMaxDistance=70})
create("DistortionSoundEffect",shriek,{Level=.55})
create("PitchShiftSoundEffect",shriek,{Octave=.75})
local ghostParts={}
for _,d in ghost:GetDescendants() do if d:IsA("BasePart") and d~=pivot then table.insert(ghostParts,d) end end
local function setGhostVisible(on)
	for _,part in ghostParts do part.LocalTransparencyModifier=if on then 0 else 1 end
end
local stepSound=bankSound("Footstep",pivot,{Name="Approaching footsteps",Volume=3,RollOffMinDistance=8,RollOffMaxDistance=38})
	or create("Sound",pivot,{Name="Approaching footsteps",SoundId="rbxasset://sounds/action_jump_land.mp3",Volume=.52,RollOffMinDistance=4,RollOffMaxDistance=38})
local stepBase=if stepSound.SoundId=="rbxasset://sounds/action_jump_land.mp3" then .76 else .9
local torch=create("Part",workspace,{Name="Flashlight",Transparency=1,Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Size=Vector3.one*.15})
for _,cone in {{32,3.6,58},{73,.95,36}} do
	create("SpotLight",torch,{Color=Color3.fromRGB(255,240,212),Angle=cone[1],Brightness=cone[2],Range=cone[3],Shadows=true,Face=Enum.NormalId.Front})
end
create("PointLight",torch,{Color=Color3.fromRGB(215,221,215),Brightness=.33,Range=11})
local dest,shown,heading,lastCam
local pursuing=false
local stride=0
local foot=0
local twitch,twitchAt=CFrame.identity,0
local wasPursuing,freezeUntil=false,0
local heldPose,nextFrame=nil,0
local blinkUntil,blinkNext=0,0
RunService:BindToRenderStep("MuyeongHandLamp",Enum.RenderPriority.Camera.Value+1,function(dt)
	local cam=workspace.CurrentCamera
	if not cam then return end
	local aim=cam.CFrame
	local desired=aim*CFrame.new(.31,-.31,-.55)
	if not lastCam or (desired.Position-lastCam.Position).Magnitude>8 then lastCam=desired end
	-- A hand catches up with the eye on turns. The camera itself stays steady.
	lastCam=lastCam:Lerp(desired,1-math.exp(-19*dt))
	torch.CFrame=CFrame.new(desired.Position)*lastCam.Rotation
	if chapter==3 and not finished then
		local t=os.clock()
		cam.CFrame*=CFrame.Angles(0,0,math.sin(t*1.3)*.005+math.sin(t*3.1)*.0015)
	end
	if not dest then return end
	local now=os.clock()
	-- The moment it spots you it stops dead, cocks its head and shrieks, then charges.
	if pursuing and not wasPursuing then
		freezeUntil=now+.75
		shriek:Play()
	end
	wasPursuing=pursuing
	local frozen=now<freezeUntil
	local previous=shown
	if not frozen then shown=shown:Lerp(dest,1-math.exp(-(if pursuing then 22 else 15)*dt)) end
	local shift=shown-previous
	local travel=shift.Magnitude
	stride+=math.min(travel,1)*1.15
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local direction=if pursuing and root then root.Position-shown else shift
	direction=v(direction.X,0,direction.Z)
	if direction.Magnitude>.012 then
		heading=(heading or direction.Unit):Lerp(direction.Unit,1-math.exp(-8*dt))
	end
	local look=if heading and heading.Magnitude>.05 then heading.Unit else v(0,0,-1)
	local pos=shown+v(0,.38+math.abs(math.sin(stride))*.072,0)
	-- While hunting, the body snaps into wrong angles and settles back.
	if pursuing and now>twitchAt then
		twitchAt=now+.25+math.random()*.9
		twitch=CFrame.Angles((math.random()-.5)*.35,(math.random()-.5)*.5,(math.random()-.5)*.45)
	end
	twitch=twitch:Lerp(CFrame.identity,1-math.exp(-7*dt))
	local cock=if frozen then .55+math.sin(now*40)*.04 else 0
	local pose=CFrame.lookAt(pos,pos+look)*CFrame.Angles(-.036,0,.14+cock+.022*math.sin(stride))*twitch
	-- Chasing, it moves like a film with frames missing: it holds, then is suddenly closer.
	if pursuing and not frozen then
		if not heldPose or now>nextFrame then
			heldPose=pose
			nextFrame=now+.07+math.random()*.1
		end
		pose=heldPose
	else
		heldPose=nil
	end
	ghost:PivotTo(pose)
	-- And now and then it is simply not there for a moment.
	if pursuing and now>blinkNext then
		blinkNext=now+.6+math.random()*1.2
		blinkUntil=now+.05+math.random()*.07
	end
	setGhostVisible(not (pursuing and now<blinkUntil))
	eyeGlow.Brightness=if pursuing then 2.4+math.random()*.8 else .9
	eyeGlow.Range=if pursuing then 9 else 5
	breath.PlaybackSpeed=breathBase*(if pursuing then 1.3 else 1)
	breath.Volume=if pursuing then 1 else .75
	for _,arm in sleeves do
		arm.part.CFrame=pose*CFrame.new(arm.shoulder)*CFrame.Angles(arm.side*.16*math.sin(stride),0,0)*CFrame.new(-arm.shoulder)*arm.rest
	end
	if math.floor(stride/math.pi)~=foot and ghost.Parent then
		foot=math.floor(stride/math.pi)
		stepSound.PlaybackSpeed=stepBase*(if foot%2==0 then .92 else 1.08)
		stepSound:Play()
	end
end)
local TweenService=game:GetService("TweenService")
local doors={}
local trainZone=workspace:WaitForChild("Train")
for index,zone in {workspace:WaitForChild("Village"),workspace:WaitForChild("School"),trainZone} do
	doors[index]={}
	for _,part in zone:GetChildren() do
		if part.Name=="Sealed door" then doors[index][part]=part.CFrame end
	end
end
local function setDoor(index,opened)
	for panel,closed in doors[index] do
		local side=if closed.Position.X<chapters[index].offset then -1 else 1
		local target=if opened then closed*CFrame.new(panel.Size.X*.95*side,0,0) else closed
		TweenService:Create(panel,TweenInfo.new(.65),{CFrame=target}):Play()
	end
end

-- Lamp: needed to read shadows, but a lit lamp is how the Echo finds you.
local lampOn=true
local lampButton
local function setLamp(on)
	lampOn=on
	for _,light in torch:GetChildren() do light.Enabled=on end
	lampButton.Text=(if on then "Lamp: on" else "Lamp: off")..(if input.KeyboardEnabled then " [F]" else "")
	lampButton.BackgroundColor3=if on then Color3.fromRGB(63,76,75) else Color3.fromRGB(34,38,40)
	signal:FireServer("lamp",on)
	cue(if on then 1.6 else 1.2,.18)
end
lampButton=button(gui,"",if input.TouchEnabled then UDim2.new(1,-104,0,52) else UDim2.new(1,-104,1,-98),UDim2.fromOffset(94,36),function() setLamp(not lampOn) end)
input.InputBegan:Connect(function(key,handled)
	if not handled and key.KeyCode==Enum.KeyCode.F then setLamp(not lampOn) end
end)

-- The night train: passing signal lamps sweep shadows through the carriage,
-- the wheels knock on rail joints, and the cabin lights fail when the Echo hunts.
local cabin={}
for _,light in trainZone:GetDescendants() do
	if light:IsA("PointLight") and light.Parent.Name=="Ceiling lamp" then
		table.insert(cabin,{light=light,part=light.Parent,off=0})
	end
end
local passing={}
for _,side in {-1,1} do
	for k=1,2 do
		local lampPart=create("Part",workspace,{Name="Passing signal lamp",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Size=Vector3.one*.6,Material=Enum.Material.Neon,Color=Color3.fromRGB(255,168,92),Transparency=1})
		local glow=create("PointLight",lampPart,{Color=Color3.fromRGB(255,176,104),Range=18,Brightness=0,Shadows=true})
		table.insert(passing,{part=lampPart,light=glow,side=side,z=-70+k*55+side*17})
	end
end
local onTrain=false
RunService.Heartbeat:Connect(function(dt)
	local now=os.clock()
	onTrain=chapter==3 and not finished
	for _,p in passing do
		if onTrain then
			p.z+=dt*85
			if p.z>75 then p.z=-75-math.random()*70 end
			p.part.CFrame=CFrame.new(chapters[3].offset+p.side*10.5,6.2,p.z)
			p.part.Transparency=0;p.light.Brightness=2.6
		else
			p.part.Transparency=1;p.light.Brightness=0
		end
	end
	local dread=onTrain and (pursuing or step>=3)
	for _,c in cabin do
		if dread and now>c.off and math.random()<dt*(if pursuing then 2.4 else .7) then
			c.off=now+.05+math.random()*(if pursuing then .6 else .25)
		end
		local lit=(not dread or now>c.off) and now>(trainZone:GetAttribute("BlackoutUntil") or 0)
		c.light.Enabled=lit
		c.part.Material=if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end)
-- The recorded wheels run as a loop while you ride; without it, a thump per rail joint.
local wheels=bankSound("Clack",SoundService,{Name="Wheels",Looped=true,Volume=0})
if wheels then
	wheels:Play()
	RunService.RenderStepped:Connect(function(dt)
		local want=if onTrain then .85 else 0
		wheels.Volume+=(want-wheels.Volume)*math.min(1,dt*2)
	end)
else
	task.spawn(function()
		while true do
			if onTrain then
				for _,pitch in {.42,.38} do
					local s=create("Sound",SoundService,{SoundId="rbxasset://sounds/action_jump_land.mp3",PlaybackSpeed=pitch,Volume=.22})
					s:Play();Debris:AddItem(s,2)
					task.wait(.15)
				end
			end
			task.wait(1.1)
		end
	end)
end

-- Departure gates: a panel while you wait under a gate, the edges darkening as the count runs
-- down, then a fade to black that lifts once the chapter opens.
local veil=create("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20})
local queuePanel=box(gui,UDim2.new(.5,0,0,18),UDim2.new(.6,0,0,86));queuePanel.AnchorPoint=Vector2.new(.5,0);queuePanel.Visible=false;queuePanel.ZIndex=8
create("UISizeConstraint",queuePanel,{MaxSize=Vector2.new(380,86)})
local queueTitle=text(queuePanel,"",UDim2.fromOffset(14,6),UDim2.new(1,-120,0,20),13,brass)
local queueCount=text(queuePanel,"",UDim2.fromOffset(14,26),UDim2.new(1,-120,0,30),22)
local queueRiders=text(queuePanel,"",UDim2.fromOffset(14,58),UDim2.new(1,-120,0,20),13)
for _,l in {queueTitle,queueCount,queueRiders} do l.ZIndex=9 end
local leave=button(queuePanel,"Step out",UDim2.new(1,-102,.5,-16),UDim2.fromOffset(90,32),function()
	signal:FireServer("leave")
end)
leave.ZIndex=9
local queueSeen,departing,lastTick=0,false,-1
local TweenService=game:GetService("TweenService")
local function showQueue(n,left,riders)
	local book=chapters[n]
	if not book then return end
	queueSeen=os.clock()
	queuePanel.Visible=true
	queueTitle.Text=book.number.."   /   "..book.title
	local secs=math.ceil(left)
	queueCount.Text=if secs>0 then "Setting out in "..secs else "Setting out…"
	queueRiders.Text=if riders>1 then riders.." travellers under the gate" else "Alone under the gate"
	if not departing then veil.BackgroundTransparency=1-.45*(1-math.clamp(left/8,0,1)) end
	if secs~=lastTick then lastTick=secs if secs>0 and secs<=3 then cue(.6+.1*(4-secs),.35) end end
end
local function hideQueue()
	queuePanel.Visible=false
	lastTick=-1
	if not departing then TweenService:Create(veil,TweenInfo.new(.4),{BackgroundTransparency=1}):Play() end
end
RunService.Heartbeat:Connect(function()
	if queuePanel.Visible and os.clock()-queueSeen>.7 then hideQueue() end
end)

local serial=0
signal.OnClientEvent:Connect(function(kind,a,b,c,d,e,f,g,h,i)
	if kind=="shadow" then
		if finished or chapter==0 then return end
		dest=a;shown=shown or a;pursuing=b;ghost.Parent=workspace
		warning.Text=if pursuing then "Wet footsteps are closing in." else ""
		return
	elseif kind=="queue" then
		if a then showQueue(a,b,c) else hideQueue() end
		return
	elseif kind=="depart" then
		departing=true
		queuePanel.Visible=false
		cue(.5,.6)
		TweenService:Create(veil,TweenInfo.new(.9),{BackgroundTransparency=0}):Play()
		task.delay(6,function()
			if departing then departing=false TweenService:Create(veil,TweenInfo.new(1),{BackgroundTransparency=1}):Play() end
		end)
		return
	elseif kind~="page" then return end
	chapter,step,bells,currentMessage,finished,read1,read2,read3=a,b,c,d,f,g,h,i
	local book=chapters[chapter]
	player.CameraMode=if chapter==0 then Enum.CameraMode.Classic else Enum.CameraMode.LockFirstPerson
	SoundService.AmbientReverb=if chapter==2 then Enum.ReverbType.Hallway elseif chapter==3 then Enum.ReverbType.SewerPipe else Enum.ReverbType.Forest
	air.Volume=if chapter==2 then .018 elseif chapter==3 then .03 else .075
	if chapter~=0 and (e=="open" or e=="resume" or e=="unlock") then
		setDoor(chapter,step==#book.objectives)
	end
	chapterLabel.Text=if chapter==0 then "Shadowless Tales   /   Muyeong Station" else book.number.."   /   "..book.title
	goal.Text=if finished then "Case record collected." else book.objectives[step]
	if chapter==1 and step==2 then goal.Text..="  ("..bells.."/3)" end
	if e=="open" or e=="caught" or finished or chapter==0 then
		dest=nil;shown=nil;heading=nil;stride=0;foot=0;pursuing=false;ghost.Parent=nil;warning.Text=""
	end
	if e=="open" and departing then
		departing=false
		task.delay(.3,function() TweenService:Create(veil,TweenInfo.new(1.6),{BackgroundTransparency=1}):Play() end)
	end
	if e=="open" then
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local cam=workspace.CurrentCamera
		if cam and root then
			local at=Vector3.new(book.offset,4,book.startZ)
			cam.CFrame=CFrame.lookAt(at+Vector3.new(0,4,9),at+Vector3.new(0,0,-10))
		end
	end
	if finished then showCard() else close() end
	serial+=1
	local mySerial=serial
	narrator.Text=currentMessage or "";narrative.Visible=not finished
	if e=="wrong" or e=="caught" then cue(.47,.55)
	elseif e=="bell" or e=="unlock" then cue(.82+bells*.22,.6)
	elseif e=="clue" then cue(1.3,.3) end
	task.delay(8,function() if serial==mySerial then narrative.Visible=false end end)
end)
setLamp(true)
signal:FireServer("ready")
