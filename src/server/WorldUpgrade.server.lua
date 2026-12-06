-- Restaurant Life: world polish pack
-- Safe to run alongside RestaurantMain. All generated objects live in this folder.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local world = Workspace:WaitForChild("RestaurantWorld", 30)
if not world then warn("RestaurantWorld was not created; WorldUpgrade skipped."); return end

local old = world:FindFirstChild("WorldUpgrade")
if old then old:Destroy() end
local decor = Instance.new("Folder")
decor.Name = "WorldUpgrade"
decor.Parent = world

local function part(name, size, cf, color, material, parent, transparency)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Transparency = transparency or 0
    p.Parent = parent or decor
    return p
end

local function model(name)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = decor
    return m
end

local function labelOn(partObject, face, text, color, textColor, size)
    local gui = Instance.new("SurfaceGui")
    gui.Face = face
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 45
    gui.Parent = partObject
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = textColor or Color3.fromRGB(255, 248, 230)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBlack
    label.Parent = gui
    return gui
end

-- Lighting: warm cafe atmosphere without relying on external assets.
Lighting.ClockTime = 16.4
Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(125, 116, 105)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 155, 164)
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 0.45
local atmosphere = Lighting:FindFirstChild("RestaurantAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "RestaurantAtmosphere"
atmosphere.Density = 0.22
atmosphere.Offset = 0.15
atmosphere.Color = Color3.fromRGB(221, 211, 194)
atmosphere.Decay = Color3.fromRGB(112, 124, 145)
atmosphere.Glare = 0.12
atmosphere.Haze = 0.8
atmosphere.Parent = Lighting

-- Ceiling and warm ceiling lights.
part("Ceiling", Vector3.new(72, 1, 58), CFrame.new(0, 18.5, 0), Color3.fromRGB(237, 228, 211), Enum.Material.SmoothPlastic)
for _, x in ipairs({-24, -8, 8, 24}) do
    for _, z in ipairs({-18, 0, 18}) do
        local lamp = part("CeilingLamp", Vector3.new(5, 0.25, 2), CFrame.new(x, 17.85, z), Color3.fromRGB(255, 230, 178), Enum.Material.Neon)
        local light = Instance.new("PointLight")
        light.Color = Color3.fromRGB(255, 220, 170)
        light.Brightness = 0.8
        light.Range = 19
        light.Parent = lamp
    end
end

-- Front facade, entrance frame and cafe sign.
part("FacadeHeader", Vector3.new(72, 3, 2), CFrame.new(0, 16.2, 29), Color3.fromRGB(104, 75, 62), Enum.Material.Wood)
part("FacadeLeftPillar", Vector3.new(2, 16, 2), CFrame.new(-35, 8, 29), Color3.fromRGB(104, 75, 62), Enum.Material.Wood)
part("FacadeRightPillar", Vector3.new(2, 16, 2), CFrame.new(35, 8, 29), Color3.fromRGB(104, 75, 62), Enum.Material.Wood)
local sign = part("RestaurantSign", Vector3.new(25, 4, 0.6), CFrame.new(0, 14.5, 30.2), Color3.fromRGB(48, 62, 53), Enum.Material.Wood)
labelOn(sign, Enum.NormalId.Front, "RESTAURANT LIFE  •  OPEN", Color3.fromRGB(48, 62, 53), Color3.fromRGB(255, 235, 190))
local awning = part("FrontAwning", Vector3.new(42, 0.6, 5), CFrame.new(0, 12.5, 32), Color3.fromRGB(177, 105, 86), Enum.Material.Fabric)
for x = -20, 20, 4 do
    part("AwningStripe", Vector3.new(2, 0.08, 5), CFrame.new(x, 12.84, 32), Color3.fromRGB(244, 224, 194), Enum.Material.Fabric)
end
-- Large front windows and glass entry panels.
for _, x in ipairs({-25, -16, 16, 25}) do
    local glass = part("FrontWindow", Vector3.new(7, 8, 0.25), CFrame.new(x, 6.5, 28.7), Color3.fromRGB(167, 205, 211), Enum.Material.Glass, decor, 0.42)
    glass.CanCollide = false
    part("WindowSill", Vector3.new(7.5, 0.35, 0.7), CFrame.new(x, 2.3, 29), Color3.fromRGB(105, 77, 62), Enum.Material.Wood)
end
for _, x in ipairs({-3.1, 3.1}) do
    local door = part("GlassDoor", Vector3.new(3, 8, 0.25), CFrame.new(x, 6.5, 28.8), Color3.fromRGB(167, 205, 211), Enum.Material.Glass, decor, 0.48)
    door.CanCollide = false
    part("DoorHandle", Vector3.new(0.12, 1.4, 0.18), CFrame.new(x + (x < 0 and 1 or -1), 6.2, 28.55), Color3.fromRGB(210, 178, 112), Enum.Material.Metal)
end

-- Kitchen equipment: ovens, fridge, shelves, sink and preparation details.
part("OvenBody", Vector3.new(5, 4, 3), CFrame.new(-27, 2.5, -12), Color3.fromRGB(65, 70, 76), Enum.Material.Metal)
part("OvenDoor", Vector3.new(4.2, 2.2, 0.15), CFrame.new(-27, 2.1, -10.42), Color3.fromRGB(37, 43, 48), Enum.Material.Metal)
part("OvenWindow", Vector3.new(3.2, 1.25, 0.08), CFrame.new(-27, 2.15, -10.31), Color3.fromRGB(100, 147, 155), Enum.Material.Glass)
part("Fridge", Vector3.new(4, 8, 4), CFrame.new(-31, 4.5, -22), Color3.fromRGB(191, 199, 201), Enum.Material.Metal)
part("FridgeHandle", Vector3.new(0.18, 3, 0.18), CFrame.new(-29.1, 4.5, -19.9), Color3.fromRGB(75, 82, 86), Enum.Material.Metal)
part("PrepShelf", Vector3.new(13, 0.5, 2), CFrame.new(-18, 5, -13), Color3.fromRGB(103, 76, 59), Enum.Material.Wood)
for x = -23, -13, 5 do
    part("ShelfBracket", Vector3.new(0.35, 2, 0.35), CFrame.new(x, 4, -13.7), Color3.fromRGB(74, 78, 82), Enum.Material.Metal)
end
part("Sink", Vector3.new(4, 0.45, 3), CFrame.new(-7, 3.2, -10), Color3.fromRGB(174, 187, 190), Enum.Material.Metal)
part("SinkBasin", Vector3.new(2.5, 0.15, 1.7), CFrame.new(-7, 3.48, -10), Color3.fromRGB(85, 101, 108), Enum.Material.Metal)
part("Faucet", Vector3.new(0.25, 1.5, 0.25), CFrame.new(-7, 4.1, -11.2), Color3.fromRGB(190, 198, 198), Enum.Material.Metal)
part("MenuBoard", Vector3.new(13, 5, 0.35), CFrame.new(13, 11, -28.2), Color3.fromRGB(42, 49, 44), Enum.Material.Slate)
labelOn(decor.MenuBoard, Enum.NormalId.Front, "TODAY'S MENU\nPIZZA  •  PASTA  •  SUSHI\nRAMEN  •  TACOS  •  BURGERS", Color3.fromRGB(42, 49, 44), Color3.fromRGB(255, 238, 205))
for i = 1, 4 do
    local jar = part("IngredientJar", Vector3.new(1.1, 1.4, 1.1), CFrame.new(-23 + i * 2.2, 5.95, -13), Color3.fromRGB(211, 184, 137), Enum.Material.Glass, decor, 0.18)
    jar.CanCollide = false
end

-- Dining details: table centrepieces, wall art, plants and booth seating.
for _, pos in ipairs({Vector3.new(15, 3.55, 7), Vector3.new(15, 3.55, -7), Vector3.new(0, 3.55, 10), Vector3.new(0, 3.55, 21)}) do
    local vase = part("TableVase", Vector3.new(0.7, 1.1, 0.7), CFrame.new(pos), Color3.fromRGB(206, 166, 128), Enum.Material.Ceramic)
    local flower = part("Flower", Vector3.new(0.35, 0.35, 0.35), CFrame.new(pos + Vector3.new(0, 0.7, 0)), Color3.fromRGB(216, 128, 145), Enum.Material.Neon)
    flower.Shape = Enum.PartType.Ball
    vase.CanCollide = false
    flower.CanCollide = false
end
for _, x in ipairs({-28, 28}) do
    local frame = part("WallArtFrame", Vector3.new(0.35, 5, 7), CFrame.new(x, 9, 0), Color3.fromRGB(104, 76, 61), Enum.Material.Wood)
    local canvas = part("WallArtCanvas", Vector3.new(0.12, 4.3, 6.3), CFrame.new(x + (x < 0 and 0.22 or -0.22), 9, 0), Color3.fromRGB(189, 157, 121), Enum.Material.Fabric)
    canvas.CanCollide = false
end
local function indoorPlant(x, z)
    local pot = part("IndoorPlanter", Vector3.new(2.2, 1.5, 2.2), CFrame.new(x, 1.25, z), Color3.fromRGB(160, 105, 79), Enum.Material.Ceramic)
    local stem = part("PlantStem", Vector3.new(0.35, 3, 0.35), CFrame.new(x, 3.4, z), Color3.fromRGB(82, 117, 75), Enum.Material.Wood)
    for i = 1, 5 do
        local leaf = part("PlantLeaf", Vector3.new(0.45, 2.2, 0.8), CFrame.new(x + math.cos(i * 1.25) * 0.7, 3.8, z + math.sin(i * 1.25) * 0.7) * CFrame.Angles(0, i, math.rad(25)), Color3.fromRGB(83, 137, 83), Enum.Material.Grass)
        leaf.CanCollide = false
    end
    pot.CanCollide = false
    stem.CanCollide = false
end
indoorPlant(-32, 23)
indoorPlant(32, 23)
indoorPlant(31, -23)

-- Outdoor plaza, walkway, road, parking bays and street furniture.
part("FrontPlaza", Vector3.new(88, 0.5, 31), CFrame.new(0, -0.35, 47), Color3.fromRGB(179, 174, 160), Enum.Material.Concrete)
part("Walkway", Vector3.new(18, 0.18, 25), CFrame.new(0, -0.02, 48), Color3.fromRGB(211, 202, 184), Enum.Material.Cobblestone)
part("Road", Vector3.new(110, 0.5, 15), CFrame.new(0, -0.35, 70), Color3.fromRGB(54, 59, 64), Enum.Material.Asphalt)
part("RoadLine", Vector3.new(100, 0.08, 0.3), CFrame.new(0, -0.05, 70), Color3.fromRGB(236, 221, 172), Enum.Material.Neon)
for _, x in ipairs({-32, -10, 10, 32}) do
    part("ParkingBayLine", Vector3.new(0.22, 0.08, 12), CFrame.new(x, -0.04, 55), Color3.fromRGB(238, 232, 214), Enum.Material.Concrete)
end
local function streetLamp(x, z)
    local pole = part("StreetLampPole", Vector3.new(0.45, 11, 0.45), CFrame.new(x, 5.3, z), Color3.fromRGB(55, 61, 59), Enum.Material.Metal)
    local arm = part("StreetLampArm", Vector3.new(2.5, 0.3, 0.3), CFrame.new(x + 1, 10.5, z), Color3.fromRGB(55, 61, 59), Enum.Material.Metal)
    local bulb = part("StreetLampBulb", Vector3.new(1.5, 0.35, 1), CFrame.new(x + 2, 10.2, z), Color3.fromRGB(255, 224, 167), Enum.Material.Neon)
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 220, 168)
    light.Brightness = 1.2
    light.Range = 24
    light.Parent = bulb
