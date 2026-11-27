-- Synthetic presentation regression; complements real Level5 gameplay.
local Hold=require(game.ReplicatedStorage.Continuous.HoldPresentation)
local View=require(game.ReplicatedStorage.Continuous.CameraView)
local O=require(game.ReplicatedStorage.Continuous.Orientation)
local count=0
for _,limbs in {{"Torso","Left Arm","Right Leg"},{"UpperTorso","LeftHand","RightFoot"}} do
    for _,rotation in {CFrame.identity,CFrame.Angles(0,0,math.pi/2),CFrame.Angles(math.pi,0,0),CFrame.Angles(.7,.3,.5)} do
        local character=Instance.new("Model")
        local humanoid=Instance.new("Humanoid");humanoid.RequiresNeck=false;humanoid.Parent=character
        local function part(name,parent)
            local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false
            p.CFrame=CFrame.new(0,1000,0)*rotation;p.Parent=parent;return p
        end
        local root=part("HumanoidRootPart",character);root.Transparency=1
        for _,name in limbs do
            local p=part(name,character)
            local joint=Instance.new("Motor6D");joint.Part0=root;joint.Part1=p;joint.Parent=root
        end
        -- Repeated accessory names exercise sibling matching.
        for i=1,2 do
            local a=Instance.new("Accessory");a.Name="Hat";a.Parent=character
            local p=part("Handle",a)
            local weld=Instance.new("Weld");weld.Name="AccessoryWeld";weld.Part0=root;weld.Part1=p;weld.Parent=p
        end
        local camera={CFrame=CFrame.new(0,1000,1)}
        local hold,view=Hold.new(),View.new()
        -- Near-camera fade is temporary and must end before hold captures it.
        view:avatarClearance(camera,character)
        assert(character.Hat.Handle.LocalTransparencyModifier>0 and character.Hat.Handle.LocalTransparencyModifier<1)
        for _,p in character:GetDescendants() do if p:IsA("BasePart") and p.Transparency<1 then
            assert(p.LocalTransparencyModifier==character.Hat.Handle.LocalTransparencyModifier,"Fragmented avatar fade")
        end end
        view:clearNearAvatar()
        local expected=camera.CFrame.Rotation:Inverse()*root.CFrame.Rotation
        hold:prepare(character,camera,true)
        for _,value in hold.hidden do assert(value==0,"Captured another presentation owner's fade") end
        for i=1,30 do
            view:clearNearAvatar()
            camera.CFrame=CFrame.new(0,1000,1)*CFrame.Angles(.03*i,-.04*i,.02*i)
            hold:update(character,camera,true,Vector3.new(.4,-.7,.3).Unit,1/60)
            assert(O.angle(camera.CFrame.Rotation:Inverse()*hold.pose.Rotation,expected)<.002,"Held orientation changed")
            assert((hold.pose.Position-root.Position).Magnitude<.001)
            view:avatarClearance(camera,character,hold:displayed(character))
        end
        view:clearNearAvatar()
        hold:update(character,camera,false,-Vector3.yAxis,.08)
        local displayed=hold.pose
        hold:prepare(character,camera,true)
        hold:update(character,camera,true,-Vector3.yAxis,0)
        assert(O.angle(displayed,hold.pose)<.002,"Regrab snapped")
        for i=1,30 do view:clearNearAvatar();hold:update(character,camera,false,-Vector3.yAxis,1/60);view:avatarClearance(camera,character,hold:displayed(character)) end
        view:clearNearAvatar()
        assert(not hold.visual)
        for _,p in character:GetDescendants() do if p:IsA("BasePart") then assert(p.LocalTransparencyModifier==0,"Persistent fade") end end
        hold:prepare(character,camera,true)
        humanoid.Health=0
        hold:update(character,camera,true,-Vector3.yAxis,1/60)
        assert(not hold.visual,"Death retained proxy")
        view:clearNearAvatar();hold:clear();character:Destroy()
        count+=1
    end
end
return {cases=count,result="PASS: R6/R15 limb layouts, duplicate accessories, four gravity poses, full held orientation, regrab, fade restoration, death cleanup"}
