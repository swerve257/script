--[[
  ███╗   ███╗███╗   ███╗██████╗     ███████╗████████╗██╗   ██╗██████╗ ██╗ ██████╗ 
  ████╗ ████║████╗ ████║╚════██╗    ██╔════╝╚══██╔══╝██║   ██║██╔══██╗██║██╔═══██╗
  ██╔████╔██║██╔████╔██║ █████╔╝    ███████╗   ██║   ██║   ██║██║  ██║██║██║   ██║
  ██║╚██╔╝██║██║╚██╔╝██║██╔═══╝     ╚════██║   ██║   ██║   ██║██║  ██║██║██║   ██║
  ██║ ╚═╝ ██║██║ ╚═╝ ██║███████╗    ███████║   ██║   ╚██████╔╝██████╔╝██║╚██████╔╝
  ╚═╝     ╚═╝╚═╝     ╚═╝╚══════╝    ╚══════╝   ╚═╝    ╚═════╝ ╚═════╝ ╚═╝ ╚═════╝ 
                 [ MM2 UNIVERSAL EXECUTABLE SCRIPT - v2.5.0 ]
                 [ OPTIMISED FOR DELTA EXECUTOR & ALL UNIVERSAL INJECTORS ]
                 [ INTEGRATED HIGH-FIDELITY DELTA AUTOSHOOT TRIGGERS ]
--]]

-- // Configurations
local Config = {
    Aimbot = {
        Enabled = true,
        Smoothness = 5, -- Lower is snap, higher is smooth
        TargetPart = "Head", -- Head or HumanoidRootPart
        DrawFOV = true,
        FOVRadius = 80,
        Keybind = Enum.KeyCode.E,
        Priority = "Murderer/Sheriff", -- Distance, Crosshair, Murderer/Sheriff
        AutoShoot = false -- Shoot instantly upon target lock (Delta and universal executor compatible!)
    },
    ESP = {
        Enabled = true,
        Boxes = true,
        Names = true,
        Tracers = true,
        Roles = true,
        Distance = true,
        TracerOrigin = "Bottom", -- Bottom, Center, Mouse
        Colors = {
            Murderer = Color3.fromHex("#ef4444"),
            Sheriff = Color3.fromHex("#3b82f6"),
            Innocent = Color3.fromHex("#10b981")
        },
        Chams = true
    },
    Misc = {
        WalkSpeed = 16,
        JumpPower = 50,
        NoClip = false,
        Fly = false,
        AutoCoins = false
    }
}

-- // Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- // Game Info & Universal Fallback Detection
local IsMM2 = false
if game.PlaceId == 142823291 or game.Name:find("Murder Mystery") then
    IsMM2 = true
end

-- // Variables
local AimbotTarget = nil
local FOVCircle = nil
local ActiveESP = {}
local lastShotTime = 0

-- // Create FOV Circle using Drawing API
if Config.Aimbot.DrawFOV and Drawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Visible = Config.Aimbot.Enabled
    FOVCircle.Radius = Config.Aimbot.FOVRadius
    FOVCircle.Color = Color3.fromRGB(0, 255, 255)
    FOVCircle.Thickness = 1.5
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
end

-- // Functions to Identify Roles in MM2
local function GetPlayerRole(player)
    if not IsMM2 then return "Player" end
    if not player.Backpack then return "Innocent" end
    
    -- Check Backpack or Character for weapons
    local hasKnife = player.Backpack:FindFirstChild("Knife") or (player.Character and player.Character:FindFirstChild("Knife"))
    local hasGun = player.Backpack:FindFirstChild("Gun") or (player.Character and player.Character:FindFirstChild("Gun"))
    local hasRevolver = player.Backpack:FindFirstChild("Revolver") or (player.Character and player.Character:FindFirstChild("Revolver"))
    
    if hasKnife then
        return "Murderer"
    elseif hasGun or hasRevolver then
        return "Sheriff"
    end
    
    return "Innocent"
end

