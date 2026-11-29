-- One client-owned mixer. Never creates server sounds or forwards audio over Sync.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Content = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Catalogue = require(script.Parent.ParallaxAudioCatalogue)
local Audio = {}
Audio.__index = Audio
local active
local nativeNames = { Running=true, Jumping=true, Landing=true, Died=true, FreeFalling=true,
    Climbing=true, GettingUp=true, Splash=true, Swimming=true }

function Audio.get() return active end
function Audio.new(owner)
    assert(Run:IsClient(), "Audio is client-only")
    if active then active:destroy() end
    local self = setmetatable({ connections={}, suppressed={}, templates={}, status={}, cooldowns={},
        voices={}, counts={}, bags={}, rng=Random.new(), preferences=table.clone(Catalogue.defaults),
        decks={}, ambience={}, lastAssets={}, time=0 }, Audio)
    active = self
    local folder = Instance.new("Folder"); folder.Name="ParallaxAudio"; folder.Parent=SoundService
    self.folder=folder
    local master=Instance.new("SoundGroup");master.Name="Master";master.Parent=folder
    self.master,self.groups=master,{}
    for _,name in {"Music","SFX","Ambience"} do
        local group=Instance.new("SoundGroup");group.Name=name;group.Parent=master;self.groups[name]=group
    end
    for name,group in self.groups do
        local eq=Instance.new("EqualizerSoundEffect");eq.Name="ComfortEQ"
        eq.HighGain=name=="Music" and -12 or -8;eq.MidGain=-2;eq.LowGain=name=="Ambience" and -8 or 0;eq.Parent=group
    end
    self:applyPreferences(self.preferences)
    local function connect(signal,fn) local c=signal:Connect(fn);self.connections[c]=c;return c end
    local player=Players.LocalPlayer
    -- Suppress only the stock character cues, including late-created/reconfigured sounds.
    -- Restore their original volumes when this controller is torn down.
    local function suppress(sound)
        if not sound:IsA("Sound") or not nativeNames[sound.Name] or self.suppressed[sound] then return end
        local root=sound.Parent
        if not root or root.Name~="HumanoidRootPart" then return end
        local record={volume=sound.Volume}
        self.suppressed[sound]=record;sound.Volume=0
        record.connection=sound:GetPropertyChangedSignal("Volume"):Connect(function()
            if sound.Volume~=0 then record.volume=sound.Volume;sound.Volume=0 end
        end)
        record.removed=sound.Destroying:Once(function()
            record.connection:Disconnect();self.suppressed[sound]=nil
        end)
    end
    local function character(model)
        if self.destroyed then return end
        for _,d in model:GetDescendants() do suppress(d) end
        local added=model.DescendantAdded:Connect(suppress)
        local removing
        removing=model.Destroying:Once(function()
            added:Disconnect();removing:Disconnect();self.connections[added]=nil;self.connections[removing]=nil
        end)
        self.connections[added]=added;self.connections[removing]=removing
    end
    local function joined(p)
        if p.Character then character(p.Character) end
        connect(p.CharacterAdded,character)
    end
    for _,p in Players:GetPlayers() do joined(p) end
    connect(Players.PlayerAdded,joined)
    local function ownCharacter(model)
        task.spawn(function()
            local h=model:WaitForChild("Humanoid",10)
            if h and not self.destroyed then
                local died=false
                local function death()
                    if died then return end
                    died=true;self:cue("Death")
                end
                local ended=connect(h.Died,death)
                -- Gravity physics disables the Humanoid state machine and its Dead transition.
                local health=connect(h.HealthChanged,function(value) if value<=0 then death() end end)
                local removed
                removed=connect(model.Destroying,function()
                    ended:Disconnect();health:Disconnect();removed:Disconnect()
                    self.connections[ended]=nil;self.connections[health]=nil;self.connections[removed]=nil
                end)
                if h.Health<=0 then death() end
            end
        end)
    end
    if player.Character then ownCharacter(player.Character) end
    connect(player.CharacterAdded,ownCharacter)
    local bound=setmetatable({},{__mode="k"})
    local function button(d)
        if not d:IsA("GuiButton") or bound[d] then return end
        if d.Name=="WorldSphere" or d.Name=="ObjectSphere" then return end
        local screen=d:FindFirstAncestorOfClass("ScreenGui")
        if not screen or not screen.Name:match("^Parallax") then return end
        bound[d]=true
        local c=d.Activated:Connect(function() self:cue("Button") end)
        local removed
        removed=d.Destroying:Once(function()
            c:Disconnect();self.connections[c]=nil;self.connections[removed]=nil
        end)
        self.connections[c]=c;self.connections[removed]=removed
    end
    local gui=player:WaitForChild("PlayerGui")
    for _,d in gui:GetDescendants() do button(d) end
    connect(gui.DescendantAdded,button)
    connect(Run.Heartbeat,function(dt)
        self.time+=dt
        if self.time<.05 then return end
        local elapsed=self.time;self.time=0;self:step(elapsed)
    end)
    connect(owner.Destroying,function() self:destroy() end)
    -- Short cues warm independently; unavailable audio never stalls gameplay.
    for key,asset in Catalogue.assets do
        if not asset.music then self:template(key) end
    end
    return self
