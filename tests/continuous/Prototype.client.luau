local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local Actions=game:GetService("ContextActionService")
local player=Players.LocalPlayer
local modules=game.ReplicatedStorage:WaitForChild("Continuous")
local O=require(modules.Orientation)
local Renderer=require(modules.Renderer)
local Skins=require(modules.Skins)
local pilotId=workspace:GetAttribute("ContinuousPilotLevel")
local pilotLevel,Camera,Optics,Catalogue
if pilotId then
    Camera=require(modules.Camera)
    Optics=require(modules.Optics)
    Catalogue=require(modules.OpticalCatalogue)
    for _,level in require(game.ReplicatedStorage.ParallaxLevelRegistry) do if level.id==pilotId then pilotLevel=level end end
end
local remote=modules:WaitForChild("SphereProtocol")
local playerModule=player.PlayerScripts:FindFirstChild("PlayerModule")
local controls=playerModule and require(playerModule):GetControls()
local screen=Instance.new("ScreenGui")
screen.Name,screen.ResetOnSpawn,screen.ScreenInsets="ContinuousPrototype",false,Enum.ScreenInsets.CoreUISafeInsets
screen.Parent=player:WaitForChild("PlayerGui")
local grip=Instance.new("ImageButton")
grip.Name,grip.Image,grip.BackgroundTransparency="BlueSphere","",1
grip.Size,grip.AnchorPoint,grip.Position=UDim2.fromOffset(126,126),Vector2.new(1,0.5),UDim2.new(1,-20,0.44,0)
grip.Parent=screen
local renderer=Renderer.new(grip,Skins.defaultId)
local preview=Instance.new("Part")
preview.Name,preview.Anchored,preview.CanCollide,preview.CanQuery,preview.CanTouch="ProposedGravity",true,false,false,false
preview.Size,preview.Color,preview.Material=Vector3.new(0.09,0.09,4),Color3.fromRGB(118,226,211),Enum.Material.Neon
preview.Transparency,preview.CastShadow=1,false
preview.Parent=workspace
local tip=Instance.new("Part")
tip.Name,tip.Shape,tip.Size="ProposedGravityTip",Enum.PartType.Ball,Vector3.one*0.25
tip.Anchored,tip.CanCollide,tip.CanQuery,tip.CanTouch=true,false,false,false
tip.Color,tip.Material,tip.Transparency,tip.CastShadow=preview.Color,preview.Material,1,false
tip.Parent=workspace
local label=Instance.new("TextLabel")
label.Size,label.Position=UDim2.new(1,-32,0,65),UDim2.fromOffset(16,10)
label.BackgroundTransparency,label.TextColor3,label.TextWrapped=0.25,Color3.new(1,1,1),true
label.BackgroundColor3,label.TextSize=Color3.fromRGB(30,40,55),16
label.Parent=screen
local state={frame=CFrame.identity,desired=CFrame.identity,authorized=CFrame.identity,sequence=0}
local inputAt,latencies=0,{}
local pointer,previous,padStick,dragging,awaiting,queuedEnd
local sentAt=0
local beginSequence=0
local moveStick=Vector2.zero
Input.InputChanged:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.Thumbstick1 then moveStick=Vector2.new(input.Position.X,input.Position.Y) end
end)
local touchStick=Vector2.zero
if not controls and Input.TouchEnabled then
    local pad=Instance.new("ImageButton")
    pad.Name,pad.Image,pad.Size="MovementPad","",UDim2.fromOffset(110,110)
    pad.Position,pad.AnchorPoint,pad.BackgroundTransparency=UDim2.new(0,22,1,-30),Vector2.new(0,1),0.55
    pad.Parent=screen
    local pointer
    pad.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch then pointer=input end end)
    Input.InputChanged:Connect(function(input)
        if input==pointer then
            local p=(Vector2.new(input.Position.X,input.Position.Y)-pad.AbsolutePosition-pad.AbsoluteSize/2)/45
            touchStick=Vector2.new(p.X,-p.Y)/math.max(1,p.Magnitude)
        end
    end)
    Input.InputEnded:Connect(function(input) if input==pointer then pointer=nil; touchStick=Vector2.zero end end)
    Actions:BindAction("ContinuousJump",function(_,phase)
        if phase==Enum.UserInputState.Begin and not dragging then state.jump=true end
        return Enum.ContextActionResult.Sink
    end,true,Enum.KeyCode.Space)
    Actions:SetTitle("ContinuousJump","Jump")
    Actions:SetPosition("ContinuousJump",UDim2.new(1,-135,1,-115))
