-- Independent test script, pre-authored by Studio and cloned by the client fixture.
task.wait(.1)
local controller=script.Parent.ParallaxClient
controller.Enabled=false
task.wait(5.8)
controller.Enabled=true
