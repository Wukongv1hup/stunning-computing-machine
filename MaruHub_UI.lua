--[[
    Maru Hub (old style) - UI + Config
    - 4 tab: General / Farm / Items / Combat, 2 cot, toggle tron co tick, dropdown xo inline
    - Config luu dang "Key:value" moi dong (giong file Maru Hub config cua ban)
    - Script farm cua ban doc gia tri qua:  getgenv().MaruConfig["AutoFarmLevel"]
    - Hoac lang nghe thay doi:             Maru.OnChanged(function(key, value) ... end)
    - Nut bam goi:                         Maru.Actions["TeleportToLabOrder"] = function() ... end
]]

local Players          = game:GetService("Players")
local UIS              = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer

--------------------------------------------------------------------
-- Logo (Roblox image asset id)
--------------------------------------------------------------------
local LOGO = "rbxassetid://85750758153769"

--------------------------------------------------------------------
-- Theme
--------------------------------------------------------------------
local T = {
    Window  = Color3.fromRGB(22, 22, 26),
    Row     = Color3.fromRGB(37, 37, 43),
    Top     = Color3.fromRGB(30, 30, 35),
    Pill    = Color3.fromRGB(44, 44, 50),
    PillOn  = Color3.fromRGB(150, 150, 156),
    Text    = Color3.fromRGB(235, 235, 240),
    Dim     = Color3.fromRGB(150, 150, 158),
    Off     = Color3.fromRGB(95, 95, 102),
    Accent  = Color3.fromRGB(40, 175, 255), -- Maru Blue
    Button  = Color3.fromRGB(70, 70, 78),
}

--------------------------------------------------------------------
-- Config  (Key:value)
--------------------------------------------------------------------
local FOLDER = "Maru Hub"
local FILE   = FOLDER .. "/BloxFruits.txt"

local Defaults = {
    AllowAttackPlayers = true, AllowFastTeleport = true, AttackM1Fruits = true,
    AutoFarmTyrant = true, AutoRepairBoat = true, AutoStats = true,
    AutoTurnOnRaceV4 = true, AutoTweenSpeed = true, AutoUseBuso = true, AutoUseKen = true,
    BoatRepairHealth = 50, BoatRepairNoSeaEvent = true, BringMob = true,
    Distance_X = -100, Distance_Y = 15, Distance_Z = 0,
    DojoContinuousSailing = true, DoubleAttack = true,
    DracoV3TerrorSkill = "C,X,Z", DracoV3TerrorWeapon = "Melee",
    EscapeDungeonSkills = true, EscapeRoughSea = true, EscapeSeaBeast = true,
    EscapeTyrantSkills = true, ESP_DevilFruit = true, FarmLevelQuestFly = true,
    FPSBoost = true, HalloweenFightSpawns = true, HalloweenBossNormalAttack = true,
    HalloweenBossCombatMode = "Farm Settings", HalloweenBossWeaponMode = "Rotate Weapons",
    HalloweenPumpkinCandyTarget = 5000, HalloweenPumpkinPriority = "Cursed Seed First",
    HalloweenWeapon = "Melee", AwakenedBossMode = "Farm Repeatedly",
    Hold_C = 0, Hold_V = 0, Hold_X = 0, Hold_Z = 0,
    InterfaceTheme = "Maru Blue", Kill_At = 25, LeviathanDamagePerSegment = 30000,
    LeviathanHeartDestination = "Tiki", LeviFindDirection = "Left",
    MaruLanguage = "Tiếng Việt", MasteryFlyUp = true, MaxPlayersDungeon = 2,
    MenuKeybind = "LeftControl", SelectWeapon = "Melee", EnhancementColor = "N/A",
}

local Cfg = {}
for k, v in pairs(Defaults) do Cfg[k] = v end
getgenv().MaruConfig = Cfg

local function parseValue(v)
    if v == "true" then return true elseif v == "false" then return false end
    return tonumber(v) or v
end

local function loadConfig()
    if not (isfile and readfile and isfile(FILE)) then return end
    local ok, data = pcall(readfile, FILE)
    if not ok then return end
    for line in data:gmatch("[^\r\n]+") do
        if line:sub(1, 1) ~= "#" then
            local k, v = line:match("^([^:]+):(.*)$")
            if k then Cfg[k] = parseValue(v) end
        end
    end
