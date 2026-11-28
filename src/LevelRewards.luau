-- PP-GLEAMS-2.0. Freeze a season's rules before release; new levels need only metadata.
local Rewards = {}
Rewards.season = "development.gleams2"
Rewards.defaults = table.freeze({ minimum = 20, maximum = 100, mastery = 60, standard = 180 })
-- Provisional: based on documented unboosted physical routes (8.6/10.9/16.4/20.8/29.5s).
-- Includes setup/learning allowance; these are not optimal-time claims.
Rewards.levels = table.freeze({
    [1] = table.freeze({ minimum=20, maximum=100, mastery=15, standard=60 }),
    [2] = table.freeze({ minimum=20, maximum=100, mastery=20, standard=75 }),
    [3] = table.freeze({ minimum=20, maximum=100, mastery=25, standard=90 }),
    [4] = table.freeze({ minimum=20, maximum=100, mastery=30, standard=120 }),
    [5] = table.freeze({ minimum=20, maximum=100, mastery=40, standard=150 }),
})
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
function Rewards.valid(c)
    return type(c)=="table" and finite(c.minimum) and finite(c.maximum)
        and c.minimum>=1 and c.maximum>=c.minimum and c.maximum<=1000000
        and c.minimum%1==0 and c.maximum%1==0 and finite(c.mastery) and finite(c.standard)
        and c.mastery>0 and c.standard>c.mastery and c.standard<=86400
end
function Rewards.config(level)
    local c = type(level)=="table" and (level.rewards or Rewards.levels[level.id]) or Rewards.levels[level]
    return Rewards.valid(c) and c or Rewards.defaults
end
function Rewards.score(milliseconds, config)
    if not finite(milliseconds) or milliseconds<1 or milliseconds%1~=0 then return nil end
    local c = Rewards.valid(config) and config or Rewards.defaults
    local fraction = math.clamp((c.standard-milliseconds/1000)/(c.standard-c.mastery),0,1)
    -- Nearest integer, half upwards. Timing is rounded UP to server milliseconds.
    return math.clamp(math.floor(c.minimum+(c.maximum-c.minimum)*fraction+0.5),c.minimum,c.maximum)
end
return table.freeze(Rewards)
