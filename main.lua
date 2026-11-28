-- =====================================================
-- SAHRUL STORE - MULTI-TAB FARM & ROTATION SUITE
-- Non-obfuscated | Modular & Safe Loop Structure
-- =====================================================

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Config = {
    -- Master & Module Toggles
    AutoFarm = false,
    AutoRotation = true,
    AutoBreak = true,
    AutoPlace = true,
    AutoCollect = true,
    AutoRefillSeed = true,
    AutoDepositWL = false,
    AutoVend = false,
    AutoFishing = false,
    AntiAFK = true,

    -- World & Rotation Settings
    RotationWorlds = {},      -- Contoh: {"WORLD1", "WORLD2"}
    StorageWorld = "",
    DepositWorld = "",
    DepositAtWL = 2,

    -- Timing / Delays (detik)
    BreakDelay = 0.22,
    PlaceDelay = 0.22,
    CollectDelay = 0.22,
    WarpDelay = 3.0,
    LoopIdleDelay = 0.15
}

local State = {
    Running = false,
    ActiveTab = "Dashboard",
    CurrentWorldIndex = 1,
    CyclesCompleted = 0,
    Status = "Idle",
    Logs = {}
}

local function pushLog(msg)
    local text = tostring(msg)
    State.Status = text
    table.insert(State.Logs, 1, os.date("%H:%M:%S") .. " | " .. text)
    if #State.Logs > 25 then
        table.remove(State.Logs)
    end
    print("[SAHRUL] " .. text)
end

-- Anti-AFK bawaan
player.Idled:Connect(function()
    if Config.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        pushLog("Anti-AFK triggered.")
    end
end)

-- =====================================================
-- HOOK AKSI GAME (Hubungkan ke remote/mekanik Growblox)
-- =====================================================
local function getCurrentWL()
    -- TODO: Ambil jumlah WL milik player dari RemoteFunction / Leaderstats / UI
    return 0
end

local function hasSeedInInventory()
    -- TODO: Cek apakah jumlah seed masih mencukupi
    return true
end

local function warpToWorld(worldName)
    if not worldName or worldName == "" then
        return false
    end
    pushLog("Warping ke world: " .. worldName)
    -- TODO: Panggil remote/event warp ke worldName
    task.wait(Config.WarpDelay)
    return true
end

local function doBreakStep()
    -- TODO: Panggil remote/aksi memecah blok di target/posisi
    task.wait(Config.BreakDelay)
end

local function doPutOrPlantStep()
    -- TODO: Panggil remote/aksi menaruh blok atau menanam seed
    task.wait(Config.PlaceDelay)
end

local function doCollectStep()
    -- TODO: Panggil remote/aksi mengambil drop/gem/seed sekitar
    task.wait(Config.CollectDelay)
end

local function doVendStep()
    -- TODO: Logika Fast Vend / beli-jual di vending bila diaktifkan
    task.wait(0.3)
end

local function doFishingStep()
    -- TODO: Logika Auto Fishing bila diaktifkan
    task.wait(0.3)
end

local function doRefillSeedStep()
    if Config.StorageWorld == "" then
        pushLog("StorageWorld kosong, refill dilewati.")
        return false
    end
    pushLog("Seed menipis -> ke StorageWorld: " .. Config.StorageWorld)
    warpToWorld(Config.StorageWorld)
    -- TODO: Ambil seed dari storage lalu kembali ke world rotasi aktif
    local targetWorld = Config.RotationWorlds[State.CurrentWorldIndex]
    if targetWorld then
        warpToWorld(targetWorld)
    end
    return true
end

local function doDepositWLStep()
    if Config.DepositWorld == "" then
        pushLog("DepositWorld kosong, setoran WL dilewati.")
        return
    end
    pushLog("Target WL tercapai (" .. tostring(Config.DepositAtWL) .. ") -> ke DepositWorld: " .. Config.DepositWorld)
    warpToWorld(Config.DepositWorld)
    -- TODO: Drop/setor WL di world setoran lalu kembali ke world rotasi
    local targetWorld = Config.RotationWorlds[State.CurrentWorldIndex]
    if targetWorld then
        warpToWorld(targetWorld)
    end
end

