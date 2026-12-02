-- Isolated client UI lifecycle test; private data, no server requests or saves.
local R=game.ReplicatedStorage
local gui=Instance.new("ScreenGui");gui.Name="SpherePreviewLifecycleQA";gui.Parent=game.Players.LocalPlayer.PlayerGui
local signal=Instance.new("BindableEvent")
local remote={OnClientEvent=signal.Event,FireServer=function()error("Unexpected server request")end}
local panel=require(R.ParallaxOperationsUI).new(gui,remote,{reduceMotion=false})
local collection={}
for _,item in require(R.ParallaxSphereCatalogue).items do
    if item.official then table.insert(collection,{key=item.key,name=item.name,art=item.art,detail=item.detail,
        category=item.category,kind=item.kind,requirement="QA preview",progress=0,total=1,owned=false})end
end
panel.state={collection=collection,equippedSphere="sphere.blue.v1",catalogue={},save=true}
panel:show("Rewards")
panel.previewSphere="sphere.royalblossom.v1"
local started=os.clock();panel:render(true);local returned=os.clock()-started
assert(panel.previewWorker,"Preview worker missing")
panel:close(true)
panel:show("Rewards")
panel.previewSphere="sphere.singularity.v1";panel:render(true)
panel.previewSphere="sphere.cybercore.v1";panel:render(true)
local start=os.clock()
repeat task.wait(.05)until not panel.previewWorker or os.clock()-start>20
assert(not panel.previewWorker,"Preview worker timed out")
assert(panel.previewRenderer and panel.previewRenderer.sculpted,"Latest preview missing")
assert(panel.previewRenderer.sculpted.id=="CyberCore","Stale preview won")
local result={nonblockingRenderMs=returned*1000,latestRequestWon=true,closeDuringLoad=true,
    oneVisiblePreview=#panel.previewRenderer.viewport:GetChildren()>0}
panel:close(true);task.wait(.1)
assert(panel.previewRenderer==nil,"Closed preview retained")
result.closedPreviewReleased=true
gui:Destroy();signal:Destroy()
result.resources=require(R.Continuous.ToonSphere).stats()
return result
