-- Restaurant Life feature patch. Run in Roblox Studio Command Bar (Edit mode).
-- Applies the latest Paris map, guest, cooking and UI scripts without Rojo.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerScriptService=game:GetService("ServerScriptService")
local StarterPlayerScripts=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local shared=ReplicatedStorage:FindFirstChild("Shared") or Instance.new("Folder")
shared.Name="Shared";shared.Parent=ReplicatedStorage
local function replace(parent,className,name,source)
 local old=parent:FindFirstChild(name);if old then old:Destroy() end
 local obj=Instance.new(className);obj.Name=name;obj.Source=source;obj.Parent=parent;return obj
end
replace(shared,"ModuleScript","GameConfig",[==[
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
replace(ServerScriptService,"Script","RestaurantMain",[==[
-- Restaurant Life: active restaurant, hands-on cooking and rarity-aware guests.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local remotes = ReplicatedStorage:FindFirstChild("RestaurantRemotes") or Instance.new("Folder")
remotes.Name = "RestaurantRemotes"; remotes.Parent = ReplicatedStorage
local function remote(name)
 local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
 r.Name = name; r.Parent = remotes; return r
end
local OrderEvent, NotifyEvent, CustomizeEvent, StateEvent =
 remote("Order"), remote("Notify"), remote("Customize"), remote("State")
local world = workspace:FindFirstChild("RestaurantWorld") or Instance.new("Folder")
world.Name = "RestaurantWorld"; world.Parent = workspace
local customers = world:FindFirstChild("Customers") or Instance.new("Folder")
customers.Name = "Customers"; customers.Parent = world
world:SetAttribute("IsOpen", true)

local function part(parent,name,size,cf,color,material)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
 p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
 return p
end
if not world:FindFirstChild("Floor") then
 part(world,"Floor",Vector3.new(72,1,58),CFrame.new(0,0,0),Color3.fromRGB(230,218,196),Enum.Material.WoodPlanks)
 part(world,"BackWall",Vector3.new(72,18,1),CFrame.new(0,9,-29),Color3.fromRGB(242,232,213))
 part(world,"LeftWall",Vector3.new(1,18,58),CFrame.new(-36,9,0),Color3.fromRGB(242,232,213))
 part(world,"RightWall",Vector3.new(1,18,58),CFrame.new(36,9,0),Color3.fromRGB(242,232,213))
 -- Front stays open for a real entrance; the decorative frame and doors are built by WorldUpgrade.
 part(world,"KitchenCounter",Vector3.new(17,2,4),CFrame.new(-19,1.5,-10),Color3.fromRGB(95,75,61),Enum.Material.Wood)
 part(world,"KitchenStoneTop",Vector3.new(17.5,.35,4.5),CFrame.new(-19,2.7,-10),Color3.fromRGB(235,226,210),Enum.Material.Marble)
 part(world,"ServiceCounter",Vector3.new(19,3,3),CFrame.new(1,2,-18),Color3.fromRGB(105,71,55),Enum.Material.Wood)
 part(world,"ServiceCounterTop",Vector3.new(20,.35,3.5),CFrame.new(1,3.7,-18),Color3.fromRGB(239,225,199),Enum.Material.Marble)
 local function tableSet(x,z)
  local m=Instance.new("Model");m.Name="DiningTable";m.Parent=world
  part(m,"TableTop",Vector3.new(6,.5,5),CFrame.new(x,3,z),Color3.fromRGB(133,88,62),Enum.Material.Wood)
  part(m,"Pedestal",Vector3.new(.7,2.5,.7),CFrame.new(x,1.5,z),Color3.fromRGB(79,60,48),Enum.Material.Wood)
  for _,dx in ipairs({-4,4}) do
   local seat=Instance.new("Seat");seat.Name="CustomerSeat";seat.Size=Vector3.new(2,.5,2)
   seat.CFrame=CFrame.new(x+dx,1.8,z);seat.Anchored=true;seat.Color=Color3.fromRGB(166,112,91)
   seat.Material=Enum.Material.Fabric;seat.Parent=m
   part(m,"ChairBack",Vector3.new(2,2,.4),CFrame.new(x+dx,2.8,z-1),Color3.fromRGB(166,112,91),Enum.Material.Fabric)
  end
 end
 tableSet(15,7); tableSet(15,-7); tableSet(0,10); tableSet(0,21)
end

local function makeDish(dish, pos)
 local m=Instance.new("Model");m.Name="Prepared_"..dish.id;m.Parent=world
 local plate=part(m,"Plate",Vector3.new(.25,3,3),CFrame.new(pos)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(250,247,239),Enum.Material.Ceramic)
 plate.Shape=Enum.PartType.Cylinder
 local topping=part(m,"Food",Vector3.new(.45,1.9,1.9),CFrame.new(pos+Vector3.new(0,.35,0)),dish.color)
 topping.Shape=Enum.PartType.Cylinder
 local garnish=part(m,"Garnish",Vector3.new(.18,.65,.65),CFrame.new(pos+Vector3.new(.1,.7,.15)),Color3.fromRGB(93,143,80))
 garnish.Shape=Enum.PartType.Ball
 return m
end

local active, cooking = {}, {}
local customerId = 0
local KPOP = {
 "Jungkook • BTS","Jimin • BTS","V • BTS","RM • BTS","Jin • BTS","SUGA • BTS","j-hope • BTS",
 "Jennie • BLACKPINK","Jisoo • BLACKPINK","Rosé • BLACKPINK","Lisa • BLACKPINK",
 "Nayeon • TWICE","Sana • TWICE","Momo • TWICE","Jihyo • TWICE",
 "Bang Chan • Stray Kids","Felix • Stray Kids","Hyunjin • Stray Kids","Lee Know • Stray Kids",
 "Karina • aespa","Winter • aespa","Danielle • NewJeans","Hanni • NewJeans"
}
local function pickGuest()
 local roll=math.random()
 if roll < 0.008 then return {name="K-pop Idol",multiplier=4,color=Color3.fromRGB(238,153,196),person=KPOP[math.random(1,#KPOP)]} end
 if roll < 0.025 then return {name="Celebrity",multiplier=3.5,color=Color3.fromRGB(205,174,112)} end
 if roll < 0.075 then return {name="VIP",multiplier=2.4,color=Color3.fromRGB(224,185,92)} end
 if roll < 0.12 then return {name="Party",multiplier=1.5,color=Color3.fromRGB(225,150,190)} end
 return {name="Local",multiplier=1,color=Color3.fromRGB(115,164,133)}
end
local function dress(humanoid, model)
 local desc=Instance.new("HumanoidDescription")
 desc.Shirt=144076358; desc.Pants=144076760
 desc.BodyTypeScale=.15; desc.ProportionScale=.2
 pcall(function() humanoid:ApplyDescription(desc) end)
 local colors=Instance.new("BodyColors")
 colors.HeadColor=BrickColor.new("Light orange")
 colors.LeftArmColor=BrickColor.new("Light orange"); colors.RightArmColor=BrickColor.new("Light orange")
 colors.LeftLegColor=BrickColor.new("Dark stone grey"); colors.RightLegColor=BrickColor.new("Dark stone grey")
 colors.TorsoColor=BrickColor.new("Bright blue"); colors.Parent=model
end
local function addCustomer(player)
 if not world:GetAttribute("IsOpen") or #customers:GetChildren()>=Config.MaxCustomers then return end
 for _,record in pairs(active) do if record.owner==player.UserId then return end end
 local kind=pickGuest()
 local ordinary=Config.FirstNames[math.random(1,#Config.FirstNames)].." "..Config.LastNames[math.random(1,#Config.LastNames)]
 local name=kind.person or ordinary
 local ok,model=pcall(function()
  return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)
 end)
 if not ok or not model then return end
 model.Name=name; model.Parent=customers; model:PivotTo(CFrame.new(math.random(-12,12),3,27))
 local humanoid=model:FindFirstChildOfClass("Humanoid")
 if humanoid then humanoid.WalkSpeed=10; dress(humanoid,model) end
 local head=model:FindFirstChild("Head")
 if head then
  local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(190,54);tag.StudsOffset=Vector3.new(0,3,0);tag.AlwaysOnTop=true;tag.Parent=head
  local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundColor3=kind.color
  text.TextColor3=Color3.fromRGB(45,39,35);text.TextScaled=true;text.Font=Enum.Font.GothamBold
  text.Text=name.."\n"..kind.name;text.Parent=tag
  Instance.new("UICorner",text).CornerRadius=UDim.new(0,9)
 end
 local dish=Config.Menu[math.random(1,#Config.Menu)]
 customerId+=1;local id=tostring(customerId)
 local record={id=id,owner=player.UserId,name=name,kind=kind.name,dish=dish,multiplier=kind.multiplier,cooked=false,started=os.clock()}
 active[model]=record
 model:SetAttribute("OwnerUserId",player.UserId);model:SetAttribute("CustomerId",id)
 StateEvent:FireClient(player,"customer",{id=id,name=name,kind=kind.name,dish=dish.name,culture=dish.culture,price=math.floor(dish.price*kind.multiplier),patience=120})
 task.spawn(function()
  local free={}
  for _,v in ipairs(world:GetDescendants()) do if v:IsA("Seat") and v.Name=="CustomerSeat" and not v.Occupant then table.insert(free,v) end end
  if humanoid and model.Parent and #free>0 then
   local seat=free[math.random(1,#free)]
   humanoid:MoveTo(seat.Position+Vector3.new(0,0,1.5))
   local reached=humanoid.MoveToFinished:Wait()
   if reached and model.Parent and not seat.Occupant then seat:Sit(humanoid) end
  end
 end)
 task.spawn(function()
  for remaining=120,0,-1 do
   if not model.Parent or not active[model] then return end
   StateEvent:FireClient(player,"timer",{id=id,remaining=remaining})
   if remaining==0 then break end
   task.wait(1)
  end
  if model.Parent and active[model] then
   active[model]=nil
   if record.preparedDish and record.preparedDish.Parent then record.preparedDish:Destroy() end
   model:Destroy()
   NotifyEvent:FireClient(player,"A guest left because their order took too long.")
   StateEvent:FireClient(player,"cleared",{})
  end
 end)
end

Players.PlayerAdded:Connect(function(player)
 local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=player
 local cash=Instance.new("IntValue");cash.Name="Cash";cash.Value=Config.StartingCash;cash.Parent=stats
 task.delay(2,function() if player.Parent then NotifyEvent:FireClient(player,"Welcome! Open your restaurant, cook each order, then serve it.") end end)
end)
Players.PlayerRemoving:Connect(function(player)
 for model,record in pairs(active) do if record.owner==player.UserId then active[model]=nil;if record.preparedDish and record.preparedDish.Parent then record.preparedDish:Destroy() end;model:Destroy() end end
 cooking[player]=nil
end)

OrderEvent.OnServerEvent:Connect(function(player,action,id)
 if action=="toggle" then
  local open=not world:GetAttribute("IsOpen")
  world:SetAttribute("IsOpen",open)
  NotifyEvent:FireClient(player,open and "Restaurant is now OPEN." or "Restaurant is now CLOSED.")
  StateEvent:FireClient(player,"open",{value=open})
  return
 end
 local target,data
 for model,record in pairs(active) do
  if record.id==tostring(id) and record.owner==player.UserId and model.Parent then target,data=model,record;break end
 end
 if not data then NotifyEvent:FireClient(player,"That guest is no longer waiting.");return end
 if action=="cook" then
  if cooking[player] then NotifyEvent:FireClient(player,"You're already cooking.");return end
  if data.cooked then NotifyEvent:FireClient(player,"That dish is already ready.");return end
  cooking[player]=true
  StateEvent:FireClient(player,"cooking",{dish=data.dish.name,duration=6})
  task.spawn(function()
   local pan=part(world,"ActivePan",Vector3.new(.35,4,3),CFrame.new(-19,3.3,-10),Color3.fromRGB(60,65,70),Enum.Material.Metal)
   pan.Shape=Enum.PartType.Cylinder
   local ingredient=part(world,"AnimatedIngredient",Vector3.new(1,.4,1),CFrame.new(-19,4.2,-10),data.dish.color)
   for i=1,3 do
    local up=TweenService:Create(ingredient,TweenInfo.new(.42,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=ingredient.Position+Vector3.new(0,2.5,0)})
    up:Play();up.Completed:Wait()
    local down=TweenService:Create(ingredient,TweenInfo.new(.42,Enum.EasingStyle.Bounce,Enum.EasingDirection.In),{Position=Vector3.new(-19,4.2,-10)})
    down:Play();down.Completed:Wait()
   end
   ingredient:Destroy();pan:Destroy()
   if target.Parent and active[target]==data then
    data.cooked=true
    data.preparedDish=makeDish(data.dish,Vector3.new(-19,3.1,-10))
    StateEvent:FireClient(player,"cooked",{id=data.id})
    NotifyEvent:FireClient(player,""..data.dish.name.." is ready! Serve your guest.")
   end
   cooking[player]=nil
  end)
 elseif action=="serve" then
  if not data.cooked then NotifyEvent:FireClient(player,"Cook the order before serving it.");return end
  local cash=player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Cash")
  local earned=math.floor(data.dish.price*data.multiplier)
  if cash then cash.Value+=earned end
  active[target]=nil
  if data.preparedDish and data.preparedDish.Parent then data.preparedDish:Destroy() end
  target:Destroy()
  StateEvent:FireClient(player,"cleared",{})
  NotifyEvent:FireClient(player,"Served "..data.dish.name.." to "..data.name.." • +$"..earned)
 end
end)
CustomizeEvent.OnServerEvent:Connect(function(player,category,styleName)
 if category~="exterior" then return end
 for _,style in ipairs(Config.ExteriorStyles) do if style.name==styleName then
  player:SetAttribute("ExteriorStyle",styleName)
  NotifyEvent:FireClient(player,"Exterior theme changed to "..styleName..".")
 end end
end)

task.spawn(function()
 while true do
  task.wait(20)
  if world:GetAttribute("IsOpen") then
   for _,player in ipairs(Players:GetPlayers()) do addCustomer(player) end
  end
 end
end)
print("Restaurant Life main systems loaded.")

]==])
replace(ServerScriptService,"Script","WorldUpgrade",[==[
-- Paris world, French-Italian cafe facade, animated entrance and kitchen rebuild.
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local TweenService=game:GetService("TweenService")
local world=Workspace:WaitForChild("RestaurantWorld",30)
if not world then warn("RestaurantWorld missing");return end
local old=world:FindFirstChild("WorldUpgrade");if old then old:Destroy() end
local decor=Instance.new("Folder");decor.Name="WorldUpgrade";decor.Parent=world
local function part(name,size,cf,color,material,parent,transparency)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.Color=color
 p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.Transparency=transparency or 0;p.Parent=parent or decor;return p
end
local function beam(name,a,b,width,color,parent)
 local mid=(a+b)/2;local len=(b-a).Magnitude
 return part(name,Vector3.new(width,width,len),CFrame.lookAt(mid,b),color,Enum.Material.Metal,parent)
end
Lighting.ClockTime=16.2;Lighting.Brightness=2.1;Lighting.Ambient=Color3.fromRGB(130,117,101);Lighting.OutdoorAmbient=Color3.fromRGB(162,157,146)
local atmosphere=Lighting:FindFirstChild("ParisCafeAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name="ParisCafeAtmosphere";atmosphere.Density=.2;atmosphere.Haze=.7;atmosphere.Color=Color3.fromRGB(232,219,194);atmosphere.Decay=Color3.fromRGB(122,139,159);atmosphere.Parent=Lighting

-- Elegant limestone facade and French-Italian cafe frontage.
part("FacadeHeader",Vector3.new(72,3,2),CFrame.new(0,16.2,29),Color3.fromRGB(220,205,177),Enum.Material.Limestone)
for _,x in ipairs({-35,35}) do
 part("StonePillar",Vector3.new(2.4,17,2.4),CFrame.new(x,8.5,29),Color3.fromRGB(213,195,163),Enum.Material.Limestone)
 part("PillarCap",Vector3.new(3,1,3),CFrame.new(x,16.7,29),Color3.fromRGB(238,226,204),Enum.Material.Marble)
end
local sign=part("CafeSign",Vector3.new(26,3.8,.7),CFrame.new(0,14.4,30.2),Color3.fromRGB(35,76,58),Enum.Material.Wood)
local sg=Instance.new("SurfaceGui");sg.Face=Enum.NormalId.Front;sg.PixelsPerStud=50;sg.Parent=sign
local txt=Instance.new("TextLabel");txt.Size=UDim2.fromScale(1,1);txt.BackgroundTransparency=1;txt.Text="CAFÉ DE PARIS  •  ITALIA";txt.TextColor3=Color3.fromRGB(255,235,195);txt.Font=Enum.Font.Garamond;txt.TextScaled=true;txt.Parent=sg
part("Awning",Vector3.new(42,.65,5),CFrame.new(0,12.4,32),Color3.fromRGB(171,59,53),Enum.Material.Fabric)
for x=-20,20,4 do part("AwningStripe",Vector3.new(2,.08,5),CFrame.new(x,12.76,32),x%8==0 and Color3.fromRGB(245,237,214) or Color3.fromRGB(53,112,78),Enum.Material.Fabric) end

-- Solid front wall sections and window framing: only the central doorway remains open.
for _,x in ipairs({-19,19}) do part("FrontLowerWall",Vector3.new(32.9,2.4,.8),CFrame.new(x+(x<0 and -.55 or .55),1.2,29),Color3.fromRGB(226,211,185),Enum.Material.Limestone) end
part("FrontUpperWall",Vector3.new(72,3,.8),CFrame.new(0,12,29),Color3.fromRGB(226,211,185),Enum.Material.Limestone)
for _,x in ipairs({-35,-29,-21,-12,-5,5,12,21,29,35}) do
 part("FrontWallPier",Vector3.new(.45,8.5,.9),CFrame.new(x,6.6,29),Color3.fromRGB(226,211,185),Enum.Material.Limestone)
end
-- Two sliding-looking glass door leaves with prompt and open/closed state.
local doors={}
for i,x in ipairs({-1.55,1.55}) do
 local d=part("CafeDoor_"..i,Vector3.new(3,8.5,.35),CFrame.new(x,5.1,29.45),Color3.fromRGB(119,158,153),Enum.Material.Glass,nil,.28)
 d.CanCollide=true
 local handle=part("DoorHandle_"..i,Vector3.new(.12,1.3,.15),CFrame.new(x+(i==1 and 1 or -1),5,29.15),Color3.fromRGB(211,174,103),Enum.Material.Metal)
 local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Toggle entrance";prompt.ObjectText="Cafe doors";prompt.MaxActivationDistance=10;prompt.Parent=d
 local entry={door=d,handle=handle,prompt=prompt,closed=d.CFrame,open=d.CFrame*CFrame.Angles(0,math.rad(i==1 and -78 or 78),0)}
 table.insert(doors,entry)
 prompt.Triggered:Connect(function()
  local opened=d:GetAttribute("DoorOpen")~=true;d:SetAttribute("DoorOpen",opened)
  local target=opened and entry.open or entry.closed
  TweenService:Create(d,TweenInfo.new(.55,Enum.EasingStyle.Quad),{CFrame=target}):Play()
  TweenService:Create(handle,TweenInfo.new(.55),{CFrame=target*CFrame.new(i==1 and 1 or -1,0,-.3)}):Play()
 end)
end
local function setDoors(open)
 for _,entry in ipairs(doors) do TweenService:Create(entry.door,TweenInfo.new(.65,Enum.EasingStyle.Quad),{CFrame=open and entry.open or entry.closed}):Play() end
end
world:GetAttributeChangedSignal("IsOpen"):Connect(function() setDoors(world:GetAttribute("IsOpen")==true) end)
setDoors(world:GetAttribute("IsOpen")==true)

for _,x in ipairs({-25,-16,16,25}) do
 local glass=part("CafeWindow",Vector3.new(7,8,.22),CFrame.new(x,6.5,28.75),Color3.fromRGB(174,207,208),Enum.Material.Glass,nil,.42);glass.CanCollide=false
 for _,y in ipairs({2.5,10.5}) do part("WindowFrame",Vector3.new(7.5,.25,.5),CFrame.new(x,y,28.55),Color3.fromRGB(237,222,193),Enum.Material.Wood) end
end

-- Kitchen makeover: marble, tiled backsplash, stove, range hood, oven and shelves.
part("KitchenBacksplash",Vector3.new(30,5,.35),CFrame.new(-19,5.3,-13),Color3.fromRGB(237,229,213),Enum.Material.Marble)
for x=-33,-5,2 do for y=4,6,2 do local tile=part("BacksplashTile",Vector3.new(1.9,1.9,.08),CFrame.new(x,y,-12.78),Color3.fromRGB(250,246,235),Enum.Material.Ceramic);tile.CanCollide=false end end
part("PrepMarble",Vector3.new(19,.35,4.7),CFrame.new(-19,2.8,-10),Color3.fromRGB(241,235,221),Enum.Material.Marble)
part("StoveTop",Vector3.new(7,.35,4),CFrame.new(-25,3.05,-10),Color3.fromRGB(61,67,71),Enum.Material.Metal)
for x=-27,-23,4 do for z=-11,-9,2 do local burner=part("GasBurner",Vector3.new(1.5,.18,1.5),CFrame.new(x,3.3,z),Color3.fromRGB(36,39,42),Enum.Material.Metal);burner.Shape=Enum.PartType.Cylinder end end
part("RangeHood",Vector3.new(9,1.3,3),CFrame.new(-25,8,-11),Color3.fromRGB(108,111,111),Enum.Material.Metal)
part("Oven",Vector3.new(5,4,3),CFrame.new(-31,2.7,-8),Color3.fromRGB(71,75,77),Enum.Material.Metal)
part("OvenGlass",Vector3.new(3.6,1.6,.12),CFrame.new(-31,2.3,-6.42),Color3.fromRGB(46,57,61),Enum.Material.Glass)
part("Fridge",Vector3.new(3.5,8,3.5),CFrame.new(-8,4.5,-10),Color3.fromRGB(190,197,196),Enum.Material.Metal)
for y=5,8,3 do part("FloatingShelf",Vector3.new(16,.35,1.5),CFrame.new(-19,y,-14),Color3.fromRGB(105,72,53),Enum.Material.Wood) end
for i=1,5 do local jar=part("IngredientJar",Vector3.new(.9,1.2,.9),CFrame.new(-25+i*2.5,5.7,-13.7),Color3.fromRGB(222,198,160),Enum.Material.Glass,nil,.2);jar.CanCollide=false end
for i=1,3 do local pan=part("HangingPan",Vector3.new(2,.25,2),CFrame.new(-23+i*4,7.7,-14),Color3.fromRGB(78,83,86),Enum.Material.Metal);pan.Shape=Enum.PartType.Cylinder end
local menuBoard=part("MenuChalkboard",Vector3.new(11,4,.3),CFrame.new(17,10,-28.3),Color3.fromRGB(41,54,45),Enum.Material.Slate)
local board=Instance.new("SurfaceGui");board.Face=Enum.NormalId.Front;board.Parent=menuBoard
local bl=Instance.new("TextLabel");bl.Size=UDim2.fromScale(1,1);bl.BackgroundTransparency=1;bl.Text="LA CARTE\nPIZZA • PASTA • CROISSANTS\nESPRESSO • TIRAMISÙ";bl.TextColor3=Color3.fromRGB(255,239,205);bl.Font=Enum.Font.Garamond;bl.TextScaled=true;bl.Parent=board

-- Paris boulevard from the restaurant to the Eiffel Tower.
part("ParisGround",Vector3.new(360,2,430),CFrame.new(0,-1.2,190),Color3.fromRGB(184,177,160),Enum.Material.Ground)
part("Boulevard",Vector3.new(34,.6,350),CFrame.new(0,-.1,205),Color3.fromRGB(56,60,65),Enum.Material.Asphalt)
for z=55,360,22 do part("RoadDash",Vector3.new(.35,.08,9),CFrame.new(0,.25,z),Color3.fromRGB(239,228,198),Enum.Material.Concrete) end
for _,x in ipairs({-19,19}) do part("Curb",Vector3.new(1,.5,350),CFrame.new(x,.1,205),Color3.fromRGB(220,214,199),Enum.Material.Concrete) end
for side=-1,1,2 do for _,z in ipairs({100,165,230,285}) do
 local x=side*48
 part("ParisBuilding",Vector3.new(30,24,36),CFrame.new(x,12,z),Color3.fromRGB(218,202,177),Enum.Material.Limestone)
 part("MansardRoof",Vector3.new(31,4,37),CFrame.new(x,26,z),Color3.fromRGB(65,67,73),Enum.Material.Slate)
 for yy=7,19,6 do for xx=-10,10,10 do
  local w=part("FrenchWindow",Vector3.new(.25,3,3),CFrame.new(x+xx,yy,z+18.2),Color3.fromRGB(99,137,147),Enum.Material.Glass,nil,.25);w.CanCollide=false
  part("WindowShutter",Vector3.new(.3,3.3,.45),CFrame.new(x+xx-1.8,yy,z+18.2),Color3.fromRGB(104,119,94),Enum.Material.Wood)
  part("WindowShutter",Vector3.new(.3,3.3,.45),CFrame.new(x+xx+1.8,yy,z+18.2),Color3.fromRGB(104,119,94),Enum.Material.Wood)
 end end
 part("Balcony",Vector3.new(5,.25,1.2),CFrame.new(x,5,z+19.2),Color3.fromRGB(48,53,52),Enum.Material.Metal)
end end
for _,z in ipairs({95,155,220,280}) do for _,x in ipairs({-25,25}) do
 part("ParisStreetLamp",Vector3.new(.35,9,.35),CFrame.new(x,4.5,z),Color3.fromRGB(48,53,51),Enum.Material.Metal)
 local bulb=part("LampGlow",Vector3.new(1.2,.5,1.2),CFrame.new(x,9.2,z),Color3.fromRGB(255,225,171),Enum.Material.Neon)
 local light=Instance.new("PointLight");light.Brightness=1;light.Range=18;light.Parent=bulb
end end

-- Eiffel Tower landmark with four legs, cross braces, platforms and summit.
local tower=Instance.new("Model");tower.Name="EiffelTower";tower.Parent=decor
local baseY,topY,baseHalf,topHalf=0,112,23,3
local corners={{-baseHalf,-baseHalf},{baseHalf,-baseHalf},{-baseHalf,baseHalf},{baseHalf,baseHalf}}
local tops={{-topHalf,-topHalf},{topHalf,-topHalf},{-topHalf,topHalf},{topHalf,topHalf}}
for i,c in ipairs(corners) do local t=tops[i];beam("TowerLeg",Vector3.new(c[1],baseY,355+c[2]),Vector3.new(t[1],topY,355+t[2]),2.6,Color3.fromRGB(93,78,62),tower) end
for _,level in ipairs({28,56,84}) do
 local half=baseHalf-(baseHalf-topHalf)*(level/topY)
 for _,s in ipairs({-1,1}) do
  beam("TowerDeckBeam",Vector3.new(-half,level,355+s*half),Vector3.new(half,level,355+s*half),1.6,Color3.fromRGB(93,78,62),tower)
  beam("TowerDeckBeam",Vector3.new(s*half,level,355-half),Vector3.new(s*half,level,355+half),1.6,Color3.fromRGB(93,78,62),tower)
 end
 part("TowerPlatform",Vector3.new(half*2,2,half*2),CFrame.new(0,level,355),Color3.fromRGB(93,78,62),Enum.Material.Metal,tower)
end
for _,level in ipairs({14,42,70,98}) do
 local half=baseHalf-(baseHalf-topHalf)*(level/topY);local nextHalf=baseHalf-(baseHalf-topHalf)*((level+20)/topY)
 for _,s in ipairs({-1,1}) do
  beam("TowerCrossBrace",Vector3.new(-half,level,355+s*half),Vector3.new(nextHalf,level+20,355+s*nextHalf),.75,Color3.fromRGB(93,78,62),tower)
  beam("TowerCrossBrace",Vector3.new(half,level,355+s*half),Vector3.new(-nextHalf,level+20,355+s*nextHalf),.75,Color3.fromRGB(93,78,62),tower)
 end
end
part("TowerSummit",Vector3.new(4,23,4),CFrame.new(0,123,355),Color3.fromRGB(93,78,62),Enum.Material.Metal,tower)
part("TowerTip",Vector3.new(1.2,13,1.2),CFrame.new(0,141,355),Color3.fromRGB(93,78,62),Enum.Material.Metal,tower)
local towerSign=part("EiffelSign",Vector3.new(26,5,.5),CFrame.new(0,4,315),Color3.fromRGB(48,65,56),Enum.Material.Wood)
local sg2=Instance.new("SurfaceGui");sg2.Face=Enum.NormalId.Front;sg2.Parent=towerSign
local tl=Instance.new("TextLabel");tl.Size=UDim2.fromScale(1,1);tl.BackgroundTransparency=1;tl.Text="PARIS  •  TOUR EIFFEL";tl.TextColor3=Color3.fromRGB(255,239,205);tl.TextScaled=true;tl.Font=Enum.Font.Garamond;tl.Parent=sg2
print("Paris boulevard, Eiffel Tower, cafe entrance and kitchen loaded.")

]==])
replace(ServerScriptService,"Script","CustomerPatience",[==[
-- Patience countdown is now handled per guest by Main.server.lua.
-- This legacy script is intentionally inactive to avoid duplicate timers.

]==])
replace(ServerScriptService,"Script","Progression",[==[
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
replace(StarterPlayerScripts,"LocalScript","RestaurantUI",[==[
-- Restaurant Life responsive controls: manage, cook and serve orders yourself.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("RestaurantRemotes")
local OrderEvent=remotes:WaitForChild("Order")
local NotifyEvent=remotes:WaitForChild("Notify")
local StateEvent=remotes:WaitForChild("State")
local gui=Instance.new("ScreenGui");gui.Name="RestaurantLifeUI";gui.ResetOnSpawn=false;gui.DisplayOrder=20;gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame");root.Size=UDim2.fromScale(1,1);root.BackgroundTransparency=1;root.Parent=gui
local scale=Instance.new("UIScale");scale.Parent=root
local camera=workspace.CurrentCamera
local function resize() if camera then scale.Scale=camera.ViewportSize.X<600 and .78 or (camera.ViewportSize.X<900 and .9 or 1) end end
resize();if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
local cream=Color3.fromRGB(250,244,231);local ink=Color3.fromRGB(61,48,40);local green=Color3.fromRGB(67,105,78);local gold=Color3.fromRGB(222,181,119)
local function round(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=o end
local function makeLabel(parent,text,size,pos,font,color)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Text=text;l.TextColor3=color or ink;l.Font=Enum.Font.GothamBold;l.TextSize=font or 15;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.Size=size;l.Position=pos;l.Parent=parent;return l
end
local function makeButton(parent,text,size,pos,color,callback)
 local b=Instance.new("TextButton");b.Text=text;b.Size=size;b.Position=pos;b.BackgroundColor3=color or gold;b.TextColor3=ink;b.Font=Enum.Font.GothamBold;b.TextSize=14;b.AutoButtonColor=true;b.Parent=parent;round(b,10);b.MouseButton1Click:Connect(callback);return b
end
local top=Instance.new("Frame");top.Size=UDim2.fromOffset(290,105);top.Position=UDim2.fromOffset(14,14);top.BackgroundColor3=cream;top.Parent=root;round(top,16)
makeLabel(top,"CAFÉ DE PARIS  •  RESTAURANT LIFE",UDim2.new(1,-20,0,26),UDim2.fromOffset(12,9),16)
local cashLabel=makeLabel(top,"CASH  $750",UDim2.new(.5,-14,0,23),UDim2.fromOffset(12,43),16,green)
local levelLabel=makeLabel(top,"LEVEL  1",UDim2.new(.5,-14,0,23),UDim2.new(.5,0,0,43),14)
local openButton=makeButton(root,"CLOSE RESTAURANT",UDim2.fromOffset(185,42),UDim2.new(1,-199,0,14),Color3.fromRGB(211,119,99),function() OrderEvent:FireServer("toggle") end)

local currentId=nil;local cooked=false;local busy=false;local toastToken=0
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(330,255);panel.Position=UDim2.new(0,14,1,-270);panel.BackgroundColor3=cream;panel.Parent=root;round(panel,16)
makeLabel(panel,"GUEST ORDER",UDim2.new(1,-24,0,26),UDim2.fromOffset(13,10),17)
local order=makeLabel(panel,"Waiting for a guest...",UDim2.new(1,-24,0,102),UDim2.fromOffset(13,43),14)
order.TextYAlignment=Enum.TextYAlignment.Top
local timer=makeLabel(panel,"WAIT TIME  --",UDim2.new(1,-24,0,22),UDim2.fromOffset(13,145),13,Color3.fromRGB(160,85,58))
local cookButton=makeButton(panel,"COOK ORDER",UDim2.new(.48,-8,0,43),UDim2.new(0,12,1,-57),gold,function()
 if currentId then OrderEvent:FireServer("cook",currentId) end
end)
local serveButton=makeButton(panel,"SERVE",UDim2.new(.48,-8,0,43),UDim2.new(.52,-4,1,-57),green,function()
 if currentId and cooked then OrderEvent:FireServer("serve",currentId) end
end)
serveButton.TextColor3=Color3.new(1,1,1)
local toast=Instance.new("TextLabel");toast.Size=UDim2.fromOffset(390,44);toast.Position=UDim2.new(.5,-195,0,16);toast.BackgroundColor3=green;toast.TextColor3=Color3.new(1,1,1);toast.Font=Enum.Font.GothamBold;toast.TextSize=14;toast.TextWrapped=true;toast.Visible=false;toast.Parent=root;round(toast,12)
local function notify(msg)
 toastToken+=1;local token=toastToken;toast.Text=tostring(msg);toast.Visible=true;toast.BackgroundTransparency=0
 task.delay(3,function() if toast.Parent and token==toastToken then toast.Visible=false end end)
end
NotifyEvent.OnClientEvent:Connect(notify)
StateEvent.OnClientEvent:Connect(function(kind,data)
 data=data or {}
 if kind=="customer" then
  currentId=data.id;cooked=false;busy=false
  order.Text=tostring(data.name).."  •  "..tostring(data.kind).."\nWants: "..tostring(data.dish).." ("..tostring(data.culture)..")\nOrder value: $"..tostring(data.price)
  timer.Text="WAIT TIME  120s";cookButton.Text="COOK ORDER";cookButton.Text="COOK ORDER";serveButton.Text="WAITING"
 elseif kind=="timer" and data.id==currentId then
  timer.Text="WAIT TIME  "..tostring(data.remaining).."s"
 elseif kind=="cooking" then
  busy=true;cookButton.Text="COOKING..."
 elseif kind=="cooked" and data.id==currentId then
  cooked=true;busy=false;cookButton.Text="READY";serveButton.Text="SERVE"
 elseif kind=="cleared" then
  currentId=nil;cooked=false;busy=false;order.Text="Waiting for a guest...";timer.Text="WAIT TIME  --"
  cookButton.Text="COOK ORDER";cookButton.Text="WAITING";serveButton.Text="WAITING"
 elseif kind=="open" then
  openButton.Text=data.value and "CLOSE RESTAURANT" or "OPEN RESTAURANT"
  openButton.BackgroundColor3=data.value and Color3.fromRGB(211,119,99) or green
 end
end)
task.spawn(function()
 local stats=player:WaitForChild("leaderstats",30);if not stats then return end
 local cash=stats:WaitForChild("Cash",20)
 local level=stats:WaitForChild("Level",10)
 if cash then cashLabel.Text="CASH  $"..cash.Value;cash.Changed:Connect(function() cashLabel.Text="CASH  $"..cash.Value end) end
 if level then levelLabel.Text="LEVEL  "..level.Value;level.Changed:Connect(function() levelLabel.Text="LEVEL  "..level.Value end) end
end)
cookButton.Text="WAITING";serveButton.Text="WAITING"

]==])
print("Restaurant Life feature patch installed. Press Play to test.")
