-- ========== SNIPER ARENA - MOBILE VERSION ==========
-- Script ini adalah versi mobile dari script asli imshrak/sniperarena
-- Mengganti Drawing dengan GUI untuk kompatibilitas dan kemudahan sentuhan

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PINK = Color3.fromRGB(255, 105, 180)
local ESP_MAX_DISTANCE = 500

-- ========== SETTINGS ==========
local Settings = {
    Enabled = true,
    FOVRadius = 200,
    WallCheck = true,
    FireRate = 0.05,
}

-- ========== DETEKSI MOBILE ==========
local IsMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

-- ========== BUAT GUI FOV (Lingkaran) ==========
local function CreateFOVCircle()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "FOVCircleMobile"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true

    local Circle = Instance.new("ImageLabel")
    Circle.Name = "FOVCircle"
    Circle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
    Circle.Position = UDim2.new(0.5, -Settings.FOVRadius, 0.5, -Settings.FOVRadius)
    Circle.BackgroundTransparency = 1
    Circle.Image = "rbxassetid://15617354357" -- Lingkaran transparan
    Circle.ImageColor3 = PINK
    Circle.ImageTransparency = 0.7
    Circle.Visible = Settings.Enabled
    Circle.ZIndex = 0
    Circle.Parent = ScreenGui

    -- Update ukuran dan posisi saat viewport berubah
    local function UpdateCircle()
        if not Circle.Parent then return end
        local ViewportSize = Camera.ViewportSize
        local Radius = Settings.FOVRadius
        Circle.Size = UDim2.new(0, Radius * 2, 0, Radius * 2)
        Circle.Position = UDim2.new(0.5, -Radius, 0.5, -Radius)
        Circle.Visible = Settings.Enabled
    end

    RunService.RenderStepped:Connect(UpdateCircle)
    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(UpdateCircle)

    return Circle
end

local FOVCircle = CreateFOVCircle()

-- ========== FUNGSI ESP MENGGUNAKAN HIGHLIGHT ==========
local ESPObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end

    -- Hanya gunakan Highlight untuk mobile (tidak pakai Drawing)
    local highlight = Instance.new("Highlight")
    highlight.FillColor = PINK
    highlight.OutlineColor = PINK
    highlight.FillTransparency = 0.8
    highlight.OutlineTransparency = 0
    highlight.Parent = game:GetService("CoreGui")

    -- Buat label jarak menggunakan GUI TextLabel
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Name = "ESP_" .. player.Name

    local DistanceLabel = Instance.new("TextLabel")
    DistanceLabel.Size = UDim2.new(0, 100, 0, 30)
    DistanceLabel.BackgroundTransparency = 1
    DistanceLabel.Text = ""
    DistanceLabel.TextColor3 = PINK
    DistanceLabel.TextSize = 14
    DistanceLabel.Font = Enum.Font.GothamBold
    DistanceLabel.TextStrokeTransparency = 0.5
    DistanceLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    DistanceLabel.Visible = false
    DistanceLabel.Parent = ScreenGui

    local function setAllVisibility(visible)
        highlight.Enabled = visible
        DistanceLabel.Visible = visible
    end

    local connection
    connection = RunService.RenderStepped:Connect(function()
        local character = player.Character
        if not character or not character:IsDescendantOf(workspace) or not LocalPlayer.Character then
            setAllVisibility(false)
            if not player:IsDescendantOf(Players) then
                highlight:Destroy()
                ScreenGui:Destroy()
                connection:Disconnect()
            end
            return
        end

        local head = character:FindFirstChild("Head")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        if head and humanoid and humanoid.Health > 0 then
            local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
            local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local distance = localRoot and (rootPart.Position - localRoot.Position).Magnitude or 0

            if onScreen and distance <= ESP_MAX_DISTANCE then
                highlight.Adornee = character
                highlight.Enabled = true

                -- Update posisi label jarak
                DistanceLabel.Position = UDim2.new(0, headPos.X - 50, 0, headPos.Y - 40)
                DistanceLabel.Text = math.floor(distance) .. "m"
                DistanceLabel.Visible = true
            else
                setAllVisibility(false)
            end
        else
            setAllVisibility(false)
        end
    end)

    -- Simpan untuk pembersihan
    table.insert(ESPObjects, {
        player = player,
        highlight = highlight,
        gui = ScreenGui,
        connection = connection
    })
end

for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end

Players.PlayerAdded:Connect(createESP)

Players.PlayerRemoving:Connect(function(player)
    for i, data in ipairs(ESPObjects) do
        if data.player == player then
            data.highlight:Destroy()
            data.gui:Destroy()
            data.connection:Disconnect()
            table.remove(ESPObjects, i)
            break
        end
    end
end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
end)

-- ========== KODE AIMBOT (SAMA SEPERTI ASLI) ==========
-- Bagian ini tidak diubah karena tidak bergantung pada Drawing
local EntityService = require(ReplicatedStorage.Remote.EntityService)
local ClientShootableComponent = require(ReplicatedStorage.Client.CombatController.ClientComponent.ClientShootableComponent)

