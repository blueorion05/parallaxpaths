local M=require(game.ReplicatedStorage.ParallaxObjectMath)
local axes={yaw={min=-180,max=180}}
assert(M.valid({pitch=0,yaw=90,roll=0},axes))
for _,a in {{pitch=1,yaw=0,roll=0},{pitch=0,yaw=181,roll=0},{pitch=0,yaw=0/0,roll=0},{pitch=0,yaw=math.huge,roll=0}} do assert(not M.valid(a,axes)) end
local a=M.project(CFrame.identity,{pitch=0,yaw=0,roll=0},axes)
assert(a.yaw==0 and a.pitch==0 and a.roll==0)
assert(M.connected(a,{connectedYaw={0,180},tolerance=3}))
assert(M.connected({yaw=180,pitch=0,roll=0},{connectedYaw={0,180}}))
assert(not M.connected({yaw=90,pitch=0,roll=0},{connectedYaw={0,180}}))
local multi={pitch={min=-45,max=45},yaw={min=-180,max=180},roll={min=-90,max=90}}
local b=M.project(M.rotation({pitch=-60,yaw=30,roll=100}),{pitch=0,yaw=0,roll=0},multi)
assert(math.abs(b.pitch+45)<.001 and math.abs(b.yaw-30)<.001 and math.abs(b.roll-90)<.001 and M.valid(b,multi))
local step=M.step({pitch=0,yaw=90,roll=0},{pitch=0,yaw=0,roll=0},90,1/60)
assert(step.yaw==88.5)
assert(M.overlap(CFrame.identity,Vector3.one*4,CFrame.new(1,0,0)*CFrame.Angles(0,.7,0),Vector3.one*2))
assert(not M.overlap(CFrame.identity,Vector3.one*2,CFrame.new(4,0,0)*CFrame.Angles(0,.7,0),Vector3.one*2))
local S=require(game.ServerScriptService.ParallaxObjectService)
local char=Instance.new("Model");local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Parent=char
local entry={player={Character=char},bounds=CFrame.identity,size=Vector3.one*20}
root.Position=Vector3.zero;assert(S.occupied({},entry,CFrame.identity))
root.Position=Vector3.new(40,0,0);assert(not S.occupied({},entry,CFrame.identity))
root.Position=Vector3.new(15,0,0)
assert(S.occupied({context=function() return {gravityController={height=8}} end},entry,CFrame.identity),"Large avatar radius was ignored")
char:Destroy()
return "PASS: bounded axes, crossings, nearest-angle projection, rate, OBB and occupancy"
