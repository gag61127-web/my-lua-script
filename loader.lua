
-- =================================
-- SAHRUL SCRIPT LOADER
-- Version: 1.0.0
-- =================================

local ScriptURL = "https://raw.githubusercontent.com/gag61127-web/my-lua-script/refs/heads/main/kocag.lua"

print("[SAHRUL] Starting loader...")

local success, result = pcall(function()
    local source = game:HttpGet(ScriptURL)
    
    if not source or source == "" then
        error("Script file is empty!")
    end

    local compiled, errorMessage = loadstring(source)

    if not compiled then
        error(errorMessage)
    end

    compiled()
end)

if success then
    print("[SAHRUL] Script loaded successfully!")
else
    warn("[SAHRUL] Error: " .. tostring(result))
end
