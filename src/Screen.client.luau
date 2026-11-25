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
-- Look: no boxes on the HUD. Bone-white text with a dark shadow, a thin blood-red accent,
-- square key caps for controls, and the journal as an open book on old paper.
local Tween=game:GetService("TweenService")
local input=game:GetService("UserInputService")
local ink=Color3.fromRGB(12,10,9)
local paper=Color3.fromRGB(236,229,214)
local dim=Color3.fromRGB(160,151,138)
local blood=Color3.fromRGB(176,30,30)
local pageInk=Color3.fromRGB(40,30,24)
local function kp(t,v) return NumberSequenceKeypoint.new(t,v) end

local gui=create("ScreenGui",player:WaitForChild("PlayerGui"),{Name="Shadowless Tales",ResetOnSpawn=false,AutoLocalize=false,DisplayOrder=3,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local function text(parent,value,pos,size,px,tint,font)
	return create("TextLabel",parent,{Text=value,AutoLocalize=false,Position=pos,Size=size,Font=font or Enum.Font.SourceSansSemibold,TextSize=px,TextWrapped=true,TextColor3=tint or paper,TextStrokeColor3=Color3.new(0,0,0),TextStrokeTransparency=.5,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1})
end
local function fadeIn(label,time)
	label.TextTransparency=1;label.TextStrokeTransparency=1
	Tween:Create(label,TweenInfo.new(time or .6,Enum.EasingStyle.Sine),{TextTransparency=0,TextStrokeTransparency=.5}):Play()
end
-- A word with a red line under it; the line widens on hover.
local function lineButton(parent,name,pos,size,tint,fn)
	local b=create("TextButton",parent,{Text=name,AutoLocalize=false,TextColor3=tint,TextSize=17,Font=Enum.Font.SourceSansBold,Position=pos,Size=size,BackgroundTransparency=1,AutoButtonColor=false})
	local line=create("Frame",b,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,1),Size=UDim2.new(.35,0,0,2),BackgroundColor3=blood,BorderSizePixel=0})
	b.MouseEnter:Connect(function() Tween:Create(line,TweenInfo.new(.18),{Size=UDim2.new(.9,0,0,2)}):Play();b.TextColor3=blood end)
	b.MouseLeave:Connect(function() Tween:Create(line,TweenInfo.new(.18),{Size=UDim2.new(.35,0,0,2)}):Play();b.TextColor3=tint end)
	b.Activated:Connect(fn)
	return b
end
-- A control hint: a square key cap, then what it does.
local function keycap(parent,key,label,pos,fn)
	local b=create("TextButton",parent,{Text="",AutoLocalize=false,Position=pos,Size=UDim2.fromOffset(150,30),BackgroundTransparency=1,AutoButtonColor=false})
	-- Long key names (Shift) get a wider cap, as on a real keyboard.
	local wide=math.max(26,utf8.len(key)*9+8)
	local cap=create("Frame",b,{Position=UDim2.fromOffset(0,2),Size=UDim2.fromOffset(wide,26),BackgroundColor3=ink,BackgroundTransparency=.3,BorderSizePixel=0})
	create("UICorner",cap,{CornerRadius=UDim.new(0,3)})
	local stroke=create("UIStroke",cap,{Color=paper,Transparency=.4,Thickness=1})
	local k=text(cap,key,UDim2.fromScale(0,0),UDim2.fromScale(1,1),if wide>26 then 12 else 14,paper,Enum.Font.GothamBold)
	k.TextXAlignment=Enum.TextXAlignment.Center
	local l=text(b,label,UDim2.fromOffset(wide+10,0),UDim2.new(1,-wide-10,1,0),16,dim)
	b.MouseEnter:Connect(function() stroke.Color=blood;stroke.Transparency=0;l.TextColor3=paper end)
	b.MouseLeave:Connect(function() stroke.Color=paper;stroke.Transparency=.4;l.TextColor3=dim end)
	b.Activated:Connect(fn)
	return b,l,stroke
end

-- Objective, top left: chapter in small red letters, the task under it, a red rule beside both.
local head=create("Frame",gui,{Position=UDim2.fromOffset(26,18),Size=UDim2.new(.55,0,0,72),BackgroundTransparency=1})
create("UISizeConstraint",head,{MaxSize=Vector2.new(470,72)})
create("Frame",head,{Position=UDim2.fromOffset(0,3),Size=UDim2.fromOffset(2,50),BackgroundColor3=blood,BorderSizePixel=0})
local chapterLabel=text(head,"무영야담",UDim2.fromOffset(14,0),UDim2.new(1,-14,0,18),14,blood,Enum.Font.SourceSansBold)
chapterLabel.TextColor3=Color3.fromRGB(224,58,52);chapterLabel.TextStrokeTransparency=.15
local goal=text(head,"",UDim2.fromOffset(14,20),UDim2.new(1,-14,0,48),20)
goal.TextYAlignment=Enum.TextYAlignment.Top
goal:GetPropertyChangedSignal("Text"):Connect(function() fadeIn(goal,.9) end)

