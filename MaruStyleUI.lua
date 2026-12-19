--// MaruStyleUI.lua  -  Khung giao diện (UI) kiểu hub: nền tối, 2 cột, tab ngang, toggle/slider/dropdown
--// Logo: rbxassetid://125616601232480
--// Chỉ là GIAO DIỆN. Bạn tự gắn chức năng vào callback của từng nút.

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")

local LOGO = "rbxassetid://125616601232480"

local THEME = {
	Bg      = Color3.fromRGB(18, 18, 20),
	Panel   = Color3.fromRGB(26, 26, 29),
	Item    = Color3.fromRGB(32, 32, 36),
	Stroke  = Color3.fromRGB(50, 50, 56),
	Text    = Color3.fromRGB(225, 225, 230),
	SubText = Color3.fromRGB(150, 150, 158),
	Accent  = Color3.fromRGB(0, 170, 255),   -- xanh "Maru Blue"
	Off     = Color3.fromRGB(70, 70, 76),
}

local Library = { Flags = {}, _setters = {} }

--------------------------------------------------------------------- helpers
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
local function stroke(o, c) new("UIStroke", { Color = c or THEME.Stroke, Thickness = 1 }, o) end
local function tween(o, t, goal) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), goal):Play() end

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

--------------------------------------------------------------------- config (lưu/đọc nếu môi trường hỗ trợ)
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
	local parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
	gui.Parent = parent

	-- Khung chính
	local main = new("Frame", {
		Size = UDim2.fromOffset(470, 280), Position = UDim2.new(0.5, -235, 0.5, -140),
		BackgroundColor3 = THEME.Bg, BorderSizePixel = 0,
	}, gui)
	corner(main, 8); stroke(main)

	-- Thanh trên: logo + tab ngang
	local top = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, main)
	new("ImageLabel", {
		Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(10, 7),
		BackgroundTransparency = 1, Image = LOGO,
	}, top)

	local tabBar = new("ScrollingFrame", {
		Size = UDim2.new(1, -56, 0, 28), Position = UDim2.fromOffset(46, 6),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, top)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, tabBar)

	local pages = new("Frame", {
		Size = UDim2.new(1, -16, 1, -48), Position = UDim2.fromOffset(8, 42), BackgroundTransparency = 1,
	}, main)

	makeDraggable(top, main)

	-- Nút logo nổi để mở/đóng menu
	local floatBtn = new("ImageButton", {
		Size = UDim2.fromOffset(42, 42), Position = UDim2.new(0, 14, 0.3, 0),
		BackgroundColor3 = THEME.Bg, Image = LOGO, AutoButtonColor = false,
	}, gui)
	corner(floatBtn, 10); stroke(floatBtn, THEME.Accent)
	makeDraggable(floatBtn, floatBtn)
	local opened = true
	floatBtn.MouseButton1Click:Connect(function()
		opened = not opened
		main.Visible = opened
	end)

	local Window, tabs, firstTab = {}, {}, true

	local function selectTab(t)
		for _, x in ipairs(tabs) do
			x.page.Visible = (x == t)
			tween(x.btn, 0.15, {
				BackgroundColor3 = (x == t) and Color3.fromRGB(190, 190, 195) or THEME.Item,
				TextColor3 = (x == t) and Color3.fromRGB(20, 20, 22) or THEME.Text,
			})
		end
	end

	function Window:AddTab(name)
		local btn = new("TextButton", {
			Size = UDim2.new(0, 90, 0, 26), BackgroundColor3 = THEME.Item, AutoButtonColor = false,
			Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
		}, tabBar)
		corner(btn, 13)

		local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)

		local function column(xScale, xOff)
			local c = new("ScrollingFrame", {
				Size = UDim2.new(0.5, -4, 1, 0), Position = UDim2.new(xScale, xOff, 0, 0),
				BackgroundColor3 = THEME.Panel, BorderSizePixel = 0, ScrollBarThickness = 2,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			}, page)
			corner(c, 6)
			new("UIListLayout", { Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center }, c)
			new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, c)
			return c
		end
		local left, right = column(0, 0), column(0.5, 4)

		local t = { btn = btn, page = page }
		table.insert(tabs, t)
		btn.MouseButton1Click:Connect(function() selectTab(t) end)
		if firstTab then firstTab = false; selectTab(t) end

		local Tab = {}

		-- side: "Left" | "Right"
		function Tab:AddSection(side, text)
			local col = (side == "Right") and right or left
			local lbl = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = text,
				Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = THEME.Text,
			}, col)
			local S = {}

			local function row(h)
				local r = new("Frame", { Size = UDim2.new(1, 0, 0, h or 30), BackgroundColor3 = THEME.Item }, col)
				corner(r, 5)
				return r
			end
			local function rowLabel(r, text)
				return new("TextLabel", {
					Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
					Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
			end

			function S:AddToggle(flag, text, default, callback)
				local r = row(30); rowLabel(r, text)
				local knob = new("TextButton", {
					Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -30, 0.5, -11),
					BackgroundColor3 = THEME.Off, Text = "", AutoButtonColor = false,
				}, r)
				corner(knob, 11)
				local function set(v)
					Library.Flags[flag] = v
					tween(knob, 0.15, { BackgroundColor3 = v and THEME.Accent or THEME.Off })
					if callback then task.spawn(callback, v) end
				end
				knob.MouseButton1Click:Connect(function() set(not Library.Flags[flag]) end)
				Library._setters[flag] = set
				set(default and true or false)
			end

			function S:AddSlider(flag, text, min, max, default, callback)
				local r = row(40)
				local lbl = new("TextLabel", {
					Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 2), BackgroundTransparency = 1,
					Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, r)
				local bar = new("Frame", {
					Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 28),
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

			function S:AddDropdown(flag, text, options, default, callback)
				local r = row(30); rowLabel(r, text)
				local btn = new("TextButton", {
					Size = UDim2.fromOffset(90, 22), Position = UDim2.new(1, -98, 0.5, -11),
					BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Font = Enum.Font.Gotham,
					TextSize = 11, TextColor3 = THEME.SubText, Text = "",
				}, r)
				corner(btn, 4); stroke(btn)
				local list = new("Frame", {
					Size = UDim2.new(0, 90, 0, #options * 22), Position = UDim2.new(1, -98, 1, 2),
					BackgroundColor3 = THEME.Bg, Visible = false, ZIndex = 10,
				}, r)
				corner(list, 4); stroke(list)
				new("UIListLayout", {}, list)

				local function set(v)
					Library.Flags[flag] = v
					btn.Text = tostring(v) .. "  v"
					list.Visible = false
					if callback then task.spawn(callback, v) end
				end
				for _, opt in ipairs(options) do
					local o = new("TextButton", {
						Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = tostring(opt),
						Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Text, ZIndex = 11,
					}, list)
					o.MouseButton1Click:Connect(function() set(opt) end)
				end
				btn.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
				Library._setters[flag] = set
				set(default or options[1])
			end

			function S:AddButton(text, callback)
				local b = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.Item, AutoButtonColor = true,
					Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = THEME.Text,
				}, col)
				corner(b, 5)
				b.MouseButton1Click:Connect(function() if callback then task.spawn(callback) end end)
			end

			function S:AddLabel(text)
				new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text,
					Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = THEME.SubText,
				}, col)
			end

			return S
		end

		return Tab
	end

	return Window