-- =====================================================
-- MAIN LOOP
-- =====================================================
local function startMainLoop()
    if State.Running then return end
    State.Running = true

    task.spawn(function()
        pushLog("Loop dimulai.")
        while Config.AutoFarm do
            if Config.AutoDepositWL and getCurrentWL() >= Config.DepositAtWL then
                doDepositWLStep()
            end

            if Config.AutoRefillSeed and not hasSeedInInventory() then
                local ok = doRefillSeedStep()
                if not ok then
                    Config.AutoFarm = false
                    break
                end
            end

            if Config.AutoRotation and #Config.RotationWorlds > 0 then
                local wName = Config.RotationWorlds[State.CurrentWorldIndex]
                if wName then
                    pushLog("Rotasi [" .. State.CurrentWorldIndex .. "/" .. #Config.RotationWorlds .. "]: " .. wName)
                end
            end

            if Config.AutoBreak then doBreakStep() end
            if Config.AutoPlace then doPutOrPlantStep() end
            if Config.AutoCollect then doCollectStep() end
            if Config.AutoVend then doVendStep() end
            if Config.AutoFishing then doFishingStep() end

            State.CyclesCompleted += 1
            task.wait(Config.LoopIdleDelay)
        end

        State.Running = false
        pushLog("Loop berhenti.")
    end)
end

-- =====================================================
-- UI MULTI-TAB (SAHRUL STORE)
-- =====================================================
if playerGui:FindFirstChild("SahrulHubUI") then
    playerGui.SahrulHubUI:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "SahrulHubUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 390, 0, 245)
mainFrame.Position = UDim2.new(0, 16, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 21, 29)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = gui

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -16, 0, 26)
header.Position = UDim2.new(0, 8, 0, 4)
header.BackgroundTransparency = 1
header.TextColor3 = Color3.fromRGB(255, 255, 255)
header.Font = Enum.Font.GothamBold
header.TextSize = 13
header.TextXAlignment = Enum.TextXAlignment.Left
header.Text = "SAHRUL STORE | Farm & Rotation Hub"
header.Parent = mainFrame

-- Sidebar Tab
local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.new(0, 105, 1, -36)
sideBar.Position = UDim2.new(0, 8, 0, 32)
sideBar.BackgroundColor3 = Color3.fromRGB(25, 29, 39)
sideBar.BorderSizePixel = 0
sideBar.Parent = mainFrame

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -125, 1, -36)
contentArea.Position = UDim2.new(0, 118, 0, 32)
contentArea.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
contentArea.BorderSizePixel = 0
contentArea.Parent = mainFrame

local tabNames = {"Dashboard", "Warping", "Automatic", "Auto Farm", "Settings"}
local pages = {}
local tabButtons = {}

local function switchTab(name)
    State.ActiveTab = name
    for tName, page in pairs(pages) do
        page.Visible = (tName == name)
    end
    for tName, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = (tName == name) and Color3.fromRGB(48, 115, 215) or Color3.fromRGB(34, 39, 52)
    end
end

for i, tName in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = UDim2.new(0, 5, 0, 6 + (i - 1) * 35)
    btn.BackgroundColor3 = Color3.fromRGB(34, 39, 52)
    btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Text = tName
    btn.Parent = sideBar
    tabButtons[tName] = btn

    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = contentArea
    pages[tName] = page

    btn.MouseButton1Click:Connect(function()
        switchTab(tName)
    end)
end

-- 1. Halaman Dashboard
local dashPage = pages["Dashboard"]
local masterBtn = Instance.new("TextButton")
masterBtn.Size = UDim2.new(1, -16, 0, 34)
masterBtn.Position = UDim2.new(0, 8, 0, 8)
masterBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
masterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
masterBtn.Font = Enum.Font.GothamBold
masterBtn.TextSize = 12
masterBtn.Text = "AUTO FARM: OFF"
masterBtn.Parent = dashPage

local dashInfo = Instance.new("TextLabel")
dashInfo.Size = UDim2.new(1, -16, 1, -52)
dashInfo.Position = UDim2.new(0, 8, 0, 48)
dashInfo.BackgroundTransparency = 1
dashInfo.TextColor3 = Color3.fromRGB(190, 200, 220)
dashInfo.Font = Enum.Font.Gotham
dashInfo.TextSize = 11
dashInfo.TextWrapped = true
dashInfo.TextXAlignment = Enum.TextXAlignment.Left
dashInfo.TextYAlignment = Enum.TextYAlignment.Top
dashInfo.Text = "Status: Idle"
dashInfo.Parent = dashPage

-- 2. Halaman Warping
local warpPage = pages["Warping"]
local rotInput = Instance.new("TextBox")
rotInput.Size = UDim2.new(1, -16, 0, 28)
rotInput.Position = UDim2.new(0, 8, 0, 10)
rotInput.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
rotInput.TextColor3 = Color3.fromRGB(255, 255, 255)
rotInput.PlaceholderText = "World Rotasi (contoh: W1,W2,W3)"
rotInput.Text = ""
rotInput.Font = Enum.Font.Gotham
rotInput.TextSize = 11
rotInput.ClearTextOnFocus = false
rotInput.Parent = warpPage

local storageInput = Instance.new("TextBox")
storageInput.Size = UDim2.new(1, -16, 0, 28)
storageInput.Position = UDim2.new(0, 8, 0, 44)
storageInput.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
storageInput.TextColor3 = Color3.fromRGB(255, 255, 255)
storageInput.PlaceholderText = "Storage World (ambil seed)"
storageInput.Text = ""
storageInput.Font = Enum.Font.Gotham
storageInput.TextSize = 11
storageInput.ClearTextOnFocus = false
storageInput.Parent = warpPage

