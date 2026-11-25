local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local chapters = require(RS.Chapters)
local signal = RS.ChapterSignal
local sessions = {}
local zones = {[0] = workspace.Station, workspace.Village, workspace.School, workspace.Train}

-- Each server picks a different passenger to lose their shadow.
local riders = workspace.Train.Passengers:GetChildren()
local shadowless = riders[math.random(#riders)]
chapters.shadowless = shadowless.Name
for _,part in shadowless:GetDescendants() do
	if part:IsA("BasePart") then part.CastShadow = false end
end

local function rootOf(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart")
end
local function send(player,s,message,event)
	s.caption = message
	signal:FireClient(player,"page",s.chapter,s.step,s.bells,message,event,s.finished,s.read[1] == true,s.read[2] == true,s.read[3] == true)
end
local function post(player,s)
	local root = rootOf(player)
	if root then
		local book = chapters[s.chapter]
		local z = if s.step>=2 and book.checkpoint then book.checkpoint else book.startZ
		local pos = Vector3.new(book.offset,4,z)
		player.Character:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(0,0,-1)))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	s.grace = time()+5
end
local function resetEnemy(s)
	s.trail = {}
	s.node = 1
	local book = chapters[s.chapter]
	local first = book.patrol and book.patrol[1]
	s.enemy = first and Vector3.new(book.offset+first[1],3.1,first[2])
end
local release -- defined with the hiding rules below
local hideToggle
local function enter(player,s,chapter)
	if s.hidden then release(player,s) end
	s.chapter,s.step,s.bells,s.finished,s.alert = chapter,1,0,false,0
	resetEnemy(s)
	post(player,s)
	send(player,s,chapters[chapter].opening,"open")
end
local function join(player)
	if sessions[player] then return end
	local s={chapter=0,step=1,bells=0,finished=false,read={},last=0,grace=0}
	sessions[player]=s
	local function spawnChar(char)
		if char:WaitForChild("HumanoidRootPart",10) and player.Character==char then
			post(player,s)
			send(player,s,s.caption or chapters[s.chapter].opening,"resume")
		end
	end
	player.CharacterAdded:Connect(spawnChar)
	if player.Character then task.spawn(spawnChar,player.Character) end
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p) sessions[p]=nil end)
for _,p in Players:GetPlayers() do join(p) end
signal.OnServerEvent:Connect(function(p,cmd,arg)
	local s=sessions[p]
	if not s then return end
	if cmd=="ready" then
		send(p,s,s.caption or chapters[s.chapter].opening,"resume")
	elseif cmd=="station" and s.chapter~=0 then
		enter(p,s,0)
	elseif cmd=="next" and s.finished and s.chapter>=1 and s.chapter<3 then
		enter(p,s,s.chapter+1)
	elseif cmd=="lamp" and typeof(arg)=="boolean" then
		s.dark = not arg
	elseif cmd=="unhide" and s.hidden then
		release(p,s)
	elseif cmd=="join" and s.chapter==0 and not s.hidden and not s.leaving and (arg==1 or arg==2 or arg==3) then
		-- Walk under a gate from the card list: stand in the middle of its stone.
		local zone=workspace.Station:FindFirstChild("Departure"..arg)
		if zone and rootOf(p) then
			s.away=nil
			local at=zone.Position
			-- The way under a gate runs across the court, toward the royal way.
			local toward=if at.X<0 then 1 else -1
			p.Character:PivotTo(CFrame.lookAt(Vector3.new(at.X,3,at.Z),Vector3.new(at.X+toward*10,3,at.Z)))
		end
	elseif cmd=="leave" and s.gate then
		-- Step back out toward the royal way and stay out of the queue for a moment.
		local zone=workspace.Station:FindFirstChild("Departure"..s.gate)
		local root=rootOf(p)
		s.gate,s.away=nil,time()+2.5
		if zone and root then
			local out=zone.Position+Vector3.new(if zone.Position.X<0 then 10 else -10,0,0)
			p.Character:PivotTo(CFrame.lookAt(Vector3.new(out.X,3,out.Z),Vector3.new(0,3,out.Z)))
		end
	end
end)
for chapter,zone in zones do
	for _,prompt in zone:GetDescendants() do
		if not prompt:IsA("ProximityPrompt") then continue end
		prompt.Triggered:Connect(function(p)
			local s,root=sessions[p],rootOf(p)
			if not s or s.chapter~=chapter or s.finished or not root then return end
			if (prompt.Parent.Position-root.Position).Magnitude>12 or time()-s.last<.28 then return end
			s.last=time()
			if string.match(prompt.Name,"^Note%d$") then
				local notes=chapters[chapter].notes
				if notes and notes[prompt.Name] then send(p,s,notes[prompt.Name],"note") end
				return
			end
			if prompt.Name=="Hide" then
				hideToggle(p,s,prompt.Parent)
				return
			end
			if chapter==0 then
				local book=tonumber(string.match(prompt.Name,"^Book(%d)$"))
				if book and chapters[book] then enter(p,s,book) end
				return
			end
			local step,bells,msg,event=chapters.act(chapter,s.step,s.bells,prompt.Name)
			local progressed=step>s.step
			s.step,s.bells=step,bells
			if progressed then s.grace=time()+3 end
			-- Asking the wrong passenger draws the apparition straight to you.
			-- Ringing the wrong bell or calling the wrong name is heard; it comes for you.
			if event=="wrong" and s.step>=2 then s.alert=time()+(if chapter==3 then 6 else 4) end
			if event=="end" then s.finished=true; s.read[chapter]=true end
			send(p,s,msg,event)
		end)
	end
