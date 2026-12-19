--// MaruStyleUI.lua  v2  -  Giao diện phẳng 2 cột như ảnh mẫu
--// Logo: rbxassetid://125616601232480
--// Chỉ là GIAO DIỆN. Bạn tự gắn chức năng vào bảng Handlers (cuối file).

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")

local LOGO = "rbxassetid://125616601232480"

local THEME = {
	Bg      = Color3.fromRGB(18, 18, 20),   -- nền cửa sổ
	Column  = Color3.fromRGB(23, 23, 26),   -- nền 2 cột
	Row     = Color3.fromRGB(32, 32, 35),   -- nền mỗi dòng
	Stroke  = Color3.fromRGB(45, 45, 50),
	Text    = Color3.fromRGB(235, 235, 240),
	SubText = Color3.fromRGB(150, 150, 158),
	Accent  = Color3.fromRGB(0, 170, 255),
	Off     = Color3.fromRGB(72, 72, 78),
	TabOff  = Color3.fromRGB(30, 30, 33),
	TabOn   = Color3.fromRGB(190, 190, 195),
	Button  = Color3.fromRGB(62, 62, 67),
}

local Library = { Flags = {}, _setters = {} }

--------------------------------------------------------------------- helpers
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 5) }, o) end
local function stroke(o, c) new("UIStroke", { Color = c or THEME.Stroke, Thickness = 1 }, o) end
local function tween(o, t, goal) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), goal):Play() end
local function nextOrder(parent)
	local n = (parent:GetAttribute("n") or 0) + 1
	parent:SetAttribute("n", n)
	return n
end

local function makeDraggable(handle, target)
	local dragging, startPos, startInput
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startInput, startPos = true, i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startInput
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

--------------------------------------------------------------------- config
function Library:SaveConfig(name)
	if not writefile then return false end
	return pcall(writefile, (name or "MaruStyle") .. ".json", HttpService:JSONEncode(self.Flags))
end
function Library:LoadConfig(name)
	if not (readfile and isfile) then return false end
	local file = (name or "MaruStyle") .. ".json"
	if not isfile(file) then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
	if not ok then return false end
	for flag, value in pairs(data) do
		if self._setters[flag] then self._setters[flag](value) end
	end
	return true
end

