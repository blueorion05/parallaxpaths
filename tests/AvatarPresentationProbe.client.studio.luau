-- PP-CHAR-FIX-002: temporary read-only live VM instrumentation. Not Rojo mapped.
-- Query actions exercise the existing navigator; never move a rig or geometry.
assert(game:GetService("RunService"):IsStudio())
local H=require(game.ReplicatedStorage.Continuous.HoldPresentation)
local N=require(game.ReplicatedStorage.Continuous.Navigator)
local V=require(game.ReplicatedStorage.Continuous.CameraView)
local player=game.Players.LocalPlayer
local data={events={},errors={},frames=0,maxModels=0,idleProxyFrames=0,mixedFadeFrames=0,maxFade=0}
local hold,nav,view
local originals={begin=H.begin,clear=H.clear,update=H.update,tick=N.tick,avatarClearance=V.avatarClearance}
local function record(kind,self)
    table.insert(data.events,{kind=kind,time=os.clock(),held=self.held==true})
end
H.begin=function(self,...) record("begin",self);return originals.begin(self,...) end
H.clear=function(self,...) if self.visual then record("clear",self) end;return originals.clear(self,...) end
H.update=function(self,...) hold=self;return originals.update(self,...) end
N.tick=function(self,...) nav=self;return originals.tick(self,...) end
V.avatarClearance=function(self,...) view=self;return originals.avatarClearance(self,...) end
local errors=game:GetService("LogService").MessageOut:Connect(function(message,kind)
    if kind==Enum.MessageType.MessageError and #data.errors<30 then table.insert(data.errors,message) end
end)
local function countModels()
    local models={}
    for _,f in workspace:GetChildren() do
        if f.Name=="SphereHoldPresentation" then
            local m=f:FindFirstChild("HeldAvatar")
            table.insert(models,{owner=f:GetAttribute("PresentationOwner"),holding=m and m:GetAttribute("Holding"),
                position=m and tostring(m.HumanoidRootPart.Position),owned=hold and hold.folder==f or false,
                realPlayer=m and game.Players:GetPlayerFromCharacter(m)~=nil or false})
        end
    end
    return models
end
local function appearance(character)
    local states,low,high={},1,0
    for _,p in character:GetDescendants() do
        if p:IsA("BasePart") and p.Transparency<1 then
            local alpha=p.LocalTransparencyModifier
            low,high=math.min(low,alpha),math.max(high,alpha)
            table.insert(states,{name=p:GetFullName(),ltm=alpha,transparency=p.Transparency})
        end
    end
    return states,low,high
end
game:GetService("RunService"):BindToRenderStep("AvatarPresentationProbe",Enum.RenderPriority.Last.Value,function()
    data.frames+=1
    local models=countModels()
    data.maxModels=math.max(data.maxModels,#models)
    if #models>0 and nav and not nav.start and not (hold and hold.releaseFrom) then data.idleProxyFrames+=1 end
    local c=hold and hold.visual or player.Character
    if c then
        local _,low,high=appearance(c)
        if high-low>.001 then data.mixedFadeFrames+=1 end
        data.maxFade=math.max(data.maxFade,high)
    end
end)
local query=Instance.new("BindableFunction")
query.Name="Query"
query.OnInvoke=function(action,value)
    if action=="align" and nav then nav.sequence=math.max(nav.sequence,value)
    elseif action=="begin" then return nav:begin(Vector2.zero)
    elseif action=="drag" then nav:drag(value)
    elseif action=="finish" then nav:finish(value)
    elseif action=="stress" then
        task.spawn(function()
            for i=1,20 do
                if nav:begin(Vector2.zero) then nav:drag(Vector2.new(.06,0));task.wait(.1);nav:finish(i%3~=0) end
                task.wait(i%2==0 and .35 or .06)
            end
            data.stressDone=true
        end)
    end
    local c=player.Character
    local visible=hold and hold.visual or c
    local states,low,high=appearance(visible)
    local outline=view and view.outline
    return game:GetService("HttpService"):JSONEncode({data=data,models=countModels(),states=states,fadeRange={low,high},
        health=c.Humanoid.Health,navHolding=nav and nav.start~=nil or false,release=hold and hold.releaseFrom~=nil or false,
        outline=outline and {enabled=outline.Enabled,adornee=outline.Adornee and outline.Adornee:GetFullName()},
        root=tostring(c.HumanoidRootPart.Position),cameraDistance=(workspace.CurrentCamera.CFrame.Position-c.HumanoidRootPart.Position).Magnitude})
end
query.Parent=script
script.Destroying:Connect(function()
    game:GetService("RunService"):UnbindFromRenderStep("AvatarPresentationProbe")
    H.begin,H.clear,H.update,N.tick,V.avatarClearance=originals.begin,originals.clear,originals.update,originals.tick,originals.avatarClearance
    errors:Disconnect()
end)
