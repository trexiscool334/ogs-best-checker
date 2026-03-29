local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

-- Wait for PlayerGui
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end

-- Theme Configuration
local themes = {
    Blue = Color3.fromRGB(0, 170, 255),
    Green = Color3.fromRGB(0, 255, 127),
    Purple = Color3.fromRGB(170, 0, 255),
    Black = Color3.fromRGB(200, 200, 200)
}
local currentTheme = themes.Blue

-- States
local trackedPlayer = nil
local spectating = false
local boxESP = false
local nameESP = false
local lastPos, realSpeed = nil, 0
local shots, hits = 0, 0
local boxes, labels = {}, {}

-- UI Setup
local gui = Instance.new("ScreenGui")
gui.Name = "OGSDetector"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Size = UDim2.new(0, 340, 0, 300)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Visible = false
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = main

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = currentTheme
titleBar.BorderSizePixel = 0
titleBar.Parent = main

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

-- Centered Title
local title = Instance.new("TextLabel")
title.Name = "TitleText"
title.Size = UDim2.new(1, 0, 1, 0)
title.Text = "OGS DETECTOR"
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.BackgroundTransparency = 1
title.Parent = titleBar

-- Minimize Button
local miniBtn = Instance.new("TextButton")
miniBtn.Name = "MiniButton"
miniBtn.Size = UDim2.new(0, 35, 1, 0)
miniBtn.Position = UDim2.new(1, -35, 0, 0)
miniBtn.Text = "_"
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextColor3 = Color3.new(1, 1, 1)
miniBtn.TextSize = 20
miniBtn.BackgroundTransparency = 1
miniBtn.Parent = titleBar

-- Restore Button (Hidden)
local restoreBtn = Instance.new("TextButton")
restoreBtn.Name = "RestoreBtn"
restoreBtn.Size = UDim2.new(0, 120, 0, 35)
restoreBtn.Position = UDim2.new(0.5, -60, 0, 20)
restoreBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
restoreBtn.Text = "SHOW HUB"
restoreBtn.Font = Enum.Font.GothamBold
restoreBtn.TextColor3 = currentTheme
restoreBtn.Visible = false
restoreBtn.Parent = gui
Instance.new("UICorner", restoreBtn).CornerRadius = UDim.new(0, 6)

miniBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    restoreBtn.Visible = true
end)

restoreBtn.MouseButton1Click:Connect(function()
    main.Visible = true
    restoreBtn.Visible = false
end)

-- Tabs Header
local tabHeader = Instance.new("Frame")
tabHeader.Name = "TabHeader"
tabHeader.Position = UDim2.new(0, 0, 0, 40)
tabHeader.Size = UDim2.new(1, 0, 0, 30)
tabHeader.BackgroundTransparency = 1
tabHeader.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabHeader

-- Tabs System
local tabButtons = {}
local frames = {}
local tabs = {"Scanner", "ESP", "Settings"}

for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Tab"
    btn.Size = UDim2.new(0, 90, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 14
    btn.Parent = tabHeader
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    local frame = Instance.new("Frame")
    frame.Name = name .. "Page"
    frame.Position = UDim2.new(0, 10, 0, 80)
    frame.Size = UDim2.new(1, -20, 1, -90)
    frame.BackgroundTransparency = 1
    frame.Visible = (i == 1)
    frame.Parent = main
    
    tabButtons[name] = btn
    frames[name] = frame
    
    if i == 1 then btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45) end

    btn.MouseButton1Click:Connect(function()
        for _, f in pairs(frames) do f.Visible = false end
        for _, b in pairs(tabButtons) do b.BackgroundColor3 = Color3.fromRGB(35, 35, 35) end
        frame.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end)
end

-- SCANNER PAGE
local scannerGrid = Instance.new("UIGridLayout")
scannerGrid.CellSize = UDim2.new(0.48, 0, 0, 60)
scannerGrid.CellPadding = UDim2.new(0.04, 0, 0.05, 0)
scannerGrid.Parent = frames["Scanner"]

local function createStat(name)
    local card = Instance.new("Frame")
    card.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    card.Parent = frames["Scanner"]
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
    
    local nameL = Instance.new("TextLabel")
    nameL.Size = UDim2.new(1, 0, 0.4, 0)
    nameL.Text = name
    nameL.TextColor3 = Color3.fromRGB(160, 160, 160)
    nameL.Font = Enum.Font.Gotham
    nameL.TextSize = 11
    nameL.BackgroundTransparency = 1
    nameL.Parent = card

    local valL = Instance.new("TextLabel")
    valL.Position = UDim2.new(0, 0, 0.4, 0)
    valL.Size = UDim2.new(1, 0, 0.6, 0)
    valL.Text = "0"
    valL.TextColor3 = currentTheme
    valL.Font = Enum.Font.GothamBold
    valL.TextSize = 18
    valL.BackgroundTransparency = 1
    valL.Parent = card
    return valL
end

local hVal = createStat("HEALTH")
local sVal = createStat("SPEED")
local aVal = createStat("ACCURACY")
local dVal = createStat("DISTANCE")

local specBtn = Instance.new("TextButton")
specBtn.Size = UDim2.new(1, 0, 0, 35)
specBtn.Position = UDim2.new(0, 0, 1, -35)
specBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
specBtn.Text = "SPECTATE: OFF"
specBtn.Font = Enum.Font.GothamBold
specBtn.TextColor3 = Color3.new(1, 1, 1)
specBtn.Parent = frames["Scanner"]
Instance.new("UICorner", specBtn).CornerRadius = UDim.new(0, 6)

