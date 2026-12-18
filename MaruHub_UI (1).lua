--[[
    Maru Hub UI v2  (bố cục theo video mẫu)
    - Logo "M" trong hình thoi vẽ bằng code (không cần asset). Muốn dùng ảnh thật: điền LOGO_ASSET.
    - Nút logo nổi: nằm bên trái, dưới thanh Roblox, bấm để mở/đóng menu, KÉO để di chuyển.
    - 5 tab: General / Farm / Items / Combat / Settings, tab bar vuốt ngang được, có ô Search.
    - Toggle tròn có tick, Slider có núm, Dropdown / Multi-Dropdown, Input, Button, Section căn giữa.
    - Config lưu dạng "Key:value" mỗi dòng (Maru Hub/BloxFruits.txt).
    - Script của bạn đọc giá trị:  getgenv().MaruConfig["AutoFarmLevel"]
    - Hoặc lắng nghe thay đổi:     Maru.OnChanged(function(key, value) ... end)
    - Nút bấm gọi:                 Maru.Actions["TeleportToLabOrder"] = function() ... end
    - Thông báo:                   Maru.Notify("nội dung", 3)
    LƯU Ý: file này CHỈ là giao diện + lưu cấu hình, không chứa logic farm.
]]

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer  = Players.LocalPlayer
local genv         = (getgenv and getgenv()) or _G

-- chạy lại script thì dọn bản cũ
if genv.Maru and genv.Maru.Destroy then pcall(genv.Maru.Destroy) end

--------------------------------------------------------------------
-- Logo
--------------------------------------------------------------------
local LOGO_ASSET = ""   -- ví dụ "rbxassetid://85750758153769"; để trống = dùng logo vẽ bằng code

--------------------------------------------------------------------
-- Theme
--------------------------------------------------------------------
local T = {
    Window     = Color3.fromRGB(20, 20, 22),
    Top        = Color3.fromRGB(26, 26, 29),
    Row        = Color3.fromRGB(31, 31, 34),
    Pill       = Color3.fromRGB(44, 44, 48),
    PillOn     = Color3.fromRGB(165, 165, 171),
    PillOnText = Color3.fromRGB(20, 20, 22),
    Text       = Color3.fromRGB(205, 205, 211),
    Dim        = Color3.fromRGB(140, 140, 148),
    Off        = Color3.fromRGB(70, 70, 76),
    Track      = Color3.fromRGB(58, 58, 64),
    Line       = Color3.fromRGB(44, 44, 49),
    Button     = Color3.fromRGB(52, 52, 58),
    Accent     = Color3.fromRGB(40, 175, 255),
}
local Themes = {
    ["Maru Blue"] = Color3.fromRGB(40, 175, 255),
    ["Dark"]      = Color3.fromRGB(190, 190, 196),
    ["Purple"]    = Color3.fromRGB(150, 100, 255),
    ["Red"]       = Color3.fromRGB(235, 70, 70),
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
    -- mới
    UIScale = UIS.TouchEnabled and 85 or 100, ShowLogoButton = true,
    SelectSkills = "Z,X,C", StatPoints = 1,
    SkillDelay_Z = 1, SkillDelay_X = 1, SkillDelay_C = 1, SkillDelay_V = 1,
}

local Cfg = {}
for k, v in pairs(Defaults) do Cfg[k] = v end
genv.MaruConfig = Cfg

local function parseValue(v)
    if v == "true" then return true elseif v == "false" then return false end
    return tonumber(v) or v
end

local function loadConfig()
    if not (isfile and readfile and isfile(FILE)) then return false end
    local ok, data = pcall(readfile, FILE)
    if not ok then return false end
    for line in data:gmatch("[^\r\n]+") do
        if line:sub(1, 1) ~= "#" then
            local k, v = line:match("^([^:]+):(.*)$")
            if k then Cfg[k] = parseValue(v) end
        end
    end
    return true
end

local function serialize()
    local keys = {}
    for k in pairs(Cfg) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = { "# Maru Hub config - one setting per line, Key:value", "Game:BloxFruits", "Version:1" }
    for _, k in ipairs(keys) do
        if k ~= "Game" and k ~= "Version" then out[#out + 1] = k .. ":" .. tostring(Cfg[k]) end
    end
    return table.concat(out, "\n")
end

local function writeConfigNow()
    if not writefile then return false end
    return (pcall(function()
        if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
        writefile(FILE, serialize())
    end))
end

local saveQueued = false
local function saveConfig()
    if saveQueued or not writefile then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        writeConfigNow()
    end)