end

local saveQueued = false
local function saveConfig()
    if saveQueued or not writefile then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        local keys = {}
        for k in pairs(Cfg) do keys[#keys + 1] = k end
        table.sort(keys)
        local out = { "# Maru Hub config - one setting per line, Key:value", "Game:BloxFruits", "Version:1" }
        for _, k in ipairs(keys) do
            if k ~= "Game" and k ~= "Version" then out[#out + 1] = k .. ":" .. tostring(Cfg[k]) end
        end
        pcall(function()
            if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
            writefile(FILE, table.concat(out, "\n"))
        end)
    end)
end
loadConfig()

--------------------------------------------------------------------
-- Core
--------------------------------------------------------------------
local Maru = { Cfg = Cfg, Actions = {} }
local Refs, Listeners = {}, {}

function Maru.OnChanged(fn) table.insert(Listeners, fn) end

function Maru.Set(key, value, silent)
    Cfg[key] = value
    for _, paint in ipairs(Refs[key] or {}) do paint(value) end
    if not silent then
        for _, fn in ipairs(Listeners) do task.spawn(fn, key, value) end
        saveConfig()
    end
end

local function bind(key, paint)
    Refs[key] = Refs[key] or {}
    table.insert(Refs[key], paint)
end

--------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------
local function new(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    if parent then i.Parent = parent end
    return i
end
local function round(i, r) new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, i) end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function makeDraggable(handle, target)
    local dragging, start, orig
    handle.InputBegan:Connect(function(i)
        if isPress(i) then dragging, start, orig = true, i.Position, target.Position end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - start
            target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i) if isPress(i) then dragging = false end end)
end

