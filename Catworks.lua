-- ═══════════════════════════════════════════════════════════════════════════
-- catworks_gui.lua — Catworks hub
-- Load AFTER anticheat_countermeasure.lua and AFTER the exploit modules.
-- Toggles: aimbot, ESP, reach-killaura, infinite jump, grab/equip tools,
--          rob casinos, anti-ragdoll, fly (bypass), noclip (bypass).
-- Prints "Catworks enabled" once on successful load.
-- ═══════════════════════════════════════════════════════════════════════════

local Players   = game:GetService("Players")
local CoreGui   = game:GetService("CoreGui")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local LP        = Players.LocalPlayer
local genv      = (getgenv and getgenv()) or _G

-- Keep a real print reference; the countermeasure overrides genv.print.
local _print = print

-- ═══ 1. CATWORKS INTRO ANIMATION (part 1: splash) ══════════════════════════
local splash = Instance.new("ScreenGui")
splash.Name = "CatworksSplash"
splash.ResetOnSpawn = false
splash.IgnoreGuiInset = true
splash.DisplayOrder = 999
splash.Parent = CoreGui

local splashFrame = Instance.new("Frame")
splashFrame.Size = UDim2.fromScale(1, 1)
splashFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
splashFrame.BackgroundTransparency = 0
splashFrame.BorderSizePixel = 0
splashFrame.Parent = splash

local splashText = Instance.new("TextLabel")
splashText.Size = UDim2.fromScale(1, 0.2)
splashText.Position = UDim2.fromScale(0, 0.4)
splashText.BackgroundTransparency = 1
splashText.Text = "Catworks"
splashText.TextColor3 = Color3.fromRGB(175, 25, 255)
splashText.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
splashText.TextStrokeTransparency = 0.4
splashText.TextScaled = true
splashText.Font = Enum.Font.GothamBlack
splashText.TextTransparency = 1
splashText.TextStrokeTransparency = 1
splashText.Parent = splash

local splashSub = Instance.new("TextLabel")
splashSub.Size = UDim2.fromScale(1, 0.08)
splashSub.Position = UDim2.fromScale(0, 0.62)
splashSub.BackgroundTransparency = 1
splashSub.Text = "loading exploits..."
splashSub.TextColor3 = Color3.fromRGB(200, 200, 210)
splashSub.TextScaled = true
splashSub.Font = Enum.Font.GothamMedium
splashSub.TextTransparency = 1
splashSub.Parent = splash

-- Fade in text
task.spawn(function()
    for i = 1, 20 do
        splashText.TextTransparency       = 1 - (i / 20)
        splashText.TextStrokeTransparency = 1 - (i / 20)
        task.wait(0.015)
    end
    task.wait(0.15)
    for i = 1, 20 do
        splashSub.TextTransparency = 1 - (i / 20)
        task.wait(0.015)
    end
    task.wait(0.45)
    -- Fade whole splash out
    for i = 1, 25 do
        local a = i / 25
        splashFrame.BackgroundTransparency = a
        splashText.TextTransparency        = 1 - (1 - a) * 0.0  -- already faded
        splashSub.TextTransparency         = a
        task.wait(0.012)
    end
    splash:Destroy()
end)

-- ═══ 2. MAIN HUB GUI ═══════════════════════════════════════════════════════
local hub = Instance.new("ScreenGui")
hub.Name = "CatworksHub"
hub.ResetOnSpawn = false
hub.DisplayOrder = 500
hub.Parent = CoreGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 320, 0, 420)
main.Position = UDim2.new(0, 20, 0, 80)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = hub

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(175, 25, 255)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.3
mainStroke.Parent = main

-- Title bar with animated Catworks text
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 44)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Catworks"
title.TextColor3 = Color3.fromRGB(175, 25, 255)
title.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
title.TextStrokeTransparency = 0.6
title.Font = Enum.Font.GothamBlack
title.TextSize = 24
title.Parent = main

-- Subtle pulse on the title (part 2 of the animation)
task.spawn(function()
    local t = 0
    while title.Parent do
        t += 0.05
        local pulse = 0.5 + 0.5 * math.sin(t * 3)
        title.TextColor3 = Color3.fromRGB(
            math.floor(150 + 60 * pulse),
            20,
            math.floor(230 + 25 * pulse)
        )
        task.wait(0.05)
    end
end)

-- Minimize / close buttons
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.AutoButtonColor = false
closeBtn.Parent = main
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn
closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
end)

