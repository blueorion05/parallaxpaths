-- Run in Studio Edit mode with the production trace module synchronized.
local copy = game.ReplicatedStorage.ParallaxInputTrace:Clone()
local Trace = require(copy)
copy:Destroy()

local root = { Position = Vector3.zero, AssemblyLinearVelocity = Vector3.zero, Parent = true }
local move = -Vector3.zAxis
local start = Trace.motion(root, Vector3.zero, move, 16)
local probes = Trace.track(nil, start, "test")
local stop = Trace.motion(root, move, Vector3.zero, 16)
probes = Trace.track(probes, stop, "test")
assert(probes.start == start and probes.stop == stop)
assert(not Trace.motion(root, move, move, 16))
assert(Trace.track(probes, nil, "test") == probes)

root.Position = move * 0.2
assert(Trace.sample(probes, root, "test") == probes)
assert(start.reached["displacement.18"], "Release suppressed the delayed start observation")
assert(stop.reached.stopped)

local reverse = Trace.motion(root, move, -move, 16)
assert(Trace.track(probes, reverse, "test").reverse == reverse)
start.expires = -1
assert(Trace.sample(probes, root, "test") == probes and probes.start == nil)
assert(Trace.sample(probes, {}, "test") == nil, "Probes survived a character change")
return "Delayed start, stop, reverse, expiry, and character replacement passed"
