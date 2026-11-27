-- PP-LV05-BUILD-002. IDs 1–4 are playable; IDs 5–16 stay reserved.
return {
    {
        id = 1, template = "Stage1", name = "First Alignment", available = true,
        chapter = "Celestial Ruins", difficulty = "Very Easy", mechanic = "Puzzle",
        description = "Rotate your view to connect two matching azure paths. Walk to the golden portal.",
        radius = 110, height = 30, yaw = 130, fov = 48,
        camera = { lockOrigin = true, weight = 0 },
        hint = "Align the matching golden path edges.", tutorial = "Drag the blue sphere sideways.",
        environment = { clock = 13.2, ambient = Color3.fromRGB(155, 161, 172), density = 0.16 },
        puzzle = {
            kind = "Alignment", observation = "ObservationZone", route = "AlignmentRoute",
            pairs = { { "NearLeft", "FarLeft" }, { "NearRight", "FarRight" } },
            tolerance = 0.085, feedback = "Paths aligned. Walk to the portal.",
        },
        -- Ordered TOP support is evidence, never a restriction on sphere orientation.
        crossing = { entry = "CrossingEntry", exit = "CrossingExit", goalSurface = "ExitTerrace" },
    },
    {
        id = 2, template = "Stage2", name = "The Rising Path", available = true,
        chapter = "Celestial Ruins", difficulty = "Very Easy", mechanic = "Gravity",
        description = "Follow the azure path. Rotate vertically to make the wall your floor.",
        radius = 100, height = 35, yaw = -90, fov = 52,
        camera = { lockOrigin = true, weight = 0.25, panLimit = 12 },
        hint = "The azure path continues up the wall.",
        tutorial = "Walk to the wall, then drag the sphere vertically and release.",
        environment = { clock = 13.2, ambient = Color3.fromRGB(155, 161, 172), density = 0.16 },
    },
    {
        id = 3, template = "Stage3", name = "The Celestial Ring", available = true,
        chapter = "Celestial Ruins", difficulty = "Very Easy", mechanic = "Gravity",
        description = "Roll your view to land on the right inner surface. Walk to the golden portal.",
        radius = 112, height = 12, yaw = 90, fov = 50,
        camera = { lockOrigin = true, weight = 0.18, panLimit = 8 },
        hint = "The azure path wraps around all four inner surfaces.",
        tutorial = "Rotate the sphere circularly, release onto the right surface, then walk to the portal.",
        environment = { clock = 13.2, ambient = Color3.fromRGB(155, 161, 172), density = 0.16 },
    },
    {
        id = 4, template = "Stage4", name = "The Broken Aqueduct", available = true,
        chapter = "Celestial Ruins", difficulty = "Easy", mechanic = "Gravity",
        description = "Realign the broken aqueduct, cross to the tower, and follow its azure wall to the portal.",
        radius = 155, height = 28, yaw = 67, fov = 58,
        camera = { lockOrigin = true, weight = 0 },
        hint = "Matching gold diamonds continue along the azure aqueduct and up the tower.", optionalHint = true,
        opticalBridges = {
            { kind = "Alignment", route = "AqueductRoute", tolerance = 0.055,
                pairs = {
                    { "Near1Left", "Far1Left" }, { "Near1Right", "Far1Right" },
                    { "Near2Left", "Far2Left" }, { "Near2Right", "Far2Right" },
                    { "Near3Left", "Far3Left" }, { "Near3Right", "Far3Right" },
                },
            },
        },
        environment = { clock = 13.2, ambient = Color3.fromRGB(155, 161, 172), density = 0.16 },
    },
    {
        id = 5, template = "Stage5", name = "The Sealed Observatory", available = true,
        chapter = "Celestial Ruins", difficulty = "Medium", mechanic = "Gravity",
        description = "Align the azure fragments, find the recessed entrance and follow the turning passage to the central portal.",
        radius = 155, height = 28, yaw = 67, fov = 62,
        camera = { lockOrigin = true, weight = 0, zones = {
            { name = "ObservatoryInterior", mode = "Follow", reference = "StartTerrace",
                frame = CFrame.new(0,30,116), size = Vector3.new(76,34,76),
                arm = Vector3.new(0,8,-10), enterInset = 1, exitPadding = 3, dwell = .18 },
        } },
        hint = "Matching golden edges lead to an azure wall and a recessed passage.", optionalHint = true,
        opticalBridges = {
            { kind = "Alignment", route = "ApproachRoute", tolerance = 0.04,
                pairs = {
                    { "Near1Left", "Far1Left" }, { "Near1Right", "Far1Right" },
                    { "Near2Left", "Far2Left" }, { "Near2Right", "Far2Right" },
                },
            },
        },
        environment = { clock = 13.2, ambient = Color3.fromRGB(155,161,172), density = 0.16 },
    },
}
