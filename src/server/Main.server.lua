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