end

function Audio:template(key)
    if self.templates[key] then return self.templates[key] end
    local asset=Catalogue.assets[key];if not asset or self.destroyed then return nil end
    local sound=Instance.new("Sound");sound.Name="Asset_"..key
    sound.SoundId="rbxassetid://"..asset.id;sound.Volume=0;sound.Parent=self.folder
    self.templates[key]=sound;self.status[key]={state="loading",started=os.clock()}
    task.spawn(function()
        local ok=pcall(function() Content:PreloadAsync({sound}) end)
        if self.destroyed then return end
        if sound.IsLoaded and sound.TimeLength>0 then self.status[key].state="ready"
        elseif not ok then self.status[key].state="unavailable" end
    end)
    return sound
end

function Audio:ready(key)
    local sound=self:template(key);if not sound then return nil end
    local status=self.status[key]
    if sound.IsLoaded and sound.TimeLength>0 then status.state="ready";return sound end
    if os.clock()-status.started>12 then status.state="unavailable" end
    if status.state=="unavailable" and not status.warned then
        status.warned=true;warn("[ParallaxAudio] Unavailable asset: "..key.." ("..Catalogue.assets[key].id..")")
    end
    return nil
end

function Audio:applyPreferences(values)
    for key,value in values do if Catalogue.validPreference(key,value) then self.preferences[key]=value end end
    local p=self.preferences
    self.master.Volume=p.audioMuted and 0 or p.masterVolume/100
    self.groups.SFX.Volume=p.volume/100
    self.groups.Ambience.Volume=p.ambienceVolume/100
    self.groups.Music.Volume=p.musicVolume/100
end

