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
local function notify(message)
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