end

--------------------------------------------------------------------- MENU (tab + nút theo video)
-- Gắn chức năng của bạn vào bảng Handlers, ví dụ:
--   Handlers.AutoFarmLevel = function(v) print("bật/tắt:", v) end
-- Mặc định các nút chỉ lưu trạng thái vào Library.Flags.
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
	for _, it in ipairs(items) do T(sec, it[1], it[2]) end
end

---------------------------------------------------------------- TAB: General
local General = Window:AddTab("General")

local Home = General:AddSection("Left", "Home Menu")
list(Home, {
	{ "AutoFarmLevel",   "Auto Farm Level" },
	{ "AutoDressrosaQuest", "Enabled Dressrosa Quests" },
	{ "AutoZouQuest",    "Enabled Zou Quests" },
})
local Berries = General:AddSection("Left", "Berries")
list(Berries, {
	{ "AutoFarmBerry", "Auto Collect Berries" },
	{ "HopFarmBerry",  "Collect Berries HOP" },
})
local Prehistoric = General:AddSection("Left", "Prehistoric Island")
list(Prehistoric, {
	{ "AutoFindPrehistoricEventIsland", "Auto Find Prehistoric Island" },
	{ "AutoRelicEvent",                 "Auto Relic Events" },
	{ "AutoCollectAzureEmber",          "Auto Collect Blaze Ember" },
	{ "AutoCollectEgg",                 "Auto Collect Dragon Eggs" },
	{ "AutoCollectBone",                "Auto Collect Dragon Bones" },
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
local Bone = General:AddSection("Left", "Bones")
list(Bone, {
	{ "AutoFarmBone",   "Auto Farm Bone" },
	{ "AutoRandomBone", "Enabled Random Bone Surprise" },
})
local Fighting = General:AddSection("Left", "Fighting Styles")
list(Fighting, {
	{ "AutoSuperhuman",    "Auto Superhuman" },
	{ "AutoDeathStep",     "Auto Death Step" },
	{ "AutoSharkmanKarate","Auto Sharkman Karate" },
	{ "AutoElectricClaw",  "Auto Electric Claw" },
})
local Bottle = General:AddSection("Left", "Bottle / Boss")
list(Bottle, {
	{ "BreakTheBottle",           "Break the Bottle" },
	{ "SummonBoss",               "Summon Boss" },
	{ "UseSkullGuitarForBottles", "Use Skull Guitar for Bottles" },
})

local Aura = General:AddSection("Right", "Aura Functions")
list(Aura, {
	{ "KillAura", "Kill Aura" },
	{ "MobAura",  "Mob Aura" },
})
local Stats = General:AddSection("Right", "Stats")
list(Stats, { { "AutoStats", "Auto Stats", true } })
local Skills = General:AddSection("Right", "Skills Settings")
Skills:AddDropdown("SelectSkills", "Select Skills", { "Z,X,C", "Z,X", "Z" }, "Z,X,C")
Skills:AddSlider("SkillZ", "Skill Z", 0, 10, 3)
Skills:AddSlider("SkillX", "Skill X", 0, 10, 3)
Skills:AddSlider("SkillC", "Skill C", 0, 10, 3)
local Misc1 = General:AddSection("Right", "Settings")
Misc1:AddSlider("TweenSpeed", "Tween Speed", 100, 400, 300)
list(Misc1, {
	{ "AutoUseBuso", "Auto Buso Haki", true },
	{ "AutoUseKen",  "Auto Observation Haki", true },
	{ "BringMob",    "Bring Mob", true },
	{ "DoubleAttack","Double Attack", true },
})

---------------------------------------------------------------- TAB: Farm
local Farm = Window:AddTab("Farm")
local FLeft = Farm:AddSection("Left", "Farm")
list(FLeft, {
	{ "AutoFarmBoss",      "Auto Farm Boss" },
	{ "AutoFarmChest",     "Auto Farm Chest" },
	{ "AutoFarmMaterials", "Auto Farm Materials" },
	{ "AutoFarmSeaEvent",  "Auto Farm Sea Event" },
	{ "AutoFarmKen",       "Auto Farm Ken" },
})
local FRight = Farm:AddSection("Right", "Events")
list(FRight, {
	{ "AutoFindMirageIsland",  "Auto Find Mirage Island" },
	{ "AutoFindKitsuneIsland", "Auto Find Kitsune Island" },
	{ "AutoFindLeviathanGate", "Auto Find Leviathan Gate" },
	{ "AutoRepairBoat",        "Auto Repair Boat", true },
})
FRight:AddSlider("BoatRepairHealth", "Boat Repair Health (%)", 0, 100, 50)

---------------------------------------------------------------- TAB: Items
local Items = Window:AddTab("Items")
local ILeft = Items:AddSection("Left", "Accessories / Swords")
list(ILeft, {
	{ "AutoSaber",  "Auto Saber" },
	{ "AutoYama",   "Auto Yama" },
	{ "AutoTushita","Auto Tushita" },
	{ "AutoCDK",    "Auto CDK" },
	{ "AutoGodhuman","Auto Godhuman" },
})
local IRight = Items:AddSection("Right", "Fruits")
list(IRight, {
	{ "AutoRandomFruit", "Auto Random Fruit" },
	{ "AutoStoreFruit",  "Auto Store Fruit" },
	{ "AutoFindFruit",   "Auto Find Fruit" },
})
local Epic = Items:AddSection("Right", "Skull Guitar / Epic Bosses")
list(Epic, {
	{ "AttackBySoulGuitar", "Auto Skull Guitar" },
	{ "AutoAwakenedBosses", "Auto Awakened Bosses" },
})

---------------------------------------------------------------- TAB: Combat
local Combat = Window:AddTab("Combat")
local CLeft = Combat:AddSection("Left", "Combat")
list(CLeft, {
	{ "AutoKillPlayerV4", "Auto Kill Player" },
	{ "AutoTurnOnPvP",    "Auto Turn On PvP" },
})
CLeft:AddSlider("KillAt", "Kill At (%)", 0, 100, 25)
local CRight = Combat:AddSection("Right", "Teleport")
CRight:AddDropdown("SelectIsland", "Select Island", { "N/A", "Starter", "Middle Town" }, "N/A")
CRight:AddButton("Teleport To Island", function() print("Teleport To Island") end)

---------------------------------------------------------------- TAB: Visuals
local Visuals = Window:AddTab("Visuals")
local VLeft = Visuals:AddSection("Left", "ESP")
list(VLeft, {
	{ "ESP_Players",    "ESP Players" },
	{ "ESP_Island",     "ESP Island" },
	{ "ESP_DevilFruit", "ESP Devil Fruit", true },
	{ "ESP_Berry",      "ESP Berry" },
})
local VRight = Visuals:AddSection("Right", "Screen")
list(VRight, {
	{ "FPSBoost",   "FPS Boost", true },
	{ "BlackScreen","Black Screen" },
	{ "FullBright", "Full Bright" },
})

---------------------------------------------------------------- TAB: Miscellaneous
local Misc = Window:AddTab("Miscellaneous")
local MLeft = Misc:AddSection("Left", "Chat")
MLeft:AddButton("Hide / Show Chat", function() print("toggle chat") end)
local MRight = Misc:AddSection("Right", "Server")
MRight:AddButton("Rejoin Server", function() print("rejoin") end)
MRight:AddButton("Server Hop", function() print("hop") end)
MRight:AddButton("Copy Job Id", function() print("jobid") end)

---------------------------------------------------------------- TAB: Webhook
local Webhook = Window:AddTab("Webhook")
local WLeft = Webhook:AddSection("Left", "Webhook")
list(WLeft, {
	{ "AutoFindFruitWebhook",   "Webhook When Find Fruit" },
	{ "AutoRandomFruitWebhook", "Webhook Random Fruit" },
})

---------------------------------------------------------------- TAB: Config
local Cfg = Window:AddTab("Config")
local CS = Cfg:AddSection("Left", "Config")
CS:AddButton("Save Config", function() Library:SaveConfig("MaruStyle") end)
CS:AddButton("Load Config", function() Library:LoadConfig("MaruStyle") end)

return Library