-- What the story says: a subtitle low in the frame over a soft dark band.
local narrative=create("Frame",gui,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-64),Size=UDim2.new(.5,0,0,62),BackgroundTransparency=1})
create("UISizeConstraint",narrative,{MaxSize=Vector2.new(720,62)})
local band=create("Frame",narrative,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.4,BorderSizePixel=0})
create("UIGradient",band,{Transparency=NumberSequence.new({kp(0,1),kp(.22,0),kp(.78,0),kp(1,1)})})
local narrator=text(narrative,"",UDim2.fromOffset(30,4),UDim2.new(1,-60,1,-8),19)
narrator.TextXAlignment=Enum.TextXAlignment.Center
narrator:GetPropertyChangedSignal("Text"):Connect(function() fadeIn(narrator,.5) end)

-- The journal: an open book on old paper over a darkened screen.
local card=create("Frame",gui,{Position=UDim2.fromOffset(0,-60),Size=UDim2.new(1,0,1,60),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.35,BorderSizePixel=0,Visible=false,ZIndex=5})
local cover=create("Frame",card,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,30),Size=UDim2.fromScale(.9,.66),BackgroundColor3=Color3.fromRGB(38,20,17),BorderSizePixel=0})
create("UISizeConstraint",cover,{MaxSize=Vector2.new(680,360)})
create("UICorner",cover,{CornerRadius=UDim.new(0,5)})
local pages={}
for i,left in {true,false} do
	local pg=create("Frame",cover,{Position=if left then UDim2.fromOffset(9,9) else UDim2.new(.5,1,0,9),Size=UDim2.new(.5,-10,1,-18),BackgroundColor3=Color3.fromRGB(222,211,186),BorderSizePixel=0})
	create("UIGradient",pg,{Rotation=if left then 0 else 180,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(230,221,199)),ColorSequenceKeypoint.new(.8,Color3.fromRGB(218,206,180)),ColorSequenceKeypoint.new(1,Color3.fromRGB(176,160,130))})})
	pages[i]=pg
end
create("Frame",pages[2],{Position=UDim2.new(1,-38,0,-9),Size=UDim2.new(0,7,1,32),BackgroundColor3=Color3.fromRGB(140,22,24),BorderSizePixel=0})
local crest=text(pages[1],"무영야담",UDim2.fromOffset(22,16),UDim2.new(1,-44,0,20),14,blood,Enum.Font.SourceSansBold)
crest.TextStrokeTransparency=1
create("Frame",pages[1],{Position=UDim2.fromOffset(22,40),Size=UDim2.new(1,-44,0,1),BackgroundColor3=pageInk,BackgroundTransparency=.6,BorderSizePixel=0})
local title=text(pages[1],"",UDim2.new(0,22,.28,0),UDim2.new(1,-44,.4,0),30,pageInk,Enum.Font.Antique)
title.TextStrokeTransparency=1;title.TextYAlignment=Enum.TextYAlignment.Top
local seal=create("Frame",pages[1],{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-22,1,-18),Size=UDim2.fromOffset(40,40),BackgroundColor3=Color3.fromRGB(160,26,26),BackgroundTransparency=.08,BorderSizePixel=0,Rotation=-4})
create("UICorner",seal,{CornerRadius=UDim.new(0,3)})
local sealText=text(seal,"無影",UDim2.fromScale(0,0),UDim2.fromScale(1,1),15,Color3.fromRGB(240,226,206),Enum.Font.Antique)
sealText.TextXAlignment=Enum.TextXAlignment.Center;sealText.TextStrokeTransparency=1
local page=text(pages[2],"",UDim2.fromOffset(22,18),UDim2.new(1,-66,1,-70),17,pageInk)
page.TextStrokeTransparency=1;page.TextYAlignment=Enum.TextYAlignment.Top
local chapter,step,bells,finished=0,1,0,false
local read1,read2,read3=false,false,false
local currentMessage=""
local main,back
local function close() card.Visible=false end
main=lineButton(pages[2],"닫기",UDim2.new(0,18,1,-44),UDim2.new(.5,-30,0,30),pageInk,function()
	if finished then signal:FireServer(if chapter<3 then "next" else "station") else close() end
end)
back=lineButton(pages[2],"역으로 돌아가기",UDim2.new(.5,-6,1,-44),UDim2.new(.5,-30,0,30),pageInk,function() signal:FireServer("station") end)
local function showCard()
	local book=chapters[chapter]
	if finished then
		crest.Text=book.number.."  ·  사건 기록"
		title.Text=book.title.."\n— 완료 —"
		page.Text=book.ending
		main.Text=if chapter<3 then "다음 장으로" else "역으로 돌아가기"
		back.Visible=chapter<3
	else
		crest.Text="무영야담  ·  조사 수첩"
		title.Text=book.title
		main.Text="닫기"
		back.Visible=chapter~=0
		if chapter==0 then
			page.Text="제1장  ·  우물 속의 달"..(if read1 then "   ✓" else "").."\n제2장  ·  마지막 출석"..(if read2 then "   ✓" else "").."\n제3장  ·  다음 역"..(if read3 then "   ✓" else "").."\n\n궁궐 마당의 홍살문 아래로 걸어 들어가면 출발합니다."
		elseif step==1 then page.Text=book.opening
		elseif chapter==2 and step==2 then page.Text="마지막 줄에 “한○울”이라고 적혀 있다. 빠진 글자는 숙직실에 있을지도 모른다."
		else page.Text=book.clue end
	end
	if not card.Visible then
		card.Visible=true
		cover.Position=UDim2.new(.5,0,.5,46)
		Tween:Create(cover,TweenInfo.new(.35,Enum.EasingStyle.Quint),{Position=UDim2.new(.5,0,.5,30)}):Play()
	end