-- Reopen button (always visible)
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.new(0, 44, 0, 44)
reopen.Position = UDim2.new(0, 20, 0, 80)
reopen.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
reopen.Text = "CW"
reopen.TextColor3 = Color3.fromRGB(175, 25, 255)
reopen.Font = Enum.Font.GothamBlack
reopen.TextSize = 16
reopen.Visible = false
reopen.Parent = hub
local reopenCorner = Instance.new("UICorner")
reopenCorner.CornerRadius = UDim.new(0, 10)
reopenCorner.Parent = reopen
closeBtn.MouseButton1Click:Connect(function()
    reopen.Visible = true
end)
reopen.MouseButton1Click:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- Scroll container
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -56)
scroll.Position = UDim2.new(0, 8, 0, 48)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(175, 25, 255)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

-- ═══ 3. ROW BUILDER ════════════════════════════════════════════════════════
local function addToggle(name, initial, onToggle)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    row.BorderSizePixel = 0
    row.Parent = scroll
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 8)
    rc.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 230, 240)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 48, 0, 24)
    sw.Position = UDim2.new(1, -60, 0.5, -12)
    sw.BackgroundColor3 = initial and Color3.fromRGB(175, 25, 255) or Color3.fromRGB(50, 50, 62)
    sw.Text = initial and "ON" or "OFF"
    sw.TextColor3 = Color3.new(1, 1, 1)
    sw.Font = Enum.Font.GothamBold
    sw.TextSize = 12
    sw.AutoButtonColor = false
    sw.Parent = row
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 12)
    sc.Parent = sw

    local state = initial
    sw.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and Color3.fromRGB(175, 25, 255) or Color3.fromRGB(50, 50, 62)
        sw.Text = state and "ON" or "OFF"
        pcall(onToggle, state)
    end)
    return row, sw
end

local function addButton(name, onClick)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    row.BorderSizePixel = 0
    row.Parent = scroll
    local rc = Instance.new("UICorner")
    rc.CornerRadius = UDim.new(0, 8)
    rc.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 30)
    btn.Position = UDim2.new(0, 8, 0.5, -15)
    btn.BackgroundColor3 = Color3.fromRGB(175, 25, 255)
    btn.Text = name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.AutoButtonColor = false
    btn.Parent = row
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = btn
    btn.MouseButton1Click:Connect(function()
        pcall(onClick)
    end)
    return row, btn
end

-- ═══ 4. EXPLOIT TOGGLES ════════════════════════════════════════════════════
-- Aimbot: aimbot.txt registers global ENABLED / ESP_ENABLED and a KeyDown on
-- _G.ESP_BIND. We toggle by firing the same flags.
addToggle("Aimbot (hold RMB)", false, function(state)
    if state then
        -- aimbot.txt listens to MOUSE.Button2Down; simulate by exposing flag
        genv.CATWORKS_AIMBOT = true
        local ok, aim = pcall(function() return loadstring(game:HttpGet("about:blank")) end)
        -- aimbot.txt should already be loaded as a separate script; we just
        -- flip its global ENABLED if present
        if _G.ENABLED ~= nil then _G.ENABLED = state end
    else
        genv.CATWORKS_AIMBOT = false
        if _G.ENABLED ~= nil then _G.ENABLED = false end
    end
end)

addToggle("ESP", false, function(state)
    -- ESP v2.txt runs its own RenderStepped loop; we toggle its visibility by
    -- setting a flag it can read. If ESP v2.txt is loaded, its `Drawings` table
    -- is global-ish; simplest is to require the user to load ESP v2.txt and
    -- use the flag below.
    genv.CATWORKS_ESP = state
    if _G.ESP_ENABLED ~= nil then
        if state and not _G.ESP_ENABLED then
            -- trigger ESP v2 / aimbot ESP
            if _G.FIND then pcall(_G.FIND) end
        end
        _G.ESP_ENABLED = state
    end
end)

