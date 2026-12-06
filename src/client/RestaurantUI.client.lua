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
