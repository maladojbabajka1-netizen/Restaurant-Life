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