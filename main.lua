-- =================================
-- SAHRUL STORE - ROTATION FARM CORE
-- =================================

local Config = {
    Enabled = false,

    -- Rotation & World Settings
    RotationWorlds = {},      -- Contoh: {"WORLD1", "WORLD2", "WORLD3"}
    StorageWorld = "",
    DepositWorld = "",
    DepositAtWL = 2,          -- Contoh: setor WL saat mencapai 2 WL

    -- Auto Farm & Delays
    AutoBreak = true,
    AutoPlace = true,
    AutoCollect = true,
    BreakDelay = 0.20,
    PlaceDelay = 0.20,
    CollectDelay = 0.20,
    WorldSwitchDelay = 3.0
}

local State = {
    Running = false,
    CurrentWorldIndex = 1,
    Status = "Idle"
}

local function logMsg(msg)
    State.Status = tostring(msg)
    print("[SAHRUL ROTATION] " .. State.Status)
end

-- Hook aksi game (akan diisi sesuai remote/mekanik Growblox)
local function getCurrentWL()
    -- TODO: Ambil jumlah WL player saat ini dari game
    return 0
end

local function hasEnoughSeed()
    -- TODO: Cek ketersediaan seed di inventory/backpack
    return true
end

local function warpToWorld(worldName)
    if not worldName or worldName == "" then return false end
    logMsg("Warping ke world: " .. worldName)
    -- TODO: Panggil remote/mekanik warp ke worldName
    task.wait(Config.WorldSwitchDelay)
    return true
end

local function doDepositWL()
    if Config.DepositWorld == "" then
        logMsg("DepositWorld belum diatur, skip setoran WL.")
        return
    end
    logMsg("WL mencapai target (" .. tostring(Config.DepositAtWL) .. "), menuju world setoran: " .. Config.DepositWorld)
    warpToWorld(Config.DepositWorld)
    -- TODO: Logika menaruh/menyetor WL di world setoran
end

local function doRefillSeed()
    if Config.StorageWorld == "" then
        logMsg("StorageWorld belum diatur.")
        return false
    end
    logMsg("Seed habis, pindah ke StorageWorld: " .. Config.StorageWorld)
    warpToWorld(Config.StorageWorld)
    -- TODO: Logika mengambil seed dari storage lalu kembali ke world rotasi aktif
    return true
end

local function doFarmTick()
    if Config.AutoBreak then
        -- TODO: Aksi break/hit
        task.wait(Config.BreakDelay)
    end
    if Config.AutoPlace then
        -- TODO: Aksi put/place/plant
        task.wait(Config.PlaceDelay)
    end
    if Config.AutoCollect then
        -- TODO: Aksi collect drop
        task.wait(Config.CollectDelay)
    end
end

local function startRotationLoop()
    if State.Running then return end
    State.Running = true

    task.spawn(function()
        logMsg("Rotation Farm dimulai.")
        while Config.Enabled do
            -- Cek setoran WL
            if getCurrentWL() >= Config.DepositAtWL then
                doDepositWL()
            end

            -- Cek seed
            if not hasEnoughSeed() then
                local ok = doRefillSeed()
                if not ok then
                    Config.Enabled = false
                    break
                end
            end

            -- Jalankan siklus farm di world aktif
            local activeWorld = Config.RotationWorlds[State.CurrentWorldIndex]
            if activeWorld then
                logMsg("Farming di world [" .. tostring(State.CurrentWorldIndex) .. "]: " .. tostring(activeWorld))
            else
                logMsg("Farming di world saat ini (RotationWorlds kosong).")
            end

            doFarmTick()
            task.wait(0.1)
        end
        State.Running = false
        logMsg("Rotation Farm berhenti.")
    end)
end

-- UI Panel Awal (Ringan & Aman untuk Delta)
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("SahrulRotationUI") then
    playerGui.SahrulRotationUI:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "SahrulRotationUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 175)
frame.Position = UDim2.new(0, 20, 0.25, 0)
frame.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 26)
title.Position = UDim2.new(0, 8, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "SAHRUL STORE | Rotation Farm"
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -16, 0, 34)
toggleBtn.Position = UDim2.new(0, 8, 0, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Text = "Rotation Farm: OFF"
toggleBtn.Parent = frame

local worldInput = Instance.new("TextBox")
worldInput.Size = UDim2.new(1, -16, 0, 28)
worldInput.Position = UDim2.new(0, 8, 0, 80)
worldInput.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
worldInput.TextColor3 = Color3.fromRGB(240, 240, 240)
worldInput.PlaceholderText = "World Rotasi (pisah koma: W1,W2)"
worldInput.Text = ""
worldInput.Font = Enum.Font.Gotham
worldInput.TextSize = 11
worldInput.ClearTextOnFocus = false
worldInput.Parent = frame

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 46)
statusLbl.Position = UDim2.new(0, 8, 0, 116)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(185, 195, 215)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextWrapped = true
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextYAlignment = Enum.TextYAlignment.Top
statusLbl.Text = "Status: Idle"
statusLbl.Parent = frame

local function parseWorlds(text)
    local list = {}
    for w in string.gmatch(text or "", "[^,]+") do
        local trimmed = w:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            table.insert(list, trimmed)
        end
    end
    return list
end

toggleBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        Config.RotationWorlds = parseWorlds(worldInput.Text)
        State.CurrentWorldIndex = 1
        toggleBtn.Text = "Rotation Farm: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 155, 85)
        startRotationLoop()
    else
        toggleBtn.Text = "Rotation Farm: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
        logMsg("Idle (dihentikan user).")
    end
    statusLbl.Text = "Status: " .. State.Status
end)

task.spawn(function()
    while gui.Parent do
        statusLbl.Text = "Status: " .. State.Status
        task.wait(0.25)
    end
end)

logMsg("UI Rotation Farm siap.")
