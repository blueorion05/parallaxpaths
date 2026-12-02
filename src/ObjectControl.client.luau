local Theme=require(game:GetService("ReplicatedStorage").ParallaxTheme)
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Actions=game:GetService("ContextActionService")
local Gui=game:GetService("GuiService")
local player=Players.LocalPlayer
local remote=game.ReplicatedStorage.ParallaxRemotes:WaitForChild("ObjectControl")
local Navigator=require(game.ReplicatedStorage.ParallaxObjectNavigator)
local Isolation=require(game.ReplicatedStorage.ParallaxObjectIsolation)
local Audio=require(game.ReplicatedStorage.ParallaxAudioController)
local screen=Instance.new("ScreenGui")
screen.Name="ParallaxObjectControl";screen.ResetOnSpawn=false;screen.DisplayOrder=20
screen.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
screen.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Name="ObjectPanel";panel.AnchorPoint=Vector2.new(1,.5);panel.Position=UDim2.new(1,-14,.5,0)
panel.Size=UDim2.fromOffset(180,258);panel.BackgroundColor3=Theme.colors.surface;panel.BackgroundTransparency=.08
panel.Visible=false;panel.Parent=screen
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,14);corner.Parent=panel
local function label(parent,name,text,size,position,fontSize,color,bold)
    local p=Instance.new("TextLabel");p.Name=name;p.Text=text;p.Size=size;p.Position=position
    p.BackgroundTransparency=1;p.TextColor3=color or Theme.colors.text
    Theme.typography(p,fontSize or 13,bold);p.Parent=parent;return p
end
local title=label(panel,"ObjectTitle","TURNING GATE",UDim2.new(1,0,0,28),UDim2.new(),13,nil,true)
local holder=Instance.new("Frame");holder.Name="GoldenSphere";holder.Size=UDim2.fromOffset(124,124)
holder.Position=UDim2.fromOffset(28,30);holder.BackgroundTransparency=1;holder.Parent=panel
local status=label(panel,"ConnectionStatus","Drag horizontally",UDim2.new(1,-12,0,34),UDim2.fromOffset(6,182),12)
status.TextWrapped=true
local navigator,session
local levels=require(game.ReplicatedStorage.ParallaxLevelRegistry)
local function finish()
    if navigator and session then navigator:finish(true);navigator:packet("Close") end
    local audio=Audio.get()
    if audio then
        audio:rotation("Object",nil,false,nil,.016)
        if session and session.holding then audio:cue("ObjectRelease") end
    end
    session=nil
    if navigator then navigator.session=nil;navigator.pad=false;Actions:UnbindAction("ParallaxObjectSphereFocus") end
    local selected=Gui.SelectedObject
    if selected and selected:IsDescendantOf(panel) then Gui.SelectedObject=nil end
    panel.Visible=false;player:SetAttribute("ParallaxObjectControlActive",false)
    Actions:UnbindAction("ParallaxObjectMovement")
end
navigator=Navigator.new(holder,label,function()
    local active=player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Level")
    local profile
    for _,level in levels do if active and level.id==active.Value then profile=level;break end end
    return {visible=panel.Visible,enabled=panel.Visible and not Gui.MenuIsOpen and not Input:GetFocusedTextBox(),context=session and session.epoch,
        profile=profile or {radius=80,height=35,yaw=-90},sensitivity=player:GetAttribute("ParallaxSphereSensitivity") or 1,
        view=workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Rotation}
end,function(packet) remote:FireServer(packet) end,finish)
local function button(name,text,x,fn)
    local p=Instance.new("TextButton");p.Name=name;p.Text=text;p.Position=UDim2.fromOffset(x,222);p.Size=UDim2.fromOffset(76,28)
    p.BackgroundColor3=Theme.colors.primary;p.TextColor3=Theme.colors.text;p.FontFace=Theme.fonts.strong;p.TextSize=12;p.Parent=panel
    local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,7);c.Parent=p;require(game.ReplicatedStorage.ParallaxInterface).contextAction(p);p.Activated:Connect(fn)