function Audio:cue(name,position)
    if self.destroyed then return false end
    local spec=Catalogue.cues[name];if not spec then return false end
    local p=self.preferences
    local channel=spec.group or "SFX"
    if p.audioMuted or p.masterVolume==0 or (channel=="SFX" and p.volume==0)
        or (channel=="Ambience" and p.ambienceVolume==0) then return false end
    local now=os.clock();local family=spec.family or name
    -- A confirmed portal attempt owns one preferred transition voice.
    if family=="arrival" and self.arrivalSound and self.arrivalSound.Parent and self.arrivalSound.IsPlaying then return false end
    if name~="Complete" and now<(self.completionUntil or 0) then return false end
    if now<(self.cooldowns[family] or 0) then return false end
    local count=0
    for sound in self.voices do
        if not sound.Parent then self.voices[sound]=nil elseif sound:IsA("Sound") then count+=1 end
    end
    if count>=12 and name~="Complete" then return false end
    local choice=self.rng:NextInteger(1,#spec.assets)
    if #spec.assets>1 and spec.assets[choice]==self.lastAssets[name] then choice=choice%#spec.assets+1 end
    local key=spec.assets[choice];local template=self:ready(key)
    if not template then return false end -- drop stale events; never queue an old success/error.
    if name=="Complete" then
        for voice in self.voices do voice:Destroy() end
        table.clear(self.voices)
        self.completionUntil=now+template.TimeLength/(spec.pitch or 1)+.25
        for _,motion in self.motionVoices or {} do
            motion.target=0;motion.value=0;if motion.sound then motion.sound:Stop() end
        end
    end
    local parent=self.folder
    if typeof(position)=="Vector3" then
        local camera=workspace.CurrentCamera
        if not camera or (camera.CFrame.Position-position).Magnitude>180 then return false end
        local point=Instance.new("Part");point.Name="ParallaxAudioPoint";point.Anchored=true
        point.Transparency=1;point.CanCollide=false;point.CanTouch=false;point.CanQuery=false
        point.Size=Vector3.one;point.Position=position;point.Parent=workspace
        self.voices[point]=true;parent=point;Debris:AddItem(point,16)
    end
    local sound=template:Clone();sound.Name=name;sound.SoundGroup=self.groups[channel]
    sound.Volume=spec.gain;sound.PlaybackSpeed=(spec.pitch or 1)*(1+self.rng:NextNumber(-(spec.variation or .025),spec.variation or .025))
    sound.RollOffMinDistance=18;sound.RollOffMaxDistance=180;sound.RollOffMode=Enum.RollOffMode.InverseTapered
    sound.Parent=parent;self.voices[sound]=true
    local function clean()
        self.voices[sound]=nil;sound:Destroy()
        if parent~=self.folder then self.voices[parent]=nil;parent:Destroy() end
    end
    sound.Ended:Once(clean);Debris:AddItem(sound,math.min(15,template.TimeLength/sound.PlaybackSpeed+.5))
    self.cooldowns[family]=now+(spec.cooldown or .2);self.lastAssets[name]=key
    self.counts[name]=(self.counts[name] or 0)+1
    if spec.duck then self.duckUntil=now+(spec.duckDuration or 2.5);self.duckLevel=spec.duckLevel or .6 end
    if family=="arrival" then self.arrivalSound=sound end
    sound:Play();return true
end

-- Confirmed attempt key deduplicates delivery; replay attempts receive fresh keys.
-- Feed from rendered, accepted presentation or the actual private object pivot.
-- One reusable voice per local motion channel; snapshots never trigger whooshes.
function Audio:rotation(channel,frame,accepted,context,dt)
    if self.destroyed then return end
    self.motionVoices=self.motionVoices or {}
    local state=self.motionVoices[channel]
    if not state then state={};self.motionVoices[channel]=state end
    local now=os.clock()
    local speed=0
    if state.context~=context then state.activity=nil;state.intensity=nil end
    if accepted and typeof(frame)=="CFrame" and state.context==context and state.frame and dt>0 and dt<.2 then
        local _,angle=state.frame:ToObjectSpace(frame):ToAxisAngle()
        -- Ignore hard rebases/teleports rather than playing a delayed burst.
        if angle<.6 then speed=angle/dt end
    end
    state.frame=frame;state.context=context;state.updated=now
    if speed>.025 then state.activity=now;state.intensity=math.sqrt(math.clamp((speed-.025)/1.8,0,1)) end
    state.target=(accepted and now-(state.activity or -100)<.12) and (state.intensity or 0) or 0
end

function Audio:updateRotations(dt)
    local now=os.clock()
    for channel,state in self.motionVoices or {} do
        local spec=Catalogue.motion[channel]
        local target=(now-(state.updated or 0)<.12 and now>=(self.completionUntil or 0)) and state.target or 0
        local p=self.preferences
        if p.audioMuted or p.masterVolume==0 or p.volume==0 then target=0 end
        state.value=(state.value or 0)+(target-(state.value or 0))*(1-math.exp(-dt*24))
        if not state.sound and state.value>.01 then
            local template=self:ready(spec.asset)
            if template then
                local sound=template:Clone();sound.Name="Motion_"..channel;sound.SoundGroup=self.groups.SFX
                sound.Looped=true;sound.Volume=0;sound.Parent=self.folder;state.sound=sound
            end
        end
        local sound=state.sound
        if sound then
            sound.Volume=spec.gain*state.value;sound.PlaybackSpeed=spec.pitch+.2*state.value
            if state.value>.01 then
                if not sound.IsPlaying then sound:Play();self.counts["Motion_"..channel]=(self.counts["Motion_"..channel] or 0)+1 end
            elseif sound.IsPlaying then sound:Stop() end
        end
    end
end

function Audio:completion(key)
    if key==nil or key==self.lastCompletion then return false end
    self.lastCompletion=key
    return self:cue("Complete")
end

-- Only the existing confirmed completion handler calls this, never generic entry.
function Audio:portal(key)
    if key==nil or key==self.lastPortal then return false end
    self.lastPortal=key
    local delay=math.max(0,(self.completionUntil or 0)-os.clock())+.05
    task.delay(delay,function()
        if not self.destroyed and self.lastPortal==key then self:cue("Portal") end
    end)
    return true
end

function Audio:setContext(stage)
    local theme=stage==0 and "Hangout" or stage<=3 and "Tutorial" or "Regular"
    if theme~=self.theme then
        self.theme=theme;self.nextTrack=nil
        if self.current and table.find(Catalogue.themes[theme],self.current.key) then self.current.theme=theme end
    end
    self.stage=stage
    local rooms=workspace:FindFirstChild("ParallaxRooms")
    local room=rooms and rooms:FindFirstChild("SharedStage"..stage)
    self.goal=room and room:FindFirstChild("GoalPad")
end

function Audio:chooseTrack()
    local bag=self.bags[self.theme]
    if not bag or #bag==0 then
        bag=table.clone(Catalogue.themes[self.theme])
        for i=#bag,2,-1 do local j=self.rng:NextInteger(1,i);bag[i],bag[j]=bag[j],bag[i] end
        if bag[#bag]==self.lastTrack and #bag>1 then bag[1],bag[#bag]=bag[#bag],bag[1] end
        self.bags[self.theme]=bag
    end
    return table.remove(bag)
end

function Audio:music(now)
    if not self.theme then return end
    if self.fade then
        -- A decoded template can still need a moment to start a new voice.
        -- Keep the outgoing deck audible until the incoming playhead advances.
        if not self.fade.start then
            if self.current.sound.TimePosition<=0 then
                if now-self.fade.requested>5 then
                    self.current.sound:Destroy();self.current=self.fade.old;self.fade=nil
                    if self.current then self.current.sound.Volume=(Catalogue.assets[self.current.key].gain or .36) end
                    self.nextTrack=nil;self.retryMusic=now+3
                end
                return
            end
            self.fade.start=now
        end
        local t=math.clamp((now-self.fade.start)/4,0,1)
        self.current.sound.Volume=(Catalogue.assets[self.current.key].gain or .36)*math.sin(t*math.pi/2)
        if self.fade.old then self.fade.old.sound.Volume=(Catalogue.assets[self.fade.old.key].gain or .36)*math.cos(t*math.pi/2) end
        if t>=1 then
            if self.fade.old then self.fade.old.sound:Destroy() end
            self.fade=nil
        end
        return -- at most two decks, even through rapid context changes.
    end
    local current=self.current
    local change=not current or current.theme~=self.theme or not current.sound.IsPlaying
        or current.sound.TimeLength-current.sound.TimePosition<=4.2
    if not self.nextTrack then self.nextTrack=self:chooseTrack() end
    local template=self:ready(self.nextTrack) -- prefetch only the next track.
    if not template then
        if self.status[self.nextTrack].state=="unavailable" then
            self.nextTrack=nil;self.retryMusic=now+3
        end
        return
    end
    if not change or now<(self.retryMusic or 0) then return end
    local sound=template:Clone();sound.Name="Music_"..self.nextTrack;sound.Volume=0
    sound.SoundGroup=self.groups.Music;sound.Parent=self.folder;sound:Play()
    self.current={sound=sound,theme=self.theme,key=self.nextTrack}
    self.lastTrack=self.nextTrack;self.nextTrack=nil
    self.fade={requested=now,old=current}
end

function Audio:movement(dt)
    local root=self.subject and self.subject()
    if not root or not root.Parent then self.motion=nil;return end
    local h=root.Parent:FindFirstChildOfClass("Humanoid")
    if not h or h.Health<=0 then self.motion=nil;return end
    local ground=root:GetAttribute("ParallaxAudioGrounded")==true
    local jump=root:GetAttribute("ParallaxAudioJump")
    local up=root:GetAttribute("ParallaxContinuousUp") or root.CFrame.UpVector
    local held=root:FindFirstChild("SphereSuspension",true)
    local state=self.motion
    if not state or state.root~=root then
        self.motion={root=root,position=root.Position,ground=ground,jump=jump,distance=0,air=0};return
    end
    local delta=root.Position-state.position;state.position=root.Position
    if delta.Magnitude>8 or (held and held.Enabled) then
        state.distance=0;state.air=0;state.ground=ground;state.jump=jump;return
    end
    if jump~=state.jump and jump~=nil then self:cue("Jump");state.distance=0 end
    if ground then
        if not state.ground and state.air>.16 then self:cue("Land") end
        state.air=0
        local distance=(delta-up*delta:Dot(up)).Magnitude
        if distance/dt>1.5 then state.distance+=distance else state.distance=0 end
        if state.distance>=3.4 then state.distance%=3.4;self:cue("Step") end
    else state.air+=dt;state.distance=0 end
    state.ground=ground;state.jump=jump
end

function Audio:step(dt)
    if self.destroyed then return end
    local now=os.clock()
    self:music(now);self:movement(dt);self:updateRotations(dt)
    local target=self.preferences.musicVolume/100*(now<(self.duckUntil or 0) and (self.duckLevel or .6) or 1)
    local group=self.groups.Music;group.Volume+=(target-group.Volume)*(1-math.exp(-dt*4))
    for key,gain in {Wind=.035} do
        local sound=self.ambience[key]
        if not sound then
            local template=self:ready(key)
            if template then
                sound=template:Clone();sound.Name="Ambience_"..key;sound.SoundGroup=self.groups.Ambience
                sound.Volume=0;sound.Looped=true;sound.Parent=self.folder;sound:Play();self.ambience[key]=sound
            end
        end
        if sound then
            local level=self.stage==5 and .012 or gain
            sound.Volume+=(level-sound.Volume)*(1-math.exp(-dt*.6))
        end
    end
end

-- Called only with the existing server-validated subject snapshot.
function Audio:sphere(snapshot)
    local last=self.sphereState
    if last and last.epoch==snapshot.epoch then
        if snapshot.holding and not last.holding then self:cue("Sphere") end
        for index,value in snapshot.active or {} do
            if value~=(last.active and last.active[index]==true) then
                self:cue(value and "Bridge" or "BridgeOff")
            end
        end
    end
    self.sphereState=snapshot
end

function Audio:destroy()
    if self.destroyed then return end
    self.destroyed=true
    for _,c in self.connections do c:Disconnect() end
    for sound,record in self.suppressed do
        record.connection:Disconnect();record.removed:Disconnect()
        if sound.Parent then sound.Volume=record.volume end
    end
    for sound in self.voices do sound:Destroy() end
    self.folder:Destroy()
    if active==self then active=nil end
end
return Audio
