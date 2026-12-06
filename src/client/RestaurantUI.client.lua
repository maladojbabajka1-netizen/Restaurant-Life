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
local currentId=nil;local cooked=false;local busy=false;local toastToken=0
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
  timer.Text="WAIT TIME  120s";cookButton.Text="COOK ORDER";cookButton.Active=true;serveButton.Active=false
 elseif kind=="timer" and data.id==currentId then
  timer.Text="WAIT TIME  "..tostring(data.remaining).."s"
 elseif kind=="cooking" then
  busy=true;cookButton.Text="COOKING...";cookButton.Active=false
 elseif kind=="cooked" and data.id==currentId then
  cooked=true;busy=false;cookButton.Text="COOK AGAIN";cookButton.Active=false;serveButton.Active=true
 elseif kind=="cleared" then
  currentId=nil;cooked=false;busy=false;order.Text="Waiting for a guest...";timer.Text="WAIT TIME  --"
  cookButton.Text="COOK ORDER";cookButton.Active=false;serveButton.Active=false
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
cookButton.Active=false;serveButton.Active=false