-- // Get Player Color helper
local function GetRoleColor(role)
    if role == "Murderer" then
        return Config.ESP.Colors.Murderer
    elseif role == "Sheriff" then
        return Config.ESP.Colors.Sheriff
    elseif role == "Player" then
        return Color3.fromRGB(0, 255, 230) -- Sleek cyan for non-MM2 games
    else
        return Config.ESP.Colors.Innocent
    end
end

-- // Helper: Calculate Distance
local function GetDistance(p1, p2)
    return math.round((p1 - p2).Magnitude)
end

-- // Aimbot Core: Get Closest Player inside FOV
local function GetClosestPlayer()
    local target = nil
    local shortestDistance = math.huge
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(Config.Aimbot.TargetPart) and player.Character:FindFirstChildOfClass("Humanoid") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            local role = GetPlayerRole(player)
            local characterPart = player.Character[Config.Aimbot.TargetPart]
            local screenPos, onScreen = Camera:WorldToViewportPoint(characterPart.Position)

            if onScreen then
                -- Priority checks
                local matchPriority = false
                if Config.Aimbot.Priority == "Murderer/Sheriff" and (role == "Murderer" or role == "Sheriff") then
                    matchPriority = true
                end

                if Config.Aimbot.DrawFOV then
                    local distToMouse = (Vector2.new(screenPos.X, screenPos.Y) - (UserInputService:GetMouseLocation() or screenCenter)).Magnitude
                    if distToMouse <= Config.Aimbot.FOVRadius then
                        if matchPriority or Config.Aimbot.Priority ~= "Murderer/Sheriff" or not IsMM2 then
                            if distToMouse < shortestDistance then
                                target = player
                                shortestDistance = distToMouse
                            end
                        end
                    end
                else
                    local rootDist = (characterPart.Position - LocalPlayer.Character.PrimaryPart.Position).Magnitude
                    if rootDist < shortestDistance then
                        if matchPriority or Config.Aimbot.Priority ~= "Murderer/Sheriff" or not IsMM2 then
                            target = player
                            shortestDistance = rootDist
                        end
                    end
                end
            end
        end
    end
    return target
end

-- // Toggle GUI Screen Elements (Draggable & Resizable with Full Page Controls)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MM2_Studio_Executor_GUI"
screenGui.ResetOnSpawn = false

-- Safe Parent Assignment to protect against limited execution environments
local parentSuccess, parentErr = pcall(function()
    screenGui.Parent = CoreGui
end)
if not parentSuccess then
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainHub"
mainFrame.Size = UDim2.new(0, 480, 0, 320)
mainFrame.Position = UDim2.new(0.5, -240, 0.5, -160)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Rounded corners
local guiCorner = Instance.new("UICorner")
guiCorner.CornerRadius = UDim.new(0, 10)
guiCorner.Parent = mainFrame

-- Title Bar
local titleFrame = Instance.new("Frame")
titleFrame.Name = "TitleBar"
titleFrame.Size = UDim2.new(1, 0, 0, 35)
titleFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
titleFrame.BorderSizePixel = 0
titleFrame.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = IsMM2 and "[MM2] Universal Script Hub v2.4.0" or "[Universal] Script Hub v2.4.0"
titleLabel.TextColor3 = Color3.fromRGB(0, 255, 230)
titleLabel.Font = Enum.Font.Code
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleFrame

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 30, 0, 25)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.Code
closeBtn.TextSize = 12
closeBtn.Parent = titleFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

-- Resizer Handle at Bottom Right
local resizeHandle = Instance.new("ImageButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.new(0, 16, 0, 16)
resizeHandle.Position = UDim2.new(1, -16, 1, -16)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Image = "rbxassetid://6031094067" -- Small drag grid icon
resizeHandle.Parent = mainFrame

local isResizing = false
local dragStartSize, dragStartPos

resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isResizing = true
        dragStartSize = mainFrame.Size
        dragStartPos = input.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isResizing and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStartPos
        local newWidth = math.clamp(dragStartSize.X.Offset + delta.X, 350, 850)
        local newHeight = math.clamp(dragStartSize.Y.Offset + delta.Y, 250, 600)
        mainFrame.Size = UDim2.new(0, newWidth, 0, newHeight)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isResizing = false
    end
end)

