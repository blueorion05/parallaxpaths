-- Append to ParallaxClient only for CameraZoomSync / CameraConsistencySync.
-- ConsistencySync also installs a temporary ParallaxCameraRouteTest module that
-- returns the production-input Level5 entry route from HybridCameraRoute.
-- Install a temporary ReplicatedStorage.ParallaxSyncTest RemoteFunction first.
-- Remove the hook/remote/server fixture before saving the production place.
do
    local test=ReplicatedStorage:WaitForChild("ParallaxSyncTest",30)
    local routeStatus
    if test then
        test.OnClientInvoke=function(action,payload)
            if action=="control" then
                controlRemote:FireServer(payload.action,payload.id)
            elseif action=="zoom" then
                return CameraView:zoom(payload,false)
            elseif action=="target" then
                CameraView.target=payload
            elseif action=="route" then
                routeStatus="running"
                task.spawn(function()
                    local ok,err=pcall(function() require(ReplicatedStorage.ParallaxCameraRouteTest)() end)
                    routeStatus=ok and "ready" or tostring(err)
                end)
            elseif action=="state" then
                local snapshot=gravity.continuous
                local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                return {epoch=snapshot and snapshot.epoch,role=role,watching=watchingId,
                    packets=#sharedCamera.packets,fov=workspace.CurrentCamera.FieldOfView,
                    target=CameraView.target,value=CameraView.value,pose=workspace.CurrentCamera.CFrame,
                    mode=CameraView.last and CameraView.last.optical and "Optical" or "Follow",
                    route=routeStatus,
                    up=root and root:GetAttribute("ParallaxContinuousUp")}
            end
            return true
        end
    end
end