end
main.Modal=true
local function toggleJournal()
	if card.Visible and not finished then close() else showCard() end
end
-- Controls: a short list in the bottom left on keyboard, each line led by a dash; top right on touch.
local corner=if input.TouchEnabled then function(row) return UDim2.new(1,-150,0,10+row*36) end
	else function(row)
		local dash=text(gui,"-",UDim2.new(0,22,1,-44-row*32),UDim2.fromOffset(10,30),14,dim)
		dash.TextTransparency=.3
		return UDim2.new(0,38,1,-44-row*32)
	end
keycap(gui,if input.KeyboardEnabled then "N" else "◆","수첩",corner(0),toggleJournal)
input.InputBegan:Connect(function(key,handled)
	if not handled and key.KeyCode==Enum.KeyCode.N then toggleJournal() end
end)
local warning=text(gui,"",UDim2.new(.5,0,.19,0),UDim2.new(.82,0,0,30),22,Color3.fromRGB(214,40,36),Enum.Font.SourceSansBold)
warning.AnchorPoint=Vector2.new(.5,0);warning.TextXAlignment=Enum.TextXAlignment.Center;warning.TextStrokeTransparency=.2
RunService.RenderStepped:Connect(function()
	if warning.Text~="" then
		warning.Position=UDim2.new(.5,math.random(-2,2),.19,math.random(-1,1))
		warning.TextTransparency=.1+.25*math.abs(math.sin(os.clock()*5))
	end
end)

