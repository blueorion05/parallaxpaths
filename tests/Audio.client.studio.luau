-- Appended to ParallaxClient by the temporary Studio runner; never shipped.
do
    local qa=ReplicatedStorage:WaitForChild("ParallaxAudioQA",30)
    if qa then
        local audio=presentation.audio
        local assets=require(ReplicatedStorage.ParallaxAudioCatalogue)
        qa.OnClientInvoke=function(action,p)
            if action=="state" then
                local root=audio.subject and audio.subject()
                local decks={}
                for _,s in audio.folder:GetChildren() do
                    if s:IsA("Sound") and s.Name:match("^Music_") then
                        table.insert(decks,{key=s.Name,playing=s.IsPlaying,time=s.TimePosition,gain=s.Volume})
                    end
                end
                local groups={master=audio.master.Volume}
                for name,g in audio.groups do groups[name]=g.Volume end
                local defaultCount,unsuppressed=0,0
                for s in audio.suppressed do defaultCount+=1;if s.Volume~=0 then unsuppressed+=1 end end
                return {counts=table.clone(audio.counts),theme=audio.theme,stage=currentStage,role=role,watching=watchingId,
                    preferences=table.clone(audio.preferences),pending=table.clone(ops.pendingPreferences),groups=groups,
                    subject=root and root.Parent.Name,up=root and root:GetAttribute("ParallaxContinuousUp"),
                    grounded=root and root:GetAttribute("ParallaxAudioGrounded"),decks=decks,
                    defaults=defaultCount,unsuppressed=unsuppressed,position=root and root.Position,
                    statuses=audio.status,frame=gravity.sphere.frame,epoch=gravity.continuous and gravity.continuous.epoch}
            elseif action=="dismiss" then
                if tutorial then tutorial:finish(false) end
                ops:close(true);hideCompletion();return true
            elseif action=="control" then controlRemote:FireServer(p.action,p.id)
            elseif action=="preference" then ops:preference(p.key,p.value)
            elseif action=="reset" then for key,value in assets.defaults do ops:preference(key,value) end
            elseif action=="settings" then ops:show("Settings");return true
            elseif action=="cue" then return audio:cue(p)
            elseif action=="select" then actionRemote:FireServer("SelectLevel",p)
            elseif action=="jump" then gravity.requestJump()
            elseif action=="wallTurn" then
                if not gravity.sphere:begin(Vector2.zero) then return false end
                gravity.sphere:drag(Vector2.new(0,-math.pi/(.7*presentation.cameraSpeed)))
                task.wait(.7);gravity.sphere:finish(true);return true
            elseif action=="walk" then
                local untilTime=os.clock()+p.seconds
                repeat
                    if role=="Driver" then controlRemote:FireServer("Drive",p.x,p.z)
                    else actionRemote:FireServer("GravityMove",Vector3.new(p.x,0,p.z)) end
                    task.wait(.06)
                until os.clock()>untilTime
                if role=="Driver" then controlRemote:FireServer("Drive",0,0) end
                actionRemote:FireServer("StopMotion")
            elseif action=="assets" then
                local report={}
                for key,asset in assets.assets do
                    local template=audio:template(key)
                    local deadline=os.clock()+15
                    repeat task.wait(.05) until template.IsLoaded or os.clock()>deadline
                    local s=template:Clone();s.Name="QAPlayback_"..key;s.Volume=.025
                    s.SoundGroup=audio.groups.SFX;s.Parent=audio.folder
                    local ended=false
                    s.Ended:Once(function() ended=true end)
                    s:Play()
                    local started=os.clock()
                    repeat task.wait(.015) until s.TimePosition>0 or ended or os.clock()-started>3
                    local time=s.TimePosition
                    report[key]={id=asset.id,loaded=s.IsLoaded,length=s.TimeLength,playing=s.IsPlaying,
                        advanced=time>0,ended=ended,time=time,loudness=s.PlaybackLoudness}
                    s:Destroy()
                end
                return report
            elseif action=="axes" then
                local originalSubject,originalMotion=audio.subject,audio.motion
                local model=Instance.new("Model");model.Name="AudioAxesFixture";model.Parent=workspace
                local h=Instance.new("Humanoid");h.Parent=model
                local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Anchored=true;root.CanCollide=false;root.Parent=model
                local run=audio.connections
                local originalCounts=table.clone(audio.counts)
                local results={}
                audio.subject=function() return root end
                for _,up in {Vector3.yAxis,-Vector3.yAxis,Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis,Vector3.new(1,2,3).Unit} do
                    root:SetAttribute("ParallaxContinuousUp",up);root:SetAttribute("ParallaxAudioGrounded",true)
                    audio.motion=nil;audio:movement(.05)
                    local tangent=up:Cross(math.abs(up.Y)<.9 and Vector3.yAxis or Vector3.xAxis).Unit
                    audio.cooldowns.Step=0
                    local before=audio.counts.Step or 0
                    root.Position+=tangent*3.5;audio:movement(.05)
                    local step=(audio.counts.Step or 0)==before+1
                    root:SetAttribute("ParallaxAudioGrounded",false);root:SetAttribute("ParallaxAudioJump",os.clock())
                    audio.cooldowns.Jump=0;local jumps=audio.counts.Jump or 0;audio:movement(.05)
                    audio:movement(.2);root:SetAttribute("ParallaxAudioGrounded",true)
                    audio.cooldowns.Land=0;local lands=audio.counts.Land or 0;audio:movement(.05)
                    table.insert(results,{up=tostring(up),step=step,jump=(audio.counts.Jump or 0)==jumps+1,land=(audio.counts.Land or 0)==lands+1})
                    task.wait(.8) -- respect the real mixer's bounded voice budget.
                end
                audio.subject=originalSubject;audio.motion=originalMotion;model:Destroy()
                return results
            elseif action=="theme" then
                -- Isolated playlist scheduling check; live State packets may otherwise restore the real level theme.
                if not audio.qaSetContext then audio.qaSetContext=audio.setContext;audio.setContext=function() end end
                audio.qaSetContext(audio,p)
            elseif action=="nearEnd" then
                if audio.current then audio.current.sound.TimePosition=audio.current.sound.TimeLength-4.1 end
            elseif action=="missing" then
                local template=audio.templates.Click
                local id=template.SoundId
                template.SoundId="";task.wait(.1)
                audio.status.Click={state="unavailable",started=0,warned=true};audio.cooldowns.Button=0
                local rejected=not audio:cue("Button")
                template.SoundId=id;audio.status.Click={state="loading",started=os.clock()}
                return rejected
            elseif action=="profile" then
                local began=os.clock()
                for _=1,1000 do audio:step(.05) end
                return {meanStepMilliseconds=(os.clock()-began),iterations=1000}
            elseif action=="cues" then
                local results={}
                for _,name in {"Rotate","Tower","Align","Bridge","BridgeOff","Step","Jump","Land","Collect",
                    "Enter","Death","Respawn","Complete","Unlock","Gleams","Button","Invite","Accept","Disconnect","Hint","Purchase","Error","Resonant"} do
                    local spec=assets.cues[name];audio.cooldowns[spec.family or name]=0
                    results[name]=audio:cue(name);task.wait(.35)
                end
                return results
            elseif action=="mixLimits" then
                audio.cooldowns.alignment=0
                local first=audio:cue("Align");local repeated=audio:cue("Align")
                local before=0
                for s in audio.voices do if s.Parent and s:IsA("Sound") then before+=1 end end
                local played=0
                for _=1,30 do audio.cooldowns.Jump=0;if audio:cue("Jump") then played+=1 end end
                local after=0
                for s in audio.voices do if s.Parent and s:IsA("Sound") then after+=1 end end
                return {cooldown=first and not repeated,before=before,accepted=played,after=after,bounded=after<=12}
            elseif action=="cleanup" then
                local restore={}
                for s,record in audio.suppressed do restore[s]=record.volume end
                audio:destroy()
                local restored=true
                for s,value in restore do if s.Parent and s.Volume~=value then restored=false end end
                return game.SoundService:FindFirstChild("ParallaxAudio")==nil and restored
            end
            return true
        end
    end
end