end

-- When sight is lost the apparition retraces its own unobstructed route to the patrol.
local function canSee(a,b,zone)
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances={zone}
	return workspace:Raycast(a,b-a,params)==nil
end
-- Hiding: wardrobes, cleaning lockers and curtains. You cannot hide while it is looking at you.
release=function(player,s)
	local spot=s.hidden
	s.hidden=nil
	s.grace=math.max(s.grace or 0,time()+1.2)
	local root=rootOf(player)
	if root then
		root.Anchored=false
		if spot then
			local look=spot.CFrame.LookVector
			local out=spot.Position+look*2.8
			local at=Vector3.new(out.X,4,out.Z)
			player.Character:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))
		end
	end
	signal:FireClient(player,"hide",nil)
end
hideToggle=function(player,s,spot)
	if s.hidden then release(player,s) return end
	local root=rootOf(player)
	if not root then return end
	local here=Vector3.new(root.Position.X,3.1,root.Position.Z)
	if s.enemy and s.step>=2 and (s.enemy-here).Magnitude<9 and canSee(s.enemy,here,zones[s.chapter]) then
		send(player,s,"그것이 정면으로 당신을 보고 있다. 숨을 시간이 없다.","wrong")
		return
	end
	s.hidden=spot
	local look=spot.CFrame.LookVector
	-- Curtains are thin; you stand in the vestibule behind them. Wardrobes and lockers hold you inside.
	local inside=if spot.Size.Z<.5 then spot.Position-look*1.3 else spot.Position
	local at=Vector3.new(inside.X,3.2,inside.Z)
	player.Character:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))
	root.AssemblyLinearVelocity=Vector3.zero
	root.Anchored=true
	signal:FireClient(player,"hide",spot)
end
local function move(a,b,d)
	local delta=b-a
	return if delta.Magnitude<=d then b else a+delta.Unit*d