-- Custom prompts: the key in a square cap that fills red while held, the action beside it.
local PPS=game:GetService("ProximityPromptService")
PPS.PromptShown:Connect(function(prompt,inputType)
	if prompt.Style~=Enum.ProximityPromptStyle.Custom then return end
	local bb=create("BillboardGui",player.PlayerGui,{Name="Prompt",Adornee=prompt.Parent,AlwaysOnTop=true,Active=true,ResetOnSpawn=false,Size=UDim2.fromOffset(240,56),SizeOffset=Vector2.new(.42,0),LightInfluence=0,MaxDistance=60})
	local cap=create("TextButton",bb,{Text="",AutoButtonColor=false,Position=UDim2.fromOffset(0,8),Size=UDim2.fromOffset(40,40),BackgroundColor3=ink,BackgroundTransparency=.25,BorderSizePixel=0,ClipsDescendants=true})
	create("UICorner",cap,{CornerRadius=UDim.new(0,4)})
	create("UIStroke",cap,{Color=paper,Transparency=.3,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local fill=create("Frame",cap,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,0),BackgroundColor3=blood,BorderSizePixel=0})
	local key=if inputType==Enum.ProximityPromptInputType.Touch then "◆"
		elseif inputType==Enum.ProximityPromptInputType.Gamepad then "X"
		else prompt.KeyboardKeyCode.Name -- not GetStringForKeyCode: that follows the IME and shows ㄷ for E on a Korean layout
	local k=text(cap,key~="" and key or "E",UDim2.fromScale(0,0),UDim2.fromScale(1,1),18,paper,Enum.Font.GothamBold)
	k.TextXAlignment=Enum.TextXAlignment.Center;k.ZIndex=2
	local object=text(bb,prompt.ObjectText,UDim2.fromOffset(52,6),UDim2.new(1,-52,0,18),14,dim)
	local action=text(bb,prompt.ActionText,UDim2.fromOffset(52,24),UDim2.new(1,-52,0,24),20,paper,Enum.Font.SourceSansBold)
	for _,l in {object,action} do fadeIn(l,.25) end
	local hold
	local c1=prompt.PromptButtonHoldBegan:Connect(function()
		hold=Tween:Create(fill,TweenInfo.new(prompt.HoldDuration,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(1,1)});hold:Play()
	end)
	local c2=prompt.PromptButtonHoldEnded:Connect(function()
		if hold then hold:Cancel() end
		Tween:Create(fill,TweenInfo.new(.15),{Size=UDim2.fromScale(1,0)}):Play()
	end)
	local c3=prompt.Triggered:Connect(function()
		fill.Size=UDim2.fromScale(1,1);Tween:Create(fill,TweenInfo.new(.35),{Size=UDim2.fromScale(1,0)}):Play()
	end)
	cap.InputBegan:Connect(function(io)
		if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then prompt:InputHoldBegin() end
	end)
	cap.InputEnded:Connect(function(io)
		if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then prompt:InputHoldEnd() end
	end)
	prompt.PromptHidden:Once(function()
		c1:Disconnect();c2:Disconnect();c3:Disconnect()
		bb:Destroy()
	end)
end)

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
local lampLabel
local function setLamp(on)
	lampOn=on
	for _,light in torch:GetChildren() do light.Enabled=on end
	lampLabel.Text=if on then "손전등 켜짐" else "손전등 꺼짐"
	lampLabel.TextColor3=if on then paper else dim
	signal:FireServer("lamp",on)
	cue(if on then 1.6 else 1.2,.18)
end
_,lampLabel=keycap(gui,if input.KeyboardEnabled then "F" else "◆","",corner(1),function() setLamp(not lampOn) end)
input.InputBegan:Connect(function(key,handled)
	if not handled and key.KeyCode==Enum.KeyCode.F then setLamp(not lampOn) end
end)

-- Running: hold Shift. Breath runs out in a few seconds; a thin white line at the very bottom
-- of the screen shows what is left, shrinking from both ends, and only while it is not full.
local WALK,RUN,BREATH=16,23,4.5
local stamina,winded,running=BREATH,false,false
local breathLine=create("Frame",gui,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-5),Size=UDim2.new(.5,0,0,2),BackgroundColor3=paper,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=6})
if input.KeyboardEnabled then
	keycap(gui,"SHIFT","달리기",corner(2),function() end)
end
RunService.Heartbeat:Connect(function(dt)
	local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local wants=input:IsKeyDown(Enum.KeyCode.LeftShift) or input:IsKeyDown(Enum.KeyCode.RightShift)
	local moving=humanoid.MoveDirection.Magnitude>.1
	running=wants and moving and not winded and stamina>0
	if running then
		stamina=math.max(0,stamina-dt)
		if stamina==0 then winded=true end
	else
		stamina=math.min(BREATH,stamina+dt*.7)
		if winded and stamina>BREATH*.3 then winded=false end
	end
	humanoid.WalkSpeed=if running then RUN else WALK
	local frac=stamina/BREATH
	breathLine.Size=UDim2.new(.5*frac,0,0,2)
	breathLine.BackgroundColor3=if winded then blood else paper
	local want=if frac<.999 then .15 else 1
	breathLine.BackgroundTransparency+=(want-breathLine.BackgroundTransparency)*math.min(1,dt*6)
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
-- Reaches up under the top bar inset so the dark covers the whole screen.
local veil=create("Frame",gui,{Position=UDim2.fromOffset(0,-60),Size=UDim2.new(1,0,1,60),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=20})
local queuePanel=create("Frame",gui,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,16),Size=UDim2.fromOffset(380,128),BackgroundTransparency=1,Visible=false,ZIndex=8})
local queueTitle=text(queuePanel,"",UDim2.fromOffset(0,0),UDim2.new(1,0,0,20),15,blood,Enum.Font.SourceSansBold)
queueTitle.TextColor3=Color3.fromRGB(224,58,52);queueTitle.TextStrokeTransparency=.15
for _,side in {0,1} do
	local rule=create("Frame",queuePanel,{AnchorPoint=Vector2.new(1-side,.5),Position=UDim2.new(.5,0,0,10),Size=UDim2.fromOffset(56,1),BackgroundColor3=blood,BorderSizePixel=0})
	create("UIGradient",rule,{Transparency=NumberSequence.new(if side==0 then 1 else 0,if side==0 then 0 else 1)})
	queueTitle:GetPropertyChangedSignal("TextBounds"):Connect(function()
		local half=queueTitle.TextBounds.X/2+10
		rule.Position=UDim2.new(.5,if side==0 then -half else half,0,10)
	end)
