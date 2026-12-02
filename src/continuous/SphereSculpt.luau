-- Small mesh authoring helpers for the collection. All samples run at construction time.
local Sculpt = {}
local tau = 2 * math.pi
local white = Color3.new(1, 1, 1)

function Sculpt.grid(vertex, face, around, across, sample, reverse)
    local previous
    for y = 0, across do
        local row = {}
        for x = 0, around do
            row[x] = vertex(sample(x / around, y / across))
            if previous and x > 0 then
                face(previous[x - 1], previous[x], row[x - 1], reverse)
                face(previous[x], row[x], row[x - 1], reverse)
            end
        end
        previous = row
    end
end

function Sculpt.surfacePoint(q, yaw, height)
    local n = Vector3.new(q.X, q.Y, math.sqrt(math.max(.025, 1 - q:Dot(q)))).Unit
    local normal = yaw:VectorToWorldSpace(n)
    return normal * (.972 + height), normal
end

-- Ribbons follow the contour of a sphere, with a raised, lit ridge and shaded edges.
function Sculpt.ribbon(vertex, face, yaw, segments, path, tint, width, height)
    Sculpt.grid(vertex, face, segments, 2, function(u, v)
        local q = path(u)
        local tangent = path(math.min(1, u + .001)) - path(math.max(0, u - .001))
        local side = Vector2.new(-tangent.Y, tangent.X).Unit
        local across = 2 * v - 1
        local w = type(width) == "function" and width(u) or width
        local c = typeof(tint) == "Color3" and tint or tint(u)
        local p, n = Sculpt.surfacePoint(q + side * w * across, yaw, height + .012 * (1 - math.abs(across)))
        return p, n, c:Lerp(across == 1 and Color3.new(.25, .12, .36) or white, v == .5 and .24 or .15)
    end)
end

-- Convex or star-shaped molded motifs. Radial rings keep the shape above the body.
function Sculpt.patch(vertex, face, yaw, center, edges, tint, height, dome)
    Sculpt.grid(vertex, face, #edges, 3, function(u, v)
        local q = center:Lerp(edges[math.round(u * #edges) % #edges + 1], v)
        local p, n = Sculpt.surfacePoint(q, yaw, height + (1 - v * v) * dome)
        return p, n, tint:Lerp(white, .28 * (1 - v) + .12 * math.max(0, math.sin(u * tau)))
    end, true)
end

function Sculpt.path(points)
    return function(t)
        local i = math.min(#points - 1, math.floor(t * (#points - 1)) + 1)
        return points[i]:Lerp(points[i + 1], t * (#points - 1) - i + 1)
    end
end

function Sculpt.outline(count, sample)
    local points = table.create(count)
    for i = 1, count do points[i] = sample((i - 1) * tau / count, i) end
    return points
end

-- Closed bevel and pavilion, with per-face hues and a central faceted peak.
function Sculpt.gem(vertex, face, frame, count, radius, ratio, colors, bezel, darkCenter)
    local function triangle(a, b, c, color)
        local n = (b - a):Cross(c - a).Unit
        face(vertex(frame * a, frame:VectorToWorldSpace(n), color),
            vertex(frame * b, frame:VectorToWorldSpace(n), color), vertex(frame * c, frame:VectorToWorldSpace(n), color))
    end
    local points = Sculpt.outline(count, function(a, i)
        local r = radius * (i % 2 == 0 and ratio or 1)
        return Vector3.new(-math.sin(a) * r, math.cos(a) * r, 0)
    end)
    local back, bevel, tip = Vector3.zAxis * (-radius * .25), Vector3.zAxis * (radius * .16), Vector3.zAxis * (radius * .52)
    for i, a in points do
        local b = points[i % count + 1]
        local innerA, innerB = a * .77 + bevel, b * .77 + bevel
        local edge = bezel:Lerp(white, .18 + .22 * math.max(0, math.sin(i * tau / count)))
        triangle(a, b, innerA, edge); triangle(innerA, b, innerB, edge)
        triangle(a + back, b + back, b, bezel); triangle(a + back, b, a, bezel)
        triangle(back, b + back, a + back, bezel)
        triangle(innerA, innerB, darkCenter and bevel or tip, colors[(i - 1) % #colors + 1])
    end
end

return Sculpt
