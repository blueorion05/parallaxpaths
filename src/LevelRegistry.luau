-- PP-TUTORIAL-001. ID 4 is a temporary welcome island; IDs 5–16 stay reserved.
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
        id = 4, template = "Stage4", name = "Welcome Island", available = true,
        placeholder = true, chapter = "Celestial Ruins", difficulty = "Welcome", mechanic = "Walk",
        description = "A peaceful place to learn the menus. More puzzles are coming soon.",
        radius = 70, height = 30, yaw = 65, fov = 52,
        camera = { lockOrigin = true, weight = 0.25, panLimit = 10 },
        hint = "Hints for this island are coming later.", optionalHint = true,
        environment = { clock = 13.2, ambient = Color3.fromRGB(155, 161, 172), density = 0.16 },
    },
}