end
loadConfig()
T.Accent = Themes[Cfg.InterfaceTheme] or T.Accent

--------------------------------------------------------------------
-- Core
--------------------------------------------------------------------
local Maru = { Cfg = Cfg, Actions = {} }
local Refs, Listeners, Conns = {}, {}, {}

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

local function repaintAll()
    for k, list in pairs(Refs) do
        for _, paint in ipairs(list) do paint(Cfg[k]) end
    end
end

-- đổi theme: đổi màu nhấn rồi vẽ lại các control (toggle, slider...)
bind("InterfaceTheme", function(v)
    T.Accent = Themes[v] or Themes["Maru Blue"]
    for k, list in pairs(Refs) do
        if k ~= "InterfaceTheme" then
            for _, paint in ipairs(list) do paint(Cfg[k]) end
        end
    end
end)

Maru.Save = writeConfigNow
Maru.Serialize = serialize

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
local function on(signal, fn)            -- connect có ghi nhớ để Destroy() ngắt hết
    local c = signal:Connect(fn)
    Conns[#Conns + 1] = c
    return c
end
local function tw(inst, t, props)
    TweenService:Create(inst, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function makeDraggable(handle, target)
    local dragging, start, orig
    handle.InputBegan:Connect(function(i)
        if isPress(i) then dragging, start, orig = true, i.Position, target.Position end
    end)
    on(UIS.InputChanged, function(i)
        if dragging and isMove(i) then
            local d = i.Position - start
            target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
        end
    end)
    on(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
end

--------------------------------------------------------------------
-- Logo: chữ M xanh-tím trong hình thoi viền trắng tím (giống hình mẫu)
--------------------------------------------------------------------
local function MaruLogo(parent, px)
    local h = new("Frame", { Name = "MaruLogo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(px, px) }, parent)
    if LOGO_ASSET ~= "" then
        new("ImageLabel", { BackgroundTransparency = 1, Image = LOGO_ASSET, ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromScale(1, 1) }, h)
        return h
    end
    local dia = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), Rotation = 45 }, h)
    new("UIStroke", { Color = Color3.fromRGB(224, 218, 246), Thickness = math.max(1, px / 26),
        Transparency = 0.05 }, dia)
    local m = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), Text = "M",
        Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1) }, h)
    new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(70, 145, 255), Color3.fromRGB(125, 70, 215)),
        Rotation = 25 }, m)
    return h
end
Maru.Logo = MaruLogo

--------------------------------------------------------------------
-- Column (cột trái / phải trong 1 tab)
--------------------------------------------------------------------
local AllItems = {}      -- để Search lọc

