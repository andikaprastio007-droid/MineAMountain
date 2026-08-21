-- ========== MENU SNIPER ARENA (MOBILE VERSION) ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local TouchService = game:GetService("TouchService")

-- ========== SETTINGS ==========
local Settings = {
    Enabled = true,
    FOVRadius = 200,
    WallCheck = true,
    FireRate = 0.05,
    ESPEnabled = true,
    TracerEnabled = true,
    DistanceEnabled = true,
    HighlightEnabled = true,
}

-- ========== DETEKSI PERANGKAT ==========
local IsMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local IsTablet = IsMobile and UserInputService.TouchEnabled

-- ========== BUAT MENU MOBILE ==========
local function CreateMobileMenu()
    -- ScreenGui utama (lebih besar untuk HP)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SniperArenaMenuMobile"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true -- Biar fullscreen

    -- Frame utama (ukuran lebih besar untuk HP)
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 380, 0, 550) -- Lebih besar dari versi PC
    MainFrame.Position = UDim2.new(0.5, -190, 0.5, -275)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    MainFrame.BackgroundTransparency = 0.08
    MainFrame.BorderSizePixel = 2
    MainFrame.BorderColor3 = Color3.fromRGB(255, 105, 180)
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui

    -- Title Bar (lebih besar untuk sentuhan)
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 50)
    TitleBar.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    TitleBar.BackgroundTransparency = 0.2
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -60, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = "🎯 SNIPER ARENA"
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.TextSize = 22
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TitleBar

    -- Tombol Close (lebih besar)
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 45, 1, -10)
    CloseBtn.Position = UDim2.new(1, -50, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CloseBtn.BackgroundTransparency = 0.3
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 24
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Parent = TitleBar
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    -- Scroll Frame untuk konten (lebih besar)
    local ScrollFrame = Instance.new("ScrollingFrame")
    ScrollFrame.Size = UDim2.new(1, -20, 1, -60)
    ScrollFrame.Position = UDim2.new(0, 10, 0, 55)
    ScrollFrame.BackgroundTransparency = 1
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 700)
    ScrollFrame.ScrollBarThickness = 8
    ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 105, 180)
    ScrollFrame.Parent = MainFrame

    local UIList = Instance.new("UIListLayout")
    UIList.Padding = UDim.new(0, 12)
    UIList.SortOrder = Enum.SortOrder.LayoutOrder
    UIList.Parent = ScrollFrame

    -- ========== FUNGSI BUAT ELEMEN (versi touch-friendly) ==========
    local function CreateSection(text)
        local Section = Instance.new("TextLabel")
        Section.Size = UDim2.new(1, 0, 0, 35)
        Section.BackgroundTransparency = 1
        Section.Text = text
        Section.TextColor3 = Color3.fromRGB(255, 105, 180)
        Section.TextSize = 18
        Section.Font = Enum.Font.GothamBold
        Section.TextXAlignment = Enum.TextXAlignment.Left
        Section.Parent = ScrollFrame
        return Section
    end

    local function CreateToggle(text, settingName, default)
        local ToggleFrame = Instance.new("Frame")
        ToggleFrame.Size = UDim2.new(1, 0, 0, 45) -- Lebih tinggi untuk sentuhan
        ToggleFrame.BackgroundTransparency = 1
        ToggleFrame.Parent = ScrollFrame

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.6, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = text
        Label.TextColor3 = Color3.fromRGB(220, 220, 220)
        Label.TextSize = 16
        Label.Font = Enum.Font.Gotham
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.Parent = ToggleFrame

        local ToggleBtn = Instance.new("TextButton")
        ToggleBtn.Size = UDim2.new(0, 90, 0, 35) -- Lebih besar untuk jari
        ToggleBtn.Position = UDim2.new(1, -95, 0.5, -17.5)
        ToggleBtn.BackgroundColor3 = default and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        ToggleBtn.BorderSizePixel = 0
        ToggleBtn.Text = default and "ON" or "OFF"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        ToggleBtn.TextSize = 16
        ToggleBtn.Font = Enum.Font.GothamBold
        ToggleBtn.Parent = ToggleFrame

        -- Event sentuh dan klik
        ToggleBtn.MouseButton1Click:Connect(function()
            Settings[settingName] = not Settings[settingName]
            ToggleBtn.BackgroundColor3 = Settings[settingName] and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
            ToggleBtn.Text = Settings[settingName] and "ON" or "OFF"
        end)

        -- Untuk touch (HP)
        ToggleBtn.TouchTap:Connect(function()
            Settings[settingName] = not Settings[settingName]
            ToggleBtn.BackgroundColor3 = Settings[settingName] and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
            ToggleBtn.Text = Settings[settingName] and "ON" or "OFF"
        end)

        return ToggleBtn
    end

    local function CreateSlider(text, settingName, min, max, default)
        local SliderFrame = Instance.new("Frame")
        SliderFrame.Size = UDim2.new(1, 0, 0, 70) -- Lebih tinggi untuk sentuhan
        SliderFrame.BackgroundTransparency = 1
        SliderFrame.Parent = ScrollFrame

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, 0, 0, 30)
        Label.BackgroundTransparency = 1
        Label.Text = text .. ": " .. tostring(default)
        Label.TextColor3 = Color3.fromRGB(220, 220, 220)
        Label.TextSize = 16
        Label.Font = Enum.Font.Gotham
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.Parent = SliderFrame

        local SliderBar = Instance.new("Frame")
        SliderBar.Size = UDim2.new(1, 0, 0, 12) -- Lebih tebal untuk sentuhan
        SliderBar.Position = UDim2.new(0, 0, 0, 40)
        SliderBar.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        SliderBar.BorderSizePixel = 0
        SliderBar.Parent = SliderFrame

        local Fill = Instance.new("Frame")
        Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        Fill.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
        Fill.BorderSizePixel = 0
        Fill.Parent = SliderBar

        -- Tombol slider yang lebih besar
        local SliderBtn = Instance.new("TextButton")
        SliderBtn.Size = UDim2.new(1, 0, 1, 0)
        SliderBtn.BackgroundTransparency = 1
        SliderBtn.Parent = SliderBar

        local function UpdateSlider(input)
            local X = math.clamp(input.Position.X / SliderBar.AbsoluteSize.X, 0, 1)
            local Value = min + (max - min) * X
            Settings[settingName] = math.round(Value)
            Label.Text = text .. ": " .. tostring(Settings[settingName])
            Fill.Size = UDim2.new(X, 0, 1, 0)
        end

        -- Untuk sentuhan dan klik
        SliderBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                UpdateSlider(input)
                local conn
                conn = UserInputService.InputChanged:Connect(function(input2)
                    if input2.UserInputType == Enum.UserInputType.MouseMovement or input2.UserInputType == Enum.UserInputType.Touch then
                        UpdateSlider(input2)
                    end
                end)
                UserInputService.InputEnded:Connect(function(inputEnd)
                    if inputEnd.UserInputType == Enum.UserInputType.MouseButton1 or inputEnd.UserInputType == Enum.UserInputType.Touch then
                        conn:Disconnect()
                    end
                end)
            end
        end)
    end

    -- ========== INFO PERANGKAT ==========
    local DeviceInfo = Instance.new("TextLabel")
    DeviceInfo.Size = UDim2.new(1, 0, 0, 30)
    DeviceInfo.BackgroundTransparency = 1
    DeviceInfo.Text = IsMobile and "📱 Mobile Mode" or "🖥️ PC Mode"
    DeviceInfo.TextColor3 = Color3.fromRGB(100, 200, 255)
    DeviceInfo.TextSize = 14
    DeviceInfo.Font = Enum.Font.Gotham
    DeviceInfo.TextXAlignment = Enum.TextXAlignment.Center
    DeviceInfo.Parent = ScrollFrame

    -- ========== BUAT MENU ==========
    CreateSection("⚙️ MAIN SETTINGS")
    CreateToggle("Enable Aimbot & ESP", "Enabled", true)

    CreateSection("🎯 AIMBOT SETTINGS")
    CreateSlider("FOV Radius", "FOVRadius", 50, 500, 200)
    CreateToggle("Wall Check (Tembus Pandang)", "WallCheck", true)

    CreateSection("👁️ ESP SETTINGS")
    CreateToggle("ESP Enabled", "ESPEnabled", true)
    CreateToggle("Show Tracer (Garis)", "TracerEnabled", true)
    CreateToggle("Show Distance (Jarak)", "DistanceEnabled", true)
    CreateToggle("Show Highlight (Cahaya)", "HighlightEnabled", true)

    CreateSection("🎮 KONTROL")
    local KeyLabel = Instance.new("TextLabel")
    KeyLabel.Size = UDim2.new(1, 0, 0, 40)
    KeyLabel.BackgroundTransparency = 1
    KeyLabel.Text = "Tekan 2x di layar kiri atas\ntuk toggle menu"
    KeyLabel.TextColor3 = Color3.fromRGB(150, 150, 200)
    KeyLabel.TextSize = 15
    KeyLabel.Font = Enum.Font.Gotham
    KeyLabel.TextXAlignment = Enum.TextXAlignment.Center
    KeyLabel.Parent = ScrollFrame

    -- ========== DRAG MENU (Touch version) ==========
    local dragging = false
    local dragInput, dragStart, startPos

    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                local delta = input.Position - dragStart
                MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)

    -- ========== TOGGLE MENU DENGAN SENTUHAN (DOUBLE TAP) ==========
    local lastTapTime = 0
    local tapCount = 0

    UserInputService.TouchStarted:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        -- Deteksi double tap di area kiri atas
        local touchPos = input.Position
        if touchPos.X < 150 and touchPos.Y < 150 then
            tapCount = tapCount + 1
            if tapCount == 1 then
                lastTapTime = tick()
            elseif tapCount >= 2 and (tick() - lastTapTime) < 0.5 then
                MainFrame.Visible = not MainFrame.Visible
                tapCount = 0
            end
            task.wait(0.5)
            if (tick() - lastTapTime) > 0.5 then
                tapCount = 0
            end
        end
    end)

    print("✅ Menu Sniper Arena Mobile loaded!")
    print("📱 Double tap di layar kiri atas untuk toggle menu")
    
    return ScreenGui
end

-- ========== JALANKAN MENU ==========
local Menu = CreateMobileMenu()

-- ========== TOMBOL DARURAT (UNIVERSAL) ==========
-- Tombol kecil di pojok kiri atas untuk toggle
local EmergencyButton = Instance.new("TextButton")
EmergencyButton.Size = UDim2.new(0, 50, 0, 50)
EmergencyButton.Position = UDim2.new(0, 5, 0, 5)
EmergencyButton.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
EmergencyButton.BackgroundTransparency = 0.5
EmergencyButton.BorderSizePixel = 0
EmergencyButton.Text = "🎯"
EmergencyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EmergencyButton.TextSize = 24
EmergencyButton.Font = Enum.Font.GothamBold
EmergencyButton.Parent = game:GetService("CoreGui")
EmergencyButton.Visible = true

EmergencyButton.MouseButton1Click:Connect(function()
    if Menu then
        Menu.MainFrame.Visible = not Menu.MainFrame.Visible
    end
end)

-- Untuk touch
EmergencyButton.TouchTap:Connect(function()
    if Menu then
        Menu.MainFrame.Visible = not Menu.MainFrame.Visible
    end
end)