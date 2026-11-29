-- PP-HINT-FIX-002. Server-only, append-only tier identities; never generate paid text.
local Hints = {
    [4] = { verified = true, text = {
        "Reach the tower at the far end of the aqueduct, then climb its azure wall to the golden portal. The gold-edged azure lanes and diamond inlays mark the crossing between the four terraces.",
        "Drag the blue sphere sideways until the gold edges at all three gaps line up and the azure spans appear. Keep that view while walking across every span; turning away makes them disappear. On the far terrace, the lane continues up the tower wall.",
        "Cross all three azure spans to the tower terrace. Walk up to the azure wall strip. Drag the blue sphere vertically until the wall becomes your floor, then release and walk up the strip into the portal. You can turn your view on the terrace before tilting for a clearer look at the wall.",
    } },
    [5] = { verified = true, text = {
        "The portal is inside the blue-domed observatory. First cross the two breaks in the gold-edged azure approach. The entrance is the recessed arch above the azure strip on the front wall, not an opening through the dome.",
        "Drag the blue sphere sideways until both approach gaps align and their azure spans appear; hold that view while crossing both. At the front wall, tilt gravity with a vertical sphere drag so the wall becomes your floor. Walk up the azure strip and through the elevated arch, then restore floor-down gravity inside.",
        "Inside, face away from the entrance toward the barrier blocking the portal. Follow the azure floor lane to your left, go around the barrier's end, and turn right back toward the sanctuary. Pass through the side opening, then follow the gold rings and azure tiles to the portal. This floor route works; other gravity routes can also work.",
    } },
    [6] = { verified = true, text = {
        "Reach the sheltered golden portal below the starting island. The tall nearby monolith has an azure landing face; the broad lower transfer platform leads toward the monument's recessed entrance.",
        "Use the blue sphere to aim gravity toward the monolith's broad azure side and release to land on it. From that face, restore downward gravity to descend onto the transfer platform. You do not need to jump between these structures.",
        "After landing on the monolith, descend onto the transfer platform and head toward the monument's entrance side. With the monument ahead of you, move left to the opening beside its broad front screen. Aim gravity through that opening to enter, then restore floor-down gravity. Continue past the inner barrier on that same side and around its far end to reach the portal behind it. This is one working route.",
    } },
    [7] = { verified = true, text = {
        "The sandstone gate's passage starts sideways across the azure approach. The golden sphere on the starting island controls the gate; your blue sphere still controls your own gravity and view.",
        "Interact with the golden pedestal to open its object sphere. Turn the gate horizontally until its gold-edged passage meets the azure walkways on both sides. Release the control before walking into the passage.",
        "From the starting island, use the golden object sphere to turn the gate a quarter turn from its starting position, in either direction. Line up the passage floor with the approach and far walkway, walk straight through, then follow the far walkway onto the open portal island. Both opposite passage alignments work.",
    } },
    [8] = { verified = true, text = {
        "The tilted staircase must connect the starting island to the upper landing. Beyond it, three separate azure platforms rise toward the open portal island. The golden pedestal controls the stairs.",
        "Interact with the golden pedestal and drag its object sphere vertically to raise the low end and lower the high end until the broad azure treads join both terraces. Release it and walk up the stairs. Your blue sphere changes your own gravity independently.",
        "Align both staircase ends with the terraces, climb to the upper landing, then jump to each of the three ascending azure platforms in turn. Start near a golden edge and aim for the middle of the next platform; after the third, jump onto the portal island. This ordinary-jump route works; creative gravity routes are also allowed.",
    } },
}
-- Fail closed for unverified, missing, sparse, duplicate, empty or placeholder tiers.
function Hints.valid(entry)
    if type(entry) ~= "table" or entry.verified ~= true or type(entry.text) ~= "table" then return false end
    local count, seen = #entry.text, {}
    if count < 1 or count > 3 then return false end
    local keys = 0
    for key, text in entry.text do
        keys += 1
        if type(key) ~= "number" or key % 1 ~= 0 or key < 1 or key > count or type(text) ~= "string" then return false end
        local normalized = string.lower(text):gsub("%s+", " "):match("^%s*(.-)%s*$")
        if #normalized < 40 or seen[normalized] or normalized:find("placeholder", 1, true)
            or normalized:find("todo", 1, true) or normalized:find("tbd", 1, true) then return false end
        seen[normalized] = true
    end
    return keys == count
end
function Hints.get(id)
    if type(id) ~= "number" or id < 4 or id % 1 ~= 0 then return nil end
    local entry = Hints[id]
    return Hints.valid(entry) and entry or nil
end
return Hints