--------------------------------------------------------------------
-- Column (cot trai / phai trong 1 tab)
--------------------------------------------------------------------
local function Column(holder)
    local C, order = {}, 0
    local function nxt() order += 1 return order end

    local function row(h)
        local f = new("Frame", { BackgroundColor3 = T.Row, BorderSizePixel = 0,
            Size = UDim2.new(1, -6, 0, h or 34), LayoutOrder = nxt() }, holder)
        round(f, 6)
        return f
    end
    local function rowLabel(parent, text, width)
        return new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
            TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(width or 1, -24, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd }, parent)
    end

    function C:Section(text)
        new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium,
            TextSize = 12, TextColor3 = T.Text, Size = UDim2.new(1, -6, 0, 28), LayoutOrder = nxt() }, holder)
    end

    function C:Label(text)
        local f = row(30)
        f.BackgroundColor3 = T.Window
        local l = new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
            TextSize = 12, TextColor3 = T.Text, Size = UDim2.fromScale(1, 1) }, f)
        return { Set = function(_, t) l.Text = t end }
    end

    function C:Toggle(key, text, cb)
        local f = row(34)
        rowLabel(f, text)
        local sw = new("TextButton", { AutoButtonColor = false, Text = "", Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(1, -34, 0.5, -11), BackgroundColor3 = T.Off }, f)
        round(sw, 11)
        local function paint(v)
            sw.BackgroundColor3 = v and T.Accent or T.Off
            sw.Text = v and "✓" or ""
        end
        if Cfg[key] == nil then Cfg[key] = false end
        paint(Cfg[key]); bind(key, paint)
        sw.MouseButton1Click:Connect(function()
            Maru.Set(key, not Cfg[key])
            if cb then task.spawn(cb, Cfg[key]) end
        end)
    end

    function C:Dropdown(key, text, options, cb)
        local box = new("Frame", { BackgroundColor3 = T.Row, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, -6, 0, 0), LayoutOrder = nxt() }, holder)
        round(box, 6)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, box)
        local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1 }, box)
        rowLabel(head, text, 0.5)
        local btn = new("TextButton", { AutoButtonColor = false, BackgroundColor3 = T.Window, Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
            Size = UDim2.new(0.5, -8, 0, 26), Position = UDim2.new(0.5, 0, 0.5, -13) }, head)
        round(btn, 5)
        new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, btn)
        local arrow = new("TextLabel", { BackgroundTransparency = 1, Text = "v", Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = T.Dim, Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -22, 0, 0) }, btn)
        local list = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Visible = false,
            Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2 }, box)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
        new("UIPadding", { PaddingBottom = UDim.new(0, 6) }, list)

        local function paint(v) btn.Text = tostring(v or "N/A") end
        if Cfg[key] == nil then Cfg[key] = options[1] end
        paint(Cfg[key]); bind(key, paint)

        for idx, opt in ipairs(options) do
            local o = new("TextButton", { AutoButtonColor = false, BackgroundTransparency = 1, Text = tostring(opt),
                Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, 0, 0, 30), LayoutOrder = idx }, list)
            new("UIPadding", { PaddingLeft = UDim.new(0, 24) }, o)
            o.MouseButton1Click:Connect(function()
                Maru.Set(key, opt); list.Visible = false; arrow.Text = "v"
                if cb then task.spawn(cb, opt) end
            end)
        end
        btn.MouseButton1Click:Connect(function()
            list.Visible = not list.Visible
            arrow.Text = list.Visible and "^" or "v"
        end)
    end

    function C:Button(text, action)
        local b = new("TextButton", { AutoButtonColor = true, BackgroundColor3 = T.Button, Text = text,
            Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, Size = UDim2.new(1, -6, 0, 30),
            LayoutOrder = nxt() }, holder)
        round(b, 5)
        b.MouseButton1Click:Connect(function()
            local fn = Maru.Actions[action or text]
            if fn then task.spawn(fn) else warn("[Maru] chua gan Maru.Actions['" .. (action or text) .. "']") end
        end)
    end

    function C:Slider(key, text, min, max)
        local f = row(48)
        rowLabel(f, text, 0.7)
        local vl = new("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
            Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, -12, 0, 26) }, f)
        local hit = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 24), Size = UDim2.new(1, -24, 0, 22) }, f)
        local bar = new("Frame", { BackgroundColor3 = T.Window, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0.5, -3),
            Size = UDim2.new(1, 0, 0, 6) }, hit)
        round(bar, 3)
        local fill = new("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, bar)
        round(fill, 3)
        local function paint(v)
            v = tonumber(v) or min
            fill.Size = UDim2.fromScale(math.clamp((v - min) / (max - min), 0, 1), 1)
            vl.Text = tostring(v)
        end
        if Cfg[key] == nil then Cfg[key] = min end
        paint(Cfg[key]); bind(key, paint)
        local sliding = false
        local function upd(x)
            local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            Maru.Set(key, math.floor(min + (max - min) * a + 0.5))
        end
        hit.InputBegan:Connect(function(i) if isPress(i) then sliding = true upd(i.Position.X) end end)
        UIS.InputChanged:Connect(function(i) if sliding and isMove(i) then upd(i.Position.X) end end)
        UIS.InputEnded:Connect(function(i) if isPress(i) then sliding = false end end)
    end

    function C:Input(key, text, placeholder)
        local f = row(34)
        rowLabel(f, text, 0.5)
        local tb = new("TextBox", { BackgroundColor3 = T.Window, Font = Enum.Font.Gotham, TextSize = 11,
            TextColor3 = T.Text, PlaceholderText = placeholder or "", PlaceholderColor3 = T.Off, ClearTextOnFocus = false,
            Text = "", Size = UDim2.new(0.5, -8, 0, 24), Position = UDim2.new(0.5, 0, 0.5, -12) }, f)
        round(tb, 5)
        local function paint(v) tb.Text = tostring(v or "") end
        paint(Cfg[key]); bind(key, paint)
        tb.FocusLost:Connect(function()
            local n = tonumber(tb.Text)
            Maru.Set(key, n or tb.Text)
        end)
    end

    return C
end

--------------------------------------------------------------------
-- Window
--------------------------------------------------------------------
local function CreateWindow()
    local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    local old = parentGui:FindFirstChild("MaruHubUI")
    if old then old:Destroy() end

    local gui = new("ScreenGui", { Name = "MaruHubUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parentGui)
    if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end

    local scale = new("UIScale", { Scale = UIS.TouchEnabled and 0.85 or 1 }, gui)

    local main = new("Frame", { BackgroundColor3 = T.Window, BorderSizePixel = 0, Size = UDim2.fromOffset(580, 310),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, gui)
    round(main, 10)

    -- top bar: logo + tab pills
    local top = new("Frame", { BackgroundColor3 = T.Top, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 8),
        Size = UDim2.new(1, -16, 0, 40) }, main)
    round(top, 8)
    new("ImageLabel", { BackgroundTransparency = 1, Image = LOGO, ScaleType = Enum.ScaleType.Fit,
        Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(32, 32) }, top)
    local pills = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 5), Size = UDim2.new(1, -54, 0, 30) }, top)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder }, pills)
    makeDraggable(top, main)

    local pages = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 56),
        Size = UDim2.new(1, -16, 1, -64), ClipsDescendants = true }, main)

    local W, tabs, tabOrder = {}, {}, 0

    function W:Tab(name)
        tabOrder += 1
        local pill = new("TextButton", { AutoButtonColor = false, Text = name, Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Text, BackgroundColor3 = T.Pill, Size = UDim2.new(0.25, -6, 1, 0), LayoutOrder = tabOrder }, pills)
        round(pill, 8)
        local page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, pages)

        local function scroller(xScale, xOff)
            local s = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                ScrollBarImageColor3 = T.Off, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Position = UDim2.new(xScale, xOff, 0, 0), Size = UDim2.new(0.5, -4, 1, 0) }, page)
            new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, s)
            return s
        end
        local tab = { Left = Column(scroller(0, 0)), Right = Column(scroller(0.5, 4)) }

        local function show()
            for _, t in ipairs(tabs) do t.page.Visible = false t.pill.BackgroundColor3 = T.Pill end
            page.Visible = true
            pill.BackgroundColor3 = T.PillOn
        end
        table.insert(tabs, { page = page, pill = pill })
        pill.MouseButton1Click:Connect(show)
        if #tabs == 1 then show() end
        return tab
    end

    -- nut logo noi (mo/dong menu)
    local fab = new("ImageButton", { Image = LOGO, ScaleType = Enum.ScaleType.Fit, BackgroundColor3 = T.Top,
        Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 12, 0.4, 0) }, gui)
    new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
        PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, fab)
    round(fab, 10)
    fab.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
    UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        local kc = Enum.KeyCode[tostring(Cfg.MenuKeybind or "LeftControl")]
        if kc and i.KeyCode == kc then main.Visible = not main.Visible end
    end)

    W.Gui, W.Main = gui, main
    return W
