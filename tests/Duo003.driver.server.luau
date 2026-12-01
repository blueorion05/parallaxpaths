-- Bindable scripted intent driver. Never teleports along the route or edits proof.
local probe=game.ServerStorage.ParallaxDuo002Test
local remote=game.ReplicatedStorage.ParallaxDuo002Client
local driver=Instance.new("BindableFunction");driver.Name="Duo002Driver"
driver.OnInvoke=function(section)
    local pilot,pathfinder=game.Players.Player1,game.Players.Player2
    local function call(p,a,v)return remote:InvokeClient(p,a,v)end
    local geometry=probe:Invoke("geometry",{section=section})
    local origin=geometry.origin
    local function walk(x,y,z,seconds,jumpAt,jumpAxis)
        call(pathfinder,"walk",{target=origin+Vector3.new(x,y or 2.65,z or 0),seconds=seconds or 10,
            jumpAt=jumpAt and origin[jumpAxis or "X"]+jumpAt,jumpAxis=jumpAxis})
        assert(pathfinder.Character.Humanoid.Health>0,"Pathfinder died during section "..section.." toward "..tostring(Vector3.new(x,y or 2.65,z or 0)).." at "..tostring(pathfinder.Character.HumanoidRootPart.Position-origin))
    end
    local function rotate(cf)assert(call(pilot,"rotate",cf),"Pilot sphere could not begin");task.wait(.45)end
    local function align(index)
        local aim=probe:Invoke("optical",{route=index});assert(aim.score<=1,"No optical solution "..section.."/"..index.." score "..aim.score)
        rotate(aim.frame)
        local deadline=os.clock()+4
        repeat
            local p=probe:Invoke("snapshot").players.Player2
            if p.active[index] and not p.holding then return end
            task.wait(.1)
        until os.clock()>deadline
        error("Optical route did not become authorized")
    end
    local function jump(x,y,z,takeoff)
        if section==7 or (section==9 and x<50) then task.delay(.15,function()call(pathfinder,"jump")end);takeoff=nil end
        walk(x,y,z,2,takeoff);task.wait(.2)
    end
    local wall=CFrame.Angles(0,0,math.pi/2)
    local function ascent(at,jumping)
        if jumping then
            walk(38,2.65,0);call(pathfinder,"jump")
            task.spawn(function()walk(at-3.65,19,0,4)end)
            task.wait(.18);rotate(wall);task.wait(.3)
        else walk(at-5,2.65,0);rotate(wall)end
        walk(at-3.65,26.5,0,5)
        rotate(CFrame.identity);walk(at+8,26.65,0,3)
        walk(105,2.65,0,7)
    end
    walk(10,2.65,0)
    if section==1 then align(1);walk(45,2.65,0)
    elseif section==2 then align(1);walk(45,2.65,0);jump(64,2.65,0,47)
    elseif section==3 then ascent(36,false)
    elseif section==4 then ascent(56,true)
    elseif section==5 or section==9 then
        if section==9 then walk(15,2.65,0);jump(29,2.65,0,17)else walk(31,2.65,0)end
        rotate(wall);walk(32.35,20.3,0,4)
        rotate(CFrame.Angles(math.pi,0,0));walk(54,21.35,0,4);walk(65,21.35,0,3)
        rotate(wall);walk(66.35,12.5,0,4)
        rotate(CFrame.identity);walk(section==9 and 75 or 96,2.65,0,4)
        if section==9 then jump(96,2.65,0,79)end
    elseif section==6 or section==8 then
        align(1);walk(40,2.65,0)
        if section==8 then jump(56,2.65,0,41);walk(56,2.65,10)
        else walk(42,2.65,18);walk(44,2.65,18)end
        align(2);walk(section==8 and 82 or 76,2.65,section==8 and 26 or 28,5)
        walk(94,2.65,26);walk(94,2.65,0)
    elseif section==7 then
        walk(20,2.65,0);jump(34,2.65,0,24);jump(49,2.65,0,38)
        walk(57,2.65,0);rotate(wall);walk(58.35,5,0,3)
        task.delay(.1,function()call(pathfinder,"jump")end);walk(58.35,22,0,2);task.wait(.3)
        walk(58.35,26.5,0,3);rotate(CFrame.identity);walk(70,26.65,0,3);walk(105,2.65,0,6)
    elseif section==10 then
        align(1);walk(41,2.65,0);rotate(wall);walk(42.35,26.5,0,5)
        rotate(CFrame.identity);walk(55,26.65,0,3);walk(60,26.65,0)
        align(2);walk(82,26.65,10,4);walk(82,26.65,0,2);walk(105,2.65,0,4)
    end
    walk(112,2.65,0,8);task.wait(.3)
    local result=probe:Invoke("snapshot")
    assert(result.members.Player2.checkpoint==section,"Checkpoint did not activate: "..section)
    return result
end
driver.Parent=game.ServerStorage