local function Column(holder, page)
    local C, order = {}, 0
    local function nxt() order += 1 return order end
    local function reg(frame, text, isSection)
        AllItems[#AllItems + 1] = { frame = frame, text = tostring(text), section = isSection, page = page }
    end

    local function row(h)
        local f = new("Frame", { BackgroundColor3 = T.Row, BorderSizePixel = 0,
            Size = UDim2.new(1, -6, 0, h or 36), LayoutOrder = nxt() }, holder)
        round(f, 6)
        return f
    end
    local function rowLabel(parent, text, width, rightPad)
        return new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
            TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(width or 1, -(24 + (rightPad or 0)), 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd }, parent)
    end

    function C:Section(text)
        local l = new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium,
            TextSize = 12, TextColor3 = T.Text, Size = UDim2.new(1, -6, 0, 28), LayoutOrder = nxt() }, holder)
        reg(l, text, true)
    end

    function C:Label(text)
        local f = row(30)
        f.BackgroundColor3 = T.Window
        reg(f, text)
        local l = new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
            TextSize = 12, TextColor3 = T.Text, Size = UDim2.fromScale(1, 1) }, f)
        return { Set = function(_, t) l.Text = t end }
    end

    function C:Toggle(key, text, cb)
        local f = row(36)
        reg(f, text)
        rowLabel(f, text, 1, 30)
        local sw = new("TextLabel", { Text = "", Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(1, -34, 0.5, -11), BackgroundColor3 = T.Off }, f)
        round(sw, 11)
        local function paint(v)
            sw.BackgroundColor3 = v and T.Accent or T.Off
            sw.Text = v and "✓" or ""
        end
        if Cfg[key] == nil then Cfg[key] = false end
        paint(Cfg[key]); bind(key, paint)
        local hit = new("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1) }, f)
        hit.MouseButton1Click:Connect(function()
            Maru.Set(key, not Cfg[key])
            if cb then task.spawn(cb, Cfg[key]) end
        end)
    end

    -- Dropdown 1 lựa chọn / Multi-dropdown (giá trị lưu "Z,X,C")
    local function dropdown(key, text, options, cb, multi)
        local box = new("Frame", { BackgroundColor3 = T.Row, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, -6, 0, 0), LayoutOrder = nxt() }, holder)
        round(box, 6)
        reg(box, text)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, box)
        local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1 }, box)
        rowLabel(head, text, 0.5)
        local btn = new("TextButton", { AutoButtonColor = false, BackgroundColor3 = T.Window, Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
            TextTruncate = Enum.TextTruncate.AtEnd,
            Size = UDim2.new(0.5, -8, 0, 26), Position = UDim2.new(0.5, 0, 0.5, -13) }, head)
        round(btn, 5)
        new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 22) }, btn)
        local arrow = new("TextLabel", { BackgroundTransparency = 1, Text = "v", Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = T.Dim, Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0) }, btn)
        local list = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Visible = false,
            Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2 }, box)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
        new("UIPadding", { PaddingBottom = UDim.new(0, 6) }, list)

        local optBtns = {}
        local function selectedSet()
            local set = {}
            for s in tostring(Cfg[key] or ""):gmatch("[^,%s]+") do set[s] = true end
            return set
        end
        local function paint(v)
            btn.Text = (v ~= nil and tostring(v) ~= "") and tostring(v) or "N/A"
            local set = multi and selectedSet()
            for name, o in pairs(optBtns) do
                local sel = multi and set[name] or (tostring(Cfg[key]) == name)
                o.TextColor3 = sel and T.Accent or T.Dim
                o.Text = (multi and sel) and (name .. "   ✓") or name
            end
        end
        if Cfg[key] == nil then Cfg[key] = multi and "" or tostring(options[1]) end
        bind(key, paint)

        for idx, opt in ipairs(options) do
            local name = tostring(opt)
            local o = new("TextButton", { AutoButtonColor = false, BackgroundTransparency = 1, Text = name,
                Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, 0, 0, 30), LayoutOrder = idx }, list)
            new("UIPadding", { PaddingLeft = UDim.new(0, 24) }, o)
            optBtns[name] = o
            o.MouseButton1Click:Connect(function()
                if multi then
                    local set = selectedSet()
                    set[name] = (not set[name]) or nil
                    local out = {}
                    for _, p in ipairs(options) do if set[tostring(p)] then out[#out + 1] = tostring(p) end end
                    Maru.Set(key, table.concat(out, ","))
                    if cb then task.spawn(cb, Cfg[key]) end
                else
                    Maru.Set(key, opt); list.Visible = false; arrow.Text = "v"
                    if cb then task.spawn(cb, opt) end
                end
            end)
        end
        paint(Cfg[key])
        btn.MouseButton1Click:Connect(function()
            list.Visible = not list.Visible
            arrow.Text = list.Visible and "^" or "v"
        end)
    end
    function C:Dropdown(key, text, options, cb) dropdown(key, text, options, cb, false) end
    function C:MultiDropdown(key, text, options, cb) dropdown(key, text, options, cb, true) end

    function C:Button(text, action)
        local b = new("TextButton", { AutoButtonColor = true, BackgroundColor3 = T.Button, Text = text,
            Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, Size = UDim2.new(1, -6, 0, 32),
            LayoutOrder = nxt() }, holder)
        round(b, 6)
        reg(b, text)
        b.MouseButton1Click:Connect(function()
            local fn = Maru.Actions[action or text]
            if fn then task.spawn(fn)
            elseif Maru.Notify then Maru.Notify("Chưa gán Maru.Actions['" .. (action or text) .. "']", 3)
            else warn("[Maru] chua gan Maru.Actions['" .. (action or text) .. "']") end
        end)
    end

    function C:Slider(key, text, min, max, step)
        step = step or 1
        local f = row(52)
        reg(f, text)
        rowLabel(f, text, 0.7)
        local vl = new("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Dim, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
            Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, -12, 0, 28) }, f)
        local hit = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 28), Size = UDim2.new(1, -24, 0, 20) }, f)
        local bar = new("Frame", { BackgroundColor3 = T.Track, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0.5, -2),
            Size = UDim2.new(1, 0, 0, 4) }, hit)
        round(bar, 2)
        local fill = new("Frame", { BackgroundColor3 = T.Accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, bar)
        round(fill, 2)
        local knob = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(12, 12), Position = UDim2.fromScale(0, 0.5) }, bar)
        round(knob, 6)
        local function paint(v)
            v = tonumber(v) or min
            local a = math.clamp((v - min) / math.max(max - min, 1e-9), 0, 1)
            fill.BackgroundColor3 = T.Accent
            fill.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.fromScale(a, 0.5)
            vl.Text = tostring(v)
        end
        if Cfg[key] == nil then Cfg[key] = min end
        paint(Cfg[key]); bind(key, paint)
        local sliding = false
        local function upd(x)
            local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local v = math.floor((min + (max - min) * a) / step + 0.5) * step
            Maru.Set(key, tonumber(("%.4f"):format(math.clamp(v, min, max))))
        end
        hit.InputBegan:Connect(function(i) if isPress(i) then sliding = true upd(i.Position.X) end end)
        on(UIS.InputChanged, function(i) if sliding and isMove(i) then upd(i.Position.X) end end)
        on(UIS.InputEnded, function(i) if isPress(i) then sliding = false end end)
    end

    function C:Input(key, text, placeholder)
        local f = row(36)
        reg(f, text)
        rowLabel(f, text, 0.5)
        local tb = new("TextBox", { BackgroundColor3 = T.Window, Font = Enum.Font.Gotham, TextSize = 11,
            TextColor3 = T.Text, PlaceholderText = placeholder or "", PlaceholderColor3 = T.Off, ClearTextOnFocus = false,
            Text = "", Size = UDim2.new(0.5, -8, 0, 26), Position = UDim2.new(0.5, 0, 0.5, -13) }, f)
        round(tb, 5)
        new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, tb)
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

    local base = math.clamp(tonumber(Cfg.UIScale) or 100, 60, 140) / 100

    local main = new("Frame", { Name = "Main", BackgroundColor3 = T.Window, BorderSizePixel = 0,
        Size = UDim2.fromOffset(560, 300), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, gui)
    round(main, 10)
    new("UIStroke", { Color = T.Line, Thickness = 1 }, main)
    local ms = new("UIScale", { Scale = base }, main)

    -- thanh trên: logo + tab (vuốt ngang) + search
    local top = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, main)
    local logoSlot = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 0), Size = UDim2.fromOffset(40, 44) }, top)
    MaruLogo(logoSlot, 32)
    local tabBar = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset(50, 8),
        Size = UDim2.new(1, -50 - 108, 0, 30) }, top)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)
    local search = new("TextBox", { BackgroundColor3 = T.Pill, Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = T.Text, PlaceholderText = "Search...", PlaceholderColor3 = T.Dim, ClearTextOnFocus = false,
        Text = "", Position = UDim2.new(1, -100, 0, 9), Size = UDim2.fromOffset(90, 26) }, top)
    round(search, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, search)
    makeDraggable(top, main)

    local pages = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 48),
        Size = UDim2.new(1, -20, 1, -56), ClipsDescendants = true }, main)

    local W, tabs, tabOrder, activeTab = {}, {}, 0, nil

    function W:Tab(name)
        tabOrder += 1
        local pill = new("TextButton", { AutoButtonColor = false, Text = name, Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Text, BackgroundColor3 = T.Pill, Size = UDim2.fromOffset(96, 28), LayoutOrder = tabOrder }, tabBar)
        round(pill, 8)
        local page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, pages)
        new("Frame", { BackgroundColor3 = T.Line, BorderSizePixel = 0, Position = UDim2.new(0.5, -1, 0, 0),
            Size = UDim2.new(0, 1, 1, 0) }, page)   -- đường kẻ giữa 2 cột

        local function scroller(xScale, xOff)
            local s = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                ScrollBarImageColor3 = T.Off, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Position = UDim2.new(xScale, xOff, 0, 0), Size = UDim2.new(0.5, -8, 1, 0) }, page)
            new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, s)
            return s
        end
        local tab = { Left = Column(scroller(0, 0), page), Right = Column(scroller(0.5, 8), page) }

        local entry = { page = page, pill = pill }
        function entry.show()
            for _, t in ipairs(tabs) do
                t.page.Visible = false
                t.pill.BackgroundColor3 = T.Pill
                t.pill.TextColor3 = T.Text
            end
            page.Visible = true
            pill.BackgroundColor3 = T.PillOn
            pill.TextColor3 = T.PillOnText
            activeTab = entry
        end
        table.insert(tabs, entry)
        pill.MouseButton1Click:Connect(entry.show)
        if #tabs == 1 then entry.show() end
        return tab
    end

    -- search: lọc hàng theo chữ, tự nhảy sang tab có kết quả
    search:GetPropertyChangedSignal("Text"):Connect(function()
        local q = search.Text:lower()
        local hasMatch = {}
        for _, it in ipairs(AllItems) do
            if it.section then
                it.frame.Visible = (q == "")
            else
                local ok = (q == "") or (it.text:lower():find(q, 1, true) ~= nil)
                it.frame.Visible = ok
                if ok then hasMatch[it.page] = true end
            end
        end
        if q ~= "" and activeTab and not hasMatch[activeTab.page] then
            for _, t in ipairs(tabs) do
                if hasMatch[t.page] then t.show() break end
            end
        end
    end)

    -- mở / đóng menu (có hiệu ứng nhỏ)
    local isOpen, token = true, 0
    local function setOpen(v)
        isOpen = v
        token += 1
        local my = token
        if v then
            ms.Scale = base * 0.92
            main.Visible = true
            tw(ms, 0.15, { Scale = base })
        else
            tw(ms, 0.12, { Scale = base * 0.92 })
            task.delay(0.12, function()
                if my == token then main.Visible = false ms.Scale = base end
            end)
        end
    end

    -- nút logo nổi: bên trái, dưới thanh Roblox (đúng vị trí hình mẫu); bấm = mở/đóng, kéo = di chuyển
    local fab = new("TextButton", { Name = "LogoButton", Text = "", AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(24, 24, 27), Size = UDim2.fromOffset(50, 50),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.11, 0, 0.33, 0), ZIndex = 20,
        Visible = Cfg.ShowLogoButton ~= false }, gui)
    round(fab, 12)
    new("UIStroke", { Color = Color3.fromRGB(46, 46, 52), Thickness = 1 }, fab)
    MaruLogo(fab, 36)
    do
        local down, moved, startPos, orig = false, false, nil, nil
        fab.InputBegan:Connect(function(i)
            if isPress(i) then down, moved, startPos, orig = true, false, i.Position, fab.Position end
        end)
        on(UIS.InputChanged, function(i)
            if down and isMove(i) then
                local d = i.Position - startPos
                if d.Magnitude > 8 then moved = true end
                if moved then
                    fab.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
                end
            end
        end)
        on(UIS.InputEnded, function(i)
            if down and isPress(i) then
                down = false
                if not moved then setOpen(not isOpen) end
            end
        end)
    end

    on(UIS.InputBegan, function(i, gp)
        if gp then return end
        local ok, kc = pcall(function() return Enum.KeyCode[tostring(Cfg.MenuKeybind or "LeftControl")] end)
        if ok and kc and i.KeyCode == kc then setOpen(not isOpen) end
    end)

    bind("UIScale", function(v)
        base = math.clamp(tonumber(v) or 100, 60, 140) / 100
        if main.Visible then ms.Scale = base end
    end)
    bind("ShowLogoButton", function(v) fab.Visible = (v ~= false) end)

    -- thông báo (toast) góc phải dưới
    local toasts = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(250, 220), ZIndex = 30 }, gui)
    new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
    function W.Notify(text, dur)
        local f = new("Frame", { BackgroundColor3 = T.Top, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, toasts)
        round(f, 8)
        local stroke = new("UIStroke", { Color = T.Accent, Thickness = 1, Transparency = 1 }, f)
        local l = new("TextLabel", { BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.Gotham, TextSize = 12,
            TextColor3 = T.Text, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0) }, f)
        tw(f, 0.2, { BackgroundTransparency = 0.05 }); tw(l, 0.2, { TextTransparency = 0 }); tw(stroke, 0.2, { Transparency = 0.4 })
        task.delay(dur or 3, function()
            if not f.Parent then return end
            tw(f, 0.25, { BackgroundTransparency = 1 }); tw(l, 0.25, { TextTransparency = 1 }); tw(stroke, 0.25, { Transparency = 1 })
            task.wait(0.3)
            f:Destroy()
        end)
    end

    W.Gui, W.Main, W.SetOpen = gui, main, setOpen
    function W.Toggle() setOpen(not isOpen) end
    return W