local function IsVisible(TargetPart)
    if not Camera or not TargetPart then return false end

    local LocalChar = LocalPlayer.Character
    if not LocalChar then return false end

    local RaycastParamsInstance = RaycastParams.new()
    RaycastParamsInstance.FilterType = Enum.RaycastFilterType.Exclude
    RaycastParamsInstance.FilterDescendantsInstances = {LocalChar, TargetPart.Parent}
    RaycastParamsInstance.IgnoreWater = true

    local Origin = Camera.CFrame.Position
    local Direction = TargetPart.Position - Origin
    local Result = workspace:Raycast(Origin, Direction, RaycastParamsInstance)

    return Result == nil
end

local function GetEntityPosition(EntityModel)
    local TargetPart = EntityModel:FindFirstChild("Head")

    if TargetPart and TargetPart:IsA("BasePart") then
        return TargetPart, TargetPart.Position
    end

    return nil, nil
end

local function IsInFOV(WorldPosition)
    if not Camera then return false, math.huge end

    local ScreenPos, OnScreen = Camera:WorldToViewportPoint(WorldPosition)
    if not OnScreen then return false, math.huge end

    local CenterPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local Distance = (Vector2.new(ScreenPos.X, ScreenPos.Y) - CenterPos).Magnitude

    return Distance <= Settings.FOVRadius, Distance
end

local function GetClosestEnemyInFOV()
    local LocalEntity = EntityService.GetLocalEntity()
    if not LocalEntity or not LocalEntity.World or not LocalEntity.World.EntitiesByTeam then
        return nil
    end

    local ClosestTarget = nil
    local ClosestDistance = math.huge

    for _, TeamDict in pairs(LocalEntity.World.EntitiesByTeam) do
        local Items = TeamDict._items or TeamDict

        for _, Entity in pairs(Items) do
            if not EntityService.IsLocalEntity(Entity) and Entity:IsAlive() then
                local Inst = Entity.Instance
                local Character = (Inst and Inst:IsA("Player")) and Inst.Character or Inst

                if Character then
                    local Humanoid = Character:FindFirstChildOfClass("Humanoid")

                    if Humanoid and Humanoid.Health > 0 then
                        local Part, Position = GetEntityPosition(Character)

                        if Position then
                            local InFOV, Distance = IsInFOV(Position)

                            if InFOV and Distance < ClosestDistance then
                                if not Settings.WallCheck or IsVisible(Part) then
                                    ClosestTarget = { Part = Part, Position = Position }
                                    ClosestDistance = Distance
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return ClosestTarget
end

local SilentTarget = nil

local OrigLocalShoot = ClientShootableComponent.LocalShoot
local OrigOriginFn, OrigTargetFn

for i = 1, 20 do
    local success, val = pcall(debug.getupvalue, OrigLocalShoot, i)

    if success and type(val) == "function" then
        local testSuccess, ret1, ret2, ret3 = pcall(val)

        if testSuccess then
            if typeof(ret1) == "CFrame" and typeof(ret3) == "table" then
                OrigOriginFn = val
            elseif typeof(ret1) == "Vector3" and typeof(ret2) == "Instance" then
                OrigTargetFn = val
            end
        end
    end
end

if OrigOriginFn then
    local OldOriginFn
    OldOriginFn = hookfunction(OrigOriginFn, function(...)
        local cf, pos, meta = OldOriginFn(...)

        if SilentTarget and Settings.Enabled then
            return CFrame.lookAt(cf.Position, SilentTarget.Position), pos, meta
        end

        return cf, pos, meta
    end)
end

if OrigTargetFn then
    local OldTargetFn
    OldTargetFn = hookfunction(OrigTargetFn, function(...)
        if SilentTarget and Settings.Enabled then
            return SilentTarget.Position, SilentTarget.Part
        end

        return OldTargetFn(...)
    end)
end

local OldLocalShoot
OldLocalShoot = hookfunction(ClientShootableComponent.LocalShoot, function(Self, ...)
    if Settings.Enabled then
        SilentTarget = GetClosestEnemyInFOV()
    end

    local Result = OldLocalShoot(Self, ...)
    SilentTarget = nil

    return Result
end)

