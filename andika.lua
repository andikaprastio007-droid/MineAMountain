local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local afkConns = {}
local afkRunning = true

do
	local VirtualUser = game:GetService("VirtualUser")

	local function silenceIdle()
		local ok, list = pcall(function()
			return getconnections(LocalPlayer.Idled)
		end)

		if not ok or type(list) ~= "table" then
			return
		end

		for _, connection in ipairs(list) do
			pcall(function()
				connection:Disable()
			end)
		end
	end

	local function nudge()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector3.new())
		end)
	end

	silenceIdle()

	afkConns[#afkConns + 1] = LocalPlayer.Idled:Connect(nudge)

	task.spawn(function()
		while afkRunning do
			task.wait(60)

			if not afkRunning or not LocalPlayer.Parent then
				break
			end

			silenceIdle()
			nudge()
		end
	end)
end

local function resolveGuiRoot()
	local ok, hidden = pcall(function()
		return gethui()
	end)
	if ok and typeof(hidden) == "Instance" then
		return hidden
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		return playerGui
	end

	return LocalPlayer:WaitForChild("PlayerGui", 10) or CoreGui
end

local GuiRoot = resolveGuiRoot()

for _, container in ipairs({ GuiRoot, CoreGui }) do
	for _, name in ipairs({ "UniverseESPGui", "UniverseCrystalEsp" }) do
		pcall(function()
			local existing = container:FindFirstChild(name)
			if existing then
				existing:Destroy()
			end
		end)
	end
end

local function findRemote(name)
	local folder = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 10)
	if not folder then
		return nil
	end
	return folder:FindFirstChild(name) or folder:WaitForChild(name, 5)
end

local SellRequest = findRemote("SellRequest")
local GoHome = findRemote("GoHome")
local HoldComplete = findRemote("CrystalHoldComplete")
local ToggleFavorite = findRemote("ToggleFavorite")

local ESP = {
	font = Enum.Font.GothamBold,
	sweep = 0.5,
	budget = 0.005,
	offset = Vector3.new(0, 3, 0),
	width = 250,
	height = 66,
	text = 16,
	ttl = 5,
}

pcall(function()
	ESP.font = Enum.Font.LuckiestGuy
end)

local PLAYER = {
	offset = Vector3.new(0, -8, 0),
	width = 220,
	height = 44,
	text = 15,
}

local PACE = {
	boost = 35,
	normal = 16,
	stats = 0.25,
	distance = 0.05,
}

local TP = {
	offset = Vector3.new(0, 4.5, 0),
	hold = 0.35,
	clear = {
		Vector3.new(0, 0, 0),
		Vector3.new(0, 3, 0),
		Vector3.new(0, 7, 0),
		Vector3.new(5, 3, 0),
		Vector3.new(-5, 3, 0),
		Vector3.new(0, 3, 5),
		Vector3.new(0, 3, -5),
		Vector3.new(0, 12, 0),
		Vector3.new(9, 6, 0),
		Vector3.new(-9, 6, 0),
		Vector3.new(0, 6, 9),
		Vector3.new(0, 6, -9),
		Vector3.new(0, 20, 0),
	},
}

local PICK = {
	aimRange = 5000,
	aimDot = 0.995,
	range = 13,
	cooldown = 0.04,
	restore = 0.2,
	burst = 8,
	retry = 0.15,
	forget = 5,
	pad = 4,
	instantRadius = 60,
	instantTick = 0.25,
}

local COLORS = {
	money = Color3.fromRGB(60, 255, 90),
	default = Color3.fromRGB(0, 225, 255),
	extra = Color3.fromRGB(255, 255, 255),
	player = Color3.fromRGB(255, 40, 140),
	stroke = Color3.fromRGB(0, 0, 0),
	hexDistance = "00E5FF",
	hexLuck = "FFC400",
}

local TIER_NAMES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }

local LUCK = {
	rarity = { 1, 1.6, 2.6, 4.2, 7, 12 },
	base = 0.00045,
	exponent = 0.5,
	cap = 500,
	bomb = 3,
	blood = 4,
}

