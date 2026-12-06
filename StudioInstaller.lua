-- Restaurant Life - Roblox Studio one-click installer
-- Run this whole file in Roblox Studio's Command Bar while in Edit mode.
-- It creates the folders and scripts directly. No Rojo required.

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
replace(StarterPlayerScripts, "LocalScript", "RestaurantUI", [==[
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local Config=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local remotes=ReplicatedStorage:WaitForChild("RestaurantRemotes")
local OrderEvent=remotes:WaitForChild("Order")
local NotifyEvent=remotes:WaitForChild("Notify")
local CustomizeEvent=remotes:WaitForChild("Customize")
local StateEvent=remotes:WaitForChild("State")
local gui=Instance.new("ScreenGui");gui.Name="RestaurantLifeUI";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local palette=Color3.fromRGB(244,226,194)
local ink=Color3.fromRGB(69,57,52)
local cream=Color3.fromRGB(250,245,235)
local currentCustomer
local notify
local function round(obj,r)
 local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 14);c.Parent=obj
end
local function outline(obj)
 local s=Instance.new("UIStroke");s.Color=Color3.fromRGB(185,157,132);s.Thickness=1.5;s.Parent=obj
end
local function makeLabel(parent,text,pos,size,fontSize)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Text=text;l.TextColor3=ink;l.Font=Enum.Font.GothamMedium;l.TextSize=fontSize or 15;l.TextWrapped=true;l.Position=pos;l.Size=size;l.Parent=parent;return l
end
local function shirtButton(parent,text,pos,size,callback)
 local b=Instance.new("TextButton");b.Name="ShirtButton";b.Text=text;b.TextColor3=ink;b.TextSize=14;b.Font=Enum.Font.GothamBold;b.BackgroundColor3=palette;b.Size=size;b.Position=pos;b.AutoButtonColor=false;b.Parent=parent
 round(b,12);outline(b)
 local collar=Instance.new("Frame");collar.Size=UDim2.fromOffset(18,9);collar.Position=UDim2.new(.5,-9,0,0);collar.BackgroundColor3=cream;collar.BorderSizePixel=0;collar.Parent=b;round(collar,5)
 local seam=Instance.new("Frame");seam.Size=UDim2.new(0,2,0,13);seam.Position=UDim2.new(.5,-1,0,6);seam.BackgroundColor3=Color3.fromRGB(185,157,132);seam.BorderSizePixel=0;seam.Parent=b
 b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundColor3=palette:Lerp(Color3.new(1,1,1),.18)}):Play() end)
 b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundColor3=palette}):Play() end)
 b.MouseButton1Click:Connect(callback);return b
end
local top=Instance.new("Frame");top.Size=UDim2.new(0,310,0,72);top.Position=UDim2.new(0,16,0,16);top.BackgroundColor3=cream;top.Parent=gui;round(top,18);outline(top)
makeLabel(top,"🍽  RESTAURANT LIFE",UDim2.new(0,14,0,7),UDim2.new(1,-28,0,30),20).Font=Enum.Font.GothamBold
local cashLabel=makeLabel(top,"Cash  •  $"..Config.StartingCash,UDim2.new(0,15,0,39),UDim2.new(1,-30,0,22),16)
local panel=Instance.new("Frame");panel.Size=UDim2.new(0,315,0,205);panel.Position=UDim2.new(0,16,1,-221);panel.BackgroundColor3=cream;panel.Parent=gui;round(panel,18);outline(panel)
makeLabel(panel,"TODAY'S GUEST",UDim2.new(0,14,0,10),UDim2.new(1,-28,0,24),15).Font=Enum.Font.GothamBold
local orderLabel=makeLabel(panel,"Waiting for your first customer...",UDim2.new(0,14,0,40),UDim2.new(1,-28,0,92),15)
shirtButton(panel,"Cook & Serve",UDim2.new(0,14,1,-56),UDim2.new(1,-28,0,42),function()
 if currentCustomer then OrderEvent:FireServer("serve",currentCustomer);currentCustomer=nil;orderLabel.Text="Cooking your guest's order..." else notify("No active order yet — wait for a guest!") end
end)
local settings=Instance.new("Frame");settings.Size=UDim2.new(0,292,0,270);settings.Position=UDim2.new(1,-308,0,16);settings.BackgroundColor3=cream;settings.Parent=gui;round(settings,18);outline(settings)
makeLabel(settings,"✦ RESTAURANT STUDIO",UDim2.new(0,10,0,8),UDim2.new(1,-20,0,28),16).Font=Enum.Font.GothamBold
makeLabel(settings,"Exterior themes",UDim2.new(0,12,0,42),UDim2.new(1,-24,0,22),14)
for i,style in ipairs(Config.ExteriorStyles) do
 shirtButton(settings,style.name,UDim2.new(0,12+((i-1)%2)*134,0,68+math.floor((i-1)/2)*44),UDim2.new(0,124,0,36),function() CustomizeEvent:FireServer("exterior",style.name) end)
end
makeLabel(settings,"Button wardrobe",UDim2.new(0,12,0,164),UDim2.new(1,-24,0,22),14)
for i,style in ipairs(Config.ButtonStyles) do
 local b=shirtButton(settings,style.name,UDim2.new(0,12+((i-1)%3)*88,0,192+math.floor((i-1)/3)*40),UDim2.new(0,80,0,32),function()
  palette=style.color
  for _,item in ipairs(gui:GetDescendants()) do if item:IsA("TextButton") and item.Name=="ShirtButton" then item.BackgroundColor3=palette end end
 end)
 b.BackgroundColor3=style.color
end
local toast=Instance.new("TextLabel");toast.Size=UDim2.new(0,420,0,46);toast.Position=UDim2.new(.5,-210,0,18);toast.BackgroundColor3=Color3.fromRGB(75,91,78);toast.TextColor3=Color3.new(1,1,1);toast.TextSize=14;toast.Font=Enum.Font.GothamMedium;toast.Visible=false;toast.Parent=gui;round(toast,14)
notify=function(message)
 toast.Text=message;toast.Visible=true
 task.delay(3.5,function() if toast.Parent then toast.Visible=false end end)
end
NotifyEvent.OnClientEvent:Connect(notify)
StateEvent.OnClientEvent:Connect(function(kind,data)
 if kind=="customer" then
  currentCustomer=data.id
  orderLabel.Text=data.name.."  •  "..data.kind.."\n"..data.age.."\nWants: "..data.dish.." ("..data.culture..")\nOrder value: $"..data.price
 end
end)
task.spawn(function()
 local stats=player:WaitForChild("leaderstats",20);if not stats then return end
 local cash=stats:WaitForChild("Cash")
 local function refresh() cashLabel.Text="Cash  •  $"..cash.Value end
 refresh();cash.Changed:Connect(refresh)
end)
]==])

print("Restaurant Life installed! Press Play to test.")
