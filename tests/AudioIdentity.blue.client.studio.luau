-- Appended temporarily to ClientMain; all rotation uses the production navigator.
do
    local probe=Instance.new("BindableFunction");probe.Name="Audio004Blue";probe.Parent=player.PlayerGui
    probe.OnInvoke=function(action,p)
        if action=="gesture" then
            assert(gravity.sphere:begin(Vector2.zero),"blue begin refused")
            local point=Vector2.zero
            for _,x in ipairs(p) do point+=Vector2.new(x,0);gravity.sphere:drag(point);task.wait(.05) end
            task.wait(.1);gravity.sphere:finish(true);return true
        elseif action=="circle" then
            assert(gravity.sphere:begin(Vector2.new(.85,0)))
            for _,sign in {1,-1} do
                for i=1,48 do
                    local angle=sign*i*2*math.pi/48
                    gravity.sphere:drag(Vector2.new(math.cos(angle),math.sin(angle))*.85);task.wait(.04)
                end
            end
            gravity.sphere:finish(true);return true
        elseif action=="stick" then
            assert(gravity.sphere:begin(Vector2.zero))
            gravity.sphere.stick=Vector2.new(.6,0);task.wait(.4)
            gravity.sphere.stick=Vector2.new(-.6,0);task.wait(.4)
            gravity.sphere:finish(true);return true
        elseif action=="interrupt" then
            assert(gravity.sphere:begin(Vector2.zero));gravity.sphere:drag(Vector2.new(.4,0));task.wait(.15);gravity.sphere:finish(false);return true
        elseif action=="select" then actionRemote:FireServer("SelectLevel",p);return true
        end
    end
end
