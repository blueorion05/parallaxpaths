-- Append to ParallaxClient only for tests/CameraZoomSync.server.luau.
-- Install a temporary ReplicatedStorage.ParallaxSyncTest RemoteFunction first.
-- Remove the hook/remote/server fixture before saving the production place.
do
    local test=ReplicatedStorage:WaitForChild("ParallaxSyncTest",30)
    if test then
        test.OnClientInvoke=function(action,payload)
            if action=="control" then
                controlRemote:FireServer(payload.action,payload.id)
            elseif action=="zoom" then
                return CameraView:zoom(payload,false)
            elseif action=="state" then
                local snapshot=gravity.continuous
                local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                return {epoch=snapshot and snapshot.epoch,role=role,watching=watchingId,
                    packets=#sharedCamera.packets,fov=workspace.CurrentCamera.FieldOfView,
                    up=root and root:GetAttribute("ParallaxContinuousUp")}
            end
            return true
        end
    end
end
