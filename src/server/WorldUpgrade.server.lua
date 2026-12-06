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