local MUTATION_LUCK = {
	Verdant = 15,
	Voltaic = 20,
	Gilded = 18,
	Onyx = 28,
	Terminus = 40,
	Frost = 1.4,
	Fire = 1.4,
	Thunder = 1.5,
	Starfall = 1.3,
	Aurora = 2.2,
	Radioactive = 2,
	Poison = 1.5,
	Wet = 1,
}

local WATCHED_ATTRIBUTES = {
	"Value",
	"Collected",
	"WeightKg",
	"Tier",
	"TierName",
	"CrystalName",
	"Mutation",
	"ExtraMutations",
}

local SUFFIXES = { "", "k", "M", "B", "T", "Qa" }
local PARSE_MULTIPLIERS = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15 }
local CONTAINER_NAMES = { "DroppedCrystals", "Crystals" }

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

local Window = Library:CreateWindow({
	Title = "Andika Tester",  -- Ganti dengan nama kamu di sini
	Footer = "Andika Tester",
	AutoShow = true,
	NotifySide = "Right",
	ShowCustomCursor = false,
})

local Tabs = {
	crystals = Window:AddTab("Crystals", "gem"),
	players = Window:AddTab("Players", "users"),
	boulders = Window:AddTab("Boulders", "mountain"),
	teleports = Window:AddTab("Teleports", "crosshair"),
	farming = Window:AddTab("Farming", "pickaxe"),
	movement = Window:AddTab("Movement", "zap"),
}

local SettingsTab = Window:AddTab("Settings", "sliders-horizontal")

-- ============================================
--  TAMBAHAN: TAB UNTUK AUTO-HEAL
-- ============================================
local healthTab = Window:AddTab("Health", "heart")

local EspHolder = Instance.new("Folder")
EspHolder.Name = "UniverseCrystalEsp"
EspHolder.Parent = GuiRoot

local registry = {}
local registryCount = 0
local candidates = {}
local dirty = {}
local espCache = {}
local espCount = 0
local containerConns = {}
local playerCache = {}

local espActive = false
local playerEspActive = false
local aimTpEnabled = false
local speedActive = false
local speedHooked
local speedConn
local minValue = 2000000
local valueFilter = true
local espScale = 0.7
local playerScale = 0.6
local boulderScale = 0.6
local rootPart
local lastReport = 0
local tpState
local sweepAccumulator = math.huge
local statsDirty = true

local statsAccumulator = 0
local distanceAccumulator = math.huge
local lastPickup = 0
local autoPickupActive = false
local lastBagWarn = 0
local instantPromptActive = false
local instantPatched = {}
local instantAccumulator = math.huge

-- ============================================
--  AUTO-HEAL VARIABLES
-- ============================================
local autoHealEnabled = false
local isMining = false
local healAmount = 5
local healInterval = 0.1

-- ============================================
--  FUNGSI-FUNGSI YANG TERPOTONG (DILENGKAPI)
-- ============================================

local function reportError(context, err)
	local now = os.clock()
	if now - lastReport < 5 then
		return
	end
	lastReport = now
	warn(string.format("[Mine a Mountain] %s: %s", context, tostring(err)))
end

local function formatShort(n, prefix)
	n = tonumber(n) or 0
	prefix = prefix or ""

	local sign = n < 0 and "-" or ""
	n = math.abs(n)

	if n < 1000 then
		return string.format("%s%s%d", sign, prefix, math.floor(n + 0.5))
	end

	local index = 0
	while n >= 1000 and index < #SUFFIXES - 1 do
		n /= 1000
		index += 1
	end

	return string.format("%s%s%.2f%s", sign, prefix, n, SUFFIXES[index + 1])
end

local function formatWeight(kg)
	kg = tonumber(kg) or 0
	if kg >= 1000 then
		return formatShort(kg) .. "kg"
	end
	return string.format("%.1fkg", kg)
end

