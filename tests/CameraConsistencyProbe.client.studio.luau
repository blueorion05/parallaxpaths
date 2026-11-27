-- Temporary live-VM measurement hook. Install in PlayerGui during Play only.
-- Deliberately not Rojo mapped. Remove the script to restore the methods.
assert(game:GetService("RunService"):IsStudio())
local V=require(game.ReplicatedStorage.Continuous.CameraView)
local N=require(game.ReplicatedStorage.Continuous.Navigator)
local H=require(game.ReplicatedStorage.Continuous.HoldPresentation)
local p=game.Players.LocalPlayer
local view,nav,hold
local oldPose,oldTick,oldUpdate=V.pose,N.tick,H.update
V.pose=function(self,...) view=self;return oldPose(self,...) end
N.tick=function(self,...) nav=self;return oldTick(self,...) end
H.update=function(self,...) hold=self;return oldUpdate(self,...) end
local errors={}
local link=game:GetService("LogService").MessageOut:Connect(function(message,kind)
    if kind==Enum.MessageType.MessageError and #errors<20 then table.insert(errors,message) end
end)
local query=Instance.new("BindableFunction");query.Name="Query"
query.OnInvoke=function(action,value)
    if action=="target" then view.target=value
    elseif action=="zoom" then return view:zoom(value,false)
    elseif action=="alignSequence" then nav.sequence=math.max(nav.sequence,value)
    elseif action=="begin" then return nav:begin(value or Vector2.zero)
    elseif action=="drag" then nav:drag(value)
    elseif action=="finish" then nav:finish(value)
    end
    local c=workspace.CurrentCamera
    local root=p.Character.HumanoidRootPart
    local point=c:WorldToViewportPoint(root.Position)
    local visual=hold and hold:displayed(p.Character) or p.Character
    local low,high=1,0
    for _,part in visual:GetDescendants() do
        if part:IsA("BasePart") and part.Transparency<1 then
            low,high=math.min(low,part.LocalTransparencyModifier),math.max(high,part.LocalTransparencyModifier)
        end
    end
    local top,bottom=math.huge,-math.huge
    -- Actual body screen bounds; accessories are excluded from this comparison.
    for _,part in visual:GetChildren() do
        if part:IsA("BasePart") and part.Transparency<1 then
            for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
                local uv=c:WorldToViewportPoint(part.CFrame:PointToWorldSpace(part.Size*Vector3.new(x,y,z)/2))
                top,bottom=math.min(top,uv.Y),math.max(bottom,uv.Y)
            end end end
        end
    end
    return {level=p.leaderstats.Level.Value,distance=(c.CFrame.Position-root.Position).Magnitude,
        fov=c.FieldOfView,heightFraction=5/(2*point.Z*math.tan(math.rad(c.FieldOfView/2))),
        bodyFraction=(bottom-top)/c.ViewportSize.Y,target=view and view.target,value=view and view.value,
        requested=view and view.last.requestedDistance,referenceDepth=view and view.last.referenceDepth,
        mode=c:GetAttribute("ParallaxZoomMode"),onScreen=point.Z>0 and point.X>=0 and point.Y>=0
            and point.X<=c.ViewportSize.X and point.Y<=c.ViewportSize.Y,
        up=root:GetAttribute("ParallaxContinuousUp"),frame=root:GetAttribute("ParallaxContinuousFrame"),
        fadeRange={low,high},holding=nav and nav.start~=nil,proxy=hold and hold.visual~=nil,
        health=p.Character.Humanoid.Health,errors=errors}
end
query.Parent=script
script.Destroying:Connect(function()
    V.pose,N.tick,H.update=oldPose,oldTick,oldUpdate
    link:Disconnect()
end)
