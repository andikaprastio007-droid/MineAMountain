-- ============================================
--  ANDIKA DUNGEON HELPER
--  Game: Iron Soul: Dungeon
--  Version: 1.0
--  Author: Andika Prastio
-- ============================================

-- ============================================
--  LOAD LIBRARY
-- ============================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()

-- ============================================
--  VARIABLES
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ============================================
--  GUI WINDOW (NAMA SUDAH DIGANTI)
-- ============================================
local Window = Library:CreateWindow({
    Title = "Andika Dungeon Helper",  -- Nama kamu
    Footer = "Created by Andika Prastio",
    AutoShow = true,
    NotifySide = "Right",
    ShowCustomCursor = false,
})

-- ============================================
--  TABS
-- ============================================
local CombatTab = Window:AddTab("Combat", "sword")
local FarmTab = Window:AddTab("Auto Farm", "pickaxe")
local ESPTab = Window:AddTab("ESP", "eye")
local MovementTab = Window:AddTab("Movement", "zap")
local MiscTab = Window:AddTab("Misc", "cog")
local HealthTab = Window:AddTab("Health", "heart")  -- Tab baru untuk Auto-Heal

-- ============================================
--  KONFIGURASI
-- ============================================
local Config = {
    AutoFarm = false,
    AutoDungeon = false,
    AutoSkill = false,
    AutoChest = false,
    AutoReplay = false,
    AutoSell = false,
    AutoHeal = false,
    HealAmount = 5,
    HealInterval = 0.1,
    ESPPlayers = false,
    ESPChests = false,
    ESPEggs = false,
    Walkspeed = 16,
    Jumppower = 50,
    Noclip = false,
    Fly = false,
    SafeMode = false,
}

-- ============================================
--  AUTO-HEAL SYSTEM
-- ============================================
local isMining = false
local autoHealEnabled = false
local healAmount = 5

local function healPlayer()
    local char = LocalPlayer.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if humanoid.Health < humanoid.MaxHealth then
        local newHealth = humanoid.Health + healAmount
        humanoid.Health = math.min(humanoid.MaxHealth, newHealth)
    end
end

-- Deteksi klik kiri
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local char = LocalPlayer.Character
        if char then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                isMining = true
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isMining = false
    end
end)

-- ============================================
--  AUTO FARM FUNCTIONS
-- ============================================
local function findMonsters()
    local monsters = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            if v:FindFirstChild("HumanoidRootPart") then
                table.insert(monsters, v)
            end
        end
    end
    return monsters
end

local function findChests()
    local chests = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("BasePart") and string.find(v.Name, "Chest") then
            table.insert(chests, v)
        end
    end
    return chests
end

local function attackMonster(monster)
    local char = LocalPlayer.Character
    if not char then return end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local targetHrp = monster:FindFirstChild("HumanoidRootPart")
    if not hrp or not targetHrp then return end
    
    hrp.CFrame = CFrame.new(targetHrp.Position + Vector3.new(0, 0, 5))
    task.wait(0.1)
    
    -- Simulate attack (klik)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    end
end

local function farmLoop()
    while Config.AutoFarm do
        local monsters = findMonsters()
        for _, monster in ipairs(monsters) do
            if not Config.AutoFarm then break end
            attackMonster(monster)
            task.wait(0.5)
        end
        task.wait(1)
    end
end

-- ============================================
--  ESP FUNCTIONS
-- ============================================
local espObjects = {}

local function createESP(part, color, name)
    if not part or not part.Parent then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name or "Target"
    label.TextColor3 = color or Color3.fromRGB(255, 0, 0)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard
    
    return billboard
end

local function updateESP()
    if Config.ESPPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp and not espObjects[hrp] then
                    espObjects[hrp] = createESP(hrp, Color3.fromRGB(255, 0, 0), player.Name)
                end
            end
        end
    end
    
    if Config.ESPChests then
        local chests = findChests()
        for _, chest in ipairs(chests) do
            if not espObjects[chest] then
                espObjects[chest] = createESP(chest, Color3.fromRGB(255, 215, 0), "Chest")
            end
        end
    end
end

-- ============================================
--  MOVEMENT FUNCTIONS
-- ============================================
local function setWalkspeed(speed)
    local char = LocalPlayer.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = speed
        end
    end
end

local function setJumppower(power)
    local char = LocalPlayer.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = power
        end
    end
end

local function toggleNoclip(state)
    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = not state
            end
        end
    end
end

-- ============================================
--  GUI: COMBAT TAB
-- ============================================
local combatSection = CombatTab:AddSection("Combat Settings")

combatSection:AddToggle("God Mode", {
    Default = false,
    Callback = function(state)
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.MaxHealth = state and math.huge or 100
                humanoid.Health = state and math.huge or 100
            end
        end
    end
})

combatSection:AddToggle("Auto Dodge", {
    Default = false,
    Callback = function(state)
        if state then
            -- Auto dodge logic
            RunService.Heartbeat:Connect(function()
                -- Implementasi sederhana
            end)
        end
    end
})

-- ============================================
--  GUI: AUTO FARM TAB
-- ============================================
local farmSection = FarmTab:AddSection("Auto Farm")

farmSection:AddToggle("Enable Auto Farm", {
    Default = false,
    Callback = function(state)
        Config.AutoFarm = state
        if state then
            task.spawn(farmLoop)
        end
    end
})