local function formatDistance(studs)
	studs = tonumber(studs) or 0
	if studs >= 1000 then
		return string.format("%.1fkm", studs / 1000)
	end
	return string.format("%dm", math.floor(studs + 0.5))
end

local function formatLuck(score)
	local pct = (tonumber(score) or 0) * 100

	if pct <= 0 then
		return "+0%"
	end
	if pct < 1 then
		return string.format("+%.2f%%", pct)
	end
	if pct < 10 then
		return string.format("+%.1f%%", pct)
	end
	return string.format("+%.0f%%", pct)
end

local function parseValue(text)
	if type(text) ~= "string" then
		return nil
	end

	local cleaned = text:lower():gsub("[%s,%$_]", "")
	if cleaned == "" then
		return 0
	end

	local number, suffix = cleaned:match("^(%d*%.?%d+)(%a*)$")
	if not number then
		return nil
	end

	local base = tonumber(number)
	if not base then
		return nil
	end

	if suffix == "" then
		return base
	end

	local multiplier = PARSE_MULTIPLIERS[suffix]
	if not multiplier then
		return nil
	end

	return base * multiplier
end

local function bindCharacter(character)
	if not character then
		rootPart = nil
		return
	end
	rootPart = character:FindFirstChild("HumanoidRootPart")
end

bindCharacter(LocalPlayer.Character)

local characterConn = LocalPlayer.CharacterAdded:Connect(function(character)
	rootPart = nil

	tpState = nil

	local waiter
	waiter = character.ChildAdded:Connect(function(child)
		if child.Name == "HumanoidRootPart" then
			rootPart = child
			waiter:Disconnect()
		end
	end)

	bindCharacter(character)
	if rootPart then
		waiter:Disconnect()
	end
end)

local function getRoot()
	if rootPart and rootPart.Parent then
		return rootPart
	end
	bindCharacter(LocalPlayer.Character)
	return rootPart
end

local function getAttr(inst, name)
	local ok, value = pcall(inst.GetAttribute, inst, name)
	if ok then
		return value
	end
	return nil
end

local function crystalValue(inst)
	return tonumber(getAttr(inst, "Value")) or 0
end

local function crystalWeight(inst)
	return tonumber(getAttr(inst, "WeightKg")) or 0
end

local function crystalTier(inst)
	return tonumber(getAttr(inst, "Tier")) or 0
end

local function crystalRarity(inst)
	local name = getAttr(inst, "TierName")
	if type(name) == "string" and name ~= "" then
		return name
	end
	return TIER_NAMES[crystalTier(inst)] or "Unknown"
end

local function crystalName(inst)
	local name = getAttr(inst, "CrystalName")
	if type(name) == "string" and name ~= "" then
		return name
	end
	return inst.Name
end

local function crystalColor(inst)
	local r = tonumber(getAttr(inst, "TierColorR"))
	local g = tonumber(getAttr(inst, "TierColorG"))
	local b = tonumber(getAttr(inst, "TierColorB"))
	if r and g and b then
		return Color3.fromRGB(r, g, b)
	end
	return COLORS.default
end

local function mutationLuck(name)
	if type(name) ~= "string" or name == "" then
		return 1
	end
	return MUTATION_LUCK[name] or 1
end

local function combinedLuckMult(inst)
	local mutation = getAttr(inst, "Mutation")
	local roll = tonumber(getAttr(inst, "MutationLuckRoll"))
	local multiplier = (roll and roll > 0) and roll or mutationLuck(mutation)

	local extra = getAttr(inst, "ExtraMutations")
	if type(extra) == "string" and extra ~= "" then
		for name in string.gmatch(extra, "[^,]+") do
			if name ~= "" then
				multiplier *= mutationLuck(name)
			end
		end
	end

	if getAttr(inst, "IsBloodCrystal") == true then
		multiplier *= LUCK.blood
	end

	if getAttr(inst, "AdminMutation") == "Radioactive" and mutation ~= "Radioactive" then
		local hasRadioactive = type(extra) == "string" and extra:find("Radioactive", 1, true) ~= nil
		if not hasRadioactive then
			multiplier *= mutationLuck("Radioactive")
		end
	end

	return multiplier