-- Content Sidebar
local sidebarFrame = Instance.new("Frame")
sidebarFrame.Size = UDim2.new(0, 120, 1, -45)
sidebarFrame.Position = UDim2.new(0, 10, 0, 40)
sidebarFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
sidebarFrame.Parent = mainFrame

local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 8)
sideCorner.Parent = sidebarFrame

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 5)
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Parent = sidebarFrame

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingLeft = UDim.new(0, 5)
sidebarPadding.PaddingRight = UDim.new(0, 5)
sidebarPadding.PaddingTop = UDim.new(0, 8)
sidebarPadding.PaddingBottom = UDim.new(0, 8)
sidebarPadding.Parent = sidebarFrame

-- Main Pages Container
local pagesContainer = Instance.new("Frame")
pagesContainer.Size = UDim2.new(1, -145, 1, -45)
pagesContainer.Position = UDim2.new(0, 135, 0, 40)
pagesContainer.BackgroundTransparency = 1
pagesContainer.Parent = mainFrame

-- Page Factory
local pages = {}
local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 100)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = pagesContainer

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingLeft = UDim.new(0, 5)
    pagePadding.PaddingRight = UDim.new(0, 5)
    pagePadding.PaddingTop = UDim.new(0, 5)
    pagePadding.PaddingBottom = UDim.new(0, 5)
    pagePadding.Parent = page

    pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, pageLayout.AbsoluteContentSize.Y + 20)
    end)

    pages[name] = page
    return page
end

-- Tab Creator
local firstTab = nil
local function CreateTab(name, page)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = name .. "Tab"
    tabBtn.Size = UDim2.new(1, 0, 0, 30)
    tabBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    tabBtn.BorderSizePixel = 0
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    tabBtn.Font = Enum.Font.Code
    tabBtn.TextSize = 12
    tabBtn.Parent = sidebarFrame

    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 6)
    tabCorner.Parent = tabBtn

    tabBtn.MouseButton1Click:Connect(function()
        for _, p in pairs(pages) do
            p.Visible = false
        end
        page.Visible = true
        for _, btn in ipairs(sidebarFrame:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
                btn.TextColor3 = Color3.fromRGB(180, 180, 180)
            end
        end
        tabBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
        tabBtn.TextColor3 = Color3.fromRGB(0, 255, 230)
    end)

    if not firstTab then
        firstTab = tabBtn
        page.Visible = true
        tabBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
        tabBtn.TextColor3 = Color3.fromRGB(0, 255, 230)
    end
end

-- Widget Section Creator
local function CreateSection(parent, text)
    local secFrame = Instance.new("Frame")
    secFrame.Size = UDim2.new(1, 0, 0, 22)
    secFrame.BackgroundTransparency = 1
    secFrame.Parent = parent

    local secLabel = Instance.new("TextLabel")
    secLabel.Size = UDim2.new(1, 0, 1, 0)
    secLabel.BackgroundTransparency = 1
    secLabel.Text = text:upper()
    secLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
    secLabel.Font = Enum.Font.Code
    secLabel.TextSize = 10
    secLabel.TextXAlignment = Enum.TextXAlignment.Left
    secLabel.Parent = secFrame
end

-- Widget Toggle Creator (Checkbox)
local function CreateToggle(parent, text, configTable, configKey, callback)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, 0, 0, 34)
    toggleFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    toggleFrame.Parent = parent

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(0, 4)
    tCorner.Parent = toggleFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 32, 0, 18)
    btn.Position = UDim2.new(1, -42, 0.5, -9)
    btn.BackgroundColor3 = configTable[configKey] and Color3.fromRGB(0, 180, 160) or Color3.fromRGB(45, 45, 55)
    btn.Text = ""
    btn.Parent = toggleFrame

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 4)
    bCorner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        configTable[configKey] = not configTable[configKey]
        btn.BackgroundColor3 = configTable[configKey] and Color3.fromRGB(0, 180, 160) or Color3.fromRGB(45, 45, 55)
        if callback then callback(configTable[configKey]) end
    end)
    
    return toggleFrame
