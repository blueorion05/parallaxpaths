-- Appended temporarily to ObjectControl for actual server-backed navigator QA.
do
    local probe=Instance.new("BindableFunction");probe.Name="Audio004Object";probe.Parent=player.PlayerGui
    probe.OnInvoke=function(action,p)
        if action=="state" then
            local a=Audio.get();local voices={}
            for key,v in a.motionVoices or {} do voices[key]={value=v.value,target=v.target,playing=v.sound and v.sound.IsPlaying} end
            return {open=panel.Visible,angles=navigator.angles,accepted=session and session.angles,
                center=holder.AbsolutePosition+holder.AbsoluteSize/2,counts=table.clone(a.counts),voices=voices,
                music=a.current and {key=a.current.key,time=a.current.sound.TimePosition},holding=session and session.holding}
        elseif action=="gesture" then
            assert(navigator:begin(Vector2.zero),"actual object begin refused")
            local point=Vector2.zero
            for _,x in ipairs(p) do point=point+Vector2.new(x,0);navigator:drag(point);task.wait(.06) end
            navigator:finish(true);task.wait(.3);return navigator.angles
        elseif action=="align" then
            assert(navigator:begin(Vector2.zero))
            local point=Vector2.zero
            local untilTime=os.clock()+9
            repeat
                local errorYaw=0-navigator.targetAngles.yaw
                if math.abs(errorYaw)<.1 then break end
                local before=navigator.targetAngles.yaw
                point+=Vector2.new(.015,0);navigator:drag(point)
                local delta=navigator.targetAngles.yaw-before
                if math.abs(delta)>.001 then
                    point+=Vector2.new(math.clamp(errorYaw/delta,-8,8)*.015-.015,0);navigator:drag(point)
                end
                task.wait(.06)
            until os.clock()>untilTime
            task.wait(.4);navigator:finish(true);task.wait(.5);return session.angles
        elseif action=="interrupt" then
            assert(navigator:begin(Vector2.zero));navigator:drag(Vector2.new(.4,0));task.wait(.15);navigator:finish(false);task.wait(.5)
            return true
        end
    end
end