end

--------------------------------------------------------------------
-- MENU
--------------------------------------------------------------------
local Win = CreateWindow()
Maru.Notify = Win.Notify

Maru.Actions["SaveConfig"] = function()
    Maru.Notify(Maru.Save() and "Đã lưu config." or "Executor không hỗ trợ writefile.", 3)
end
Maru.Actions["LoadConfig"] = function()
    if loadConfig() then repaintAll() Maru.Notify("Đã tải config.", 3)
    else Maru.Notify("Không tìm thấy file config.", 3) end
end
Maru.Actions["ResetConfig"] = function()
    for k in pairs(Cfg) do
        if Defaults[k] ~= nil then Cfg[k] = Defaults[k]
        elseif type(Cfg[k]) == "boolean" then Cfg[k] = false end
    end
    repaintAll(); Maru.Save()
    Maru.Notify("Đã reset config về mặc định.", 3)
end
Maru.Actions["CopyConfig"] = function()
    if setclipboard then setclipboard(serialize()) Maru.Notify("Đã copy config.", 3)
    else Maru.Notify("Executor không hỗ trợ setclipboard.", 3) end
end
Maru.Actions["DestroyUI"] = function() Maru.Destroy() end
local General = Win:Tab("General")
local Farm    = Win:Tab("Farm")
local Items   = Win:Tab("Items")
local Combat  = Win:Tab("Combat")
local Settings = Win:Tab("Settings")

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
    L:Section("🐉 Dragon Island 🐉")
    L:Toggle("AutoCollectBlazeEmber", "Auto Collect Blaze Ember")
    L:Toggle("AutoCollectDragonEggs", "Auto Collect Dragon Eggs")
    L:Toggle("AutoCollectDragonBones", "Auto Collect Dragon Bones")
    L:Section("🐉 Dojo 🐉")
    L:Toggle("AutoDragonHunter", "Auto Dragon Hunter")
    L:Toggle("AutoDojoQuests", "Auto Dojo Quests")
    L:Toggle("DojoContinuousSailing", "Dojo Continuous Sailing")
    L:Section("🔥 Fire Flowers 🌸")
    L:Toggle("AutoCollectFireFlowers", "Auto Collect Fire Flowers")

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
    R:Section("Stats")
    R:Slider("StatPoints", "Points", 1, 100)
    R:Section("Skills Settings")
    R:MultiDropdown("SelectSkills", "Select Skills", { "Z", "X", "C", "V", "F" })
    R:Section("Skills Delay")
    R:Slider("SkillDelay_Z", "Skill Z", 0, 5, 0.1)
    R:Slider("SkillDelay_X", "Skill X", 0, 5, 0.1)
    R:Slider("SkillDelay_C", "Skill C", 0, 5, 0.1)
    R:Slider("SkillDelay_V", "Skill V", 0, 5, 0.1)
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
end