end
local queueCount=text(queuePanel,"",UDim2.fromOffset(0,22),UDim2.new(1,0,0,44),36,paper,Enum.Font.Antique)
local queueRiders=text(queuePanel,"",UDim2.fromOffset(0,66),UDim2.new(1,0,0,20),15,dim)
for _,l in {queueTitle,queueCount,queueRiders} do l.ZIndex=9;l.TextXAlignment=Enum.TextXAlignment.Center end
local leave=lineButton(queuePanel,"나가기",UDim2.new(.5,-50,0,92),UDim2.fromOffset(100,28),paper,function()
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
	queueTitle.Text=book.number.."  ·  "..book.title
	local secs=math.ceil(left)
	queueCount.Text=if secs>0 then secs.."초 뒤 출발" else "출발합니다…"
	queueRiders.Text=if riders>1 then "문 아래 "..riders.."명" else "문 아래 혼자"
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

-- Gate cards, bottom right in the palace court: one per chapter, the busiest gate on top.
-- Each shows how many stand under it, a dot for each of them, and a way to walk there.
local myGate
local board=create("Frame",gui,{AnchorPoint=Vector2.new(1,1),Position=if input.TouchEnabled then UDim2.new(1,-12,1,-12) else UDim2.new(1,-22,1,-22),Size=UDim2.fromOffset(262,3*70),BackgroundTransparency=1,Visible=false,ZIndex=7})
local cards={}
for n=1,3 do
	local book=chapters[n]
	local c=create("Frame",board,{Size=UDim2.fromOffset(262,62),Position=UDim2.fromOffset(0,(n-1)*70),BackgroundColor3=ink,BackgroundTransparency=.22,BorderSizePixel=0,ZIndex=7})
	create("UICorner",c,{CornerRadius=UDim.new(0,4)})
	local edge=create("UIStroke",c,{Color=paper,Transparency=.85,Thickness=1})
	create("Frame",c,{Position=UDim2.fromOffset(0,8),Size=UDim2.new(0,2,1,-16),BackgroundColor3=blood,BorderSizePixel=0,ZIndex=8})
	local title=text(c,book.number.."  "..book.title,UDim2.fromOffset(14,6),UDim2.new(1,-90,0,18),14,paper,Enum.Font.SourceSansBold)
	local state=text(c,"",UDim2.fromOffset(14,6),UDim2.new(1,-90,0,18),13,Color3.fromRGB(224,58,52),Enum.Font.SourceSansBold)
	state.TextXAlignment=Enum.TextXAlignment.Right
	local count=text(c,"0",UDim2.fromOffset(14,26),UDim2.fromOffset(40,30),24,paper,Enum.Font.GothamBold)
	local dots={}
	for i=1,4 do
		dots[i]=create("Frame",c,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromOffset(48+(i-1)*14,42),Size=UDim2.fromOffset(9,9),BackgroundColor3=paper,BackgroundTransparency=.85,BorderSizePixel=0,ZIndex=8})
		create("UICorner",dots[i],{CornerRadius=UDim.new(1,0)})
	end
	local go=create("TextButton",c,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(62,30),Text="참가",AutoLocalize=false,Font=Enum.Font.SourceSansBold,TextSize=16,TextColor3=paper,BackgroundColor3=ink,BackgroundTransparency=.1,AutoButtonColor=false,ZIndex=8})
	create("UICorner",go,{CornerRadius=UDim.new(0,3)})
	local goEdge=create("UIStroke",go,{Color=paper,Transparency=.4,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	go.MouseEnter:Connect(function() goEdge.Color=blood;goEdge.Transparency=0 end)
	go.MouseLeave:Connect(function() goEdge.Color=paper;goEdge.Transparency=.4 end)
	go.Activated:Connect(function()
		cue(1.4,.2)
		if myGate==n then signal:FireServer("leave") return end
		signal:FireServer("join",n)
		-- Swing the camera round behind you, looking out through the gate, not into a pillar.
		local zone=workspace:FindFirstChild("Station") and workspace.Station:FindFirstChild("Departure"..n)
		if zone then
			task.delay(.25,function()
				local toward=Vector3.new(if zone.Position.X<0 then 1 else -1,0,0)
				local at=Vector3.new(zone.Position.X,4,zone.Position.Z)
				workspace.CurrentCamera.CFrame=CFrame.lookAt(at-toward*10+Vector3.new(0,3,0),at+toward*12)
			end)
		end
	end)
	for _,l in {title,state,count} do l.ZIndex=8 end
	cards[n]={frame=c,edge=edge,state=state,count=count,dots=dots,go=go,order=n}
end
local boardSeen=0
local function showBoard(status)
	boardSeen=os.clock()
	board.Visible=chapter==0 and not departing
	local order={1,2,3}
	table.sort(order,function(a,b)
		local ca,cb=(status[a] and status[a].count) or 0,(status[b] and status[b].count) or 0
		if ca~=cb then return ca>cb end
		return a<b
	end)
	for slot,n in order do
		local card,info=cards[n],status[n] or {count=0}
		if card.order~=slot then
			card.order=slot
			Tween:Create(card.frame,TweenInfo.new(.3,Enum.EasingStyle.Quint),{Position=UDim2.fromOffset(0,(slot-1)*70)}):Play()
		end
		card.count.Text=tostring(info.count)
		for i,dot in card.dots do dot.BackgroundTransparency=if i<=info.count then .1 else .85 end
		local mine=myGate==n
		card.edge.Transparency=if mine then .1 else .85
		card.edge.Color=if mine then paper else paper
		if info.left and info.left<=3 then
			card.state.Text="출발 중";card.state.TextColor3=Color3.fromRGB(232,184,90)
		elseif info.left then
			card.state.Text=math.ceil(info.left).."초";card.state.TextColor3=Color3.fromRGB(224,58,52)
		else
			card.state.Text=""
		end
		card.go.Text=if mine then "나가기" else "참가"
		card.go.TextColor3=if mine then Color3.fromRGB(224,58,52) else paper
	end
end
RunService.Heartbeat:Connect(function()
	if board.Visible and (os.clock()-boardSeen>1 or chapter~=0) then board.Visible=false end
end)

-- Leaving the court: the dark that falls on departure carries a small seal and a few thin
-- streaks of light that sweep across it, as if the night were passing the window.
local departSeal=create("TextLabel",veil,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(120,40),BackgroundTransparency=1,Text="無影",Font=Enum.Font.Antique,TextSize=34,TextColor3=Color3.fromRGB(196,40,36),TextTransparency=1,AutoLocalize=false,ZIndex=21})
-- The seal never outlasts the dark it sits on.
RunService.Heartbeat:Connect(function()
	departSeal.TextTransparency=veil.BackgroundTransparency
end)
-- A tip sits low on the dark while the next place is laid out, and a small count in the
-- corner shows the pages being turned.
local tips={
	"Shift를 누르고 있으면 달린다. 숨이 차면 걸어서 숨을 고른다.",
	"그림자가 없는 것은 손전등(F) 빛에 비춰 보면 드러난다.",
	"숨을 곳 앞에서 E를 누르면 숨는다. 발소리가 멀어질 때까지 기다린다.",
	"수첩(N)에 모은 기록이 다음 길을 알려 준다.",
}
local tipLine=create("TextLabel",veil,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-70),Size=UDim2.new(.6,0,0,24),BackgroundTransparency=1,Text="",Font=Enum.Font.Antique,TextSize=17,TextColor3=paper,TextTransparency=1,TextWrapped=true,ZIndex=21})
local pageCount=create("TextLabel",veil,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-28,1,-24),Size=UDim2.fromOffset(260,18),BackgroundTransparency=1,Text="",Font=Enum.Font.Antique,TextSize=13,TextColor3=paper,TextTransparency=1,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=21})
local departAt=0
RunService.Heartbeat:Connect(function()
	local dark=veil.BackgroundTransparency
	tipLine.TextTransparency=if departing then math.max(dark,.15) else 1
	pageCount.TextTransparency=if departing then math.max(dark,.55) else 1
	if departing then
		local total=412
		pageCount.Text=("기록을 펼치는 중  (%d/%d)"):format(math.min(total,math.floor((os.clock()-departAt)/3.2*total)),total)
	end
end)
local function sweep()
	for i=1,4 do
		task.delay(.35+i*.55,function()
			if not departing then return end
			local y=math.random(18,82)/100
			local streak=create("Frame",veil,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.fromScale(0,y),Size=UDim2.new(math.random(25,45)/100,0,0,1),BackgroundColor3=paper,BorderSizePixel=0,ZIndex=21})
			create("UIGradient",streak,{Transparency=NumberSequence.new({kp(0,1),kp(.8,.55),kp(1,.2)})})
			local run=Tween:Create(streak,TweenInfo.new(1.1,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(1.5,y)})
			run:Play()
			Debris:AddItem(streak,1.3)
		end)
	end
