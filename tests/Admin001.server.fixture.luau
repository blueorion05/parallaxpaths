-- TEMPORARY append to ServerMain in Ephemeral only; never save this in the place.
assert(isStudio and not studioPersistence and ServerStorage:GetAttribute("ParallaxStudioProfile")=="Ephemeral")
do
    local probe=Instance.new("BindableFunction");probe.Name="Admin001Probe";probe.Parent=ServerStorage
    probe.OnInvoke=function(action,p,argument)
        if action=="identity"then
            ServerStorage:SetAttribute("ParallaxTestOwner",p.UserId)
            ServerStorage:SetAttribute("ParallaxTestModerator",argument and argument.UserId or nil)
        elseif action=="snapshot"then
            local d=playerStates[p];local s=duo.members[p]
            return d and {stage=d.stage,progress=Progress.merge(nil,d.progress,levels),wallet=operations:public(d),
                test=d.adminTesting,panel=d.adminPanel,held=d.continuous and d.continuous.hold~=nil,
                member=s and admin:session(s),queued=duo.reservations[p]~=nil,guide=controlledBy[p]~=nil or controlling[p]~=nil,
                watch=cameraRelay.watching[p]~=nil,body=p.Character and p.Character.HumanoidRootPart.Anchored,
                audit=admin:role(p),focus=workspace:FindFirstChild("DuoStreamingFocus")~=nil}
        elseif action=="seed"then
            return operations:change(p,playerStates[p],function(_,w)
                w.tickets=7;w.ownedSpheres["sphere.twinorbit.v1"]=true;return true
            end)
        elseif action=="earned"then
            return operations:change(p,playerStates[p],function(_,w)
                local Config=require(ReplicatedStorage.ParallaxLevelRewards)
                local ok=Score.apply(w.performance,{stage=1,milliseconds=30000,season=Config.season,assisted=false})
                w.gleams=w.performance.total;return ok
            end)
        elseif action=="pod"then
            local pod=duo.pairs.NexusA.pods[argument]
            local root=p.Character.HumanoidRootPart;root.CFrame=pod.CFrame+Vector3.new(0,3,0);root.AssemblyLinearVelocity=Vector3.zero;MovementGuard.reset(playerStates[p],root)
        elseif action=="lease"then return admin:receive(p,argument.verb,argument.packet)
        elseif action=="reload"then
            local latest=progressStore:GetAsync("user_"..p.UserId)
            operations:refresh(playerStates[p],latest);operations:send(p)
            return operations:public(playerStates[p])
        elseif action=="records"then return {jobs=admin.context.competition.jobs,storage=admin.context.competition.backend.storage.data}
        end
        return true
    end
end