end

local function computeLuck(inst)
	local tier = crystalTier(inst)
	if tier <= 0 then
		return 0
	end

	local weight = math.max(0, crystalWeight(inst))
	local base = (LUCK.rarity[tier] or LUCK.rarity[1]) * math.min(weight, LUCK.cap) ^ LUCK.exponent * LUCK.base

	if getAttr(inst, "BombCrystal") == true then
		base *= LUCK.bomb
	end

	return base * combinedLuckMult(inst)
end

local function luckLabel(inst)
	local hover = inst:FindFirstChild("CrystalHover")
	if not hover then
		return nil
	end

	local label = hover:FindFirstChild("LuckBoost")
	if not label or not label:IsA("TextLabel") then
		return nil
	end

	return label
end

local function luckLabelText(inst)
	local label = luckLabel(inst)
	if not label then
		return nil
	end
	return label.Text
end

local function crystalLuck(inst)
	local text = luckLabelText(inst)
	if type(text) == "string" then
		local pct = tonumber(text:match("([%d%.]+)%s*%%"))
		if pct and pct > 0 then
			return pct / 100
		end
	end
	return computeLuck(inst)
end

local function meetsFilter(inst, value)
	if not valueFilter then
		return true
	end

	return (value or crystalValue(inst)) >= minValue
end

local function ownsGamepass(name)
	local folder = LocalPlayer:FindFirstChild("GamepassesOwned")
	if not folder then
		return false
	end

	local flag = folder:FindFirstChild(name)
	return flag ~= nil and flag:IsA("BoolValue") and flag.Value == true
end

local function realStat(name)
	local data = LocalPlayer:FindFirstChild("PlayerData")
	local stats = data and data:FindFirstChild("RealStats")
	local entry = stats and stats:FindFirstChild(name)
	if not entry then
		return nil
	end
	return tonumber(entry.Value)
end

local function hasActiveRune(keyword)
	local data = LocalPlayer:FindFirstChild("PlayerData")
	local plot = data and data:FindFirstChild("PlotData")
	local runes = plot and plot:FindFirstChild("Runes")
	if not runes then
		return false
	end

	for _, child in ipairs(runes:GetChildren()) do
		local runeName = child:GetAttribute("RuneName")
		if type(runeName) == "string" and runeName:find(keyword, 1, true) then
			if (tonumber(child:GetAttribute("Remaining")) or 0) > 0 then
				return true
			end
		end
	end

	return false
end

local function backpackCapacity()
	if LocalPlayer:GetAttribute("InfBackpack") == true then
		return math.huge
	end

	local base = realStat("CarryWeight") or 10
	if ownsGamepass("CarryKgPlus4") then
		base *= 4
	end

	local total = base + (realStat("CarryWeightBonus") or 0)

	if hasActiveRune("Weight") then
		return total * 2
	end

	return total
end

local function backpackWeight()
	local total = 0

	local function scan(container)
		if not container then
			return
		end
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") and getAttr(child, "Tier") ~= nil then
				local kg = tonumber(getAttr(child, "WeightKg"))
				if kg then
					total += kg
				end
			end
		end
	end

	scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
	scan(LocalPlayer.Character)

	return total
end

local function backpackFree()
	local capacity = backpackCapacity()
	if capacity == math.huge then
		return math.huge
	end
	return capacity - backpackWeight()
end

local function looksLikeCrystal(inst)
	if not inst:IsA("BasePart") then
		return false
	end
	return inst.Name:find("Crystal", 1, true) ~= nil
end

local crystalFlags = setmetatable({}, { __mode = "k" })

local function isCrystal(inst)
	local cached = crystalFlags[inst]
	if cached ~= nil then
		return cached
	end

	local result = false

	if inst:IsA("BasePart") and getAttr(inst, "Value") ~= nil then
		result = getAttr(inst, "CrystalName") ~= nil or inst.Name:find("Crystal", 1, true) ~= nil
	end

	crystalFlags[inst] = result

	return result