--------------------------------------------------------------------- window
function Library:CreateWindow(title)
	local gui = new("ScreenGui", {
		Name = "MaruStyleUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")

	local main = new("Frame", {
		Size = UDim2.fromOffset(520, 300), Position = UDim2.new(0.5, -260, 0.5, -150),
		BackgroundColor3 = THEME.Bg, BorderSizePixel = 0,
	}, gui)
	corner(main, 8); stroke(main)

	-- thanh trên: logo (bấm để đổi nhóm tab) + 4 tab chia đều
	local top = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1 }, main)
	local logoBtn = new("ImageButton", {
		Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(8, 6),
		BackgroundColor3 = Color3.fromRGB(14, 14, 16), Image = LOGO, AutoButtonColor = false,
	}, top)
	corner(logoBtn, 4)

	local tabBar = new("Frame", {
		Size = UDim2.new(1, -56, 0, 28), Position = UDim2.fromOffset(46, 7), BackgroundTransparency = 1,
	}, top)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)

	local pages = new("Frame", {
		Size = UDim2.new(1, -16, 1, -52), Position = UDim2.fromOffset(8, 46), BackgroundTransparency = 1,
	}, main)

	makeDraggable(top, main)

	-- nút logo nổi để mở/đóng menu
	local floatBtn = new("ImageButton", {
		Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 14, 0.3, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 14), Image = LOGO, AutoButtonColor = false,
	}, gui)
	corner(floatBtn, 10); stroke(floatBtn, THEME.Accent)
	makeDraggable(floatBtn, floatBtn)
	local opened = true
	floatBtn.MouseButton1Click:Connect(function()
		opened = not opened
		main.Visible = opened
	end)

	local Window = {}
	local tabs, group = {}, "main"

	local function relayout(g)
		local list = {}
		for _, t in ipairs(tabs) do if t.group == g then table.insert(list, t) end end
		local n = #list
		for i, t in ipairs(list) do
			t.btn.LayoutOrder = i
			t.btn.Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0)
		end
	end
	local function select(t)
		for _, x in ipairs(tabs) do
			x.page.Visible = (x == t)
			tween(x.btn, 0.15, {
				BackgroundColor3 = (x == t) and THEME.TabOn or THEME.TabOff,
				TextColor3 = (x == t) and Color3.fromRGB(20, 20, 22) or THEME.Text,
			})
		end
	end
	local function showGroup(g)
		group = g
		local first
		for _, t in ipairs(tabs) do
			t.btn.Visible = (t.group == g)
			if t.group == g and not first then first = t end
		end
		if first then select(first) end
	end
	logoBtn.MouseButton1Click:Connect(function()
		local has = false
		for _, t in ipairs(tabs) do if t.group == "extra" then has = true end end
		if has then showGroup(group == "main" and "extra" or "main") end
	end)

	-- group: "main" (4 tab chính) hoặc "extra" (bấm logo để xem)
	function Window:AddTab(name, g)
		g = g or "main"
		local btn = new("TextButton", {
			Size = UDim2.new(0.25, -5, 1, 0), BackgroundColor3 = THEME.TabOff, AutoButtonColor = false,
			Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
			Visible = (g == group),
		}, tabBar)
		corner(btn, 7)

		local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
		local function column(side)
			local c = new("ScrollingFrame", {
				Size = UDim2.new(0.5, -3, 1, 0), Position = UDim2.new(side == "Left" and 0 or 0.5, side == "Left" and 0 or 3, 0, 0),
				BackgroundColor3 = THEME.Column, BorderSizePixel = 0, ScrollBarThickness = 2,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			}, page)
			corner(c, 6)
			new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, c)
			new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, c)
			return c
		end
		local cols = { Left = column("Left"), Right = column("Right") }

		local t = { btn = btn, page = page, group = g }
		table.insert(tabs, t)
		relayout(g)
		btn.MouseButton1Click:Connect(function() select(t) end)
		if g == group then
			local count = 0
			for _, x in ipairs(tabs) do if x.group == g then count = count + 1 end end
			if count == 1 then select(t) end
		end

		local Tab = {}

		function Tab:AddSection(side, text)
			local col = cols[side] or cols.Left
			-- tiêu đề mục: chữ trắng căn giữa
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = text,
				Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
				LayoutOrder = nextOrder(col),
			}, col)
			local S = {}

			local function row(h)
				local r = new("Frame", {
					Size = UDim2.new(1, 0, 0, h or 28), BackgroundColor3 = THEME.Row, LayoutOrder = nextOrder(col),
				}, col)
				corner(r, 4)
				return r
			end
			local function rowLabel(r, txt, w)
				return new("TextLabel", {
					Size = UDim2.new(1, -(w or 50), 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
					Text = txt, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
				}, r)
			end

			function S:AddToggle(flag, text, default, callback)
				local r = row(28); rowLabel(r, text)
				local knob = new("TextButton", {
					Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -28, 0.5, -10),
					BackgroundColor3 = THEME.Off, Text = "", Font = Enum.Font.GothamBold,
					TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				}, r)
				corner(knob, 10)
				local function set(v)
					Library.Flags[flag] = v
					knob.Text = v and "✓" or ""
					tween(knob, 0.15, { BackgroundColor3 = v and THEME.Accent or THEME.Off })
					if callback then task.spawn(callback, v) end
				end
				knob.MouseButton1Click:Connect(function() set(not Library.Flags[flag]) end)
				Library._setters[flag] = set
				set(default and true or false)
			end

			function S:AddSlider(flag, text, min, max, default, callback)
				local r = row(42)
				local lbl = new("TextLabel", {
					Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(10, 3), BackgroundTransparency = 1,
					Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, r)
				local bar = new("Frame", {
					Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 0, 28),
					BackgroundColor3 = THEME.Off, BorderSizePixel = 0,
				}, r)
				corner(bar, 3)
				local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, bar)
				corner(fill, 3)
				local knob = new("Frame", {
					Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
				}, bar)
				corner(knob, 6)
				local function set(v)
					v = math.clamp(math.floor(v + 0.5), min, max)
					Library.Flags[flag] = v
					local a = (v - min) / (max - min)
					fill.Size = UDim2.fromScale(a, 1)
					knob.Position = UDim2.fromScale(a, 0.5)
					lbl.Text = text .. ": " .. v
					if callback then task.spawn(callback, v) end
				end
				local sliding = false
				local function fromInput(x)
					set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
				end
				bar.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						sliding = true; fromInput(i.Position.X)
					end
				end)
				UserInputService.InputChanged:Connect(function(i)
					if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
						fromInput(i.Position.X)
					end
				end)
				UserInputService.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						sliding = false
					end
				end)
				Library._setters[flag] = set
				set(default or min)
			end

			-- dropdown mở NGAY TRONG cột (đẩy các dòng bên dưới xuống) như ảnh mẫu
			function S:AddDropdown(flag, text, options, default, callback)
				local r = row(30); rowLabel(r, text, 110)
				local btn = new("TextButton", {
					Size = UDim2.new(0, 104, 0, 22), Position = UDim2.new(1, -112, 0.5, -11),
					BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Font = Enum.Font.Gotham,
					TextSize = 11, TextColor3 = THEME.SubText, Text = "",
				}, r)
				corner(btn, 4); stroke(btn)
				local list = new("Frame", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(27, 27, 30), Visible = false, LayoutOrder = nextOrder(col),
				}, col)
				corner(list, 4)
				new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)

				local function set(v)
					Library.Flags[flag] = v
					btn.Text = tostring(v) .. "  v"
					list.Visible = false
					if callback then task.spawn(callback, v) end
				end
				for i, opt in ipairs(options) do
					local o = new("TextButton", {
						Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "   " .. tostring(opt),
						Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.SubText,
						TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
					}, list)
					o.MouseButton1Click:Connect(function() set(opt) end)
				end
				btn.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
				Library._setters[flag] = set
				set(default or options[1])
			end

			-- nút xám phẳng (Teleport..., Place...)
			function S:AddButton(text, callback)
				local b = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.Button, AutoButtonColor = true,
					Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(185, 185, 190),
					LayoutOrder = nextOrder(col),
				}, col)
				corner(b, 4)
				b.MouseButton1Click:Connect(function() if callback then task.spawn(callback) end end)
			end

			-- dòng chữ căn giữa (vd: "Killed: 497")
			function S:AddLabel(text)
				return new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text,
					Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Text, LayoutOrder = nextOrder(col),
				}, col)
			end

			-- đồng hồ "2 Minute(s), 33 Second(s)" chạy từ lúc mở menu
			function S:AddTimer()
				local lbl = S:AddLabel("0 Minute(s), 0 Second(s)")
				local t0 = os.clock()
				task.spawn(function()
					while lbl.Parent do
						local s = math.floor(os.clock() - t0)
						lbl.Text = string.format("%d Minute(s), %d Second(s)", s // 60, s % 60)
						task.wait(1)
					end
				end)
			end

			return S
		end

		return Tab
	end

	return Window
end

--------------------------------------------------------------------- MENU
-- Gắn chức năng của bạn:  Handlers.AutoFarmLevel = function(v) ... end
local Handlers = {}
Library.Handlers = Handlers

local Window = Library:CreateWindow("Maru Style")

local function T(sec, flag, text, default)
	sec:AddToggle(flag, text, default or false, function(v)
		local h = Handlers[flag]
		if h then h(v) end
	end)
end
local function list(sec, items)
	for _, it in ipairs(items) do T(sec, it[1], it[2], it[3]) end
end

---------------------------------------------------------------- General
local General = Window:AddTab("General")

local Home = General:AddSection("Left", "Home Menu")
list(Home, {
	{ "AutoFarmLevel",      "Auto Farm Level" },
	{ "AutoDressrosaQuest", "Enabled Dressrosa Quests" },
	{ "AutoZouQuest",       "Enabled Zou Quests" },
})
local Berries = General:AddSection("Left", "Berries")
list(Berries, {
	{ "AutoFarmBerry", "Auto Collect Berries" },
	{ "HopFarmBerry",  "Collect Berries HOP" },
})
local Prehistoric = General:AddSection("Left", "Prehistoric Island")
list(Prehistoric, {
	{ "AutoFindPrehistoricEventIsland", "Auto Find Prehistoric Island" },
	{ "AutoRelicEvent",        "Auto Relic Events" },
	{ "AutoCollectAzureEmber", "Auto Collect Blaze Ember" },
	{ "AutoCollectEgg",        "Auto Collect Dragon Eggs" },
	{ "AutoCollectBone",       "Auto Collect Dragon Bones" },
})
local Dojo = General:AddSection("Left", "Dojo")
list(Dojo, {
	{ "AutoDragonHunter", "Auto Dragon Hunter" },
	{ "AutoDojoQuest",    "Auto Dojo Quests" },
})
local Mix = General:AddSection("Left", "Mix Functions")
list(Mix, { { "AutoCastleRaid", "Enabled Castle Raid" } })
local Mastery = General:AddSection("Left", "Mastery Farm")
list(Mastery, {
	{ "AutoFarmMasteryFruit", "Auto Farm Devil Fruits Mastery" },
	{ "AutoFarmMasteryGun",   "Auto Farm Gun Mastery" },
})
local Elite = General:AddSection("Left", "Elite Hunter")
list(Elite, {
	{ "AutoEliteHunter", "Auto Elite Hunter Quests" },
	{ "HopFarmElite",    "Enabled Elite Hunter HOP" },
})
local Mode = General:AddSection("Left", "Mode")
list(Mode, {
	{ "RiskyMode", "Enabled Risky Mode" },
	{ "EnabledHOP","Enabled HOP" },
})
local Aura = General:AddSection("Left", "Aura Functions")
list(Aura, {
	{ "KillAura", "Kill Aura" },
	{ "MobAura",  "Mob Aura" },
})
local Colors = General:AddSection("Left", "Enhancement Colors")
Colors:AddDropdown("SelectColors", "Select Colors", { "N/A", "Pure Red", "Bright Yellow", "Yellow Sunshine" }, "N/A")
list(Colors, { { "AutoBuyHakiColor", "Auto Buy Haki Color" } })

local Stats = General:AddSection("Right", "Stats")
list(Stats, { { "AutoStats", "Auto Stats" } })
Stats:AddSlider("StatPoints", "Points", 1, 100, 1)
local Skills = General:AddSection("Right", "Skills Settings")
Skills:AddDropdown("SelectSkills", "Select Skills", { "Z,X,C", "Z,X", "Z" }, "Z,X,C")
local Delay = General:AddSection("Right", "Skills Delay")
Delay:AddSlider("SkillZ", "Skill Z", 0, 10, 3)
Delay:AddSlider("SkillX", "Skill X", 0, 10, 3)
Delay:AddSlider("SkillC", "Skill C", 0, 10, 3)
local Set = General:AddSection("Right", "⚙ Settings ⚙")
Set:AddTimer()
Set:AddDropdown("SelectWeapon", "Select Combat / Weapon", { "Melee", "Sword", "Gun", "Blox Fruit" }, "Melee")
list(Set, {
	{ "FastAttack",       "Enabled Fast Attack", true },
	{ "BypassTP",         "Enabled Bypass TP" },
	{ "DisabledDamageText","Disabled Damage Text" },
})

---------------------------------------------------------------- Farm
local Farm = Window:AddTab("Farm")

local Cake = Farm:AddSection("Left", "Cake Prince")
Cake:AddLabel("Killed: 0")
list(Cake, {
	{ "AutoFarmCakePrince", "Auto Farm Cake Prince" },
	{ "AcceptQuestCake",    "Enabled Accept Quests" },
	{ "SpawnCakePrince",    "Enabled Spawn Cake Prince" },
})
local Hallow = Farm:AddSection("Left", "Hallow Events")
list(Hallow, { { "AutoHalloweenBosses", "Auto Hallow Scythe Boss" } })
local Bones = Farm:AddSection("Left", "Bones")
list(Bones, {
	{ "AutoFarmBone",   "Auto Farm Bone" },
	{ "AutoRandomBone", "Enabled Random Bone Surprise" },
})
local Bottle = Farm:AddSection("Left", "Bottle / Boss")
list(Bottle, {
	{ "BreakTheBottle",           "Break the Bottle" },
	{ "SummonBoss",               "Summon Boss" },
	{ "UseSkullGuitarForBottles", "Use Skull Guitar for Bottles" },
})

local Phoenix = Farm:AddSection("Right", "Phoenix")
list(Phoenix, { { "AutoFinishPhoenix", "Auto Finish Phoenix Awaken" } })
local Rainbow = Farm:AddSection("Right", "Rainbow Haki")
list(Rainbow, { { "AutoRainbowHaki", "Auto Rainbow Haki" } })
local Order = Farm:AddSection("Right", "Order - Law")
list(Order, {
	{ "AutoFarmLawBoss", "Auto Farm Order Boss" },
	{ "BuyChipLawBoss",  "Enabled Buy Order Chip" },
})
Order:AddButton("Teleport To Lab Order", function() print("Teleport To Lab Order") end)
local Places = Farm:AddSection("Right", "Places")
Places:AddButton("Place Indra Spawner", function() print("Place Indra Spawner") end)
Places:AddButton("Place Holy Torchs",   function() print("Place Holy Torchs") end)

---------------------------------------------------------------- Items
local Items = Window:AddTab("Items")

local Sw = Items:AddSection("Left", "Swords")
list(Sw, {
	{ "AutoSaber",   "Auto Saber" },
	{ "AutoYama",    "Auto Yama" },
	{ "AutoTushita", "Auto Tushita" },
	{ "AutoCDK",     "Auto CDK" },
})
local Fs = Items:AddSection("Left", "Fighting Styles")
list(Fs, {
	{ "AutoSuperhuman",     "Auto Superhuman" },
	{ "AutoDeathStep",      "Auto Death Step" },
	{ "AutoSharkmanKarate", "Auto Sharkman Karate" },
	{ "AutoElectricClaw",   "Auto Electric Claw" },
	{ "AutoGodhuman",       "Auto Godhuman" },
})
local Fr = Items:AddSection("Right", "Fruits")
list(Fr, {
	{ "AutoRandomFruit", "Auto Random Fruit" },
	{ "AutoStoreFruit",  "Auto Store Fruit" },
	{ "AutoFindFruit",   "Auto Find Fruit" },
})
local Sg = Items:AddSection("Right", "Skull Guitar")
Sg:AddLabel("Moon Status: Wait For Moon")
list(Sg, { { "AttackBySoulGuitar", "Auto Skull Guitar" } })
local Epic = Items:AddSection("Right", "Epic Bosses")
list(Epic, { { "AutoAwakenedBosses", "Auto Awakened Bosses" } })

---------------------------------------------------------------- Combat
local Combat = Window:AddTab("Combat")

local Pl = Combat:AddSection("Left", "Players")
Pl:AddLabel("Players: 11 / 12")
Pl:AddDropdown("SelectPlayer", "Select Player", { "N/A" }, "N/A")
Pl:AddButton("Refresh Players Dropdown", function() print("refresh") end)
list(Pl, {
	{ "AutoKillPlayerV4", "Auto Farm Player" },
	{ "AutoTurnOnPvP",    "Auto Turn On PvP" },
})
Pl:AddSlider("KillAt", "Kill At (%)", 0, 100, 25)

local Tp = Combat:AddSection("Right", "Teleport Island")
Tp:AddDropdown("SelectIsland", "Select Island", { "N/A", "Starter", "Middle Town" }, "N/A")
Tp:AddButton("Teleport Island", function() print("Teleport Island") end)
local Aim = Combat:AddSection("Right", "Aimbot Settings")
list(Aim, {
	{ "AimbotGun",   "Enabled Aimbot Gun" },
	{ "AimbotSkill", "Enabled Aimbot Skill" },
})

---------------------------------------------------------------- Trang phụ (bấm logo trong menu để mở)
local Visuals = Window:AddTab("Visuals", "extra")
local VL = Visuals:AddSection("Left", "ESP")
list(VL, {
	{ "ESP_Players",    "ESP Players" },
	{ "ESP_Island",     "ESP Island" },
	{ "ESP_DevilFruit", "ESP Devil Fruit", true },
	{ "ESP_Berry",      "ESP Berry" },
})
local VR = Visuals:AddSection("Right", "Screen")
list(VR, {
	{ "FPSBoost",    "FPS Boost", true },
	{ "BlackScreen", "Black Screen" },
	{ "FullBright",  "Full Bright" },
})

local Misc = Window:AddTab("Miscellaneous", "extra")
local ML = Misc:AddSection("Left", "Chat")
ML:AddButton("Hide / Show Chat", function() print("toggle chat") end)
local MR = Misc:AddSection("Right", "Server")
MR:AddButton("Rejoin Server", function() print("rejoin") end)
MR:AddButton("Server Hop",    function() print("hop") end)
MR:AddButton("Copy Job Id",   function() print("jobid") end)

local Webhook = Window:AddTab("Webhook", "extra")
local WL = Webhook:AddSection("Left", "Webhook")
list(WL, {
	{ "AutoFindFruitWebhook",   "Webhook When Find Fruit" },
	{ "AutoRandomFruitWebhook", "Webhook Random Fruit" },
})

local Cfg = Window:AddTab("Config", "extra")
local CS = Cfg:AddSection("Left", "Config")
CS:AddButton("Save Config", function() Library:SaveConfig("MaruStyle") end)
CS:AddButton("Load Config", function() Library:LoadConfig("MaruStyle") end)

return Library
