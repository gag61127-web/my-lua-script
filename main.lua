-- =================================
-- SAHRUL STORE - AUTO FARM CORE
-- =================================

local Config = {
    AutoFarm = false,
    SeedId = 0,
    WorldStorage = "",
    HarvestDelay = 0.25,
    PutDelay = 0.25,
    PlantDelay = 0.25,
    CollectRadius = 12
}

local isRunning = false

local function logStatus(msg)
    print("[SAHRUL AUTO FARM] " .. tostring(msg))
end

local function hasSeed(seedId)
    -- TODO: Sesuaikan pengecekan jumlah seed di inventory/backpack game
    return true
end

local function doBreakStep()
    -- TODO: Sesuaikan aksi break/panen di game
    logStatus("Step: Break (delay " .. Config.HarvestDelay .. "s)")
end

local function doPutOrPlantStep()
    -- TODO: Sesuaikan aksi put/plant di game
    logStatus("Step: Put/Plant SeedID=" .. tostring(Config.SeedId) .. " (delay " .. Config.PutDelay .. "s)")
end

local function doCollectStep()
    -- TODO: Sesuaikan aksi collect drop di sekitar karakter
    logStatus("Step: Collect radius=" .. tostring(Config.CollectRadius))
end

local function startFarmLoop()
    if isRunning then return end
    isRunning = true

    task.spawn(function()
        logStatus("Loop started.")
        while Config.AutoFarm do
            if not hasSeed(Config.SeedId) then
                logStatus("Seed habis. WorldStorage target: " .. tostring(Config.WorldStorage))
                Config.AutoFarm = false
                break
            end

            doBreakStep()
            task.wait(Config.HarvestDelay)

            doPutOrPlantStep()
            task.wait(Config.PutDelay)

            doCollectStep()
            task.wait(Config.PlantDelay)
        end
        isRunning = false
        logStatus("Loop stopped.")
    end)
end

-- UI Ringkas Bawaan (ScreenGui) agar bisa langsung dites tanpa tergantung link UI eksternal
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("SahrulAutoFarmUI") then
    playerGui.SahrulAutoFarmUI:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "SahrulAutoFarmUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 230, 0, 115)
frame.Position = UDim2.new(0, 20, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 28)
title.Position = UDim2.new(0, 8, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "SAHRUL STORE | Auto Farm"
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -16, 0, 36)
toggleBtn.Position = UDim2.new(0, 8, 0, 40)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Text = "Auto Farm: OFF"
toggleBtn.Parent = frame

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 24)
statusLbl.Position = UDim2.new(0, 8, 0, 82)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(180, 190, 210)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Text = "Status: Idle"
statusLbl.Parent = frame

toggleBtn.MouseButton1Click:Connect(function()
    Config.AutoFarm = not Config.AutoFarm
    if Config.AutoFarm then
        toggleBtn.Text = "Auto Farm: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 155, 85)
        statusLbl.Text = "Status: Running..."
        startFarmLoop()
    else
        toggleBtn.Text = "Auto Farm: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
        statusLbl.Text = "Status: Stopped"
    end
end)

logStatus("UI loaded.")