end
local function send(action,frame,move,jump)
    if not state.epoch then return end
    state.sequence+=1
    remote:FireServer({epoch=state.epoch,sequence=state.sequence,action=action,frame=frame,move=move,jump=jump})
end
local function finish()
    if not dragging and not awaiting then return end
    dragging,pointer,padStick=false,nil,nil
    preview.Transparency,tip.Transparency=1,1
    -- End is transmitted after the final visual pose catches up; no preset blend.
    state.desired=state.frame
    queuedEnd=true
end
local function begin(point)
    if dragging or awaiting or queuedEnd or not state.epoch or Gui.MenuIsOpen or Input:GetFocusedTextBox() then return end
    dragging,awaiting,previous=true,true,point
    state.freeGrab=point.Magnitude>=O.freeGrabRadius
    send("Begin",state.authorized)
    beginSequence=state.sequence
end
local function point(input)
    return (Vector2.new(input.Position.X,input.Position.Y)-grip.AbsolutePosition-grip.AbsoluteSize/2)/(grip.AbsoluteSize.X/2)
end
grip.InputBegan:Connect(function(input)
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    if point(input).Magnitude>1 then return end
    begin(point(input))
    if dragging then pointer=input end
end)
Input.InputChanged:Connect(function(input)
    if not pointer or not dragging then return end
    if input==pointer or (pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
        local p=point(input)
        if (p-previous).Magnitude<O.inputFilter then return end
        state.desired=if pilotLevel then Camera.drag(state.desired,pilotLevel,previous,p,state.freeGrab) else O.drag(state.desired,previous,p,state.freeGrab)
        previous,inputAt=p,os.clock()
    end
end)
Input.InputEnded:Connect(function(input) if input==pointer then finish() end end)
Input.WindowFocusReleased:Connect(finish)
Input.TextBoxFocused:Connect(finish)
Input.GamepadDisconnected:Connect(finish)
Gui.MenuOpened:Connect(finish)
player.CharacterRemoving:Connect(finish)
grip.Destroying:Connect(finish)
local function jump()
    if not dragging and not awaiting then state.jump=true end
end
Input.JumpRequest:Connect(jump)
Input.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.Space then jump() end
end)
Actions:BindActionAtPriority("ContinuousSphere",function(_,phase,input)
    if input.KeyCode==Enum.KeyCode.ButtonY and phase==Enum.UserInputState.Begin then
        if dragging then finish() else begin(Vector2.zero) end
    elseif input.KeyCode==Enum.KeyCode.ButtonB and phase==Enum.UserInputState.Begin then finish()
    elseif input.KeyCode==Enum.KeyCode.Thumbstick2 then
        if not dragging then return Enum.ContextActionResult.Pass end
        padStick=if phase==Enum.UserInputState.End then Vector2.zero else Vector2.new(input.Position.X,-input.Position.Y)
    elseif input.KeyCode==Enum.KeyCode.ButtonA and phase==Enum.UserInputState.Begin then jump() end
    return Enum.ContextActionResult.Sink
end,false,5000,Enum.KeyCode.ButtonY,Enum.KeyCode.ButtonB,Enum.KeyCode.Thumbstick2,Enum.KeyCode.ButtonA)
remote.OnClientEvent:Connect(function(m)
    if m.epoch~=state.epoch then
        state.epoch,state.sequence=m.epoch,0
        state.frame,state.desired=m.frame,m.frame
        dragging,awaiting,pointer,queuedEnd=false,false,nil,false
    end
    state.authorized,state.air=m.frame,m.air
    state.equippedSphereId=m.sphereId
    state.alignment,state.bridge,state.completed=m.alignment,m.bridge,m.completed
    state.alignments,state.routeAuthorized=m.alignments,m.authorized
    if awaiting and m.sequence<beginSequence then return end
    if awaiting then
        awaiting=false
        if not m.holding then dragging,pointer,queuedEnd=false,nil,false; state.frame,state.desired=m.frame,m.frame end
    elseif not m.holding and dragging then
        dragging,pointer=false,nil
        state.frame,state.desired=m.frame,m.frame
    elseif m.reason=="rejected" or m.reason=="hold expired" then
        state.frame,state.desired=m.frame,m.frame
    end
    state.holding=m.holding
end)
local faded={}
local function restore()
    for p,original in faded do if p.Parent then p.LocalTransparencyModifier=original end end
    table.clear(faded)