end

--------------------------------------------------------------------
-- MENU  (bo cuc theo anh + phan bu them tu config)
--------------------------------------------------------------------
local Win = CreateWindow()
local General = Win:Tab("General")
local Farm    = Win:Tab("Farm")
local Items   = Win:Tab("Items")
local Combat  = Win:Tab("Combat")

local colors  = { "N/A", "Pure Red", "Bright Yellow", "Yellow Sunshine", "Hot Pink", "Royal Blue", "Neon Green", "Purple Haze", "White" }
local weapons = { "Melee", "Sword", "Blox Fruit", "Gun" }

------------------------------------------------------------ GENERAL
do
    local L, R = General.Left, General.Right
    L:Toggle("RiskyMode", "Enabled Risky Mode")
    L:Toggle("EnabledHOP", "Enabled HOP")
    L:Section("Aura Functions")
    L:Toggle("MobAura", "Mob Aura")
    L:Toggle("KillAura", "Kill Aura")
    L:Toggle("DamageAura", "Damage Aura")
    L:Section("Enhancement Colors")
    L:Dropdown("EnhancementColor", "Select Colors", colors)
    L:Section("Movement")
    L:Toggle("Fly", "Fly")
    L:Toggle("FlyBoat", "Fly Boat")
    L:Toggle("InfGeppo", "Infinite Geppo")
    L:Toggle("InfSoru", "Infinite Soru")
    L:Toggle("DodgeNoCD", "Dodge No Cooldown")
    L:Toggle("AutoTweenSpeed", "Auto Tween Speed")
    L:Toggle("AllowFastTeleport", "Allow Fast Teleport")

    R:Section("⚙ Settings ⚙")
    local timer = R:Label("0 Minute(s), 0 Second(s)")
    local t0 = os.clock()
    task.spawn(function()
        while Win.Gui.Parent do
            local s = math.floor(os.clock() - t0)
            timer:Set(("%d Minute(s), %d Second(s)"):format(s // 60, s % 60))
            task.wait(1)
        end
    end)
    R:Dropdown("SelectWeapon", "Select Combat / Weapon", weapons)
    R:Toggle("DoubleAttack", "Enabled Fast Attack")
    R:Toggle("BypassTP", "Enabled Bypass TP")
    R:Toggle("DisableDamageText", "Disabled Damage Text")
    R:Section("Auto Skills / Buffs")
    R:Toggle("AutoUseBuso", "Auto Buso Haki")
    R:Toggle("AutoUseKen", "Auto Observation (Ken)")
    R:Toggle("AutoTurnOnRaceV3", "Auto Turn On Race V3")
    R:Toggle("AutoTurnOnRaceV4", "Auto Turn On Race V4")
    R:Toggle("AutoStats", "Auto Stats")
    R:Toggle("AutoTurnOnPvP", "Auto Turn On PvP")
    R:Section("Visual")
    R:Toggle("FPSBoost", "FPS Boost")
    R:Toggle("BlackScreen", "Black Screen")
    R:Toggle("FullBright", "Full Bright")
    R:Section("ESP")
    R:Toggle("ESP_Players", "ESP Players")
    R:Toggle("ESP_Island", "ESP Island")
    R:Toggle("ESP_DevilFruit", "ESP Devil Fruit")
    R:Toggle("ESP_Berry", "ESP Berry")
    R:Toggle("ESP_Gear", "ESP Gear")
    R:Toggle("ESP_CursedSeed", "ESP Cursed Seed")
    R:Section("Interface")
    R:Dropdown("InterfaceTheme", "Theme", { "Maru Blue", "Dark", "Purple", "Red" })
    R:Dropdown("MaruLanguage", "Language", { "Tiếng Việt", "English" })
end

------------------------------------------------------------ FARM
do
    local L, R = Farm.Left, Farm.Right
    L:Section("🍬 Cake Prince 🍬")
    local killed = L:Label("Killed: 0")
    Maru.CakeKilledLabel = killed          -- script farm goi Maru.CakeKilledLabel:Set("Killed: "..n)
    L:Toggle("AutoFarmCakePrince", "Auto Farm Cake Prince")
    L:Toggle("FarmQuestCake", "Enabled Accept Quests")
    L:Toggle("SpawnCakePrince", "Enabled Spawn Cake Prince")
    L:Section("🎃 Hallow Events 🎃")
    L:Toggle("AutoHalloweenScytheBoss", "Auto Hallow Scythe Boss")
    L:Toggle("AutoHalloweenBosses", "Auto Halloween Bosses")
    L:Toggle("AutoHalloweenPumpkins", "Auto Halloween Pumpkins")
    L:Toggle("AutoHalloweenSummon", "Auto Halloween Summon")
    L:Toggle("AutoHalloweenGacha", "Auto Halloween Gacha")
    L:Toggle("AutoHalloweenTreat", "Auto Halloween Treat")
    L:Dropdown("HalloweenWeapon", "Halloween Weapon", weapons)
    L:Dropdown("HalloweenPumpkinPriority", "Pumpkin Priority", { "Cursed Seed First", "Candy First" })
    L:Section("Level / Quest")
    L:Toggle("AutoFarmLevel", "Auto Farm Level")
    L:Toggle("FarmLevelQuestFly", "Fly While Quest")
    L:Toggle("BringMob", "Bring Mob")
    L:Toggle("AutoKillMonster", "Auto Kill Monster")
    L:Toggle("AutoFarmMasteryFruit", "Auto Farm Mastery (Fruit)")
    L:Toggle("AutoFarmMasteryGun", "Auto Farm Mastery (Gun)")
    L:Toggle("AutoFarmInventoryMastery", "Auto Farm Inventory Mastery")
    L:Toggle("MasteryFlyUp", "Mastery Fly Up")
    L:Slider("Kill_At", "Kill Mastery At (%)", 0, 100)
    L:Section("Bones")
    L:Toggle("AutoFarmBone", "Auto Farm Bone")
    L:Toggle("FarmQuestBone", "Accept Bone Quest")
    L:Toggle("AutoCollectBone", "Auto Collect Bone")
    L:Toggle("AutoRandomBone", "Auto Random Bone")

    R:Toggle("AutoFinishPhoenix", "Auto Finish Phoenix Awaken")
    R:Section("Rainbow Haki")
    R:Toggle("AutoRainbowHaki", "Auto Rainbow Haki")
    R:Section("Order - Law")
    R:Toggle("AutoFarmLawBoss", "Auto Farm Order Boss")
    R:Toggle("BuyChipLawBoss", "Enabled Buy Order Chip")
    R:Button("Teleport To Lab Order", "TeleportToLabOrder")
    R:Section("Places")
    R:Button("Place Indra Spawner", "PlaceIndraSpawner")
    R:Button("Place Holy Torchs", "PlaceHolyTorchs")
    R:Section("Bosses / Elite")
    R:Toggle("AutoFarmBoss", "Auto Farm Boss")
    R:Toggle("AutoAcceptBossQuest", "Auto Accept Boss Quest")
    R:Toggle("AutoEliteHunter", "Auto Elite Hunter")
    R:Toggle("FarmEliteIndra", "Farm Elite / Rip Indra")
    R:Toggle("AutoFarmTyrant", "Auto Farm Tyrant")
    R:Toggle("AutoFarmDarkbeard", "Auto Farm Darkbeard")
    R:Toggle("AutoFarmKen", "Auto Farm Ken (Ken V2)")
    R:Toggle("AutoAwakenedBosses", "Auto Awakened Bosses")
    R:Dropdown("AwakenedBossMode", "Awakened Boss Mode", { "Farm Repeatedly", "Farm Once" })
    R:Section("Materials / Misc")
    R:Toggle("AutoFarmMaterials", "Auto Farm Materials")
    R:Toggle("AutoFarmUpgradeMaterials", "Auto Farm Upgrade Materials")
    R:Toggle("AutoFarmEctoplasm", "Auto Farm Ectoplasm")
    R:Toggle("AutoFarmFactory", "Auto Farm Factory")
    R:Toggle("AutoFarmBerry", "Auto Farm Berry")
    R:Toggle("AutoFarmChest", "Auto Farm Chest")
    R:Toggle("AutoFarmSoulReaper", "Auto Farm Soul Reaper")
    R:Section("Sea Events")
    R:Toggle("AutoFarmSeaEvent", "Auto Farm Sea Event")
    R:Toggle("AutoRepairBoat", "Auto Repair Boat")
    R:Slider("BoatRepairHealth", "Repair Boat At (%)", 0, 100)
    R:Toggle("EscapeRoughSea", "Escape Rough Sea")
    R:Toggle("EscapeSeaBeast", "Escape Sea Beast")
    R:Toggle("AutoKillLeviathan", "Auto Kill Leviathan")
    R:Dropdown("LeviFindDirection", "Find Direction", { "Left", "Right" })
    R:Section("Dungeon / Raid")
    R:Toggle("AutoFarmDungeon", "Auto Farm Dungeon")
    R:Toggle("AutoJoinDungeon", "Auto Join Dungeon")
    R:Toggle("AutoStartRaid", "Auto Start Raid")
    R:Toggle("AutoCastleRaid", "Auto Castle Raid")
    R:Toggle("EscapeDungeonSkills", "Escape Dungeon Skills")
    R:Slider("MaxPlayersDungeon", "Max Players Dungeon", 1, 4)
end

------------------------------------------------------------ ITEMS
do
    local L, R = Items.Left, Items.Right
    L:Section("Devil Fruit")
    L:Toggle("AutoFindFruit", "Auto Find Fruit")
    L:Toggle("HopFindFruit", "Hop Find Fruit")
    L:Toggle("AutoSnipeFruit", "Auto Snipe Fruit")
    L:Toggle("AutoRandomFruit", "Auto Random Fruit")
    L:Toggle("AutoStoreFruit", "Auto Store Fruit")
    L:Toggle("AutoUnstoreFruit", "Auto Unstore Fruit")
    L:Toggle("AutoAwakeFruit", "Auto Awake Fruit")
    L:Input("FruitPrice", "Max Fruit Price", "ví dụ 1000000")
    L:Section("Webhook")
    L:Toggle("AutoFindFruitWebhook", "Fruit Found Webhook")
    L:Toggle("AutoRandomFruitWebhook", "Random Fruit Webhook")
    L:Input("FruitWebhookURL", "Webhook URL", "https://...")
    L:Section("Fighting Styles")
    L:Toggle("AutoSuperhuman", "Auto Superhuman")
    L:Toggle("AutoDeathStep", "Auto Death Step")
    L:Toggle("AutoSharkmanKarate", "Auto Sharkman Karate")
    L:Toggle("AutoElectricClaw", "Auto Electric Claw")
    L:Toggle("AutoDragonTalon", "Auto Dragon Talon")
    L:Toggle("AutoGodhuman", "Auto Godhuman")
    L:Toggle("AutoSGT", "Auto Sanguine Art")

    R:Section("Swords")
    R:Toggle("AutoSaber", "Auto Saber")
    R:Toggle("AutoYama", "Auto Yama")
    R:Toggle("AutoTushita", "Auto Tushita")
    R:Toggle("AutoCDK", "Auto Cursed Dual Katana")
    R:Toggle("AutoMidnightBlade", "Auto Midnight Blade")
    R:Toggle("AutoDarkBladeV2", "Auto Dark Blade V2")
    R:Toggle("AutoBuyLegendarySwrod", "Auto Buy Legendary Sword")
    R:Section("Race")
    R:Toggle("AutoRaceV2", "Auto Race V2")
    R:Toggle("AutoRaceV3", "Auto Race V3")
    R:Toggle("AutoGhoulRace", "Auto Ghoul Race")
    R:Toggle("AutoCyborgRace", "Auto Cyborg Race")
    R:Toggle("AutoFinishTrial", "Auto Finish Trial")
    R:Section("Buy / Craft")
    R:Toggle("AutoBuyChip", "Auto Buy Chip")
    R:Toggle("AutoBuyHakiColor", "Auto Buy Haki Color")
    R:Toggle("AutoBuyBait", "Auto Buy Bait")
    R:Toggle("AutoCraftPotions", "Auto Craft Potions")
    R:Toggle("AutoCraftRings", "Auto Craft Rings")
    R:Toggle("AutoUsePotions", "Auto Use Potions")
    R:Toggle("AutoUpgradeSwordInventory", "Auto Upgrade Sword")
    R:Toggle("AutoUpgradeGunInventory", "Auto Upgrade Gun")
    R:Section("Fishing")
    R:Toggle("AutoFishing", "Auto Fishing")
    R:Toggle("AutoFishSlapMinigame", "Auto Fish Minigame")
    R:Toggle("AutoSellFish", "Auto Sell Fish")
    R:Toggle("AutoUseRodSkill", "Auto Use Rod Skill")
end

------------------------------------------------------------ COMBAT
do
    local L, R = Combat.Left, Combat.Right
    L:Section("Attack")
    L:Toggle("DoubleAttack", "Fast Attack / Double Attack")
    L:Toggle("AttackM1Fruits", "Attack M1 Fruits")
    L:Toggle("AttackByDragonStorm", "Attack By Dragon Storm")
    L:Toggle("AttackBySoulGuitar", "Attack By Soul Guitar")
    L:Toggle("AllowAttackPlayers", "Allow Attack Players")
    L:Toggle("AutoKillPlayerV4", "Auto Kill Player V4")
    L:Section("Aim")
    L:Toggle("AimbotGun", "Aimbot Gun")
    L:Toggle("AimbotSkill", "Aimbot Skill")
    L:Section("Position")
    L:Slider("Distance_X", "Distance X", -200, 200)
    L:Slider("Distance_Y", "Distance Y", -50, 100)
    L:Slider("Distance_Z", "Distance Z", -200, 200)

    R:Section("Hold Skill")
    R:Toggle("HoldingSkill", "Holding Skill")
    R:Slider("Hold_Z", "Hold Z (giây)", 0, 10)
    R:Slider("Hold_X", "Hold X (giây)", 0, 10)
    R:Slider("Hold_C", "Hold C (giây)", 0, 10)
    R:Slider("Hold_V", "Hold V (giây)", 0, 10)
    R:Section("Escape")
    R:Toggle("EscapeTyrantSkills", "Escape Tyrant Skills")
    R:Toggle("EscapeTerrorShark", "Escape Terror Shark")
    R:Section("Draco V3")
    R:Input("DracoV3TerrorSkill", "Terror Skills", "C,X,Z")
    R:Dropdown("DracoV3TerrorWeapon", "Terror Weapon", weapons)
    R:Section("Menu")
    R:Input("MenuKeybind", "Menu Keybind", "LeftControl")
end

Maru.Window = Win
getgenv().Maru = Maru
return Maru
