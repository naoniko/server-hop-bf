-- ==========================================
-- ⚠️ BLOX FRUITS SMART AUTO-HOPPER CORE ⚠️
-- HOSTED ON GITHUB
-- ==========================================
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

-- Dynamically read variables from the executor bootstrapper
local CFG = getgenv().HOP_CFG or {}
local WEBHOOK = CFG.Webhook or ""
local TARGET_REGION = CFG.Region or "Oregon"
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
                    footer = {text="Smart Player-Count Hopper"}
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

-- Extracts the player count from the server label (e.g. "Players: 8/12")
local function getPlayerCount(joinBtn)
    local container = joinBtn.Parent
    if container then
        for _, obj in pairs(container:GetDescendants()) do
            if obj:IsA("TextLabel") then
                local count = string.match(obj.Text, "Players: (%d+)/")
                if count then return tonumber(count) end
            end
        end
    end
    return 0 -- Default to 0 if it fails to read
end

local function executeMasterHop()
    local PlayerGui = lp:WaitForChild("PlayerGui")
    local main = PlayerGui:WaitForChild("Main")
    local browserFrame = main:FindFirstChild("ServerBrowser")

    -- 1. LEGITIMATE TERMINAL OPENER (Fixes the "Refreshing..." infinite loop)
    if browserFrame and not browserFrame.Visible then
        sendLog("🔍 Scanning", "Hunting for the physical Terminal button to trigger game network...", 0x3498DB)
        for _, obj in pairs(PlayerGui:GetDescendants()) do
            if obj:IsA("ImageButton") and obj.AbsolutePosition.X > 0 then
                local name = string.lower(obj.Name)
                if string.find(name, "server") or string.find(name, "browser") then
                    if not obj:IsDescendantOf(browserFrame) then
                        ghostClick(obj) 
                        break
                    end
                end
            end
        end
        task.wait(1.5) -- Wait for the animation to open and network to connect
    end

    -- 2. DYNAMIC SCAN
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

    if not regionBox or not refreshButton then 
        return sendLog("❌ Failed", "Could not find UI. Manual tap required.", 0xE74C3C) 
    end

    -- 3. INJECT & REFRESH
    regionBox.Text = TARGET_REGION
    pcall(function()
        if getconnections then for _, conn in pairs(getconnections(regionBox.FocusLost)) do conn:Fire(true) end end
        if firesignal then firesignal(regionBox.FocusLost, true) end
    end)

    task.wait(0.5)
    ghostClick(refreshButton)
    sendLog("⏳ Loading Servers", "Injected " .. TARGET_REGION .. ". Waiting 3 seconds for list to populate...", 0xF1C40F)
    
    task.wait(3)

    -- 4. SMART PLAYER-COUNT FILTER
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

    local validJoins = {}
    for _, btn in pairs(joinButtons) do
        if btn.AbsolutePosition.X > 0 and btn.AbsolutePosition.Y > 0 then
            local count = getPlayerCount(btn)
            -- ONLY accept servers that have 6, 7, 8, or 9 players to avoid Error 769!
            if count >= 6 and count <= 9 then
                table.insert(validJoins, btn)
            end
        end
    end

    -- 5. EXECUTE HOP
    if #validJoins > 0 then
        sendLog("🚀 Target Locked", "Found " .. #validJoins .. " servers with perfect capacity (6-9 players). Spamming teleports now!", 0x2ECC71)
        
        -- Auto-Re-Execution via bootstrapper link
        local queue_teleport = queue_on_teleport or (syn and syn.queue_on_teleport)
        if queue_teleport and SCRIPT_URL ~= "" then
            pcall(function() queue_teleport("loadstring(game:HttpGet('" .. SCRIPT_URL .. "'))()") end)
        end

        local limit = math.min(3, #validJoins)
        for i = 1, limit do
            ghostClick(validJoins[i])
            task.wait(0.3)
        end
    else
        sendLog("❌ No Ideal Servers", "Could not find any servers with 6-9 players. Try running it again.", 0xE74C3C)
    end
end

executeMasterHop()
