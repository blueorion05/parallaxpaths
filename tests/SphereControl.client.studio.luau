-- Ephemeral Play Client verification; never mapped into the place.
local R=game.ReplicatedStorage
local Hit=require(R.ParallaxGravityNavigator)
local Nav=require(R.Continuous.Navigator)
local Camera=require(R.Continuous.Camera)
local O=require(R.Continuous.Orientation)
local Skins=require(R.Continuous.Skins)
local results={}
local function check(name,ok)assert(ok,name);table.insert(results,name)end
check("mouse inner body",Hit.classify(Vector2.new(.51,0),false)=="Center")
check("mouse circumference",Hit.classify(Vector2.new(.52,0),false)=="Rim")
check("mouse outward tolerance",Hit.classify(Vector2.new(1.21,0),false)=="Rim")
check("mouse outer rejection",Hit.classify(Vector2.new(1.23,0),false)==nil)
check("touch outward tolerance",Hit.classify(Vector2.new(1.37,0),true)=="Rim")
check("touch outer rejection",Hit.classify(Vector2.new(1.39,0),true)==nil)
check("touch inner body",Hit.classify(Vector2.new(.49,0),true)=="Center")
check("touch inward circumference",Hit.classify(Vector2.new(.50,0),true)=="Rim")
local profile={radius=25,height=15,yaw=45}
for _,touch in {false,true}do
    for _,mode in {"horizontal","vertical","circular"}do
        local host=Instance.new("Frame");host.Size=UDim2.fromOffset(94,94)
        host.Visible=false;host.Parent=game.Players.LocalPlayer.PlayerGui.ParallaxHUD
        local function label(parent,name,value,size,pos,points,color)
            local t=Instance.new("TextLabel");t.Name,t.Text,t.Size,t.Position=name,value,size,pos
            t.TextSize,t.TextColor3,t.Parent=points,color,parent;return t
        end
        local packets={}
        local n=Nav.new(host,label,function()return {enabled=true,visible=false,context="probe",profile=profile,sensitivity=1}end,
            function(p)table.insert(packets,p)end,function()end,Hit)
        n:sync({epoch=1,sequence=0,frame=CFrame.identity,holding=false})
        n.captureTouch=touch
        local a=mode=="circular"and Vector2.new(.60,0)or Vector2.zero
        local b=mode=="horizontal"and Vector2.new(.32,0)or mode=="vertical"and Vector2.new(0,.32)or Vector2.new(.9,.6)
        check(tostring(touch)..mode.." begin",n:begin(a))
        local circular=mode=="circular"
        check(tostring(touch)..mode.." selection",n.freeGrab==circular)
        n:drag(b)
        check(tostring(touch)..mode.." unchanged rotation math",O.angle(n.target,Camera.drag(CFrame.identity,profile,a,b,circular,1))<.00001)
        n:drag(circular and Vector2.zero or Vector2.new(1.2,0))
        check(tostring(touch)..mode.." mode lock",n.freeGrab==circular)
        n:tick(.016)
        n:finish(true)
        check(tostring(touch)..mode.." packet lifecycle",packets[1].action=="Begin"and packets[#packets].action=="End")
        check(tostring(touch)..mode.." caption removed",not n.caption.Visible and n.caption.Text=="")
        host:Destroy()
    end
end
for id in Skins.definitions do check("uniform region "..id,Hit.classify(Vector2.new(1.12,0),false)=="Rim")end
return results
