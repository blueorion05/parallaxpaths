local Interface = {}
local Assets = require(script.Parent.ParallaxUIAssets)
local marks = {
    TrailMark = { {3,6,9,6,14,10,21,10}, {3,12,8,12,13,16,21,16}, {3,18,7,18,11,21,17,21} },
    TitleMark = { {4,6,20,6}, {12,6,12,20}, {8,20,16,20}, {4,6,4,10}, {20,6,20,10} },
    Gift = { {4,9,20,9,20,20,4,20,4,9}, {4,13,20,13}, {12,9,12,20},
        {12,9,7,7,6,4,9,4,12,9,15,4,18,4,17,7,12,9} },
    Shop = { {5,8,19,8,21,20,3,20,5,8}, {8,10,8,6,10,4,14,4,16,6,16,10} },
    Friends = { {5,5,9,5,11,7,9,10,5,10,3,7,5,5}, {3,19,3,16,5,14,9,14,11,16,11,19},
        {15,6,18,6,20,8,18,10,15,10}, {15,14,18,14,21,17,21,19} },
    Settings = { {4,6,20,6}, {4,12,20,12}, {4,18,20,18}, {9,4,9,8}, {15,10,15,14}, {10,16,10,20} },
    Gem = { {3,10,7,5,17,5,21,10,12,20,3,10,21,10}, {9,10,12,20,15,10} },
    Left = { {15,5,8,12,15,19} },
    Right = { {9,5,16,12,9,19} },
    Skip = { {4,6,10,12,4,18}, {11,6,17,12,11,18}, {21,6,21,18} },
    Hint = { {9,15,6,11,6,7,9,4,15,4,18,7,18,11,15,15,9,15}, {9,18,15,18}, {10,21,14,21} },
    Level = { {3,7,9,4,15,7,21,4,21,17,15,20,9,17,3,20,3,7}, {9,4,9,17}, {15,7,15,20} },
    Coil = { {7,4,18,4,18,7,6,10,6,13,18,13,18,16,6,19,6,21,17,21} },
    Close = { {6,6,18,18}, {18,6,6,18} },
    Check = { {5,12,10,17,19,7} },
    Back = { {11,6,5,12,11,18}, {5,12,20,12} },
    TiltForward = { {5,14,5,10,8,6,13,5,17,7,19,11,19,15}, {15,12,19,16,22,12} },
    TiltBack = { {19,14,19,10,16,6,11,5,7,7,5,11,5,15}, {9,12,5,16,2,12} },
    Interact = { {12,4,20,12,12,20,4,12,12,4}, {12,9,12,15}, {9,12,15,12} },
    Lock = { {5,10,19,10,19,20,5,20,5,10}, {8,10,8,7,10,4,14,4,16,7,16,10} },
    Ticket = { {3,6,21,6,21,9,18,12,21,15,21,18,3,18,3,15,6,12,3,9,3,6}, {12,9,12,11}, {12,13,12,15} },
    Credit = { {3,6,21,6,21,18,3,18,3,6}, {7,9,7,15,13,12,7,9}, {16,9,16,15} },
    VIP = { {4,8,8,11,12,5,16,11,20,8,18,17,6,17,4,8}, {7,20,17,20} },
    Chest = { {3,10,5,6,19,6,21,10,21,19,3,19,3,10,21,10}, {10,10,10,14,14,14,14,10} },
    Completion = { {12,3,20,7,20,16,12,21,4,16,4,7,12,3}, {8,12,11,15,16,9} },
    Watch = { {3,12,7,8,12,6,17,8,21,12,17,16,12,18,7,16,3,12}, {12,9,15,12,12,15,9,12,12,9} },
    Drive = { {4,15,5,8,8,6,16,6,19,8,20,15,18,18,14,15,10,15,6,18,4,15}, {7,11,11,11}, {9,9,9,13}, {15,11,17,11} },
    Stop = { {6,6,18,6,18,18,6,18,6,6} },
}