end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt
	if elapsed<.12 then return end
	dt=math.min(elapsed,.32)
	elapsed=0
	for player,s in sessions do
		if s.chapter==0 or s.step<2 or s.finished then continue end
		local root=rootOf(player)
		if not root then continue end
		local book=chapters[s.chapter]
		local target=Vector3.new(root.Position.X,3.1,root.Position.Z)
		local dist=(target-s.enemy).Magnitude
		-- A lit lamp can be seen down a whole carriage; in the dark it must nearly touch you.
		local sight=if s.dark then 7 else 26
		local alerted=time()<(s.alert or 0)
		local chase=time()>s.grace and not s.hidden and (alerted or (dist<sight and canSee(s.enemy,target,zones[s.chapter])))
		if chase and dist<2.8 and math.abs(root.Position.Y-3.1)<6 then
			resetEnemy(s)
			s.alert=0
			post(player,s)
			send(player,s,book.caught or "누군가 당신의 이름을 불렀다. 등불 옆에서 깨어났다. 단서는 수첩에 그대로 남아 있다.","caught")
			continue
		end
		if chase then
			local trail=s.trail
			if #trail==0 or (trail[#trail]-s.enemy).Magnitude>1.8 then table.insert(trail,s.enemy) end
			-- Far away it sprints to close the gap, then slows to a stalking pace.
			s.enemy=move(s.enemy,target,dt*(if dist>12 then 14.5 else 11))
		elseif #s.trail>0 then
			local back=s.trail[#s.trail]
			s.enemy=move(s.enemy,back,dt*9)
			if s.enemy==back then table.remove(s.trail) end
		else
			local point=book.patrol[s.node]
			local dest=Vector3.new(book.offset+point[1],3.1,point[2])
			-- Near a hiding place with someone inside, it lingers.
			s.enemy=move(s.enemy,dest,dt*(if s.hidden and dist<12 then 1.6 else 6))
			if s.enemy==dest then s.node=s.node%#book.patrol+1 end
		end
		signal:FireClient(player,"shadow",s.enemy,chase)
	end
end)

-- Departure gates in the palace court. Standing inside one starts its countdown; whoever is
-- still inside when it runs out sets out together, so friends can gather under the same gate.
local COUNTDOWN=8
local gates={}
for n=1,3 do
	local zone=workspace.Station:FindFirstChild("Departure"..n)
	if zone then gates[n]={zone=zone} end
end
local function inside(zone,pos)
	local p=zone.CFrame:PointToObjectSpace(pos)
	local h=zone.Size/2
	return math.abs(p.X)<=h.X and math.abs(p.Z)<=h.Z and p.Y>-h.Y-1 and p.Y<h.Y
end
task.spawn(function()
	while true do
		task.wait(.2)
		-- Everyone in the court sees every gate: who stands under it and how long is left.
		local board={}
		for n,gate in gates do
			local count=0
			for _,s in sessions do if s.gate==n then count+=1 end end
			board[n]={count=count,left=if gate.ends then math.max(0,gate.ends-time()) else nil}
		end
		for p,s in sessions do
			if s.chapter==0 then signal:FireClient(p,"gates",board) end
		end
		for n,gate in gates do
			local riders={}
			for p,s in sessions do
				local root=rootOf(p)
				if root and s.chapter==0 and not s.hidden and not s.leaving and time()>(s.away or 0) and inside(gate.zone,root.Position) then
					table.insert(riders,p)
				elseif s.gate==n then
					s.gate=nil
					signal:FireClient(p,"queue",nil)
				end
			end
			if #riders==0 then gate.ends=nil continue end
			gate.ends=gate.ends or time()+COUNTDOWN
			local left=math.max(0,gate.ends-time())
			for _,p in riders do
				sessions[p].gate=n
				signal:FireClient(p,"queue",n,left,#riders)
			end
			if left<=0 then
				gate.ends=nil
				for _,p in riders do
					local s=sessions[p]
					s.gate,s.leaving=nil,true
					signal:FireClient(p,"depart",n)
					-- The dark lasts long enough to read the tip shown on it.
					task.delay(3.4,function()
						s.leaving=nil
						if sessions[p]==s and s.chapter==0 then enter(p,s,n) end
					end)
				end
			end
		end
	end
end)
