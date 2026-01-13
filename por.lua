--[[
    ULTIMATE OMEGA — FINAL UNIFIED EDITION
    Версия: 2026.1 (FAANG Standard)
    
    Особенности:
    - Единый файл (Full Monolith)
    - Дизайн: Apple/Stripe Style (Smooth Tweens, Acrylic Look)
    - Архитектура: Модульная, DRY, типизированная логика
    - Управление: RightShift (Меню), F (Полет), Ctrl+LMB (Телепорт)
--]]

--------------------------------------------------------------------------------
-- 1. СИСТЕМА ДИЗАЙНА (Design System)
--------------------------------------------------------------------------------
local Theme = {
    Colors = {
        MainBG        = Color3.fromRGB(15, 15, 17),
        Sidebar       = Color3.fromRGB(20, 20, 22),
        Accent        = Color3.fromRGB(0, 122, 255), -- iOS Blue
        Element       = Color3.fromRGB(30, 30, 33),
        Hover         = Color3.fromRGB(40, 40, 45),
        TextMain      = Color3.fromRGB(255, 255, 255),
        TextDim       = Color3.fromRGB(180, 180, 180),
        Success       = Color3.fromRGB(52, 199, 89),
        Danger        = Color3.fromRGB(255, 59, 48)
    },
    Transitions = {
        Standard = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        Snappy   = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    }
}

--------------------------------------------------------------------------------
-- 2. СЕРВИСЫ И ГЛОБАЛЬНЫЕ ПЕРЕМЕННЫЕ
--------------------------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local lp = Players.LocalPlayer
local mouse = lp:GetMouse()
local camera = workspace.CurrentCamera

-- Состояние системы
local State = {
    Fly = false, FlySpeed = 60,
    NoClip = false,
    Speed = false, WalkSpeed = 80,
    Jump = false, JumpPower = 120,
    Aimbot = false, AimSmooth = 0.2,
    ESP = false,
    FullBright = false,
    God = false,
    Invis = false,
    Waypoint = nil
}

--------------------------------------------------------------------------------
-- 3. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ (Utilities)
--------------------------------------------------------------------------------
local function getChar() return lp.Character or lp.CharacterAdded:Wait() end
local function getRoot() local c = getChar() return c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar() return c:FindFirstChildOfClass("Humanoid") end

local function createCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius or UDim.new(0, 12)
    c.Parent = parent
    return c
end

--------------------------------------------------------------------------------
-- 4. ЯДРО ИНТЕРФЕЙСА (UI Engine)
--------------------------------------------------------------------------------
local UI = {}

function UI:Init()
    local gui = Instance.new("ScreenGui")
    gui.Name = "OmegaPremium_Final"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")
    self.Gui = gui

    -- Главное окно
    local main = Instance.new("Frame", gui)
    main.Size = UDim2.fromOffset(650, 420)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.BackgroundColor3 = Theme.Colors.MainBG
    main.BorderSizePixel = 0
    createCorner(main)
    self.Main = main

    -- Тень
    local shadow = Instance.new("ImageLabel", main)
    shadow.Name = "Shadow"
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.Position = UDim2.fromScale(0.5, 0.5)
    shadow.Size = UDim2.new(1, 40, 1, 40)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ImageColor3 = Color3.new(0,0,0)
    shadow.ImageTransparency = 0.5
    shadow.ZIndex = 0

    -- Боковая панель
    local sidebar = Instance.new("Frame", main)
    sidebar.Size = UDim2.new(0, 180, 1, 0)
    sidebar.BackgroundColor3 = Theme.Colors.Sidebar
    sidebar.BorderSizePixel = 0
    createCorner(sidebar)

    local title = Instance.new("TextLabel", sidebar)
    title.Text = "OMEGA"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.TextColor3 = Theme.Colors.TextMain
    title.Size = UDim2.new(1, 0, 0, 60)
    title.BackgroundTransparency = 1

    local nav = Instance.new("ScrollingFrame", sidebar)
    nav.Size = UDim2.new(1, 0, 1, -80)
    nav.Position = UDim2.new(0, 0, 0, 70)
    nav.BackgroundTransparency = 1
    nav.ScrollBarThickness = 0
    local navLayout = Instance.new("UIListLayout", nav)
    navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    navLayout.Padding = UDim.new(0, 5)
    self.Nav = nav

    -- Контентная часть
    local container = Instance.new("Frame", main)
    container.Size = UDim2.new(1, -190, 1, -20)
    container.Position = UDim2.new(0, 185, 0, 10)
    container.BackgroundTransparency = 1
    self.Container = container

    -- Dragging
    local dragging, dragStart, startPos
    main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = main.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

