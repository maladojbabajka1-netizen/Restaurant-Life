-- Restaurant Life - Roblox Studio one-click installer
-- Run this whole file in Roblox Studio's Command Bar while in Edit mode.
-- No Rojo required. Re-running replaces the generated scripts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterPlayerScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")

local function replace(parent, className, name, source)
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    local obj = Instance.new(className)
    obj.Name = name
    obj.Source = source
    obj.Parent = parent
    return obj
end

local shared = ReplicatedStorage:FindFirstChild("Shared") or Instance.new("Folder")
shared.Name = "Shared"
shared.Parent = ReplicatedStorage

replace(shared, "ModuleScript", "GameConfig", [==[
local Config = {}
Config.StartingCash = 750
Config.CustomerInterval = 14
Config.MaxCustomers = 8
Config.Menu = {
 {id="pizza",name="Margherita Pizza",culture="Italian",price=18,color=Color3.fromRGB(221,130,64)},
 {id="pasta",name="Creamy Alfredo",culture="Italian",price=21,color=Color3.fromRGB(244,216,151)},
 {id="sushi",name="Salmon Sushi Set",culture="Japanese",price=26,color=Color3.fromRGB(245,153,143)},
 {id="ramen",name="Tonkotsu Ramen",culture="Japanese",price=24,color=Color3.fromRGB(238,187,94)},
 {id="tteokbokki",name="Tteokbokki",culture="Korean",price=19,color=Color3.fromRGB(205,79,64)},
 {id="bibimbap",name="Bibimbap Bowl",culture="Korean",price=23,color=Color3.fromRGB(116,159,92)},
 {id="burger",name="Classic Burger",culture="American",price=17,color=Color3.fromRGB(190,119,65)},
 {id="taco",name="Street Tacos",culture="Mexican",price=18,color=Color3.fromRGB(225,180,85)},
 {id="curry",name="Butter Chicken",culture="Indian",price=22,color=Color3.fromRGB(206,117,52)},
 {id="croissant",name="French Croissant",culture="French",price=12,color=Color3.fromRGB(205,145,75)}
}
Config.CustomerTypes = {
 {name="Local",multiplier=1,color=Color3.fromRGB(115,164,133)},
 {name="Party",multiplier=1.5,color=Color3.fromRGB(225,150,190)},
 {name="VIP",multiplier=2.4,color=Color3.fromRGB(224,185,92)},
 {name="Celebrity",multiplier=2.8,color=Color3.fromRGB(163,145,219)},
 {name="Superhero",multiplier=2,color=Color3.fromRGB(105,157,220)},
 {name="K-pop Idol",multiplier=2.5,color=Color3.fromRGB(232,153,192)}
}
Config.FirstNames={"Ava","Noah","Mina","Leo","Sofia","Kai","Amara","Theo","Yuna","Mateo","Iris","Jin","Luca","Zara","Elliot","Hana","Milo","Nari"}
Config.LastNames={"Bennett","Kim","Rossi","Chen","Patel","Martin","Rivera","Park","Okafor","Sato","Silva","Moreau"}
Config.AgeGroups={"Child","Teen","Adult","Senior"}
Config.ButtonStyles={
 {name="Vanilla",color=Color3.fromRGB(244,226,194)},
 {name="Sage",color=Color3.fromRGB(177,198,169)},
 {name="Rose",color=Color3.fromRGB(224,173,174)},
 {name="Lavender",color=Color3.fromRGB(194,180,221)},
 {name="Midnight",color=Color3.fromRGB(63,69,84)}
}
Config.ExteriorStyles={
 {name="Garden",color=Color3.fromRGB(125,159,117)},
 {name="Rose Cafe",color=Color3.fromRGB(211,157,164)},
 {name="Coastal",color=Color3.fromRGB(125,174,190)},
 {name="Classic",color=Color3.fromRGB(176,139,103)}
}
return Config
]==])
replace(ServerScriptService, "Script", "RestaurantMain", [==[
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local Config=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local remotes=Instance.new("Folder")
remotes.Name="RestaurantRemotes"
remotes.Parent=ReplicatedStorage
local function makeRemote(name)
 local event=Instance.new("RemoteEvent")
 event.Name=name
 event.Parent=remotes
 return event
end
local OrderEvent=makeRemote("Order")
local NotifyEvent=makeRemote("Notify")
local CustomizeEvent=makeRemote("Customize")
local StateEvent=makeRemote("State")

local world=Instance.new("Folder")
world.Name="RestaurantWorld"
world.Parent=workspace
local customers=Instance.new("Folder")
customers.Name="Customers"
customers.Parent=world

local function part(parent,name,size,cf,color,material)
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent
 return p
end
part(world,"Floor",Vector3.new(72,1,58),CFrame.new(0,0,0),Color3.fromRGB(231,220,202),Enum.Material.WoodPlanks)
part(world,"BackWall",Vector3.new(72,18,1),CFrame.new(0,9,-29),Color3.fromRGB(244,235,219))
part(world,"LeftWall",Vector3.new(1,18,58),CFrame.new(-36,9,0),Color3.fromRGB(244,235,219))
part(world,"RightWall",Vector3.new(1,18,58),CFrame.new(36,9,0),Color3.fromRGB(244,235,219))
part(world,"Counter",Vector3.new(20,3,3),CFrame.new(0,2,-17),Color3.fromRGB(122,85,65),Enum.Material.Wood)
part(world,"CounterTop",Vector3.new(21,.35,3.4),CFrame.new(0,3.65,-17),Color3.fromRGB(239,222,194),Enum.Material.Marble)
part(world,"KitchenIsland",Vector3.new(16,2,5),CFrame.new(-18,1.5,-8),Color3.fromRGB(89,94,99),Enum.Material.Metal)
part(world,"KitchenTop",Vector3.new(16.5,.3,5.5),CFrame.new(-18,2.65,-8),Color3.fromRGB(211,207,197),Enum.Material.Marble)
local function makeTable(x,z)
 local m=Instance.new("Model");m.Name="DiningTable";m.Parent=world
 part(m,"TableTop",Vector3.new(6,.5,5),CFrame.new(x,3,z),Color3.fromRGB(153,111,83),Enum.Material.Wood)
 part(m,"TableLeg",Vector3.new(.6,2.5,.6),CFrame.new(x,1.5,z),Color3.fromRGB(92,75,65),Enum.Material.Wood)
 for _,dx in ipairs({-4,4}) do
  local seat=Instance.new("Seat")
  seat.Name="CustomerSeat";seat.Size=Vector3.new(2,.5,2);seat.CFrame=CFrame.new(x+dx,1.8,z)
  seat.Anchored=true;seat.Color=Color3.fromRGB(190,151,129);seat.Material=Enum.Material.Fabric;seat.Parent=m
  part(m,"ChairBack",Vector3.new(2,2,.4),CFrame.new(x+dx,2.8,z-1),Color3.fromRGB(190,151,129),Enum.Material.Fabric)
 end
end
makeTable(15,7);makeTable(15,-7);makeTable(0,10);makeTable(0,21)
part(world,"WelcomeMat",Vector3.new(14,.15,5),CFrame.new(0,.6,27),Color3.fromRGB(181,143,126),Enum.Material.Fabric)
local exteriorParts={}
for i=1,5 do
 local x=-27+i*13
 table.insert(exteriorParts,part(world,"Planter",Vector3.new(5,1,3),CFrame.new(x,.7,32),Color3.fromRGB(125,159,117),Enum.Material.Wood))
 table.insert(exteriorParts,part(world,"Greenery",Vector3.new(4,.4,2),CFrame.new(x,1.4,32),Color3.fromRGB(96,142,91),Enum.Material.Grass))
end

local function createFood(id,position)
 local model=Instance.new("Model");model.Name="Dish_"..id;model.Parent=world
 local plate=part(model,"CeramicPlate",Vector3.new(.25,3.2,3.2),CFrame.new(position)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(250,247,239),Enum.Material.Ceramic)
 plate.Shape=Enum.PartType.Cylinder
 local function food(name,size,offset,color,shape)
  local p=part(model,name,size,CFrame.new(position+offset),color)
  p.Shape=shape or Enum.PartType.Ball
  return p
 end
 if id=="pizza" then
  food("Crust",Vector3.new(.3,2.4,2.4),Vector3.new(0,.35,0),Color3.fromRGB(218,157,75),Enum.PartType.Cylinder)
  for i=1,6 do local a=math.pi*2*i/6;food("Tomato",Vector3.new(.18,.4,.4),Vector3.new(.24,.45*math.cos(a),.45*math.sin(a)),Color3.fromRGB(190,65,53)) end
 elseif id=="sushi" then
  for i=1,5 do food("Rice",Vector3.new(.65,.35,.65),Vector3.new(0,.45,-1.05+i*.42),Color3.fromRGB(250,247,232));food("Salmon",Vector3.new(.35,.18,.7),Vector3.new(.15,.68,-1.05+i*.42),Color3.fromRGB(235,130,119)) end
 elseif id=="ramen" then
  local bowl=food("Bowl",Vector3.new(1.2,2.4,2.4),Vector3.new(0,.65,0),Color3.fromRGB(237,231,215),Enum.PartType.Cylinder)
  bowl.CFrame=bowl.CFrame*CFrame.Angles(0,0,math.rad(90))
  food("Broth",Vector3.new(.12,1.9,1.9),Vector3.new(0,1.2,0),Color3.fromRGB(222,164,86),Enum.PartType.Cylinder)
  for i=1,4 do food("Noodles",Vector3.new(.12,.5,.5),Vector3.new(0,1.35,(i-2.5)*.35),Color3.fromRGB(246,211,130)) end
  food("Egg",Vector3.new(.2,.5,.5),Vector3.new(.45,1.45,.2),Color3.fromRGB(248,225,163))
 elseif id=="burger" then
  food("BottomBun",Vector3.new(.55,1.8,1.8),Vector3.new(0,.55,0),Color3.fromRGB(202,139,72),Enum.PartType.Cylinder)
  food("Patty",Vector3.new(.35,1.65,1.65),Vector3.new(0,.95,0),Color3.fromRGB(105,62,43),Enum.PartType.Cylinder)
  food("Lettuce",Vector3.new(.15,1.8,1.8),Vector3.new(0,1.2,0),Color3.fromRGB(106,157,83),Enum.PartType.Cylinder)
  food("TopBun",Vector3.new(.7,1.8,1.8),Vector3.new(0,1.55,0),Color3.fromRGB(221,163,91),Enum.PartType.Cylinder)
 elseif id=="taco" then
  food("TacoShell",Vector3.new(.6,1.9,1.1),Vector3.new(0,.65,0),Color3.fromRGB(228,185,95),Enum.PartType.Wedge)
  food("Filling",Vector3.new(.35,1.2,.65),Vector3.new(0,.9,0),Color3.fromRGB(115,143,76))
 elseif id=="croissant" then
  food("Pastry",Vector3.new(.65,1.8,.8),Vector3.new(0,.65,0),Color3.fromRGB(209,146,70))
 else
  food("Main",Vector3.new(.65,1.8,1.8),Vector3.new(0,.65,0),Color3.fromRGB(217,171,106),Enum.PartType.Cylinder)
  food("Garnish",Vector3.new(.2,.55,.55),Vector3.new(.2,1.1,.2),Color3.fromRGB(102,151,79))
 end
 return model
end

local function cookAnimation(dishId)
 local pan=part(world,"Pan",Vector3.new(.35,4,3),CFrame.new(-18,4,-8),Color3.fromRGB(70,75,82),Enum.Material.Metal)
 pan.Shape=Enum.PartType.Cylinder
 local ingredient=part(world,"Ingredient",Vector3.new(1.1,.5,1.1),CFrame.new(-18,4.5,-8),Color3.fromRGB(222,157,89))
 local start=ingredient.Position
 local up=TweenService:Create(ingredient,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=start+Vector3.new(0,4,0)})
 local down=TweenService:Create(ingredient,TweenInfo.new(.45,Enum.EasingStyle.Bounce,Enum.EasingDirection.In),{Position=start})
 up:Play();up.Completed:Wait();down:Play();down.Completed:Wait()
 ingredient:Destroy();pan:Destroy()
 local dish=createFood(dishId,Vector3.new(-18,3.2,-8))
 task.delay(5,function() if dish.Parent then dish:Destroy() end end)
end

local active={}
local nextCustomerId=0
local function addCustomer(player)
 if #customers:GetChildren()>=Config.MaxCustomers then return end
 local kind=Config.CustomerTypes[math.random(1,#Config.CustomerTypes)]
 local first=Config.FirstNames[math.random(1,#Config.FirstNames)]
 local last=Config.LastNames[math.random(1,#Config.LastNames)]
 local age=Config.AgeGroups[math.random(1,#Config.AgeGroups)]
 local model
 local ok,result=pcall(function()
  return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)
 end)
 if not ok then return end
 model=result;model.Name=first.." "..last;model.Parent=customers
 model:PivotTo(CFrame.new(math.random(-12,12),3,27))
 local humanoid=model:FindFirstChildOfClass("Humanoid")
 if humanoid then humanoid.WalkSpeed=10 end
 local head=model:FindFirstChild("Head")
 if head then
  local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(180,55);tag.StudsOffset=Vector3.new(0,3,0);tag.AlwaysOnTop=true;tag.Parent=head
  local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundColor3=kind.color;text.TextColor3=Color3.fromRGB(48,42,42);text.TextScaled=true;text.Font=Enum.Font.GothamBold;text.Text=first.." "..last.."\n"..kind.name.." • "..age;text.Parent=tag
  local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=text
 end
 local dish=Config.Menu[math.random(1,#Config.Menu)]
 nextCustomerId+=1
 local customerId=tostring(nextCustomerId)
 active[model]={id=customerId,owner=player.UserId,name=first.." "..last,age=age,kind=kind.name,dish=dish,multiplier=kind.multiplier}
 model:SetAttribute("OwnerUserId",player.UserId)
 model:SetAttribute("CustomerId",customerId)
 StateEvent:FireClient(player,"customer",{id=customerId,name=first.." "..last,age=age,kind=kind.name,dish=dish.name,culture=dish.culture,price=math.floor(dish.price*kind.multiplier)})
 task.spawn(function()
  if humanoid and model.Parent then
   local freeSeats={}
   for _,item in ipairs(world:GetDescendants()) do
    if item:IsA("Seat") and item.Name=="CustomerSeat" and not item.Occupant then table.insert(freeSeats,item) end
   end
   if #freeSeats>0 then
    local seat=freeSeats[math.random(1,#freeSeats)]
    humanoid:MoveTo(seat.Position+Vector3.new(0,0,1.5))
    local reached=humanoid.MoveToFinished:Wait()
    if reached and model.Parent and seat.Parent and not seat.Occupant then seat:Sit(humanoid) end
   end
  end
 end)
end

Players.PlayerAdded:Connect(function(player)
 local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=player
 local cash=Instance.new("IntValue");cash.Name="Cash";cash.Value=Config.StartingCash;cash.Parent=stats
 task.delay(3,function() if player.Parent then NotifyEvent:FireClient(player,"Welcome to Restaurant Life! Take an order, cook it and serve your guest.") end end)
end)

OrderEvent.OnServerEvent:Connect(function(player,action,customerId)
 if action~="serve" then return end
 local target,data
 for model,record in pairs(active) do
  if record.id==tostring(customerId) and record.owner==player.UserId and model.Parent then target=model;data=record;break end
 end
 if not data then NotifyEvent:FireClient(player,"That guest has already left.");return end
 cookAnimation(data.dish.id)
 local cash=player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
 local earned=math.floor(data.dish.price*data.multiplier)
 if cash then cash.Value+=earned end
 NotifyEvent:FireClient(player,"Served "..data.dish.name.." to "..data.name.."  •  +$"..earned)
 active[target]=nil;target:Destroy()
end)

CustomizeEvent.OnServerEvent:Connect(function(player,category,styleName)
 if category~="exterior" then return end
 for _,style in ipairs(Config.ExteriorStyles) do
  if style.name==styleName then
   player:SetAttribute("ExteriorStyle",styleName)
   for _,item in ipairs(exteriorParts) do item.Color=style.color end
   NotifyEvent:FireClient(player,"Exterior theme changed to "..styleName..".")
   break
  end
 end
end)

task.spawn(function()
 while true do
  task.wait(Config.CustomerInterval)
  for _,player in ipairs(Players:GetPlayers()) do addCustomer(player) end
 end
end)
]==])
replace(ServerScriptService, "Script", "WorldUpgrade", [==[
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

]==])
replace(ServerScriptService, "Script", "Progression", [==[
-- Restaurant Life progression: session-based XP and restaurant levels.
-- Cash, XP and levels currently reset when the server session ends.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("RestaurantRemotes", 30)
if not remotes then warn("RestaurantRemotes missing; progression skipped."); return end
local notify = remotes:WaitForChild("Notify")

local tracked = {}
local function xpNeeded(level)
    return 100 + (level - 1) * 75
end

local function setup(player)
    local stats = player:WaitForChild("leaderstats", 30)
    if not stats then return end
    local cash = stats:WaitForChild("Cash", 20)
    if not cash then return end
    if stats:FindFirstChild("Level") then return end

    local level = Instance.new("IntValue")
    level.Name = "Level"
    level.Value = 1
    level.Parent = stats

    local xp = Instance.new("IntValue")
    xp.Name = "XP"
    xp.Value = 0
    xp.Parent = stats

    tracked[player] = {lastCash = cash.Value, level = level, xp = xp, busy = false}
    cash.Changed:Connect(function()
        local data = tracked[player]
        if not data or data.busy then return end
        local gained = cash.Value - data.lastCash
        data.lastCash = cash.Value
        if gained <= 0 then return end
        data.xp.Value += math.max(1, math.floor(gained / 2))

        while data.level.Value < 50 and data.xp.Value >= xpNeeded(data.level.Value) do
            data.xp.Value -= xpNeeded(data.level.Value)
            data.level.Value += 1
            local reward = 100 + data.level.Value * 50
            data.busy = true
            cash.Value += reward
            data.lastCash = cash.Value
            data.busy = false
            notify:FireClient(player, "Restaurant level " .. data.level.Value .. "! Level-up bonus: $" .. reward)
        end
    end)
end

Players.PlayerAdded:Connect(function(player) task.spawn(setup, player) end)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(setup, player) end
Players.PlayerRemoving:Connect(function(player) tracked[player] = nil end)

]==])
replace(ServerScriptService, "Script", "CustomerPatience", [==[
-- Guests will leave politely if an order is ignored for too long.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local world = workspace:WaitForChild("RestaurantWorld", 30)
if not world then return end
local customers = world:WaitForChild("Customers", 15)
local remotes = ReplicatedStorage:WaitForChild("RestaurantRemotes", 30)
if not customers or not remotes then return end
local notify = remotes:WaitForChild("Notify")
local PATIENCE_SECONDS = 150

local function trackCustomer(model)
    if not model:IsA("Model") then return end
    task.spawn(function()
        local ownerId
        for _ = 1, 30 do
            ownerId = model:GetAttribute("OwnerUserId")
            if ownerId then break end
            if model.Parent ~= customers then return end
            task.wait(0.1)
        end
        if not ownerId then return end

        local head = model:FindFirstChild("Head")
        local label
        if head then
            local tag = head:FindFirstChildOfClass("BillboardGui")
            if tag then
                local oldLabel = tag:FindFirstChildOfClass("TextLabel")
                if oldLabel then
                    tag.Size = UDim2.fromOffset(190, 72)
                    oldLabel.Size = UDim2.new(1, 0, 0, 48)
                    label = Instance.new("TextLabel")
                    label.Name = "PatienceTimer"
                    label.Size = UDim2.new(1, 0, 0, 22)
                    label.Position = UDim2.new(0, 0, 1, -22)
                    label.BackgroundColor3 = Color3.fromRGB(57, 72, 60)
                    label.BackgroundTransparency = 0.1
                    label.TextColor3 = Color3.fromRGB(255, 246, 220)
                    label.TextScaled = true
                    label.Font = Enum.Font.GothamBold
                    label.Parent = tag
                end
            end
        end

        local expiresAt = os.clock() + PATIENCE_SECONDS
        while model.Parent == customers do
            local remaining = math.max(0, math.ceil(expiresAt - os.clock()))
            if label and label.Parent then
                local original = model.Name
                local kind = model:GetAttribute("CustomerKind") or "Guest"
                label.Text = original .. "\n" .. kind .. " • " .. remaining .. "s"
            end
            if remaining <= 0 then break end
            task.wait(5)
        end
        if model.Parent == customers and os.clock() >= expiresAt then
            local player = Players:GetPlayerByUserId(ownerId)
            if player then notify:FireClient(player, "A guest left after waiting too long. Try serving orders sooner!") end
            model:Destroy()
        end
    end)
end

customers.ChildAdded:Connect(trackCustomer)
for _, model in ipairs(customers:GetChildren()) do trackCustomer(model) end

]==])
replace(StarterPlayerScripts, "LocalScript", "RestaurantUI", [==[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local remotes = ReplicatedStorage:WaitForChild("RestaurantRemotes")
local OrderEvent = remotes:WaitForChild("Order")
local NotifyEvent = remotes:WaitForChild("Notify")
local CustomizeEvent = remotes:WaitForChild("Customize")
local StateEvent = remotes:WaitForChild("State")

local gui = Instance.new("ScreenGui")
gui.Name = "RestaurantLifeUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundTransparency = 1
root.Parent = gui

local uiScale = Instance.new("UIScale")
uiScale.Parent = root
local camera = workspace.CurrentCamera
local function updateScale()
    if not camera then camera = workspace.CurrentCamera end
    if not camera then return end
    local width = camera.ViewportSize.X
    uiScale.Scale = width < 500 and 0.78 or (width < 850 and 0.88 or 1)
end
updateScale()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end

local colors = {
    ink = Color3.fromRGB(57, 48, 43),
    cream = Color3.fromRGB(250, 245, 235),
    border = Color3.fromRGB(196, 171, 145),
    green = Color3.fromRGB(77, 104, 82),
    muted = Color3.fromRGB(128, 113, 100),
}
local palette = Color3.fromRGB(244, 226, 194)
local currentCustomer = nil
local serving = false
local notify
local toastToken = 0

local function round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 14)
    corner.Parent = object
end
local function stroke(object, color)
    local outline = Instance.new("UIStroke")
    outline.Color = color or colors.border
    outline.Thickness = 1.3
    outline.Parent = object
end
local function panel(parent, name, size, position)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = colors.cream
    frame.BorderSizePixel = 0
    frame.Parent = parent
    round(frame, 18)
    stroke(frame)
    return frame
end
local function label(parent, text, size, position, fontSize, bold, color)
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = color or colors.ink
    item.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    item.TextSize = fontSize or 15
    item.TextWrapped = true
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Size = size
    item.Position = position
    item.Parent = parent
    return item
end
local function button(parent, text, size, position, callback)
    local item = Instance.new("TextButton")
    item.Name = "RestaurantButton"
    item.Text = text
    item.TextColor3 = colors.ink
    item.TextSize = 14
    item.Font = Enum.Font.GothamBold
    item.BackgroundColor3 = palette
    item.BorderSizePixel = 0
    item.AutoButtonColor = false
    item.Size = size
    item.Position = position
    item.Parent = parent
    round(item, 11)
    stroke(item)
    item.MouseEnter:Connect(function()
        TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = palette:Lerp(Color3.new(1, 1, 1), 0.2)}):Play()
    end)
    item.MouseLeave:Connect(function()
        TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = palette}):Play()
    end)
    item.MouseButton1Click:Connect(callback)
    return item
end

-- Main status card.
local top = panel(root, "StatusPanel", UDim2.fromOffset(300, 112), UDim2.fromOffset(16, 16))
label(top, "🍽  RESTAURANT LIFE", UDim2.new(1, -24, 0, 27), UDim2.fromOffset(13, 9), 19, true)
local cashLabel = label(top, "CASH   $750", UDim2.new(0.55, -12, 0, 24), UDim2.fromOffset(14, 43), 16, true, colors.green)
local levelLabel = label(top, "LEVEL  1", UDim2.new(0.45, -12, 0, 24), UDim2.new(0.55, 0, 0, 43), 15, true)
local xpBack = Instance.new("Frame")
xpBack.Size = UDim2.new(1, -28, 0, 10)
xpBack.Position = UDim2.fromOffset(14, 78)
xpBack.BackgroundColor3 = Color3.fromRGB(225, 216, 203)
xpBack.BorderSizePixel = 0
xpBack.Parent = top
round(xpBack, 6)
local xpFill = Instance.new("Frame")
xpFill.Size = UDim2.fromScale(0, 1)
xpFill.BackgroundColor3 = colors.green
xpFill.BorderSizePixel = 0
xpFill.Parent = xpBack
round(xpFill, 6)
local xpLabel = label(top, "0 / 100 XP", UDim2.new(1, -28, 0, 16), UDim2.fromOffset(14, 91), 11, false, colors.muted)

-- Current guest and serving action.
local orderPanel = panel(root, "OrderPanel", UDim2.fromOffset(320, 220), UDim2.new(0, 16, 1, -236))
label(orderPanel, "YOUR CURRENT GUEST", UDim2.new(1, -28, 0, 25), UDim2.fromOffset(14, 10), 15, true)
local orderLabel = label(orderPanel, "Waiting for your first customer...", UDim2.new(1, -28, 0, 115), UDim2.fromOffset(14, 42), 14, false)
orderLabel.TextYAlignment = Enum.TextYAlignment.Top
local serveButton
serveButton = button(orderPanel, "COOK & SERVE", UDim2.new(1, -28, 0, 42), UDim2.new(0, 14, 1, -55), function()
    if serving then return end
    if not currentCustomer then
        if notify then notify("No active order yet — wait for a guest!") end
        return
    end
    serving = true
    serveButton.Text = "COOKING..."
    serveButton.BackgroundColor3 = Color3.fromRGB(221, 211, 194)
    OrderEvent:FireServer("serve", currentCustomer)
    currentCustomer = nil
    orderLabel.Text = "Your chef is preparing the order..."
end)

-- Settings are collapsed by default, keeping the screen clear.
local settings\nlocal settingsToggle = button(root, "⚙  CUSTOMIZE", UDim2.fromOffset(145, 42), UDim2.new(1, -161, 0, 16), function()
    settings.Visible = not settings.Visible
end)
settings = panel(root, "SettingsPanel", UDim2.fromOffset(282, 286), UDim2.new(1, -298, 0, 66))
settings.Visible = false
label(settings, "RESTAURANT CUSTOMIZATION", UDim2.new(1, -20, 0, 25), UDim2.fromOffset(12, 10), 14, true)
label(settings, "Exterior theme", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 43), 13, false, colors.muted)
for i, style in ipairs(Config.ExteriorStyles) do
    local x = 12 + ((i - 1) % 2) * 132
    local y = 68 + math.floor((i - 1) / 2) * 42
    local b = button(settings, style.name, UDim2.fromOffset(122, 34), UDim2.fromOffset(x, y), function()
        CustomizeEvent:FireServer("exterior", style.name)
    end)
    b.BackgroundColor3 = style.color
end
label(settings, "Button wardrobe", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 157), 13, false, colors.muted)
for i, style in ipairs(Config.ButtonStyles) do
    local x = 12 + ((i - 1) % 3) * 86
    local y = 183 + math.floor((i - 1) / 3) * 40
    local b = button(settings, style.name, UDim2.fromOffset(78, 32), UDim2.fromOffset(x, y), function()
        palette = style.color
        for _, item in ipairs(root:GetDescendants()) do
            if item:IsA("TextButton") then item.BackgroundColor3 = palette end
        end
        b.BackgroundColor3 = style.color
    end)
    b.BackgroundColor3 = style.color
end

local toast = Instance.new("TextLabel")
toast.Size = UDim2.new(0, 390, 0, 46)
toast.Position = UDim2.new(0.5, -195, 0, 18)
toast.BackgroundColor3 = colors.green
toast.TextColor3 = Color3.new(1, 1, 1)
toast.TextSize = 14
toast.Font = Enum.Font.GothamMedium
toast.TextWrapped = true
toast.Visible = false
toast.Parent = root
round(toast, 13)

notify = function(message)
    toastToken += 1
    local thisToken = toastToken
    toast.Text = tostring(message)
    toast.Visible = true
    toast.BackgroundTransparency = 0
    task.delay(3.5, function()
        if toast.Parent and toastToken == thisToken then
            TweenService:Create(toast, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
            task.delay(0.22, function()
                if toast.Parent and toastToken == thisToken then toast.Visible = false; toast.BackgroundTransparency = 0 end
            end)
        end
    end)
end

NotifyEvent.OnClientEvent:Connect(function(message)
    notify(message)
    if string.find(tostring(message), "Served ") or string.find(tostring(message), "level ") then
        serving = false
        serveButton.Text = "COOK & SERVE"
        serveButton.BackgroundColor3 = palette
    end
end)

StateEvent.OnClientEvent:Connect(function(kind, data)
    if kind == "customer" and type(data) == "table" then
        currentCustomer = data.id
        serving = false
        serveButton.Text = "COOK & SERVE"
        serveButton.BackgroundColor3 = palette
        orderLabel.Text = tostring(data.name) .. "  •  " .. tostring(data.kind)
            .. "\n" .. tostring(data.age)
            .. "\nWants: " .. tostring(data.dish) .. " (" .. tostring(data.culture) .. ")"
            .. "\nOrder value: $" .. tostring(data.price)
    end
end)

task.spawn(function()
    local stats = player:WaitForChild("leaderstats", 30)
    if not stats then return end
    local cash = stats:WaitForChild("Cash", 20)
    local level = stats:WaitForChild("Level", 20)
    local xp = stats:WaitForChild("XP", 20)
    if not cash then return end
    local function refresh()
        cashLabel.Text = "CASH   $" .. tostring(cash.Value)
        if level and xp then
            levelLabel.Text = "LEVEL  " .. tostring(level.Value)
            local needed = 100 + (level.Value - 1) * 75
            xpLabel.Text = tostring(xp.Value) .. " / " .. tostring(needed) .. " XP"
            xpFill.Size = UDim2.new(math.clamp(xp.Value / needed, 0, 1), 0, 1, 0)
        end
    end
    refresh()
    cash.Changed:Connect(refresh)
    if level then level.Changed:Connect(refresh) end
    if xp then xp.Changed:Connect(refresh) end
end)

]==])

print("Restaurant Life upgraded and installed! Press Play to test.")