end

-- Widget Slider Creator
local function CreateSlider(parent, text, min, max, configTable, configKey, callback)
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, 0, 0, 44)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    sliderFrame.Parent = parent

    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(0, 4)
    sCorner.Parent = sliderFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -80, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0, 70, 0, 20)
    valLabel.Position = UDim2.new(1, -80, 0, 2)
    valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(configTable[configKey])
    valLabel.TextColor3 = Color3.fromRGB(0, 255, 230)
    valLabel.Font = Enum.Font.Code
    valLabel.TextSize = 11
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Parent = sliderFrame

    local slideBar = Instance.new("Frame")
    slideBar.Size = UDim2.new(1, -20, 0, 5)
    slideBar.Position = UDim2.new(0, 10, 1, -12)
    slideBar.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    slideBar.BorderSizePixel = 0
    slideBar.Parent = sliderFrame

    local sBarCorner = Instance.new("UICorner")
    sBarCorner.CornerRadius = UDim.new(0, 3)
    sBarCorner.Parent = slideBar

    local slideProgress = Instance.new("Frame")
    local percent = math.clamp((configTable[configKey] - min) / (max - min), 0, 1)
    slideProgress.Size = UDim2.new(percent, 0, 1, 0)
    slideProgress.BackgroundColor3 = Color3.fromRGB(0, 180, 160)
    slideProgress.BorderSizePixel = 0
    slideProgress.Parent = slideBar

    local pCorner = Instance.new("UICorner")
    pCorner.CornerRadius = UDim.new(0, 3)
    pCorner.Parent = slideProgress

    local slideBtn = Instance.new("TextButton")
    slideBtn.Size = UDim2.new(0, 12, 0, 12)
    slideBtn.Position = UDim2.new(percent, -6, 0.5, -6)
    slideBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 230)
    slideBtn.Text = ""
    slideBtn.Parent = slideBar

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(1, 0)
    btnCorner.Parent = slideBtn

    local isDragging = false
    slideBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)

    local function update(input)
        local barX = slideBar.AbsolutePosition.X
        local barWidth = slideBar.AbsoluteSize.X
        local mouseX = input.Position.X
        local newPercent = math.clamp((mouseX - barX) / barWidth, 0, 1)
        local value = math.round(min + (newPercent * (max - min)))
        configTable[configKey] = value
        
        slideProgress.Size = UDim2.new(newPercent, 0, 1, 0)
        slideBtn.Position = UDim2.new(newPercent, -6, 0.5, -6)
        valLabel.Text = tostring(value)
        if callback then callback(value) end
    end

    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)

    return sliderFrame
end

-- Widget Selector Creator
local function CreateSelector(parent, text, options, configTable, configKey, callback)
    local selectorFrame = Instance.new("Frame")
    selectorFrame.Size = UDim2.new(1, 0, 0, 34)
    selectorFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    selectorFrame.Parent = parent

    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(0, 4)
    sCorner.Parent = selectorFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -120, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Code
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = selectorFrame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 20)
    btn.Position = UDim2.new(1, -110, 0.5, -10)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.TextColor3 = Color3.fromRGB(0, 255, 230)
    btn.Text = tostring(configTable[configKey])
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = selectorFrame

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 4)
    bCorner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        local curIdx = 1
        for i, opt in ipairs(options) do
            if tostring(opt) == tostring(configTable[configKey]) then
                curIdx = i
                break
            end
        end
        local nextIdx = (curIdx % #options) + 1
        configTable[configKey] = options[nextIdx]
        btn.Text = tostring(options[nextIdx])
        if callback then callback(options[nextIdx]) end
    end)

    return selectorFrame
end

-- // Instantiating the Tabs and Custom GUI Controls
local combatPage = CreatePage("Combat")
local visualsPage = CreatePage("Visuals")
local movementPage = CreatePage("Movement")