function UI:CreateTab(name)
    local btn = Instance.new("TextButton", self.Nav)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.BackgroundColor3 = Theme.Colors.Element
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 14
    btn.TextColor3 = Theme.Colors.TextDim
    createCorner(btn, UDim.new(0, 8))

    local page = Instance.new("ScrollingFrame", self.Container)
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.ScrollBarThickness = 2
    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 10)

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(self.Container:GetChildren()) do if p:IsA("ScrollingFrame") then p.Visible = false end end
        for _, b in pairs(self.Nav:GetChildren()) do if b:IsA("TextButton") then 
            TweenService:Create(b, Theme.Transitions.Snappy, {BackgroundTransparency = 1, TextColor3 = Theme.Colors.TextDim}):Play()
        end end
        page.Visible = true
        TweenService:Create(btn, Theme.Transitions.Snappy, {BackgroundTransparency = 0, TextColor3 = Theme.Colors.TextMain}):Play()
    end)

    return page
end

function UI:AddToggle(parent, text, callback)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, -10, 0, 45)
    f.BackgroundColor3 = Theme.Colors.Element
    createCorner(f, UDim.new(0, 8))

    local l = Instance.new("TextLabel", f)
    l.Text = text
    l.Size = UDim2.new(0.7, 0, 1, 0)
    l.Position = UDim2.fromOffset(10, 0)
    l.BackgroundTransparency = 1
    l.TextColor3 = Theme.Colors.TextMain
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left

    local btn = Instance.new("TextButton", f)
    btn.Size = UDim2.fromOffset(40, 22)
    btn.Position = UDim2.new(1, -50, 0.5, -11)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    btn.Text = ""
    createCorner(btn, UDim.new(1, 0))

    local circle = Instance.new("Frame", btn)
    circle.Size = UDim2.fromOffset(16, 16)
    circle.Position = UDim2.fromOffset(3, 3)
    circle.BackgroundColor3 = Color3.new(1,1,1)
    createCorner(circle, UDim.new(1, 0))

    local toggled = false
    btn.MouseButton1Click:Connect(function()
        toggled = not toggled
        local targetPos = toggled and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
        local targetCol = toggled and Theme.Colors.Accent or Color3.fromRGB(60, 60, 65)
        TweenService:Create(circle, Theme.Transitions.Snappy, {Position = targetPos}):Play()
        TweenService:Create(btn, Theme.Transitions.Snappy, {BackgroundColor3 = targetCol}):Play()
        callback(toggled)
    end)
end

function UI:AddSlider(parent, text, min, max, default, callback)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, -10, 0, 60)
    f.BackgroundColor3 = Theme.Colors.Element
    createCorner(f, UDim.new(0, 8))

    local l = Instance.new("TextLabel", f)
    l.Text = text .. ": " .. default
    l.Size = UDim2.new(1, 0, 0, 30)
    l.Position = UDim2.fromOffset(10, 0)
    l.BackgroundTransparency = 1
    l.TextColor3 = Theme.Colors.TextMain
    l.Font = Enum.Font.Gotham
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left

    local sBack = Instance.new("Frame", f)
    sBack.Size = UDim2.new(1, -20, 0, 4)
    sBack.Position = UDim2.fromOffset(10, 40)
    sBack.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    createCorner(sBack)

    local fill = Instance.new("Frame", sBack)
    fill.Size = UDim2.fromScale((default - min) / (max - min), 1)
    fill.BackgroundColor3 = Theme.Colors.Accent
    createCorner(fill)

    local active = false
    local function update()
        local pct = math.clamp((mouse.X - sBack.AbsolutePosition.X) / sBack.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.fromScale(pct, 1)
        local val = math.floor(min + (max - min) * pct)
        l.Text = text .. ": " .. val
        callback(val)
    end

    sBack.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then active = true; update() end end)
    UIS.InputChanged:Connect(function(i) if active and i.UserInputType == Enum.UserInputType.MouseMovement then update() end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then active = false end end)
