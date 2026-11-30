-- ReplicatedFirst-only presentation. No gameplay, camera, audio or profile ownership.
local Join = {}
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Content = game:GetService("ContentProvider")
local Tween = game:GetService("TweenService")
local GOLD = Color3.fromRGB(231, 202, 148)
local WHITE = Color3.fromRGB(243, 249, 255)
local MUTED = Color3.fromRGB(213, 228, 240)
local BLUE_SPHERE = "rbxassetid://114219391307927" -- UIAssets.icons.StarterSphere

local function make(class, parent, props)
    local o = Instance.new(class)
    for k,v in props do o[k] = v end
    o.Parent = parent
    return o
end
local function text(parent, name, value, y, size, color, font)
    return make("TextLabel", parent, {Name=name, Text=value, BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,size+12), Position=UDim2.fromOffset(0,y), TextSize=size,
        TextColor3=color, Font=font or Enum.Font.Gotham, TextWrapped=true})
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
        BackgroundColor3=Color3.fromRGB(13,24,44)})
    self.cover=cover
    local sky=make("Frame",cover,{Name="Sky",Size=UDim2.fromScale(1,1),BorderSizePixel=0,
        BackgroundColor3=Color3.new(1,1,1),ZIndex=1})
    make("UIGradient",sky,{Rotation=75,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(12,23,44)),
        ColorSequenceKeypoint.new(.58,Color3.fromRGB(32,58,78)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(99,123,135))})})
    -- A passive input shield: no CoreGui, native controls or camera state is modified.
    make("TextButton",cover,{Name="Shield",Text="",AutoButtonColor=false,Selectable=false,
        Active=true,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=1})
    local scenery=make("CanvasGroup",cover,{Name="FloatingRuins",BackgroundTransparency=1,
        Size=UDim2.fromScale(1,1),GroupTransparency=1,ZIndex=2})
    self.scenery=scenery
    self.islands={}
    -- Authored graphic silhouettes, kept separate from the physical level geometry.
    for i, data in {{.08,.64,.17,14,-9},{.73,.57,.21,12,7},{.18,.84,.12,9,-5},{.80,.83,.11,8,10}} do
        local island=make("Frame",scenery,{Name="Island"..i,AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(data[1],data[2]),Size=UDim2.new(data[3],0,0,data[4]),
            Rotation=data[5],BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(93,119,130),BackgroundTransparency=.38})
        table.insert(self.islands,{frame=island,origin=island.Position,depth=i<=2 and 1 or .45,phase=i*1.3})
        make("Frame",island,{Name="GoldEdge",Size=UDim2.new(1,0,0,1),BorderSizePixel=0,
            BackgroundColor3=GOLD,BackgroundTransparency=.65})
        for j=1,3 do
            make("Frame",island,{Name="Pillar"..j,AnchorPoint=Vector2.new(0,1),
                Position=UDim2.fromScale(.15+(j-1)*.27,0),Size=UDim2.new(.065,0,0,25+j*10),
                BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(72,97,113),BackgroundTransparency=.32})
        end
        make("Frame",island,{Name="Lintel",Position=UDim2.new(.13,0,0,-56),Size=UDim2.new(.65,0,0,5),
            BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(107,128,137),BackgroundTransparency=.42})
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
    text(splash,"Eyebrow","A MATTER OF PERSPECTIVE",115,12,GOLD)
    local title=text(splash,"Title","Parallax Paths",149,54,WHITE,Enum.Font.GothamBold)
    title.RichText=true
    title.Text='Parallax <font color="#E7CA94">Paths</font>'
    text(splash,"Tagline","Rotate. Align. Discover.",224,18,MUTED)
    make("Frame",splash,{Name="Rule",Position=UDim2.new(.5,-25,0,283),Size=UDim2.fromOffset(50,1),
        BackgroundColor3=GOLD,BorderSizePixel=0,BackgroundTransparency=.25})
    make("Frame",splash,{Name="AlignmentMark",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.new(.5,0,0,283),Size=UDim2.fromOffset(6,6),Rotation=45,
        BackgroundColor3=GOLD,BorderSizePixel=0})
    local loading=make("CanvasGroup",stage,{Name="Loading",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,GroupTransparency=1,Visible=false})
    self.loading=loading
    text(loading,"Wordmark","PARALLAX PATHS",8,15,GOLD,Enum.Font.GothamMedium)
    local fallback=make("Frame",loading,{Name="SphereFallback",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromOffset(340,177),Size=UDim2.fromOffset(124,124),BorderSizePixel=0,
        BackgroundColor3=Color3.new(1,1,1)})
    make("UICorner",fallback,{CornerRadius=UDim.new(1,0)})
    make("UIGradient",fallback,{Rotation=45,Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(91,218,255)),
        ColorSequenceKeypoint.new(.45,Color3.fromRGB(20,113,240)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(8,35,115))})})
    local orb=make("ImageLabel",loading,{Name="OfficialBlueSphere",BackgroundTransparency=1,
        Image=BLUE_SPHERE,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(340,177),Size=UDim2.fromOffset(210,210)})
    self.orb=orb
    fallback.Visible=not orb.IsLoaded
    table.insert(self.connections,orb:GetPropertyChangedSignal("IsLoaded"):Connect(function()
        fallback.Visible=not orb.IsLoaded
    end))
    local orbit=make("Frame",loading,{Name="Orbit",AnchorPoint=Vector2.new(.5,.5),Position=orb.Position,
        Size=UDim2.fromOffset(248,248),BackgroundTransparency=1})
    self.orbit=orbit
    for i=1,48 do
        local a=i*math.pi/24
        make("Frame",orbit,{Name="Arc"..i,AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5+.5*math.cos(a),.5+.5*math.sin(a)),Size=UDim2.fromOffset(2,5),
            Rotation=math.deg(a)+90,BorderSizePixel=0,BackgroundColor3=i<=12 and GOLD or MUTED,
            BackgroundTransparency=i<=12 and .15 or .87})
    end
    self.line=text(loading,"LoadingLine","Preparing your path...",319,21,WHITE,Enum.Font.GothamMedium)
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