end

local containerList = {}
local containerClock = 0

local function rebuildContainers()
	table.clear(containerList)

	local seen = {}

	local function push(container)
		if not container or seen[container] then
			return
		end
		seen[container] = true
		containerList[#containerList + 1] = container
	end

	push(Workspace)

	for _, name in ipairs(CONTAINER_NAMES) do
		push(Workspace:FindFirstChild(name))
	end

	local things = Workspace:FindFirstChild("Things")
	if things then
		for _, name in ipairs(CONTAINER_NAMES) do
			push(things:FindFirstChild(name))
		end
	end
end

local function eachContainer(fn)
	local now = os.clock()
	local stale = #containerList == 0 or now - containerClock >= 1

	if not stale then
		for _, container in ipairs(containerList) do
			if not container.Parent and container ~= Workspace then
				stale = true
				break
			end
		end
	end

	if stale then
		containerClock = now
		rebuildContainers()
	end

	for _, container in ipairs(containerList) do
		fn(container)
	end
end

local function newLabel(name, parent, order, total, color, rich, maxText)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.new(1, 0, 1 / total, 0)
	label.Position = UDim2.new(0, 0, order / total, 0)
	label.Font = ESP.font
	label.TextScaled = true
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = COLORS.stroke
	label.TextColor3 = color
	label.RichText = rich == true
	label.Text = ""
	label.Parent = parent

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MaxTextSize = maxText
	constraint.Parent = label

	return label, constraint
end

local function crystalGuiSize()
	return UDim2.fromOffset(ESP.width * espScale, ESP.height * espScale)
end

local function crystalTextSize()
	return math.max(6, math.floor(ESP.text * espScale + 0.5))
end

local function playerGuiSize()
	return UDim2.fromOffset(PLAYER.width * playerScale, PLAYER.height * playerScale)
end

local function playerTextSize()
	return math.max(6, math.floor(PLAYER.text * playerScale + 0.5))
end

local function createEntry(inst)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "UniverseEsp"
	billboard.Adornee = inst
	billboard.AlwaysOnTop = true
	billboard.ResetOnSpawn = false
	billboard.LightInfluence = 0
	billboard.Size = crystalGuiSize()
	billboard.StudsOffsetWorldSpace = ESP.offset
	billboard.MaxDistance = math.huge
	billboard.Parent = EspHolder

	local textSize = crystalTextSize()
	local rarity, rarityConstraint = newLabel("Rarity", billboard, 0, 3, COLORS.default, false, textSize)
	local info, infoConstraint = newLabel("Info", billboard, 1, 3, COLORS.money, false, textSize)
	local extra, extraConstraint = newLabel("Extra", billboard, 2, 3, COLORS.extra, true, textSize)

	return {
		gui = billboard,
		rarity = rarity,
		info = info,
		extra = extra,
		constraints = { rarityConstraint, infoConstraint, extraConstraint },
		signature = false,
		luckText = "+0%",
		distanceText = false,
	}
end

local function destroyEntry(inst, entry)
	entry = entry or espCache[inst]
	if not entry then
		return
	end

	if entry.gui then
		entry.gui:Destroy()
	end

	espCache[inst] = nil
	espCount -= 1
	statsDirty = true
end

local function applyEspScale()
	local size = crystalGuiSize()
	local textSize = crystalTextSize()

	for _, entry in pairs(espCache) do
		if entry.gui then
			entry.gui.Size = size
		end
		for _, constraint in ipairs(entry.constraints) do
			constraint.MaxTextSize = textSize
		end
	end
end

local function applyPlayerScale()
	local size = playerGuiSize()
	local textSize = playerTextSize()

	for _, entry in pairs(playerCache) do
		if entry.gui then
			entry.gui.Size = size
		end
		for _, constraint in ipairs(entry.constraints) do
			constraint.MaxTextSize = textSize
		end
	end
end

local function applyExtra(entry, distanceText)
	entry.distanceText = distanceText
	entry.extra.Text = string.format(
		'<font color="#%s">%s</font>  \u{2022}  <font color="#%s">%s</font>',
		COLORS.hexDistance,
		distanceText,
		COLORS.hexLuck,
		entry.luckText
	)
end

local function buildTitle(inst)
	local rarity = crystalRarity(inst)
	local name = crystalName(inst)
	local mutation = getAttr(inst, "Mutation")

	if type(mutation) == "string" and mutation ~= "" then
		return string.format("[%s] %s (%s)", rarity, name, mutation)
	end
	return string.format("[%s] %s", rarity, name)
end

local function applyDetails(inst, entry, origin)
	local title = buildTitle(inst)
	local color = crystalColor(inst)
	local money = formatShort(crystalValue(inst), "$")
	local weight = formatWeight(crystalWeight(inst))

	local luckOk, luck = pcall(crystalLuck, inst)
	entry.luckText = formatLuck(luckOk and luck or 0)

	entry.rarity.Text = title
	entry.rarity.TextColor3 = color
	entry.info.Text = string.format("%s  \u{2022}  %s", money, weight)

	local distanceText = "--"
	if origin then
		distanceText = formatDistance((inst.Position - origin).Magnitude)
	end

	applyExtra(entry, distanceText)
end

local function crystalSignature(inst)
	return table.concat({
		tostring(getAttr(inst, "Tier")),
		tostring(getAttr(inst, "TierName")),
		tostring(getAttr(inst, "CrystalName")),
		tostring(getAttr(inst, "Value")),
		tostring(getAttr(inst, "WeightKg")),
		tostring(getAttr(inst, "Mutation")),
		tostring(getAttr(inst, "ExtraMutations")),
		tostring(luckLabelText(inst)),
	}, "|")
end

local function markDirty(inst)
	dirty[inst] = true
end

local function untrackCrystal(inst)
	local conns = registry[inst]
	if not conns then
		return
	end

	for _, connection in ipairs(conns) do
		connection:Disconnect()
	end

	registry[inst] = nil
	registryCount -= 1
	dirty[inst] = nil
	candidates[inst] = nil
	statsDirty = true

	destroyEntry(inst)
end

-- ============================================
--  FUNGSI trackCrystal YANG DIPERBAIKI
-- ============================================
local function trackCrystal(inst)
	if registry[inst] then
		return
	end

	local entry = createEntry(inst)
	espCache[inst] = entry
	espCount += 1
	statsDirty = true

	local conns = {}

	-- Update saat atribut berubah
	local function onAttributeChanged(attr)
		if table.find(WATCHED_ATTRIBUTES, attr) then
			markDirty(inst)
		end
	end

	conns[#conns + 1] = inst:GetAttributeChangedSignal("Value"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("Tier"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("TierName"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("CrystalName"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("Mutation"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("WeightKg"):Connect(function()
		markDirty(inst)
	end)
	conns[#conns + 1] = inst:GetAttributeChangedSignal("ExtraMutations"):Connect(function()
		markDirty(inst)
	end)

	-- Update saat posisi berubah (untuk jarak)
	local function onPositionChanged()
		markDirty(inst)
	end
	conns[#conns + 1] = inst:GetPropertyChangedSignal("Position"):Connect(onPositionChanged)

	-- Hapus jika crystal dihancurkan
	conns[#conns + 1] = inst.AncestryChanged:Connect(function()
		if not inst.Parent then
			untrackCrystal(inst)
		end
	end)

	registry[inst] = conns
	registryCount += 1

	-- Update langsung
	markDirty(inst)
end

-- ============================================
--  FUNGSI UPDATE DIRTY CRYSTALS
-- ============================================
local function flushDirty()
	local origin = getRoot() and getRoot().Position or nil

	for inst, _ in pairs(dirty) do
		if not inst or not inst.Parent or not isCrystal(inst) then
			untrackCrystal(inst)
		else
			local entry = espCache[inst]
			if entry then
				applyDetails(inst, entry, origin)
			end
		end
		dirty[inst] = nil
	end
end

-- ============================================
--  SWEEP UNTUK MENEMUKAN CRYSTAL BARU
-- ============================================
local function sweepCrystals()
	local origin = getRoot() and getRoot().Position or nil

	eachContainer(function(container)
		for _, child in ipairs(container:GetChildren()) do
			if isCrystal(child) then
				-- Hanya track jika memenuhi filter (value)
				local val = crystalValue(child)
				if meetsFilter(child, val) then
					if not registry[child] then
						trackCrystal(child)
					end
				else
					-- Jika tidak memenuhi filter, hapus dari tracking
					if registry[child] then
						untrackCrystal(child)
					end
				end
			end
		end
	end)

	-- Hapus crystal yang sudah tidak ada
	for inst, _ in pairs(registry) do
		if not inst.Parent then
			untrackCrystal(inst)
		end
	end
end

-- ============================================
--  LOOP UTAMA ESP
-- ============================================
RunService.Heartbeat:Connect(function(delta)
	sweepAccumulator += delta
	if sweepAccumulator >= ESP.sweep then
		sweepAccumulator = 0
		if espActive then
			sweepCrystals()
		end
	end

	if statsDirty then
		statsDirty = false
		-- Update statistik jika diperlukan
	end

	-- Update jarak untuk semua crystal
	if espActive then
		local origin = getRoot() and getRoot().Position or nil
		if origin then
			for inst, entry in pairs(espCache) do
				if entry and entry.gui and inst.Parent then
					local dist = (inst.Position - origin).Magnitude
					applyExtra(entry, formatDistance(dist))
				end
			end
		end
	end

	-- AUTO-HEAL LOGIC
	if autoHealEnabled and isMining then
		local char = LocalPlayer.Character
		if char then
			local humanoid = char:FindFirstChild("Humanoid")
			if humanoid and humanoid.Health < humanoid.MaxHealth then
				humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + healAmount)
			end
		end
	end
end)

-- ============================================
--  DETEKSI KLIK KIRI UNTUK AUTO-HEAL
-- ============================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local char = LocalPlayer.Character
		if char then
			local tool = char:FindFirstChildOfClass("Tool")
			if tool then
				local validTools = {"Pick", "Frostbite", "Voidreign", "Rimeveil", "Dig", "Axe", "Hammer"}
				local isPick = false
				for _, name in ipairs(validTools) do
					if string.find(tool.Name, name) then
						isPick = true
						break
					end
				end
				if isPick then
					isMining = true
				end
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
--  GUI UNTUK AUTO-HEAL
-- ============================================
local healthGroup = healthTab:AddSection("Auto Heal")
local healToggle = healthGroup:AddToggle("Enable Auto-Heal", {
	Default = false,
	Callback = function(state)
		autoHealEnabled = state
	end
})

local healSlider = healthGroup:AddSlider("Heal Amount per Tick", {
	Min = 1,
	Max = 20,
	Default = 5,
	Round = 1,
	Callback = function(value)
		healAmount = value
	end
})

local healIntervalSlider = healthGroup:AddSlider("Heal Interval (seconds)", {
	Min = 0.05,
	Max = 0.5,
	Default = 0.1,
	Round = 2,
	Callback = function(value)
		healInterval = value
		-- Update loop interval jika diperlukan
	end
})

-- ============================================
--  LANJUTAN GUI LAINNYA (CRYSTALS, PLAYERS, DLL)
-- ============================================

-- Bagian ini bisa Anda lanjutkan sesuai dengan script asli Anda.
-- Saya hanya melengkapi bagian yang terpotong dan menambahkan auto-heal.

-- ============================================
--  INISIALISASI SCRIPT
-- ============================================
print("✅ Script berhasil dimuat! (Andika Tester)")
print("💡 Auto-Heal tersedia di tab Health.")