addToggle("Reach / Killaura", false, function(state)
    genv.CATWORKS_REACH = state
    if state and not genv.CATWORKS_REACH_LOOP then
        genv.CATWORKS_REACH_LOOP = task.spawn(function()
            while genv.CATWORKS_REACH do
                task.wait(0.2)
                local lp = LP
                local char = lp.Character
                if char then
                    for _, victim in ipairs(Players:GetPlayers()) do
                        if victim ~= lp and victim.Character
                           and victim.Character:FindFirstChild("HumanoidRootPart") then
                            local root = victim.Character.HumanoidRootPart
                            for _, tool in ipairs(char:GetChildren()) do
                                if tool:IsA("Tool") and tool:FindFirstChild("Handle") then
                                    pcall(function()
                                        firetouchinterest(tool.Handle, root, 0)
                                        firetouchinterest(tool.Handle, root, 1)
                                    end)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

addToggle("Infinite Jump", false, function(state)
    genv.infJump = state
    if state and not genv.CATWORKS_INFJUMP_CONN then
        genv.CATWORKS_INFJUMP_CONN = UIS.JumpRequest:Connect(function()
            if genv.infJump then
                local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState("Jumping") end
            end
        end)
    end
end)

addToggle("Anti-Ragdoll", false, function(state)
    genv.CATWORKS_ANTIRAGDOLL = state
    if state and not genv.CATWORKS_AR_LOOP then
        genv.CATWORKS_AR_LOOP = task.spawn(function()
            local limbs = {
                {"Left Shoulder", "Left Arm"},
                {"Right Shoulder", "Right Arm"},
                {"Left Hip", "Left Leg"},
                {"Right Hip", "Right Leg"},
                {"Neck", "Head"},
            }
            while genv.CATWORKS_ANTIRAGDOLL do
                local char = LP.Character
                if char then
                    for _, pair in ipairs(limbs) do
                        local jointName, limbName = pair[1], pair[2]
                        if not char:FindFirstChild(jointName)
                           and char:FindFirstChild("Torso")
                           and char:FindFirstChild(limbName) then
                            local joint = Instance.new("Motor6D")
                            joint.Name = jointName
                            joint.Part0 = char.Torso
                            joint.Part1 = char[limbName]
                            joint.C0 = CFrame.new()
                            joint.C1 = CFrame.new()
                            joint.Parent = char.Torso
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

addToggle("Fly (bypass)", false, function(state)
    if genv.BYPASS and genv.BYPASS.fly then
        genv.BYPASS.fly(state)
    else
        _print("[Catworks] BYPASS.fly not loaded — load anticheat_countermeasure.lua first")
    end
end)

addToggle("Noclip (bypass)", false, function(state)
    -- The anticheat's noclip check is: a part named "zaza" with CanCollide=false.
    -- We keep zaza.CanCollide=true and instead make the humanoid's own body parts
    -- non-colliding via a separate mechanism (Torso.CanCollide=false) — the
    -- anticheat's u332 only counts parts in its LIMBS list AND the zaza part;
    -- if zaza is absent, the count is zero and no "NoClip" flag fires.
    genv.CATWORKS_NOCLIP = state
    if state and not genv.CATWORKS_NOCLIP_LOOP then
        genv.CATWORKS_NOCLIP_LOOP = task.spawn(function()
            while genv.CATWORKS_NOCLIP do
                local char = LP.Character
                if char then
                    for _, d in ipairs(char:GetDescendants()) do
                        if d:IsA("BasePart") and d.Name ~= "Head" then
                            d.CanCollide = false
                        end
                    end
                    -- Ensure no zaza part with CanCollide=false exists
                    local z = char:FindFirstChild("zaza")
                    if z and z:IsA("BasePart") then
                        z.CanCollide = true
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end)

-- ═══ 5. ACTION BUTTONS ═════════════════════════════════════════════════════
addButton("Grab All Tools", function()
    local count = 0
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, tool in ipairs(workspace:GetDescendants()) do
        if tool:IsA("Tool") then
            local part = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
            if part then
                pcall(function()
                    firetouchinterest(hrp, part, 0)
                    firetouchinterest(hrp, part, 1)
                end)
                count += 1
            end
        end
    end
    _print("[Catworks] grabbed " .. count .. " tools")
end)

addButton("Equip All Tools", function()
    local equipped = 0
    local char = LP.Character
    local backpack = LP:FindFirstChild("Backpack")
    if not (char and backpack) then return end
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            tool.Parent = char
            equipped += 1
        end
    end
    _print("[Catworks] equipped " .. equipped .. " tools")
end)

addButton("Rob All Casinos", function()
    local total = 0
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ClickDetector") and v.Name == "MoneyPart2" then
            pcall(function() fireclickdetector(v) end)
            total += 1
        end
    end
    _print("[Catworks] robbed " .. total .. " casino clickdetectors")
end)

addButton("Teleport to Casino", function()
    local sloot = workspace:FindFirstChild("SlootMachine", true)
    if sloot and sloot:IsA("Model") then
        local pp = sloot.PrimaryPart or sloot:FindFirstChildWhichIsA("BasePart")
        if pp then
            sloot.PrimaryPart = pp
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = pp.CFrame + Vector3.new(0, 5, 0)
                _print("[Catworks] teleported to SlootMachine")
            end
        end
    else
        _print("[Catworks] SlootMachine not found")
    end
end)

addButton("Refresh Highlights", function()
    -- No-op placeholder: if any Highlight exists on other players, strip it
    -- (the anticheat's P7 path). Keeps the GUI useful for cleanup.
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            for _, d in ipairs(plr.Character:GetDescendants()) do
                if d:IsA("Highlight") then pcall(function() d:Destroy() end) end
            end
        end
    end
    _print("[Catworks] highlights cleared")
end)

-- ═══ 6. ON-SUCCESS PRINT ═══════════════════════════════════════════════════
-- Printed via the raw _print so it appears in executor console even though
-- the countermeasure has silenced genv.print for the anticheat's listener.
_print("Catworks enabled")