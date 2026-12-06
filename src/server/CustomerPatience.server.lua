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
