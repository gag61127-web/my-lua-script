-- SAHRUL STORE - Multi-Account Runner (Clean Base)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local Config = {
    Default = {
        AntiAFK = true,
        LowGraphics = true,
        AutoRotate = false, -- Aktifkan setelah logika arah/rotasi diuji
        LoopDelay = 0.25,
    },
    Accounts = {
        -- ["NamaAkun1"] = { LowGraphics = true, AutoRotate = false },
        -- ["NamaAkun2"] = { LowGraphics = true, AutoRotate = false },
    }
}

local function getAccountConfig()
    local cfg = {}
    for k, v in pairs(Config.Default) do
        cfg[k] = v
    end
    local custom = Config.Accounts[LocalPlayer.Name]
    if type(custom) == "table" then
        for k, v in pairs(custom) do
            cfg[k] = v
        end
    end
    return cfg
end

local cfg = getAccountConfig()

-- 1. Anti-AFK
if cfg.AntiAFK then
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

-- 2. Low Graphics
local function applyLowGraphics()
    if not cfg.LowGraphics then return end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj:Destroy()
        end
    end
end

-- 3. Placeholder Auto-Rotation
local function stepAutoRotate()
    if not cfg.AutoRotate then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- TODO: Atur arah/rotasi sesuai kebutuhan posisi atau target di game
end

local function isInWorld()
    return ReplicatedStorage:FindFirstChild("MenuRemotes") == nil
end

applyLowGraphics()

task.spawn(function()
    while true do
        if isInWorld() then
            if cfg.AutoRotate then
                pcall(stepAutoRotate)
            end
        end
        task.wait(cfg.LoopDelay)
    end
end)