end
streetLamp(-43, 45)
streetLamp(43, 45)
local function tree(x, z, scale)
    local trunk = part("TreeTrunk", Vector3.new(1.3, 7 * scale, 1.3), CFrame.new(x, 3.5 * scale, z), Color3.fromRGB(111, 81, 60), Enum.Material.Wood)
    local crown = part("TreeCanopy", Vector3.new(6 * scale, 6 * scale, 6 * scale), CFrame.new(x, 8 * scale, z), Color3.fromRGB(91, 135, 83), Enum.Material.Grass)
    crown.Shape = Enum.PartType.Ball
    local crown2 = part("TreeCanopySmall", Vector3.new(4 * scale, 4 * scale, 4 * scale), CFrame.new(x + 2 * scale, 7 * scale, z + 1 * scale), Color3.fromRGB(110, 153, 94), Enum.Material.Grass)
    crown2.Shape = Enum.PartType.Ball
    trunk.CanCollide = false
    crown.CanCollide = false
    crown2.CanCollide = false
end
tree(-48, 37, 1)
tree(48, 37, 1)
tree(-48, 65, 0.85)
tree(48, 65, 0.85)
local function bench(x, z)
    part("BenchSeat", Vector3.new(7, 0.45, 1.8), CFrame.new(x, 1.5, z), Color3.fromRGB(121, 82, 61), Enum.Material.Wood)
    part("BenchBack", Vector3.new(7, 2.2, 0.4), CFrame.new(x, 2.7, z - 0.7), Color3.fromRGB(121, 82, 61), Enum.Material.Wood)
    for _, dx in ipairs({-2.7, 2.7}) do
        part("BenchLeg", Vector3.new(0.4, 1.4, 0.4), CFrame.new(x + dx, 0.8, z), Color3.fromRGB(62, 67, 65), Enum.Material.Metal)
    end
end
bench(-24, 43)
bench(24, 43)

-- Ambient sound is intentionally not inserted; no external asset IDs are assumed.
print("Restaurant Life world polish loaded.")