end
button("Done","Done",10,finish)
button("Cancel","Cancel",94,function() navigator:finish(false);finish() end)
remote.OnClientEvent:Connect(function(s)
    if s.event=="Close" then if session and session.epoch==s.epoch then finish() end;return end
    if s.event=="Open" then
        session=s;panel.Visible=true;player:SetAttribute("ParallaxObjectControlActive",true)
        title.Text=string.upper(s.label or "OBJECT CONTROL")
        Actions:BindActionAtPriority("ParallaxObjectMovement",function() return Enum.ContextActionResult.Sink end,false,4500,
            Enum.PlayerActions.CharacterForward,Enum.PlayerActions.CharacterBackward,Enum.PlayerActions.CharacterLeft,
            Enum.PlayerActions.CharacterRight,Enum.PlayerActions.CharacterJump)
        if Input.PreferredInput==Enum.PreferredInput.Gamepad then task.defer(function() if session then navigator:focus() end end) end
    end
    if not session or s.epoch~=session.epoch then return end
    local audio=Audio.get()
    if audio and s.event~="Open" then
        if s.notice then audio:cue("Error")
        end
        if s.holding and not session.holding then audio:cue("ObjectGrab") end
        if session.holding and not s.holding and not s.notice then audio:cue("ObjectRelease") end
    end
    session=s;navigator:sync(s)
    status.Text=s.notice or (s.connected and "Passage connected" or s.instruction or "Drag the sphere to turn the object")
    status.TextColor3=s.connected and Theme.colors.cyan or Theme.colors.text
end)
Input.InputBegan:Connect(function(input,processed)
    if session and not processed and input.KeyCode==Enum.KeyCode.ButtonY then navigator:focus() end
end)
player.CharacterRemoving:Connect(finish)
local visibleOwner,lastFolder
local shadows=setmetatable({},{__mode="k"})
local function showPart(part,hide)
    if shadows[part]==nil then shadows[part]=part.CastShadow end
    part.LocalTransparencyModifier=hide and 1 or 0
    part.CastShadow=not hide and shadows[part] or false
end
local function showModel(model,owner)
    if not model:IsA("Model") then return end
    local hide=model:GetAttribute("ObjectOwnerId")~=owner
    for _,p in model:GetDescendants() do if p:IsA("BasePart") then showPart(p,hide) end end
end
Run:BindToRenderStep("ParallaxObjectControl",Enum.RenderPriority.Camera.Value+10,function(dt)
    local hud=player.PlayerGui:FindFirstChild("ParallaxHUD")
    local gameplay=hud and hud:FindFirstChild("SafeArea") and hud.SafeArea:FindFirstChild("Gameplay")
    local personal=gameplay and gameplay:FindFirstChild("Rotation")
    if personal and personal.AbsoluteSize.X>0 then
        local diameter=personal.AbsoluteSize.X
        holder.Size=UDim2.fromOffset(diameter,diameter)
        holder.Position=UDim2.fromOffset((panel.Size.X.Offset-diameter)/2,30)
    end
    local folder=workspace:FindFirstChild("ParallaxObjectInstances")
    local owner=Isolation.viewOwner or player.UserId
    if folder~=lastFolder then
        lastFolder=folder
        if folder then
            folder.ChildAdded:Connect(function(model) showModel(model,Isolation.viewOwner or player.UserId) end)
            folder.DescendantAdded:Connect(function(p)
                if not p:IsA("BasePart") then return end
                local model=Isolation.model(p)
                if model and model:GetAttribute("ObjectOwnerId")~=(Isolation.viewOwner or player.UserId) then showPart(p,true) end
            end)
        end
        visibleOwner=nil
    end
    if folder and visibleOwner~=owner then for _,model in folder:GetChildren() do showModel(model,owner) end;visibleOwner=owner end
    if not session then return end
    local scrim=player.PlayerGui:FindFirstChild("ParallaxScrim")
    if Gui.MenuIsOpen or Input:GetFocusedTextBox() or (scrim and scrim.Enabled) then navigator:finish(false);finish();return end
    navigator:tick(dt)
    local audio=Audio.get()
    if audio then
        local owned
        if folder then for _,model in folder:GetChildren() do
            if model:GetAttribute("ObjectOwnerId")==player.UserId and model:GetAttribute("ObjectId")==session.id then owned=model;break end
        end end
        audio:rotation("Object",owned and owned:GetPivot().Rotation,owned~=nil and not session.notice,session.epoch,dt)
        local connected=owned and owned:GetAttribute("ObjectConnected")
        if connected and audio.objectContext==session.epoch and audio.objectConnected==false then audio:cue("ObjectAlign") end
        audio.objectContext=session.epoch;audio.objectConnected=connected
    end
    if os.clock()-(navigator.keepAlive or 0)>1 then navigator.keepAlive=os.clock();navigator:packet("KeepAlive") end
end)