CreateTab("Combat", combatPage)
CreateTab("Visuals", visualsPage)
CreateTab("Movement", movementPage)

-- Populate Combat
CreateSection(combatPage, "Aimbot Lock-on")
CreateToggle(combatPage, "Enabled", Config.Aimbot, "Enabled", function(val)
    if FOVCircle then FOVCircle.Visible = val and Config.Aimbot.DrawFOV end
end)
CreateSelector(combatPage, "Target Part", {"Head", "HumanoidRootPart"}, Config.Aimbot, "TargetPart")
CreateSlider(combatPage, "Smoothness", 1, 25, Config.Aimbot, "Smoothness")
CreateSelector(combatPage, "Priority Target", {"Distance", "Crosshair", "Murderer/Sheriff"}, Config.Aimbot, "Priority")
CreateToggle(combatPage, "Instant Auto-Shoot (Delta)", Config.Aimbot, "AutoShoot")

CreateSection(combatPage, "FOV Boundary")
CreateToggle(combatPage, "Draw FOV Circle", Config.Aimbot, "DrawFOV", function(val)
    if FOVCircle then FOVCircle.Visible = val and Config.Aimbot.Enabled end
end)
CreateSlider(combatPage, "FOV Size Radius", 20, 400, Config.Aimbot, "FOVRadius", function(val)
    if FOVCircle then FOVCircle.Radius = val end
end)

-- Populate Visuals
CreateSection(visualsPage, "ESP Highlight Modes")
CreateToggle(visualsPage, "Global ESP Enabled", Config.ESP, "Enabled")
CreateToggle(visualsPage, "Glow Chams", Config.ESP, "Chams")

CreateSection(visualsPage, "Visual Extras")
CreateToggle(visualsPage, "Draw Full Boxes", Config.ESP, "Boxes")
CreateToggle(visualsPage, "Display Names", Config.ESP, "Names")
CreateToggle(visualsPage, "Draw Tracers", Config.ESP, "Tracers")
CreateToggle(visualsPage, "Display Game Distance", Config.ESP, "Distance")
if IsMM2 then
    CreateToggle(visualsPage, "Display MM2 Roles", Config.ESP, "Roles")
end

-- Populate Movement
CreateSection(movementPage, "Character Attributes")
CreateSlider(movementPage, "WalkSpeed Hack", 16, 150, Config.Misc, "WalkSpeed")
CreateSlider(movementPage, "JumpPower Hack", 50, 250, Config.Misc, "JumpPower")

CreateSection(movementPage, "Noclip & Flight")
CreateToggle(movementPage, "Noclip Hack", Config.Misc, "NoClip")
CreateToggle(movementPage, "Flight Hack Mode", Config.Misc, "Fly")
if IsMM2 then
    CreateSection(movementPage, "MM2 Specialized")
    CreateToggle(movementPage, "Auto-Collect Coins", Config.Misc, "AutoCoins")
end

-- // Quick Minimizing / Toggle visibility toggle via Keyboard Hook
local isGuiVisible = true
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        isGuiVisible = not isGuiVisible
        mainFrame.Visible = isGuiVisible
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    if FOVCircle then FOVCircle:Destroy() end
    -- Clean ESP states
    for _, esp in pairs(ActiveESP) do
        if esp.Highlight then esp.Highlight:Destroy() end
    end
end)

-- // ESP System Loop
local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "MM2_ESP_HL_" .. player.Name
    highlight.FillColor = GetRoleColor(GetPlayerRole(player))
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0.2
    
    local function ApplyHighlight()
         if player.Character and Config.ESP.Enabled then
             highlight.Adornee = player.Character
             highlight.Parent = player.Character
             highlight.FillColor = GetRoleColor(GetPlayerRole(player))
         else
             highlight.Parent = nil
         end
    end

    ApplyHighlight()
    player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        ApplyHighlight()
    end)

    ActiveESP[player.Name] = {
        Highlight = highlight,
        Player = player
    }
end