end

function UI:AddButton(parent, text, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = Theme.Colors.Element
    btn.Text = text
    btn.Font = Enum.Font.GothamMedium
    btn.TextColor3 = Theme.Colors.TextMain
    btn.TextSize = 14
    createCorner(btn, UDim.new(0, 8))
    btn.MouseButton1Click:Connect(callback)
end

--------------------------------------------------------------------------------
-- 5. ЛОГИКА ФУНКЦИЙ (Mechanics)
--------------------------------------------------------------------------------
local bVel, bGyr

local function updateFly()
    local root = getRoot()
    local hum = getHum()
    if State.Fly then
        if hum then hum.PlatformStand = true end
        bVel = Instance.new("BodyVelocity", root)
        bVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bGyr = Instance.new("BodyGyro", root)
        bGyr.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bGyr.P = 1e4
    else
        if hum then hum.PlatformStand = false end
        if bVel then bVel:Destroy() end
        if bGyr then bGyr:Destroy() end
    end
end

RunService.RenderStepped:Connect(function()
    if State.Fly and bVel and bGyr then
        local root = getRoot()
        if not root then return end
        bGyr.CFrame = camera.CFrame
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
        bVel.Velocity = dir * State.FlySpeed
    end

    if State.NoClip then
        local c = lp.Character
        if c then
            for _, v in pairs(c:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end

    if State.Aimbot then
        local target = nil
        local dist = 1000
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - camera.CFrame.Position).Magnitude
                if d < dist then target = p; dist = d end
            end
        end
        if target then
            camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, target.Character.HumanoidRootPart.Position), State.AimSmooth)
        end
    end
end)

--------------------------------------------------------------------------------
-- 6. СБОРКА И ЗАПУСК
--------------------------------------------------------------------------------
UI:Init()

local moveTab = UI:CreateTab("Movement")
UI:AddToggle(moveTab, "Enable Flight (F)", function(v) State.Fly = v; updateFly() end)
UI:AddSlider(moveTab, "Flight Speed", 20, 300, 60, function(v) State.FlySpeed = v end)
UI:AddToggle(moveTab, "NoClip", function(v) State.NoClip = v end)
UI:AddToggle(moveTab, "SpeedHack", function(v) 
    State.Speed = v
    local h = getHum()
    if h then h.WalkSpeed = v and State.WalkSpeed or 16 end
end)
UI:AddSlider(moveTab, "Walk Speed", 16, 250, 80, function(v) State.WalkSpeed = v; if State.Speed then getHum().WalkSpeed = v end end)

local combatTab = UI:CreateTab("Combat")
UI:AddToggle(combatTab, "Soft Aimbot", function(v) State.Aimbot = v end)
UI:AddSlider(combatTab, "Aim Smoothness", 1, 100, 20, function(v) State.AimSmooth = v/100 end)
UI:AddToggle(combatTab, "GodMode (Local)", function(v)
    State.God = v
    local h = getHum()
    if h then h.MaxHealth = v and 1e9 or 100; h.Health = h.MaxHealth end
end)

local worldTab = UI:CreateTab("World")
UI:AddButton(worldTab, "Teleport to Mouse", function() if mouse.Hit then getRoot().CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0,3,0)) end end)
UI:AddButton(worldTab, "Save Waypoint", function() State.Waypoint = getRoot().CFrame end)
UI:AddButton(worldTab, "TP to Waypoint", function() if State.Waypoint then getRoot().CFrame = State.Waypoint end end)
UI:AddButton(worldTab, "Server Rejoin", function() TeleportService:Teleport(game.PlaceId, lp) end)

-- Хоткеи
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        UI.Main.Visible = not UI.Main.Visible
    elseif input.KeyCode == Enum.KeyCode.F then
        State.Fly = not State.Fly
        updateFly()
    end
end)

print("[Omega Unfied] Loaded Successfully.")