end

local serial=0
signal.OnClientEvent:Connect(function(kind,a,b,c,d,e,f,g,h,i)
	if kind=="shadow" then
		if finished or chapter==0 then return end
		dest=a;shown=shown or a;pursuing=b;ghost.Parent=workspace
		warning.Text=if pursuing then "젖은 발소리가 다가온다." else ""
		return
	elseif kind=="queue" then
		myGate=a
		if a then showQueue(a,b,c) else hideQueue() end
		return
	elseif kind=="gates" then
		showBoard(a)
		return
	elseif kind=="depart" then
		departing=true
		myGate=nil
		queuePanel.Visible=false
		board.Visible=false
		cue(.5,.6)
		departAt=os.clock()
		tipLine.Text="- "..tips[math.random(#tips)]
		TweenService:Create(veil,TweenInfo.new(.9),{BackgroundTransparency=0}):Play()
		sweep()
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
	chapterLabel.Text=if chapter==0 then "무영야담  ·  무영역" else book.number.."  ·  "..book.title
	goal.Text=if finished then "사건 기록을 모았다." else book.objectives[step]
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

-- Title: the thing that casts no shadow, lit one deep red, and a line asking for any key.
-- Then three cards of the story on black, each rising out of the dark and sinking back, which
-- Space skips. Only after that does the court open, so the first shot is not wasted behind it.
local function titleScreen()
	local screen=create("ScreenGui",player.PlayerGui,{Name="Title",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=50,AutoLocalize=false})
	local back=create("Frame",screen,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(10,1,1),BorderSizePixel=0,Active=true})
	local view=create("ViewportFrame",back,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Ambient=Color3.fromRGB(110,10,8),LightColor=Color3.fromRGB(255,70,56),LightDirection=Vector3.new(.5,-.6,.8),ImageColor3=Color3.fromRGB(255,96,84)})
	local cam=create("Camera",view,{FieldOfView=34})
	view.CurrentCamera=cam
	local source=RS:WaitForChild("ExternalEcho",3) or workspace:FindFirstChild("The Echo")
	local head
	if source then
		local body=source:Clone()
		for _,d in body:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
		end
		local _,size=body:GetBoundingBox()
		body:ScaleTo(body:GetScale()*7.4/size.Y)
		local root=body:FindFirstChild("HumanoidRootPart") or body.PrimaryPart
		local facing=if root then root.CFrame.LookVector else Vector3.new(0,0,-1)
		facing=Vector3.new(facing.X,0,facing.Z)
		if facing.Magnitude<.01 then facing=Vector3.new(0,0,-1) end
		local current=body:GetPivot()
		body:PivotTo(CFrame.lookAt(Vector3.zero,facing.Unit):Inverse()*current.Rotation+current.Position)
		body.Parent=view
		local box,sz=body:GetBoundingBox()
		head=Vector3.new(box.X,box.Y+sz.Y/2-sz.Y*.1,box.Z)
	end
	-- Dark at the left for the words, and at every edge.
	local shade=create("Frame",back,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0})
	create("UIGradient",shade,{Transparency=NumberSequence.new({kp(0,.05),kp(.45,.55),kp(.75,.85),kp(1,.35)})})
	local vignette=create("Frame",back,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0})
	create("UIGradient",vignette,{Rotation=90,Transparency=NumberSequence.new({kp(0,.2),kp(.25,1),kp(.75,1),kp(1,.1)})})
	local kanji=text(back,"無影夜譚",UDim2.new(.08,0,.34,0),UDim2.fromOffset(400,30),22,Color3.fromRGB(214,46,40),Enum.Font.Antique)
	local name=text(back,"무영야담",UDim2.new(.08,0,.34,30),UDim2.fromOffset(600,80),72,paper,Enum.Font.Antique)
	local tag=text(back,"그림자 없는 밤의 이야기",UDim2.new(.08,4,.34,112),UDim2.fromOffset(500,24),18,dim)
	local press=text(back,"아무 키나 눌러 시작",UDim2.new(0,0,1,-92),UDim2.new(1,0,0,30),22,paper,Enum.Font.Antique)
	press.TextXAlignment=Enum.TextXAlignment.Center
	for _,l in {kanji,name,tag,press} do l.TextStrokeTransparency=.6 end
	for _,l in {kanji,name,tag} do fadeIn(l,1.6) end
	local start=os.clock()
	local leaving=false
	local live=RunService.RenderStepped:Connect(function()
		local t=os.clock()-start
		if head then
			-- A slow drift toward the face, with the faintest unsteady hand.
			local dist=4.6-math.min(t,20)*.04
			local at=head+Vector3.new(math.sin(t*.37)*.12+.15,math.sin(t*.53)*.08-.3,-dist)
			cam.CFrame=CFrame.lookAt(at,head+Vector3.new(1.05,-.5,0))
		end
		if not leaving then press.TextTransparency=.25+.55*(.5+.5*math.sin(t*2.4)) end
		-- Now and then the red fails for a frame.
		view.ImageTransparency=if math.random()<.012 then .55 else 0
	end)
	task.wait(.8)
	local pressed=Instance.new("BindableEvent")
	local hook=input.InputBegan:Connect(function(key)
		local kind=key.UserInputType
		if kind==Enum.UserInputType.Keyboard or kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch or kind==Enum.UserInputType.Gamepad1 then pressed:Fire() end
	end)
	pressed.Event:Wait()
	hook:Disconnect()
	leaving=true
	cue(.55,.5)
	for _,l in {kanji,name,tag,press} do Tween:Create(l,TweenInfo.new(.6),{TextTransparency=1,TextStrokeTransparency=1}):Play() end
	Tween:Create(view,TweenInfo.new(.9),{ImageTransparency=1}):Play()
	task.wait(1)
	live:Disconnect()
	view:Destroy()

	-- The prologue, on the black that is left.
	local lines={
		"막차가 끊긴 밤, 아홉 살 한여울이 무영역 승강장에서 사라졌다.",
		"사람들은 그 역에 그림자가 없는 것이 산다고 했다. 이름을 두 번 부르면 따라온다고.",
		"일주일 뒤, 누군가 문틈으로 기차표 두 장을 밀어 넣었다. 두 장 모두 여울이의 이름이 적혀 있었다.",
	}
	local card=text(back,"",UDim2.new(.5,0,.5,0),UDim2.new(.62,0,0,90),24,paper,Enum.Font.Antique)
	card.AnchorPoint=Vector2.new(.5,.5);card.TextXAlignment=Enum.TextXAlignment.Center;card.TextTransparency=1;card.TextStrokeTransparency=1
	local skip=text(back,"스페이스 키를 눌러 건너뛰기",UDim2.new(1,-260,1,-40),UDim2.fromOffset(240,20),13,dim)
	skip.TextXAlignment=Enum.TextXAlignment.Right;skip.TextTransparency=1;skip.TextStrokeTransparency=1
	if not input.KeyboardEnabled then skip.Text="화면을 눌러 건너뛰기" end
	local skipped=false
	local skipHook=input.InputBegan:Connect(function(key)
		if key.KeyCode==Enum.KeyCode.Space or key.UserInputType==Enum.UserInputType.Touch then skipped=true end
	end)
	task.delay(2,function() if not skipped then Tween:Create(skip,TweenInfo.new(.8),{TextTransparency=.2}):Play() end end)
	for _,line in lines do
		if skipped then break end
		card.Text=line
		Tween:Create(card,TweenInfo.new(1.2,Enum.EasingStyle.Sine),{TextTransparency=0}):Play()
		local shown=os.clock()
		while not skipped and os.clock()-shown<5.5 do task.wait() end
		Tween:Create(card,TweenInfo.new(.9,Enum.EasingStyle.Sine),{TextTransparency=1}):Play()
		local gone=os.clock()
		while not skipped and os.clock()-gone<1.1 do task.wait() end
	end
	skipHook:Disconnect()
	for _,l in {card,skip} do Tween:Create(l,TweenInfo.new(.5),{TextTransparency=1}):Play() end
	Tween:Create(back,TweenInfo.new(1.6,Enum.EasingStyle.Sine),{BackgroundTransparency=1}):Play()
	Tween:Create(shade,TweenInfo.new(1.2),{BackgroundTransparency=1}):Play()
	Tween:Create(vignette,TweenInfo.new(1.2),{BackgroundTransparency=1}):Play()
	Debris:AddItem(screen,2)
end
-- While a chapter's opening shot plays, the whole HUD steps aside; the line is in the letterbox.
player:GetAttributeChangedSignal("Cinematic"):Connect(function()
	gui.Enabled=not player:GetAttribute("Cinematic")
end)
titleScreen()
player:SetAttribute("TitleSeen",true)
signal:FireServer("ready")