-- ========== MENU TOGGLE UNTUK MOBILE ==========
local function CreateMobileMenu()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SniperArenaMenuMobile"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true

    -- Tombol toggle di pojok kiri atas
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 60, 0, 60)
    ToggleBtn.Position = UDim2.new(0, 10, 0, 10)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    ToggleBtn.BackgroundTransparency = 0.3
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Text = "🎯"
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.TextSize = 30
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.Parent = ScreenGui

    -- Menu settings (sederhana)
    local MenuFrame = Instance.new("Frame")
    MenuFrame.Size = UDim2.new(0, 250, 0, 200)
    MenuFrame.Position = UDim2.new(0.5, -125, 0.5, -100)
    MenuFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    MenuFrame.BackgroundTransparency = 0.1
    MenuFrame.BorderSizePixel = 2
    MenuFrame.BorderColor3 = PINK
    MenuFrame.Visible = false
    MenuFrame.Parent = ScreenGui

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundTransparency = 1
    Title.Text = "⚙️ SETTINGS"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 18
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MenuFrame

    -- Tombol Close
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 5)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    CloseBtn.TextSize = 18
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Parent = MenuFrame
    CloseBtn.MouseButton1Click:Connect(function()
        MenuFrame.Visible = false
    end)

    -- Toggle Enable
    local EnableBtn = Instance.new("TextButton")
    EnableBtn.Size = UDim2.new(0.8, 0, 0, 40)
    EnableBtn.Position = UDim2.new(0.1, 0, 0, 50)
    EnableBtn.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    EnableBtn.BorderSizePixel = 0
    EnableBtn.Text = Settings.Enabled and "✅ ENABLED" or "❌ DISABLED"
    EnableBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    EnableBtn.TextSize = 16
    EnableBtn.Font = Enum.Font.GothamBold
    EnableBtn.Parent = MenuFrame
    EnableBtn.MouseButton1Click:Connect(function()
        Settings.Enabled = not Settings.Enabled
        EnableBtn.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        EnableBtn.Text = Settings.Enabled and "✅ ENABLED" or "❌ DISABLED"
    end)

    -- Slider FOV (sederhana dengan tombol +/-)
    local FOVLabel = Instance.new("TextLabel")
    FOVLabel.Size = UDim2.new(0.6, 0, 0, 30)
    FOVLabel.Position = UDim2.new(0.05, 0, 0, 100)
    FOVLabel.BackgroundTransparency = 1
    FOVLabel.Text = "FOV: " .. Settings.FOVRadius
    FOVLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    FOVLabel.TextSize = 14
    FOVLabel.Font = Enum.Font.Gotham
    FOVLabel.TextXAlignment = Enum.TextXAlignment.Left
    FOVLabel.Parent = MenuFrame

    local FOVMinus = Instance.new("TextButton")
    FOVMinus.Size = UDim2.new(0, 30, 0, 30)
    FOVMinus.Position = UDim2.new(0.7, 0, 0, 100)
    FOVMinus.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    FOVMinus.BorderSizePixel = 0
    FOVMinus.Text = "-"
    FOVMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
    FOVMinus.TextSize = 18
    FOVMinus.Font = Enum.Font.GothamBold
    FOVMinus.Parent = MenuFrame
    FOVMinus.MouseButton1Click:Connect(function()
        Settings.FOVRadius = math.max(50, Settings.FOVRadius - 10)
        FOVLabel.Text = "FOV: " .. Settings.FOVRadius
    end)

    local FOVPlus = Instance.new("TextButton")
    FOVPlus.Size = UDim2.new(0, 30, 0, 30)
    FOVPlus.Position = UDim2.new(0.85, 0, 0, 100)
    FOVPlus.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    FOVPlus.BorderSizePixel = 0
    FOVPlus.Text = "+"
    FOVPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
    FOVPlus.TextSize = 18
    FOVPlus.Font = Enum.Font.GothamBold
    FOVPlus.Parent = MenuFrame
    FOVPlus.MouseButton1Click:Connect(function()
        Settings.FOVRadius = math.min(500, Settings.FOVRadius + 10)
        FOVLabel.Text = "FOV: " .. Settings.FOVRadius
    end)

    -- Toggle WallCheck
    local WallBtn = Instance.new("TextButton")
    WallBtn.Size = UDim2.new(0.8, 0, 0, 35)
    WallBtn.Position = UDim2.new(0.1, 0, 0, 145)
    WallBtn.BackgroundColor3 = Settings.WallCheck and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    WallBtn.BorderSizePixel = 0
    WallBtn.Text = Settings.WallCheck and "WALL: ON" or "WALL: OFF"
    WallBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    WallBtn.TextSize = 14
    WallBtn.Font = Enum.Font.GothamBold
    WallBtn.Parent = MenuFrame
    WallBtn.MouseButton1Click:Connect(function()
        Settings.WallCheck = not Settings.WallCheck
        WallBtn.BackgroundColor3 = Settings.WallCheck and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        WallBtn.Text = Settings.WallCheck and "WALL: ON" or "WALL: OFF"
    end)

    -- Toggle menu
    ToggleBtn.MouseButton1Click:Connect(function()
        MenuFrame.Visible = not MenuFrame.Visible
    end)

    -- Untuk touch
    ToggleBtn.TouchTap:Connect(function()
        MenuFrame.Visible = not MenuFrame.Visible
    end)

    return ScreenGui
end

-- Jalankan menu mobile
local MobileMenu = CreateMobileMenu()

print("✅ Sniper Arena Mobile Loaded!")
print("📱 Tekan tombol 🎯 di pojok kiri atas untuk menu")