-- Hook up existing and new players for ESP
for _, player in ipairs(Players:GetPlayers()) do
    CreateESP(player)
end
Players.PlayerAdded:Connect(CreateESP)

Players.PlayerRemoving:Connect(function(player)
    if ActiveESP[player.Name] then
        if ActiveESP[player.Name].Highlight then
            ActiveESP[player.Name].Highlight:Destroy()
        end
        ActiveESP[player.Name] = nil
    end
end)

-- // Main Core Loop: WalkSpeed, JumpPower, Aimbot, ESP, Flight & Noclip Updates
RunService.RenderStepped:Connect(function()
    -- Maintain Wallhacks/ESP highlight colors and settings
    if Config.ESP.Enabled then
        for _, active in ipairs(ActiveESP) do
            local pl = active.Player
            if pl.Character and active.Highlight then
                active.Highlight.Enabled = true
                active.Highlight.FillColor = GetRoleColor(GetPlayerRole(pl))
                -- Enable / disable Chams base properties
                if not Config.ESP.Chams then
                    active.Highlight.FillTransparency = 1
                else
                    active.Highlight.FillTransparency = 0.5
                end
            end
        end
    else
        for _, active in pairs(ActiveESP) do
            if active.Highlight then active.Highlight.Enabled = false end
        end
    end

    -- Run Walkspeed and JumpPower Hacks
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        humanoid.WalkSpeed = Config.Misc.WalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.Misc.JumpPower
    end

    -- Run Noclip Hack
    if Config.Misc.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    -- Run Flight Hack
    if Config.Misc.Fly and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
        local pPart = LocalPlayer.Character.PrimaryPart
        pPart.Velocity = Vector3.new(0, 0, 0)
        local moveDir = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDir = moveDir + Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDir = moveDir - Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDir = moveDir - Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDir = moveDir + Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end
        
        if moveDir.Magnitude > 0 then
            pPart.CFrame = pPart.CFrame + (moveDir.Unit * (Config.Misc.WalkSpeed / 10))
        end
    end

    -- Smooth Aimbot lock-on mechanism
    if Config.Aimbot.Enabled then
        if FOVCircle then
            FOVCircle.Visible = Config.Aimbot.DrawFOV
            FOVCircle.Position = UserInputService:GetMouseLocation()
        end

        local isPressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or 
                          UserInputService:IsKeyDown(Config.Aimbot.Keybind)
        
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild(Config.Aimbot.TargetPart) then
            -- Auto-Shoot Trigger (Delta & Universal Executor compatible)
            if Config.Aimbot.AutoShoot then
                local currentTime = tick()
                if currentTime - lastShotTime >= 0.35 then
                    lastShotTime = currentTime
                    task.spawn(function()
                        local char = LocalPlayer.Character
                        if char then
                            -- Auto-equip gun tool if in backpack and activate
                            local tool = char:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
                            if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("revolver")) then
                                if tool.Parent == LocalPlayer.Backpack then
                                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                                    if humanoid then
                                        humanoid:EquipTool(tool)
                                    end
                                end
                                tool:Activate()
                            end
                            
                            -- Delta Executor visual click trigger emulation
                            if mouse1click then
                                mouse1click()
                            elseif mouse1down and mouse1up then
                                mouse1down()
                                task.wait(0.02)
                                mouse1up()
                            end
                        end
                    end)
                end
            end

            if isPressed then
                local targetPos = target.Character[Config.Aimbot.TargetPart].Position
                local currentCFrame = Camera.CFrame
                local lookAtCFrame = CFrame.new(currentCFrame.Position, targetPos)
                
                -- Smooth lerping based on smoothness factor
                local smoothFactor = 1 / math.clamp(Config.Aimbot.Smoothness, 1, 25)
                Camera.CFrame = currentCFrame:Lerp(lookAtCFrame, smoothFactor)
            end
        end
    else
        if FOVCircle then FOVCircle.Visible = false end
    end
end)

print("[Script Hub]: Execution successful! Press Right-Shift to show/hide GUI.")