local depositInput = Instance.new("TextBox")
depositInput.Size = UDim2.new(1, -16, 0, 28)
depositInput.Position = UDim2.new(0, 8, 0, 78)
depositInput.BackgroundColor3 = Color3.fromRGB(36, 42, 56)
depositInput.TextColor3 = Color3.fromRGB(255, 255, 255)
depositInput.PlaceholderText = "Deposit WL World (contoh: SETORWL)"
depositInput.Text = ""
depositInput.Font = Enum.Font.Gotham
depositInput.TextSize = 11
depositInput.ClearTextOnFocus = false
depositInput.Parent = warpPage

local applyWarpBtn = Instance.new("TextButton")
applyWarpBtn.Size = UDim2.new(1, -16, 0, 30)
applyWarpBtn.Position = UDim2.new(0, 8, 0, 114)
applyWarpBtn.BackgroundColor3 = Color3.fromRGB(50, 130, 210)
applyWarpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyWarpBtn.Font = Enum.Font.GothamBold
applyWarpBtn.TextSize = 11
applyWarpBtn.Text = "Simpan Pengaturan World"
applyWarpBtn.Parent = warpPage

local function parseCsv(text)
    local out = {}
    for item in string.gmatch(text or "", "[^,]+") do
        local clean = item:match("^%s*(.-)%s*$")
        if clean ~= "" then
            table.insert(out, clean)
        end
    end
    return out
end

applyWarpBtn.MouseButton1Click:Connect(function()
    Config.RotationWorlds = parseCsv(rotInput.Text)
    Config.StorageWorld = storageInput.Text:match("^%s*(.-)%s*$") or ""
    Config.DepositWorld = depositInput.Text:match("^%s*(.-)%s*$") or ""
    State.CurrentWorldIndex = 1
    pushLog("World disimpan (" .. tostring(#Config.RotationWorlds) .. " world rotasi).")
end)

-- Helper pembuat toggle di tab Automatic / Auto Farm / Settings
local function makeToggle(parent, yPos, labelText, configKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 28)
    btn.Position = UDim2.new(0, 8, 0, yPos)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = parent

    local function refresh()
        local active = Config[configKey]
        btn.Text = labelText .. ": " .. (active and "ON" or "OFF")
        btn.BackgroundColor3 = active and Color3.fromRGB(45, 150, 85) or Color3.fromRGB(65, 70, 85)
    end

    refresh()
    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        refresh()
        pushLog(labelText .. " -> " .. (Config[configKey] and "ON" or "OFF"))
    end)
end

-- 3. Halaman Automatic
makeToggle(pages["Automatic"], 10, "Auto Rotation", "AutoRotation")
makeToggle(pages["Automatic"], 44, "Auto Refill Seed", "AutoRefillSeed")
makeToggle(pages["Automatic"], 78, "Auto Deposit WL", "AutoDepositWL")
makeToggle(pages["Automatic"], 112, "Fast Vend", "AutoVend")
makeToggle(pages["Automatic"], 146, "Auto Fishing", "AutoFishing")

-- 4. Halaman Auto Farm
makeToggle(pages["Auto Farm"], 10, "Auto Break", "AutoBreak")
makeToggle(pages["Auto Farm"], 44, "Auto Place / Plant", "AutoPlace")
makeToggle(pages["Auto Farm"], 78, "Auto Collect", "AutoCollect")

-- 5. Halaman Settings
makeToggle(pages["Settings"], 10, "Anti-AFK", "AntiAFK")

masterBtn.MouseButton1Click:Connect(function()
    Config.AutoFarm = not Config.AutoFarm
    if Config.AutoFarm then
        if #Config.RotationWorlds == 0 and rotInput.Text ~= "" then
            Config.RotationWorlds = parseCsv(rotInput.Text)
        end
        masterBtn.Text = "AUTO FARM: ON"
        masterBtn.BackgroundColor3 = Color3.fromRGB(45, 155, 85)
        startMainLoop()
    else
        masterBtn.Text = "AUTO FARM: OFF"
        masterBtn.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
        pushLog("Dihentikan oleh pengguna.")
    end
end)

task.spawn(function()
    while gui.Parent do
        local recentLog = State.Logs[1] or "Belum ada log."
        local secondLog = State.Logs[2] or ""
        dashInfo.Text = string.format(
            "Status: %s\nSiklus: %d | World Rotasi: %d\nLog 1: %s\nLog 2: %s",
            State.Status,
            State.CyclesCompleted,
            #Config.RotationWorlds,
            recentLog,
            secondLog
        )
        task.wait(0.25)
    end
end)

switchTab("Dashboard")
pushLog("SAHRUL STORE Hub siap.")
