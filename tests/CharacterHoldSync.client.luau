-- Append to ParallaxClient temporarily; remove before saving the place.
do
    local test=ReplicatedStorage:WaitForChild("ParallaxCharacterTest",30)
    if test then test.OnClientInvoke=function(action,payload)
        if action=="control" then controlRemote:FireServer(payload.action,payload.id)
        elseif action=="dismissTutorial" then tutorial:finish(true)
        elseif action=="begin" then return gravity.continuousSphere:begin(Vector2.zero)
        elseif action=="drag" then gravity.continuousSphere:drag(payload)
        elseif action=="finish" then gravity.continuousSphere:finish(payload)
        elseif action=="zoom" then return CameraView:zoom(payload,false)
        elseif action=="state" then
            local s=gravity.continuous
            local subject=Players:GetPlayerByUserId(controlledSubjectId())
            local c=subject and subject.Character
            local hidden=0
            for _,p in c and c:GetDescendants() or {} do
                if p:IsA("BasePart") and p.Transparency<1 and p.LocalTransparencyModifier>.001 then hidden+=1 end
            end
            return {epoch=s and s.epoch,role=role,watching=watchingId,packets=#sharedCamera.packets,
                holding=ContinuousHold.held==true,proxy=ContinuousHold.visual~=nil,hidden=hidden,
                heldError=ContinuousHold.visual and ContinuousHold.held and
                    require(ReplicatedStorage.Continuous.Orientation).angle(workspace.CurrentCamera.CFrame.Rotation:Inverse()*ContinuousHold.pose.Rotation,ContinuousHold.relative) or 0,
                fov=workspace.CurrentCamera.FieldOfView,health=c and c.Humanoid.Health}
        end
        return true
    end end
end