function Interface.icon(parent, kind, color, size, position)
    if kind=="Gem" or kind=="IQ" or kind=="Brain" then
        local root=Instance.new("Frame")
        root.Name,root.BackgroundTransparency,root.Size,root.Position,root.Parent="Icon",1,UDim2.fromOffset(size,size),position,parent
        root:SetAttribute("Artwork","PuzzleIQBrain")
        local function lobe(x,y,w,h,c,outline)
            local f=Instance.new("Frame");f.BorderSizePixel=0
            f.Size,f.Position,f.BackgroundColor3,f.Parent=UDim2.fromScale(w,h),UDim2.fromScale(x,y),c,root
            local corner=Instance.new("UICorner");corner.CornerRadius,corner.Parent=UDim.new(.5,0),f
            if outline then local stroke=Instance.new("UIStroke");stroke.Color,stroke.Thickness,stroke.Parent=Color3.fromRGB(47,31,64),math.max(1,size*.045),f end
        end
        local pink=Color3.fromRGB(242,137,182)
        for _,p in {{.14,.30,.38,.48},{.25,.16,.32,.46},{.49,.16,.30,.46},{.58,.30,.30,.48},{.32,.48,.38,.35}}do lobe(p[1],p[2],p[3],p[4],pink,true)end
        lobe(.30,.35,.38,.36,pink,false)
        lobe(.49,.26,.045,.48,Color3.fromRGB(152,67,124),false)
        lobe(.23,.40,.19,.045,Color3.fromRGB(152,67,124),false)
        lobe(.63,.48,.17,.045,Color3.fromRGB(152,67,124),false)
        lobe(.31,.22,.12,.08,Color3.fromRGB(255,215,230),false)
        return root
    end
    local configured=Assets.slot(kind)
    if configured and configured.image=="" then kind=configured.fallback end
    local approved=configured and configured.image~="" and configured.image
    if approved or Assets.icons[kind] ~= nil then
        local slot = Instance.new("Frame")
        slot.Name, slot.BackgroundTransparency = "Icon", 1
        slot.Size, slot.Position = UDim2.fromOffset(size, size), position
        slot:SetAttribute("Artwork", kind)
        slot.Parent = parent
        local optical = approved and configured or Assets.presentation[kind] or { scale = 1, x = 0, y = 0 }
        local icon = Instance.new("ImageLabel")
        icon.Name, icon.BackgroundTransparency = "Artwork", 1
        icon.Image, icon.ScaleType = approved or Assets.icons[kind], Enum.ScaleType.Fit
        icon.AnchorPoint = Vector2.one / 2
        icon.Size = UDim2.fromScale(optical.scale, optical.scale)
        icon.Position = UDim2.fromScale(0.5 + optical.x, 0.5 + optical.y)
        icon:SetAttribute("Artwork", kind)
        icon.Parent = slot
        -- Full-colour artwork is never tinted with a level's palette.
        return slot
    end
    local icon = Instance.new("Frame")
    icon.Name, icon.BackgroundTransparency = "Icon", 1
    icon.Size, icon.Position = UDim2.fromOffset(size, size), position
    icon.Parent = parent
    local weight = math.clamp(size * 0.10, 1.3, 2.1)
    for _, path in marks[kind] or {} do
        for index = 1, #path - 2, 2 do
            local a = Vector2.new(path[index], path[index + 1]) * size / 24
            local b = Vector2.new(path[index + 2], path[index + 3]) * size / 24
            local center = (a + b) / 2
            local line = Instance.new("Frame")
            line.AnchorPoint = Vector2.new(0.5, 0.5)
            line.Size = UDim2.fromOffset((b - a).Magnitude + weight * 0.66, weight)
            line.Position = UDim2.fromOffset(center.X, center.Y)
            line.Rotation = math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
            line.BorderSizePixel, line.BackgroundColor3 = 0, color
            line.Parent = icon
        end
    end
    return icon
end

function Interface.buttonFeedback(button, presentation)
    local scale = Instance.new("UIScale")
    scale.Parent = button
    local outline = button:FindFirstChildOfClass("UIStroke")
    if outline then outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end
    local unavailable
    local focused = false
    local function refresh()
        local state = button.GuiState
        local ready = button.Interactable
        local locked = button:GetAttribute("Locked") == true
        local amount = not ready and 1 or state == Enum.GuiState.Press and 0.96
            or (state == Enum.GuiState.Hover or focused) and 1.035 or 1
        presentation:animate(scale, 0.1, { Scale = amount })
        if outline then outline.Transparency = focused and ready and 0.12 or 0.65 end
        local artwork = button:FindFirstChild("Icon")
        if artwork and artwork:IsA("Frame") then artwork = artwork:FindFirstChild("Artwork") end
        if artwork and artwork:IsA("ImageLabel") then
            presentation:animate(artwork, 0.1, { ImageTransparency = not ready and 0.56 or locked and 0.3 or 0 })
        end
        if button:GetAttribute("IconOnly") or button:GetAttribute("HUDControl") then
            presentation:animate(button, 0.1, { BackgroundTransparency = not ready and 0.88
                or state == Enum.GuiState.Press and 0.35 or (focused or state == Enum.GuiState.Hover) and 0.48 or 0.76 })
        end
        local showLock = (locked or not ready) and button:GetAttribute("ShowLock") ~= false
        if showLock and not unavailable then
            unavailable = Interface.icon(button, "Lock", Color3.fromRGB(195, 215, 224), 11,
                UDim2.new(1, -4, 0, 4))
            unavailable.Name, unavailable.AnchorPoint = "Unavailable", Vector2.new(1, 0)
            unavailable.ZIndex = button.ZIndex + 2
        end
        if unavailable then unavailable.Visible = showLock end
    end
    button:GetPropertyChangedSignal("GuiState"):Connect(refresh)
    button:GetPropertyChangedSignal("Interactable"):Connect(refresh)
    button.SelectionGained:Connect(function()
        focused = true
        refresh()
    end)
    button.SelectionLost:Connect(function()
        focused = false
        refresh()
    end)
    button.ChildAdded:Connect(function(child) if child.Name == "Icon" then task.defer(refresh) end end)
    button:GetAttributeChangedSignal("IconOnly"):Connect(refresh)
    button:GetAttributeChangedSignal("HUDControl"):Connect(refresh)
    button:GetAttributeChangedSignal("ShowLock"):Connect(refresh)
    button:GetAttributeChangedSignal("Locked"):Connect(refresh)
    refresh()
end

function Interface.scrim(gui)
    local screen = Instance.new("ScreenGui")
    screen.Name = "ParallaxScrim"
    screen.DisplayOrder, screen.ResetOnSpawn, screen.Enabled = gui.DisplayOrder - 1, false, false
    screen.ScreenInsets = Enum.ScreenInsets.None
    screen.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    screen.ClipToDeviceSafeArea = false
    local dim = Instance.new("Frame")
    dim.Name, dim.Size = "Dim", UDim2.fromScale(1, 1)
    dim.BackgroundColor3, dim.BackgroundTransparency = Color3.fromRGB(5, 12, 27), 0.53
    dim.BorderSizePixel, dim.Active = 0, false
    dim.Parent = screen
    local old = gui.Parent:FindFirstChild(screen.Name)
    if old then old:Destroy() end
    screen.Parent = gui.Parent
    gui.Destroying:Once(function() screen:Destroy() end)
    return screen
end

return Interface
