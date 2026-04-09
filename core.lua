-- ==========================================
-- ⚠️ BLOX FRUITS INVISIBLE SCROLLER AUTO-HOP ⚠️
-- HOSTED ON GITHUB
-- ==========================================
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

-- Read variables from your executor (Keeps webhooks private!)
local CFG = getgenv().HOP_CFG or {}
local WEBHOOK = CFG.Webhook or ""
local TARGET_REGION = CFG.Region or "Oregon"
local HOP_DELAY = CFG.HopDelay or 60
local SCRIPT_URL = CFG.ScriptUrl or ""

local req = request or http_request or (syn and syn.request)

local function sendLog(title, msg, color)
    if not req or WEBHOOK == "" then return end
    pcall(function()
        req({
            Url = WEBHOOK,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode({
                embeds = {{
                    title = title,
                    description = msg,
                    color = color or 0x9B59B6,
                    footer = {text="Invisible Scroller Active"}
                }}
            })
        })
    end)
end

local function ghostClick(target)
    pcall(function()
        if getconnections then
            for _, conn in pairs(getconnections(target.MouseButton1Click)) do conn:Fire() end
            for _, conn in pairs(getconnections(target.Activated)) do conn:Fire() end
        end
        if firesignal then
            firesignal(target.MouseButton1Click)
            firesignal(target.Activated)
        end
    end)
end

local function executeMasterHop()
    -- 1. TEAM SELECTION / AFK WAITING PHASE
    sendLog("⏳ Script Initialized", "Sleeping for " .. HOP_DELAY .. " seconds to allow Team Selection and map rendering...", 0x3498DB)
    task.wait(HOP_DELAY)

    local PlayerGui = lp:WaitForChild("PlayerGui")
    sendLog("🔍 Invisible Scan", "Waking up! Searching for background UI elements...", 0xF1C40F)

    -- 2. DYNAMIC SCAN (No Terminal Opening Required)
    local regionBox, refreshButton = nil, nil
    for _, obj in pairs(PlayerGui:GetDescendants()) do
        pcall(function()
            if obj:IsA("TextBox") then
                local ph, tx = string.lower(obj.PlaceholderText or ""), string.lower(obj.Text or "")
                if string.find(ph, "region") or string.find(tx, "region") then regionBox = obj end
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local tx = string.lower(obj.Text or "")
                if tx == "refresh" or string.find(tx, "refresh") then
                    if obj:IsA("TextButton") then refreshButton = obj
                    elseif obj.Parent and (obj.Parent:IsA("ImageButton") or obj.Parent:IsA("TextButton")) then refreshButton = obj.Parent end
                end
            end
        end)
    end

    if not regionBox or not refreshButton then return sendLog("❌ Failed", "Could not find background UI elements. Did the HUD load?", 0xE74C3C) end

    -- 3. INJECT & REFRESH (Background)
    regionBox.Text = TARGET_REGION
    pcall(function()
        if getconnections then for _, conn in pairs(getconnections(regionBox.FocusLost)) do conn:Fire(true) end end
        if firesignal then firesignal(regionBox.FocusLost, true) end
    end)

    task.wait(0.5)
    ghostClick(refreshButton)
    sendLog("⏳ Refreshing", "Injected " .. TARGET_REGION .. " invisibly. Waiting 3s for game to load servers...", 0x3498DB)
    
    task.wait(3) -- Give Blox Fruits extra time to fetch the list

    -- 4. GATHER ALL BUTTONS
    local joinButtons = {}
    for _, obj in pairs(PlayerGui:GetDescendants()) do
        pcall(function()
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                if string.lower(obj.Text or "") == "join" then
                    if obj:IsA("TextButton") then table.insert(joinButtons, obj)
                    elseif obj.Parent and (obj.Parent:IsA("ImageButton") or obj.Parent:IsA("TextButton")) then table.insert(joinButtons, obj.Parent) end
                end
            end
        end)
    end

    -- Filter out the hidden (0,0) templates
    local validJoins = {}
    for _, btn in pairs(joinButtons) do
        if btn.AbsolutePosition.Y > 0 then
            table.insert(validJoins, btn)
        end
    end

    -- 5. THE BOTTOM SCROLLER (Reverse Click)
    if #validJoins > 0 then
        sendLog("🚀 Target Locked", "Found " .. #validJoins .. " servers. Re-executing script and ghosting into the bottom servers!", 0x2ECC71)
        
        -- Queue the script for the next server so it creates an infinite loop
        local queue_teleport = queue_on_teleport or (syn and syn.queue_on_teleport)
        if queue_teleport and SCRIPT_URL ~= "" then
            pcall(function() queue_teleport("loadstring(game:HttpGet('" .. SCRIPT_URL .. "'))()") end)
        end

        -- Loop backwards! Start at the very last button and go up.
        local limit = math.min(3, #validJoins)
        local startIndex = #validJoins
        local endIndex = #validJoins - limit + 1
        
        for i = startIndex, endIndex, -1 do
            ghostClick(validJoins[i])
            task.wait(0.3)
        end
    else
        sendLog("❌ Empty", "No Join buttons found in the background. The server list might be empty.", 0xE74C3C)
    end
end

executeMasterHop()

