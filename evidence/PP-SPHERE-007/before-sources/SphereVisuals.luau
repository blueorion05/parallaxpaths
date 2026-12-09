-- Cosmetic data only. No input dimensions, physics, remotes or entitlement decisions.
-- Optional approved bake mappings: bodyMeshUri, orbitMeshUri, bodyTextureUri,
-- orbitTextureUri and bodyMaterial. Leave nil until asset ownership/loading is verified.
local function rgb(r,g,b)return Color3.fromRGB(r,g,b)end
local gold,mint,ice=rgb(255,200,65),rgb(163,255,166),rgb(154,240,255)
local defs={
    StarterBlue={base=rgb(13,92,235),bottom=rgb(5,30,151),orbit=rgb(95,220,255),effect="twinkle"},
    Amber={base=rgb(255,171,15),bottom=rgb(163,66,2),orbit=gold,pattern="amber",facets=true,ornament="star",effect="glint"},
    Jade={base=rgb(25,187,78),bottom=rgb(0,90,56),orbit=mint,pattern="jade",facets=true,motif="leaf",ornament="diamond",effect="leaf"},
    Frostbite={base=rgb(38,172,255),bottom=rgb(20,84,210),orbit=ice,pattern="ice",facets=true,motif="snowflake",ornament="diamond",effect="snow"},
    Magma={base=rgb(76,31,37),bottom=rgb(35,21,30),orbit=rgb(255,139,12),pattern="magma",ornament="hex",effect="ember"},
    TwinOrbit={base=rgb(83,44,205),bottom=rgb(15,30,132),orbit=rgb(92,229,255),orbit2=rgb(255,144,242),ornament="diamond",effect="paired"},
    Aurora={base=rgb(104,39,214),bottom=rgb(25,32,146),orbit=rgb(188,177,255),pattern="aurora",ornament="diamond",effect="aurora"},
    OceanHeart={base=rgb(0,166,205),bottom=rgb(0,67,112),orbit=rgb(110,242,255),pattern="water",motif="heart",wave=true,effect="bubble"},
    RoyalAmethyst={base=rgb(193,35,255),bottom=rgb(87,9,181),orbit=gold,pattern="amethyst",motif="royalFiligree",ornament="diamond",effect="glint",benchmark="Royal"},
    CelestialRoyal={base=rgb(50,30,145),bottom=rgb(12,21,98),orbit=gold,pattern="cosmic",motif="comet",ornament="star",effect="starlight"},
    RoyalBlossom={base=rgb(255,100,176),bottom=rgb(167,30,105),orbit=gold,pattern="rose",motif="tiara",ornament="diamond",effect="petal"},
    ImperialPearl={base=rgb(255,238,223),bottom=rgb(174,123,234),orbit=gold,pattern="pearl",motif="filigree",ornament="diamond",effect="pearl"},
    CyberCore={base=rgb(24,44,70),bottom=rgb(9,18,39),orbit=rgb(37,227,255),pattern="circuit",motif="core",ornament="hex",effect="energy"},
    Prismatic={base=rgb(251,124,255),bottom=rgb(85,158,255),orbit=rgb(216,208,255),pattern="prism",facets=true,ornament="diamond",effect="rainbow"},
    Mastermind={base=rgb(116,20,189),bottom=rgb(32,9,87),orbit=rgb(228,164,255),pattern="cosmic",motif="mind",ornament="star",effect="constellation"},
    Singularity={base=rgb(28,18,77),bottom=rgb(8,8,28),orbit=rgb(183,154,255),pattern="cosmic",motif="vortex",ornament="hole",effect="vortex"},
    Sakura={base=rgb(255,172,126),bottom=rgb(232,67,132),orbit=rgb(255,212,168),pattern="sakura",motif="flower",ornament="flower",effect="petal"},
    CandyPop={base=rgb(255,124,200),bottom=rgb(137,191,255),orbit=rgb(153,229,255),pattern="candy",motif="swirl",ornament="star",effect="candy"},
}
for _,v in defs do table.freeze(v)end
return table.freeze(defs)