------------------------------------------------------------ SETTINGS
do
    local L, R = Settings.Left, Settings.Right
    L:Section("🎨 Interface 🎨")
    L:Dropdown("InterfaceTheme", "Theme", { "Maru Blue", "Dark", "Purple", "Red" })
    L:Dropdown("MaruLanguage", "Language", { "Tiếng Việt", "English" })
    L:Slider("UIScale", "UI Scale (%)", 60, 140, 5)
    L:Toggle("ShowLogoButton", "Show Logo Button")
    L:Section("⌨ Menu ⌨")
    L:Input("MenuKeybind", "Menu Keybind", "LeftControl")
    L:Button("Close Menu", "CloseMenu")

    R:Section("💾 Config 💾")
    R:Label(FILE)
    R:Button("Save Config", "SaveConfig")
    R:Button("Load Config", "LoadConfig")
    R:Button("Reset Config", "ResetConfig")
    R:Button("Copy Config", "CopyConfig")
    R:Section("⚠ Danger ⚠")
    R:Button("Destroy UI", "DestroyUI")
end
Maru.Actions["CloseMenu"] = function() Win.SetOpen(false) end

function Maru.Destroy()
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
    Conns = {}
    if Win.Gui then Win.Gui:Destroy() end
    if genv.Maru == Maru then genv.Maru = nil end
end

Maru.Window = Win
genv.Maru = Maru
return Maru