-- ESP PAGE
local espList = Instance.new("UIListLayout")
espList.Padding = UDim.new(0, 8)
espList.Parent = frames["ESP"]

local function createToggle(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.Text = "   " .. name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = frames["ESP"]
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local indicator = Instance.new("Frame")
    indicator.AnchorPoint = Vector2.new(1, 0.5)
    indicator.Position = UDim2.new(0.95, 0, 0.5, 0)
    indicator.Size = UDim2.new(0, 12, 0, 12)
    indicator.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    indicator.Parent = btn
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        local state = callback()
        indicator.BackgroundColor3 = state and currentTheme or Color3.fromRGB(60, 60, 60)
    end)
end

createToggle("BOX ESP", function() boxESP = not boxESP return boxESP end)
createToggle("NAME/DISTANCE", function() nameESP = not nameESP return nameESP end)

-- SETTINGS PAGE
local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(1,0,0,30)
colorLabel.Text = "Accent Theme Color:"
colorLabel.Font = Enum.Font.GothamSemibold
colorLabel.TextColor3 = Color3.new(1,1,1)
colorLabel.BackgroundTransparency = 1
colorLabel.Parent = frames["Settings"]

local colorGrid = Instance.new("UIGridLayout")
colorGrid.CellSize = UDim2.new(0.48, 0, 0, 35)
colorGrid.CellPadding = UDim2.new(0.04, 0, 0.05, 0)
colorGrid.Parent = frames["Settings"]

local function updateGlobalTheme(color)
    currentTheme = color
    titleBar.BackgroundColor3 = color
    restoreBtn.TextColor3 = color
    hVal.TextColor3 = color
    sVal.TextColor3 = color
    aVal.TextColor3 = color
    dVal.TextColor3 = color
end

for name, color in pairs(themes) do
    local cBtn = Instance.new("TextButton")
    cBtn.Text = name
    cBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
    cBtn.TextColor3 = color
    cBtn.Font = Enum.Font.GothamBold
    cBtn.Parent = frames["Settings"]
    Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 6)
    cBtn.MouseButton1Click:Connect(function() updateGlobalTheme(color) end)
end

-- Logic - Spectate
specBtn.MouseButton1Click:Connect(function()
    spectating = not spectating
    specBtn.Text = "SPECTATE: " .. (spectating and "ON" or "OFF")
    specBtn.TextColor3 = spectating and currentTheme or Color3.new(1, 1, 1)
    if not spectating then
        local myHum = player.Character and player.Character:FindFirstChild("Humanoid")
        if myHum then camera.CameraSubject = myHum end
    end
end)

-- Logic - Click to Scan
mouse.Button1Down:Connect(function()
    shots += 1
    if mouse.Target then
        local char = mouse.Target:FindFirstAncestorOfClass("Model")
        local plr = game.Players:GetPlayerFromCharacter(char)
        if plr and plr ~= player then
            trackedPlayer = plr
            lastPos = nil
            hits += 1
        end
    end
end)

-- Main Loop
runService.RenderStepped:Connect(function()
    if spectating and trackedPlayer and trackedPlayer.Character then
        local hum = trackedPlayer.Character:FindFirstChild("Humanoid")
        if hum then camera.CameraSubject = hum end
    end

    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            if not boxes[plr] then
                pcall(function()
                    local box = Drawing.new("Square")
                    box.Thickness = 1.5
                    box.Filled = false
                    local text = Drawing.new("Text")
                    text.Size = 13
                    text.Center = true
                    text.Outline = true
                    text.Color = Color3.new(1, 1, 1)
                    boxes[plr] = box
                    labels[plr] = text
                end)
            end
            local root = plr.Character.HumanoidRootPart
            local pos, visible = camera:WorldToViewportPoint(root.Position)
            local box, text = boxes[plr], labels[plr]
            if visible and box then
                local size = 1000 / pos.Z
                if boxESP then
                    box.Size = Vector2.new(30 * size, 50 * size)
                    box.Position = Vector2.new(pos.X - box.Size.X / 2, pos.Y - box.Size.Y / 2)
                    box.Visible = true
                    box.Color = currentTheme
                else box.Visible = false end
                if nameESP and player.Character then
                    local dist = math.floor((player.Character.HumanoidRootPart.Position - root.Position).Magnitude)
                    text.Text = plr.Name .. " [" .. dist .. "m]"
                    text.Position = Vector2.new(pos.X, pos.Y - 30)
                    text.Visible = true
                else text.Visible = false end
            elseif box then
                box.Visible = false
                text.Visible = false
            end
        end
    end

    if trackedPlayer and trackedPlayer.Character and trackedPlayer.Character:FindFirstChild("Humanoid") then
        local humanoid = trackedPlayer.Character.Humanoid
        local root = trackedPlayer.Character:FindFirstChild("HumanoidRootPart")
        hVal.Text = math.floor(humanoid.Health) .. "%"
        if root then
            if lastPos then realSpeed = math.floor((root.Position - lastPos).Magnitude * 60) end
            lastPos = root.Position
            sVal.Text = realSpeed .. " m/s"
            if player.Character then
                local dist = math.floor((player.Character.HumanoidRootPart.Position - root.Position).Magnitude)
                dVal.Text = dist .. "m"
            end
        end
        aVal.Text = (shots > 0 and math.floor((hits / shots) * 100) or 0) .. "%"
    end
end)

-- Opening Animation
main.Size = UDim2.new(0, 0, 0, 0)
main.Visible = true
tweenService:Create(main, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 340, 0, 300)
}):Play()