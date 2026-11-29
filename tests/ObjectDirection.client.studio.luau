-- Coordinate-space and live navigator adapter contract; no hardware claim.
local R=game.ReplicatedStorage
local M=require(R.ParallaxObjectMath)
local O=require(R.Continuous.Orientation)
local Camera=require(R.Continuous.Camera)
local Navigator=require(R.ParallaxObjectNavigator)
local profile={radius=80,height=35,yaw=-90}
local base=Camera.base(profile).Rotation
local pivots={CFrame.identity,CFrame.Angles(.4,-.7,.2)}
local views={base,CFrame.Angles(.2,.7,.3)*base,CFrame.Angles(0,1.3,math.pi)*base,CFrame.Angles(1.2,-.4,1.1)*base}
local all={pitch={min=-180,max=180},yaw={min=-180,max=180},roll={min=-180,max=180}}
local count=0
local function close(a,b)
    -- Compare bases directly: ToAxisAngle has a ~0.0005-rad float floor near I.
    return (a.RightVector-b.RightVector).Magnitude<.00001
        and (a.UpVector-b.UpVector).Magnitude<.00001 and (a.LookVector-b.LookVector).Magnitude<.00001
end
for _,pivot in pivots do for _,view in views do
    local map=M.controlMapping(base,view,pivot)
    for _,a in {{pitch=0,yaw=90,roll=0},{pitch=25,yaw=37,roll=-18},{pitch=0,yaw=180,roll=0}} do
        local physical=M.rotation(a)
        local control=M.controlFrame(physical,map)
        assert(O.angle(M.objectFrame(control,map),physical)<.0001)
        local shown=O.sphere(control,base)
        local viewed=view:Inverse()*pivot*physical*pivot:Inverse()*view
        assert(O.angle(shown,viewed)<.0001,"Sphere/object view spaces disagree")
        for _,axis in M.axes do for _,sign in {-1,1} do
            local nextAngles=M.copy(a);nextAngles[axis]+=sign*4
            local nextPhysical=M.rotation(nextAngles)
            local nextShown=O.sphere(M.controlFrame(nextPhysical,map),base)
            local shownDelta=nextShown*shown:Inverse()
            local objectDelta=view:Inverse()*pivot*nextPhysical*physical:Inverse()*pivot:Inverse()*view
            assert(O.angle(shownDelta,objectDelta)<.0001,"Enabled axis has reversed visual feedback")
            count+=1
        end end
    end
end end
local gui=Instance.new("ScreenGui");gui.Parent=game.Players.LocalPlayer.PlayerGui
local made={}
local function label(parent,name,text,size,pos)
    local p=Instance.new("TextLabel");p.Name=name;p.Text=text;p.Size=size;p.Position=pos;p.Parent=parent;return p
end
local ok,issue=xpcall(function()
    for _,pivot in pivots do for _,view in views do
        for _,axis in M.axes do for _,sign in {-1,1} do
            local holder=Instance.new("Frame");holder.Size=UDim2.fromOffset(94,94);holder.Parent=gui
            local state={enabled=true,visible=true,context="QA",profile=profile,view=view}
            local nav=Navigator.new(holder,label,function()return state end,function()end,function()end)
            table.insert(made,nav)
            local a={pitch=12,yaw=33,roll=-8}
            nav:sync({epoch="QA",id="QA",sequence=0,axes=all,angles=a,basis=pivot})
            assert(nav:begin(axis=="roll" and Vector2.new(.76,0) or Vector2.zero))
            local point=axis=="yaw" and Vector2.new(sign*.25,0)
                or axis=="pitch" and Vector2.new(0,sign*.25) or Vector2.new(.7,sign*.22)
            nav:drag(point)
            for _=1,25 do nav:tick(1/60) end
            local rendered=nav.renderer.model:GetPivot()
            local viewed=view:Inverse()*pivot*M.rotation(nav.angles)*pivot:Inverse()*view
            assert(O.angle(rendered,viewed)<.0001)
            local angles,target=M.copy(nav.angles),M.copy(nav.targetAngles)
            -- Rebase while held: no physical target jump and no personal-frame write.
            state.view=CFrame.Angles(.1,-.3,.4)*view
            nav:rebase(state)
            assert(close(M.objectFrame(nav.frame,nav.mapping),M.rotation(angles)),"Rebase changed physical pose")
            assert(close(M.objectFrame(nav.target,nav.mapping),M.rotation(target)),"Rebase changed physical target")
            nav:finish(true)
            nav:sync({epoch="QA",id="QA",sequence=nav.sequence,axes=all,angles=angles,basis=pivot,holding=false})
            nav:tick(1/60)
            assert(close(M.objectFrame(nav.frame,nav.mapping),M.rotation(angles)),"Ack reversed/jumped")
            nav:sync({epoch="QA",id="QA",sequence=nav.sequence,axes=all,angles=a,basis=pivot,holding=false,notice="Blocked"})
            nav:tick(1/60)
            assert(not nav.start and close(M.objectFrame(nav.frame,nav.mapping),M.rotation(a)))
            task.wait()
        end end
    end end
end,debug.traceback)
for _,nav in made do nav.session=nil end
gui:Destroy();assert(ok,issue)
return {result="PASS",signedAxisComparisons=count,liveAdapterCases=#made,scope="yaw/pitch/roll, both signs, camera/pivot bases, rebase and acknowledgements"}