end
player.CharacterRemoving:Connect(restore)
local query=RaycastParams.new()
query.RespectCanCollide=true
Run:BindToRenderStep("ContinuousSphereCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local camera=workspace.CurrentCamera
    if not root or not camera then restore(); return end
    -- Stock input stays enabled. EvaluateStateMachine=false prevents its Humanoid
    -- movement from competing with the server constraints.
    local humanoid=character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health<=0 then finish(); return end
    preview.Transparency,tip.Transparency=if dragging then 0.25 else 1,if dragging then 0.15 else 1
    if dragging then
        local down=if pilotLevel and not pilotLevel.gravity then -Vector3.yAxis else -state.frame.UpVector
        preview.CFrame=CFrame.lookAt(root.Position,root.Position+down)*CFrame.new(0,0,-2)
        tip.Position=root.Position+down*4
    end
    if dragging and padStick and padStick.Magnitude>0.15 then
        local point=padStick*math.min(dt,0.05)*2.8
        state.desired=if pilotLevel then Camera.drag(state.desired,pilotLevel,Vector2.zero,point,state.freeGrab)
            else O.drag(state.desired,Vector2.zero,point,state.freeGrab)
        inputAt=os.clock()
    end
    if dragging then
        state.frame=O.smooth(state.frame,state.desired,dt)
    end
    local pivot=root.Position
    local pilotRoom=pilotId and workspace:FindFirstChild("ContinuousPilotRoom")
    local pose=if pilotRoom then Camera.pose(pilotLevel,pilotRoom.CameraFocus.Position,pivot,state.frame) else O.pose(state.frame,pivot)
    query.FilterDescendantsInstances={character}
    query.CollisionGroup=root.CollisionGroup
    local arm=pose.Position-pivot
    local hit=workspace:Spherecast(pivot,0.65,arm,query)
    if hit and not (pilotLevel and pilotLevel.camera and pilotLevel.camera.lockOrigin) then
        pose=CFrame.new(pivot+arm.Unit*math.max(1,hit.Distance-0.3))*pose.Rotation
    end
    camera.CameraType,camera.CFrame,camera.Focus,camera.FieldOfView=Enum.CameraType.Scriptable,pose,CFrame.new(pivot),if pilotLevel then pilotLevel.fov else 55
    renderer:paint(O.sphere(state.frame))
    -- Fade only blockers between the final camera and avatar. Never affect collision.
    local active={}
    for _,part in camera:GetPartsObscuringTarget({pivot,pivot+root.CFrame.UpVector*1.5},{character}) do
        if part:IsA("BasePart") and part.CanCollide and part:GetAttribute("OpticalClue")~=true then
            active[part]=true
            if faded[part]==nil then faded[part]=part.LocalTransparencyModifier end
            part.LocalTransparencyModifier+=(math.max(faded[part],0.7)-part.LocalTransparencyModifier)*(1-math.exp(-dt*15))
        end
    end
    for part,original in faded do
        if not part.Parent then faded[part]=nil
        elseif not active[part] then
            part.LocalTransparencyModifier+=(original-part.LocalTransparencyModifier)*(1-math.exp(-dt*12))
            if math.abs(part.LocalTransparencyModifier-original)<0.005 then part.LocalTransparencyModifier=original; faded[part]=nil end
        end
    end
    if inputAt>0 then
        table.insert(latencies,(os.clock()-inputAt)*1000)
        if #latencies>120 then table.remove(latencies,1) end
        local sum=0
        for _,n in latencies do sum+=n end
        screen:SetAttribute("InputCameraMeanMs",sum/#latencies)
        inputAt=0
    end
    screen:SetAttribute("Orientation",state.frame)
    screen:SetAttribute("BridgeAuthorized",state.bridge==true)
    screen:SetAttribute("PilotCompleted",state.completed==true)
    if pilotRoom then
        if state.previewRoom~=pilotRoom and pilotId~=13 then
            state.previewRoom=pilotRoom
            state.previewRoutes=Catalogue.compile(pilotRoom,pilotLevel)
        end
        local feedback={}
        for index,puzzle in state.previewRoutes or {} do
            local score=Optics.evaluate(puzzle,pose,pilotLevel.fov,false)
            feedback[index]=math.clamp(1-score/4,0,1)
        end
        for _,part in pilotRoom:GetDescendants() do
            if part:IsA("BasePart") and part:GetAttribute("ContinuousBridge") then
                local index=part:GetAttribute("ContinuousRoute") or 1
                local target=if state.routeAuthorized and state.routeAuthorized[index] then 0 else 1-0.55*(feedback[index] or 0)
                part.LocalTransparencyModifier+=(target-part.LocalTransparencyModifier)*(1-math.exp(-dt*18))
            end
        end
    end
    label.Text=if dragging then "Suspended • drag in any direction • release to fall"
        else string.format("Continuous mechanics prototype • drag the blue sphere • WASD / touch / stick • jump\nAir hold budget %.2fs • Y: gamepad sphere • reset character: recovery",state.air or 0)
    if state.completed then label.Text="Pilot traversal confirmed by the server" end
    local now=os.clock()
    if now-sentAt<0.05 or awaiting then return end
    sentAt=now
    if queuedEnd then send("End",state.frame); queuedEnd=false
    elseif dragging then send("Update",state.frame)
    else
        -- Read PlayerModule even with its movement application disabled.
        local move=Vector2.zero
        if not Gui.MenuIsOpen and not Input:GetFocusedTextBox() then
            if controls then
                local raw=controls:GetMoveVector()
                move=Vector2.new(raw.X,-raw.Z)
            else
                local function down(key) return if Input:IsKeyDown(key) then 1 else 0 end
                move=Vector2.new(down(Enum.KeyCode.D)-down(Enum.KeyCode.A),down(Enum.KeyCode.W)-down(Enum.KeyCode.S))
                if move.Magnitude==0 then move=if Input.TouchEnabled then touchStick else moveStick end
            end
        end
        send("Move",state.authorized,move/math.max(1,move.Magnitude),state.jump)
        state.jump=false
    end
end)
script.Destroying:Connect(function()
    finish()
    if queuedEnd then send("End",state.frame) end
    restore()
    if controls then controls:Enable() end
    Run:UnbindFromRenderStep("ContinuousSphereCamera")
    Actions:UnbindAction("ContinuousSphere")
    Actions:UnbindAction("ContinuousJump")
    renderer:destroy()
    preview:Destroy()
    tip:Destroy()
    screen:Destroy()
end)
