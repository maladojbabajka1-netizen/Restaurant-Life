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