farmSection:AddToggle("Auto Dungeon", {
    Default = false,
    Callback = function(state)
        Config.AutoDungeon = state
    end
})

farmSection:AddToggle("Auto Skill", {
    Default = false,
    Callback = function(state)
        Config.AutoSkill = state
    end
})

farmSection:AddToggle("Auto Chest", {
    Default = false,
    Callback = function(state)
        Config.AutoChest = state
    end
})

farmSection:AddToggle("Auto Replay", {
    Default = false,
    Callback = function(state)
        Config.AutoReplay = state
    end
})

farmSection:AddToggle("Auto Sell", {
    Default = false,
    Callback = function(state)
        Config.AutoSell = state
    end
})

farmSection:AddToggle("Safe Mode", {
    Default = false,
    Callback = function(state)
        Config.SafeMode = state
    end
})

-- ============================================
--  GUI: ESP TAB
-- ============================================
local espSection = ESPTab:AddSection("ESP Settings")

espSection:AddToggle("ESP Players", {
    Default = false,
    Callback = function(state)
        Config.ESPPlayers = state
        if state then
            task.spawn(function()
                while Config.ESPPlayers do
                    updateESP()
                    task.wait(1)
                end
            end)
        else
            for obj, esp in pairs(espObjects) do
                pcall(function()
                    esp:Destroy()
                end)
                espObjects[obj] = nil
            end
        end
    end
})

espSection:AddToggle("ESP Chests", {
    Default = false,
    Callback = function(state)
        Config.ESPChests = state
        if state then
            task.spawn(function()
                while Config.ESPChests do
                    updateESP()
                    task.wait(1)
                end
            end)
        end
    end
})

espSection:AddToggle("ESP Eggs", {
    Default = false,
    Callback = function(state)
        Config.ESPEggs = state
    end
})

-- ============================================
--  GUI: MOVEMENT TAB
-- ============================================
local movementSection = MovementTab:AddSection("Movement Settings")

movementSection:AddSlider("Walkspeed", {
    Min = 16,
    Max = 100,
    Default = 16,
    Round = 1,
    Callback = function(value)
        Config.Walkspeed = value
        setWalkspeed(value)
    end
})

movementSection:AddSlider("Jump Power", {
    Min = 50,
    Max = 200,
    Default = 50,
    Round = 1,
    Callback = function(value)
        Config.Jumppower = value
        setJumppower(value)
    end
})

movementSection:AddToggle("Noclip", {
    Default = false,
    Callback = function(state)
        Config.Noclip = state
        toggleNoclip(state)
    end
})

movementSection:AddToggle("Fly", {
    Default = false,
    Callback = function(state)
        Config.Fly = state
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying, state)
                if state then
                    humanoid:ChangeState(Enum.HumanoidStateType.Flying)
                end
            end
        end
    end
})

-- ============================================
--  GUI: HEALTH TAB (AUTO-HEAL)
-- ============================================
local healthSection = HealthTab:AddSection("Auto Heal")

healthSection:AddToggle("Enable Auto-Heal", {
    Default = false,
    Callback = function(state)
        autoHealEnabled = state
        Config.AutoHeal = state
    end
})

healthSection:AddSlider("Heal Amount per Tick", {
    Min = 1,
    Max = 20,
    Default = 5,
    Round = 1,
    Callback = function(value)
        healAmount = value
        Config.HealAmount = value
    end
})

healthSection:AddSlider("Heal Interval (seconds)", {
    Min = 0.05,
    Max = 0.5,
    Default = 0.1,
    Round = 2,
    Callback = function(value)
        Config.HealInterval = value
    end
})

-- ============================================
--  GUI: MISC TAB
-- ============================================
local miscSection = MiscTab:AddSection("Misc Settings")

miscSection:AddButton("Teleport to Spawn", function()
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(0, 10, 0)
        end
    end
end)

miscSection:AddButton("Reset Character", function()
    LocalPlayer.Character = nil
    LocalPlayer:LoadCharacter()
end)

miscSection:AddButton("Rejoin Game", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)

-- ============================================
--  GUI: SETTINGS TAB
-- ============================================
local SettingsTab = Window:AddTab("Settings", "sliders-horizontal")

SettingsTab:AddSection("About")
SettingsTab:AddLabel("Andika Dungeon Helper")
SettingsTab:AddLabel("Version 1.0")
SettingsTab:AddLabel("Created by Andika Prastio")
SettingsTab:AddLabel("For educational purposes only")

-- ============================================
--  MAIN LOOP (AUTO-HEAL)
-- ============================================
RunService.Heartbeat:Connect(function(delta)
    if autoHealEnabled and isMining then
        healPlayer()
    end
    
    -- Update ESP terus menerus
    if Config.ESPPlayers or Config.ESPChests then
        updateESP()
    end
    
    -- Update movement
    if Config.Walkspeed ~= 16 then
        setWalkspeed(Config.Walkspeed)
    end
    if Config.Jumppower ~= 50 then
        setJumppower(Config.Jumppower)
    end
end)

-- ============================================
--  LOADING NOTIFICATION
-- ============================================
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Andika Dungeon Helper",
    Text = "Script loaded successfully!",
    Duration = 5,
})

print("========================================")
print("  ANDIKA DUNGEON HELPER")
print("  Created by: Andika Prastio")
print("  Version: 1.0")
print("  Game: Iron Soul: Dungeon")
print("========================================")
print("✅ Script loaded successfully!")
print("💡 Enjoy the game!")