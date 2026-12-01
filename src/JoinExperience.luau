-- ReplicatedFirst-only presentation. No gameplay, camera, audio or profile ownership.
local Join = {}
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Content = game:GetService("ContentProvider")
local Tween = game:GetService("TweenService")
local Theme=require(script.Parent.ParallaxTheme)
local Assets=require(script.Parent.ParallaxUIAssets)
local GOLD,WHITE,MUTED=Theme.colors.gold,Theme.colors.text,Theme.colors.muted
local BLUE_SPHERE=Assets.icons.StarterSphere

local function make(class, parent, props)
    local o = Instance.new(class)
    for k,v in props do o[k] = v end
    o.Parent = parent
    return o
end
local function text(parent, name, value, y, size, color, font)
    return make("TextLabel", parent, {Name=name, Text=value, BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,size+12), Position=UDim2.fromOffset(0,y), TextSize=size,
        TextColor3=color, FontFace=font or Theme.fonts.body, LineHeight=Theme.lineHeights.body, TextWrapped=true})
end
local function fade(o, target, duration)
    local t=Tween:Create(o,TweenInfo.new(duration,Enum.EasingStyle.Sine),{GroupTransparency=target})
    t:Play()
    return t
end

function Join.mount(playerGui)
    local self={closed=false, connections={}}
    local gui=make("ScreenGui",playerGui,{Name="ParallaxJoin",ResetOnSpawn=false,DisplayOrder=1000,
        ScreenInsets=Enum.ScreenInsets.None,SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,
        ClipToDeviceSafeArea=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    self.gui=gui
    local cover=make("CanvasGroup",gui,{Name="Cover",Size=UDim2.fromScale(1,1),BorderSizePixel=0,
        BackgroundColor3=Theme.colors.base})
    self.cover=cover
    local sky=make("Frame",cover,{Name="Sky",Size=UDim2.fromScale(1,1),BorderSizePixel=0,
        BackgroundColor3=Color3.new(1,1,1),ZIndex=1})
    Theme.wash(sky,Theme.colors.sky:Lerp(Color3.new(1,1,1),.3),Theme.colors.lavender:Lerp(Color3.new(1,1,1),.3))
    -- A passive input shield: no CoreGui, native controls or camera state is modified.
    make("TextButton",cover,{Name="Shield",Text="",AutoButtonColor=false,Selectable=false,
        Active=true,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=1})
    local scenery=make("CanvasGroup",cover,{Name="FloatingRuins",BackgroundTransparency=1,
        Size=UDim2.fromScale(1,1),GroupTransparency=1,ZIndex=2})
    self.scenery=scenery
    self.islands={}
    for i,data in {{.03,.28,.24},{.78,.20,.25},{.22,.91,.32}}do
        local cloud=make("Frame",scenery,{Name="Cloud"..i,BackgroundTransparency=1,Position=UDim2.fromScale(data[1],data[2]),Size=UDim2.fromScale(data[3],.12)})
        for j=1,4 do
            local puff=make("Frame",cloud,{Name="Puff"..j,BorderSizePixel=0,BackgroundColor3=Theme.colors.cream,BackgroundTransparency=.35,
                Position=UDim2.fromScale((j-1)*.20,j%2*.12),Size=UDim2.fromScale(.44,.7)})
            make("UICorner",puff,{CornerRadius=UDim.new(1,0)})
        end
    end
    -- A few rounded path tiles echo the puzzle without copying any level theme.
    for i,data in {{.10,.65,.12,16,-8},{.88,.57,.13,16,7},{.16,.84,.09,12,-5},{.85,.84,.08,12,9}} do
        local island=make("Frame",scenery,{Name="PathTile"..i,AnchorPoint=Vector2.one/2,
            Position=UDim2.fromScale(data[1],data[2]),Size=UDim2.new(data[3],0,0,data[4]),
            Rotation=data[5],BorderSizePixel=0,BackgroundColor3=i%2==0 and Theme.colors.mint or Theme.colors.lavender})
        make("UICorner",island,{CornerRadius=UDim.new(0,8)})
        Theme.outline(island)
        local pillar=make("Frame",island,{Name="Pillar",Position=UDim2.new(.17,0,0,-40),Size=UDim2.new(.13,0,0,40),BorderSizePixel=0,BackgroundColor3=Theme.colors.cream})
        make("UICorner",pillar,{CornerRadius=UDim.new(0,4)})
        Theme.outline(pillar)
        local cap=make("Frame",island,{Name="Cap",Position=UDim2.new(.10,0,0,-46),Size=UDim2.new(.28,0,0,9),BorderSizePixel=0,BackgroundColor3=Theme.colors.reward})
        make("UICorner",cap,{CornerRadius=UDim.new(0,4)})
        table.insert(self.islands,{frame=island,origin=island.Position,depth=.45,phase=i*1.3})
    end
    -- Content stays central, away from notches, native bar and home indicator.
    local stage=make("Frame",cover,{Name="SafeStage",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale(.5,.49),Size=UDim2.fromOffset(680,400),BackgroundTransparency=1,ZIndex=3})
    local scale=make("UIScale",stage,{Scale=1})
    local function resize()
        local s=cover.AbsoluteSize
        scale.Scale=math.min(1.15,math.max(.1,math.min((s.X-100)/680,(s.Y-66)/400)))
    end
    table.insert(self.connections,cover:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
    resize()
    local splash=make("CanvasGroup",stage,{Name="Splash",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,GroupTransparency=1})
    self.splash=splash
    make("ImageLabel",splash,{Name="OfficialStarter",BackgroundTransparency=1,Image=BLUE_SPHERE,ScaleType=Enum.ScaleType.Fit,AnchorPoint=Vector2.one/2,Position=UDim2.fromOffset(340,66),Size=UDim2.fromOffset(112,112)})
    text(splash,"Eyebrow","A NEW WAY TO PLAY",125,12,MUTED)
    local title=text(splash,"Title","Parallax Paths",149,54,WHITE,Theme.fonts.heading)
    title.RichText=true
    title.Text='Parallax <font color="#FFD043">Paths</font>'
    title.TextColor3,title.TextStrokeColor3,title.TextStrokeTransparency=Theme.colors.onPanel,Theme.colors.outline,0
    text(splash,"Tagline","Rotate. Align. Discover.",224,18,MUTED)
    make("Frame",splash,{Name="Rule",Position=UDim2.new(.5,-25,0,283),Size=UDim2.fromOffset(50,1),
        BackgroundColor3=GOLD,BorderSizePixel=0,BackgroundTransparency=.25})
    make("Frame",splash,{Name="AlignmentMark",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.new(.5,0,0,283),Size=UDim2.fromOffset(6,6),Rotation=45,
        BackgroundColor3=GOLD,BorderSizePixel=0})
    local loading=make("CanvasGroup",stage,{Name="Loading",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,GroupTransparency=1,Visible=false})
    self.loading=loading
    text(loading,"Wordmark","PARALLAX PATHS",8,15,GOLD,Theme.fonts.strong)
    local fallback=make("Frame",loading,{Name="SphereFallback",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromOffset(340,177),Size=UDim2.fromOffset(124,124),BorderSizePixel=0,
        BackgroundColor3=Theme.colors.blue})
    make("UICorner",fallback,{CornerRadius=UDim.new(1,0)})
    Theme.outline(fallback,4)
    local orb=make("ImageLabel",loading,{Name="OfficialBlueSphere",BackgroundTransparency=1,
        Image=BLUE_SPHERE,ScaleType=Enum.ScaleType.Fit,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(340,177),Size=UDim2.fromOffset(210,210)})
    self.orb=orb
    fallback.Visible=not orb.IsLoaded
    table.insert(self.connections,orb:GetPropertyChangedSignal("IsLoaded"):Connect(function()
        fallback.Visible=not orb.IsLoaded
    end))
    local orbit=make("Frame",loading,{Name="Orbit",AnchorPoint=Vector2.new(.5,.5),Position=orb.Position,
        Size=UDim2.fromOffset(248,248),BackgroundTransparency=1})
    self.orbit=orbit
    for i=1,8 do
        local a=i*math.pi/4
        make("Frame",orbit,{Name="Arc"..i,AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5+.5*math.cos(a),.5+.5*math.sin(a)),Size=UDim2.fromOffset(6,6),
            Rotation=math.deg(a)+90,BorderSizePixel=0,BackgroundColor3=i%2==0 and Theme.colors.pink or Theme.colors.lavender,
            BackgroundTransparency=.1})
    end
    self.line=text(loading,"LoadingLine","Preparing your path...",319,21,WHITE,Theme.fonts.strong)
    self.hint=text(loading,"Hint","A new perspective can reveal a path.",360,14,MUTED)
    function self:destroy()
        if self.closed then return end
        self.closed=true
        for _,c in self.connections do c:Disconnect() end
        gui:Destroy()
    end
    return self
end

function Join.run(options)
    options=options or {}
    local player=Players.LocalPlayer
    local pg=player:WaitForChild("PlayerGui")
    if pg:FindFirstChild("ParallaxJoin") or player:GetAttribute("ParallaxJoinFinished") then return end
    if not options.ready and player:GetAttribute("ParallaxJoinGateReleased")==true then
        -- Bootstrap recovered after the server's missing-client safeguard; do not cover a scored run.
        game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
        player:SetAttribute("ParallaxJoinFinished",true)
        return
    end
    local view=Join.mount(pg)
    game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
    local started=os.clock()
    local gateRemote
    local gateEnded=false
    if not options.ready then
        task.spawn(function()
            local folder=game:GetService("ReplicatedStorage"):WaitForChild("ParallaxRemotes",30)
            gateRemote=folder and folder:WaitForChild("JoinPresentation",30)
            while player:GetAttribute("ParallaxJoinGateReleased")==nil and os.clock()-started<30 do
                Run.Heartbeat:Wait()
            end
            if gateRemote then
                gateRemote:FireServer("Begin")
                if gateEnded then gateRemote:FireServer("Finish") end
            end
        end)
    end
    local assetsDone=false
    -- Only the identity artwork is preloaded; never wait for the entire game's audio/catalogue.
    task.spawn(function()
        pcall(function() Content:PreloadAsync({view.orb}) end)
        assetsDone=true
    end)
    local function ready()
        if options.ready then return options.ready() end
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        return game:IsLoaded() and player:GetAttribute("ParallaxJoinStateReady")==true
            and player:GetAttribute("ParallaxJoinPreferencesReady")==true
            and player:GetAttribute("ParallaxJoinCameraReady")==true
            and humanoid and humanoid.Health>0 and character:FindFirstChild("HumanoidRootPart")
    end
    local function reduced()
        -- Conservative until the saved preference arrives: never animate before consent is known.
        return player:GetAttribute("ParallaxJoinReduceMotion")~=false
    end
    local ok,err=xpcall(function()
        view.gui:SetAttribute("Phase","Splash")
        fade(view.splash,0,.18)
        repeat
            Run.Heartbeat:Wait()
            if not reduced() then
                view.splash.Position=UDim2.fromOffset(0,-math.min(2,(os.clock()-started)*1.7))
            end
        until os.clock()-started>=1.78
        fade(view.splash,1,.22).Completed:Wait()
        view.splash.Visible=false
        view.loading.Visible=true
        view.gui:SetAttribute("Phase","Loading")
        fade(view.loading,0,.25)
        fade(view.scenery,.18,.35)
        local elapsed=0
        local hints={"A new perspective can reveal a path.","Rotate. Align. Discover.","Take your time. Find your angle."}
        table.insert(view.connections,Run.RenderStepped:Connect(function(dt)
            elapsed+=dt
            if not reduced() then
                view.orbit.Rotation=(elapsed*19)%360
                view.orb.Position=UDim2.fromOffset(340,177+math.sin(elapsed*.8)*3)
                view.scenery.Position=UDim2.fromOffset(math.sin(elapsed*.16)*3,math.cos(elapsed*.2)*2)
            else
                view.orbit.Rotation=0
                view.orb.Position=UDim2.fromOffset(340,177)
                view.scenery.Position=UDim2.fromOffset(0,0)
            end
            for _,island in view.islands do
                local drift=not reduced() and math.sin(elapsed*.35+island.phase)*3*island.depth or 0
                island.frame.Position=island.origin+UDim2.fromOffset(0,drift)
            end
            view.hint.Text=hints[math.floor(elapsed/6)%#hints+1]
            if elapsed>15 then view.line.Text="Still preparing your path..." end
        end))
        -- Artwork failure/slow CDN must never hold an otherwise ready player hostage.
        repeat Run.Heartbeat:Wait() until (os.clock()-started>=4.5 and ready()
            and (assetsDone or os.clock()-started>3)) or os.clock()-started>=29.5
        view.gui:SetAttribute("Phase","TransitionReady")
        view.line.Text=ready() and "Your path awaits." or "Connecting to your path..."
        if options.beforeExit then options.beforeExit(view) end
        Run.RenderStepped:Wait()
        fade(view.cover,1,.5).Completed:Wait()
    end,debug.traceback)
    view:destroy()
    player:SetAttribute("ParallaxJoinFinished",true)
    gateEnded=true
    if gateRemote then gateRemote:FireServer("Finish") end
    player:SetAttribute("ParallaxJoinDuration",os.clock()-started)
    if not ok then warn("Parallax join presentation closed: "..tostring(err)) end
end

return Join
