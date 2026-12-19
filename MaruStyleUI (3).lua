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


local TAB_ICONS = {
	["Trang Chủ"]="🏠", ["Cài Đặt Farm"]="⚙️", ["Farm"]="🌾", ["Boss"]="☠️",
	["Vật Phẩm"]="🎒", ["Sự Kiện Biển"]="🌊", ["Leviathan"]="🐉", ["Thuyền"]="⛵",
	["Đảo Tiền Sử"]="🌋", ["Trái & Raid"]="🍎", ["Chủng Tộc"]="🧬", ["Shop"]="🛒",
	["Server"]="🌐", ["LocalPlayer"]="👤", ["Hiển Thị"]="👁", ["Config"]="💾",
}
local SEC_ICONS = {
	["Thống Kê Máy Chủ"]="📊", ["Trạng Thái"]="📌", ["Cài Đặt Vũ Khí"]="⚔️",
	["Tùy Chọn Farm Gom Quái"]="👾", ["Cài Đặt Khoảng Cách Kỹ Năng"]="📏",
	["Cài Đặt Nhân Vật"]="🧍", ["Cài Đặt Kỹ Năng Tộc"]="🧬", ["Tốc Độ Bay"]="🕊",
	["Cài Đặt Kỹ Năng"]="✨", ["Auto Farm Level"]="⭐", ["Farm Bone"]="🦴",
	["Nhiệm Vụ Bí Mật"]="🗝", ["Độ Thành Thạo"]="📈", ["Nguyên Liệu"]="🧱",
	["Chuyển Biển / Sự Kiện Game"]="🗺", ["Nhiệm Vụ Dragon"]="🐲", ["Sharkman Master"]="🦈",
	["Berry"]="🫐", ["Chế Tạo Màu Haki"]="🎨", ["Farm Rương"]="📦", ["Farm Ken Haki"]="👁",
	["Boss Rip Indra"]="👑", ["Raid Law"]="🩺", ["Boss Soul Reaper"]="💀", ["Boss Dough King"]="🍰",
	["Boss Darkbeard"]="🏴‍☠️", ["Tự Đánh Boss"]="🎯", ["Đổi / Mua"]="🛍", ["Lấy Vật Phẩm"]="🗡",
	["Vật Phẩm Khác"]="🧰", ["Nâng Cấp Vũ Khí"]="🔨", ["Farm Sự Kiện Biển"]="🌊",
	["Vũ Khí Sự Kiện Biển"]="🔫", ["Thuyền / Né Skill"]="🛡", ["Cùng Bạn Bè"]="🤝",
	["Sửa Thuyền"]="🔧", ["Mirage"]="🏝", ["Sự Kiện Kitsune"]="🦊", ["Sự Kiện Leviathan"]="🐉",
	["Tìm Leviathan"]="🔍", ["Đánh Nhiều Đốt"]="💥", ["Đánh Leviathan"]="⚔️", ["Bắn Tim Leviathan"]="❤️",
	["Frozen Dimension"]="❄️", ["Lái Thuyền"]="⛵", ["Thuyền Bay / Bảo Vệ"]="🚀",
	["Vũ Khí / Phương Pháp"]="⚔️", ["Farm Núi Lửa"]="🌋", ["Sự Kiện Đảo Tiền Sử"]="🦖",
	["Hoàn Thành Núi Lửa"]="✅", ["Trái Ác Quỷ"]="🍎", ["Raid"]="🌀", ["Draco"]="🐲",
	["Tộc V2 / V3"]="🧬", ["Tộc V4"]="⚡", ["Thử Nghiệm"]="🧪", ["Abilities Shop"]="🛒", ["Võ"]="🥋",
	["Tham Gia"]="🔗", ["Đổi Máy Chủ"]="🔄", ["Người Chơi"]="👤", ["Thống Kê"]="📊", ["Dịch Chuyển"]="📍",
	["ESP"]="👁", ["Màn Hình"]="🖥", ["Config"]="💾", ["Webhook"]="🔔",
}

local Library = { Flags = {}, _setters = {}, Info = {} }
function Library:SetInfo(key, value)
	if self.Info[key] then self.Info[key](value) end
end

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
		Size = UDim2.fromOffset(580, 340), Position = UDim2.new(0.5, -290, 0.5, -170),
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
	local groupOrder = { "main" }
	logoBtn.MouseButton1Click:Connect(function()
		if #groupOrder < 2 then return end
		local idx = table.find(groupOrder, group) or 1
		showGroup(groupOrder[idx % #groupOrder + 1])
	end)

	-- group: "main" (trang 1) hoặc "p2","p3",... (bấm logo để chuyển trang tab)
	function Window:AddTab(name, g)
		g = g or "main"
		if not table.find(groupOrder, g) then table.insert(groupOrder, g) end
		local btn = new("TextButton", {
			Size = UDim2.new(0.25, -5, 1, 0), BackgroundColor3 = THEME.TabOff, AutoButtonColor = false,
			Text = (TAB_ICONS[name] and (TAB_ICONS[name] .. " ") or "") .. name, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.Text,
			Visible = (g == group), TextTruncate = Enum.TextTruncate.AtEnd,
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
				Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
				Text = SEC_ICONS[text] and (SEC_ICONS[text] .. "  " .. text .. "  " .. SEC_ICONS[text]) or text,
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


			-- dòng thông tin: nhãn trái, giá trị phải (Trang Chủ)
			function S:AddInfo(flag, text, value)
				local r = row(26)
				new("TextLabel", {
					Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
					Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
				local v = new("TextLabel", {
					Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1,
					Text = tostring(value), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.Text,
					TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
				Library.Info[flag] = function(val) v.Text = tostring(val) end
				return v
			end

			-- ghi chú nhỏ, tự xuống dòng
			function S:AddNote(text)
				return new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
					Text = text, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.SubText,
					TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(col),
				}, new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1, LayoutOrder = nextOrder(col) }, col))
			end

			-- ô nhập chữ
			function S:AddInput(flag, text, placeholder)
				local r = row(30); rowLabel(r, text, 130)
				local box = new("TextBox", {
					Size = UDim2.new(0, 124, 0, 22), Position = UDim2.new(1, -132, 0.5, -11),
					BackgroundColor3 = THEME.Bg, Text = "", PlaceholderText = placeholder or "",
					PlaceholderColor3 = THEME.SubText, TextColor3 = THEME.Text, Font = Enum.Font.Gotham,
					TextSize = 11, ClearTextOnFocus = false,
				}, r)
				corner(box, 4); stroke(box)
				local function set(v) box.Text = tostring(v or ""); Library.Flags[flag] = box.Text end
				box:GetPropertyChangedSignal("Text"):Connect(function() Library.Flags[flag] = box.Text end)
				Library._setters[flag] = set
				Library.Flags[flag] = ""
			end

			return S
		end

		return Tab
	end

	return Window
end

---------------------------------------------------------------- MENU
-- Gắn chức năng của bạn:  Handlers.AutoFarmLevel = function(v) ... end
-- Cập nhật Trang Chủ:      Library:SetInfo("RaceTier", "V4")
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
local function D(sec, flag, text, options, default)
	sec:AddDropdown(flag, text, options, default, function(v)
		local h = Handlers[flag]
		if h then h(v) end
	end)
end
local function S(sec, flag, text, min, max, default)
	sec:AddSlider(flag, text, min, max, default, function(v)
		local h = Handlers[flag]
		if h then h(v) end
	end)
end
local function B(sec, text, flag)
	sec:AddButton(text, function()
		local h = Handlers[flag or text]
		if h then h() else print(text) end
	end)
end

local function fmtTime(s)
	s = math.floor(s)
	return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
end

local WEAPONS = { "Võ", "Kiếm", "Súng", "Trái" }

---------------------------------------------------------------- TRANG 1
local Home = Window:AddTab("Trang Chủ")
local H1 = Home:AddSection("Left", "Thống Kê Máy Chủ")
H1:AddInfo("PlaceId",     "Place Id",        tostring(game.PlaceId))
H1:AddInfo("SessionTime", "Thời Gian Phiên", "00:00:00")
H1:AddInfo("ServerAge",   "Tuổi Máy Chủ",    "00:00:00")
local H2 = Home:AddSection("Right", "Trạng Thái")
H2:AddInfo("EliteProgress",     "Elite Progress",     "N/A")
H2:AddInfo("KenLevel",          "Ken Level",          "N/A")
H2:AddInfo("CakePrince",        "Cake Prince",        "N/A")
H2:AddInfo("MysticIsland",      "Mystic Island",      "N/A")
H2:AddInfo("MoonStatus",        "Moon Status",        "N/A")
H2:AddInfo("PrehistoricIsland", "Prehistoric Island", "N/A")
H2:AddInfo("SpyStatus",         "Spy Status",         "N/A")
H2:AddInfo("AwakenedBosses",    "Awakened Bosses",    "N/A")
H2:AddInfo("RaceTier",          "Race Tier",          "N/A")
do
	local t0 = os.clock()
	task.spawn(function()
		while true do
			Library:SetInfo("SessionTime", fmtTime(os.clock() - t0))
			Library:SetInfo("ServerAge", fmtTime(workspace.DistributedGameTime))
			task.wait(1)
		end
	end)
end

---------------------------------------------------------------- Cài Đặt Farm
local SFarm = Window:AddTab("Cài Đặt Farm")

local W1 = SFarm:AddSection("Left", "Cài Đặt Vũ Khí")
D(W1, "SelectWeapon", "Chọn Vũ Khí", WEAPONS, "Võ")
local W2 = SFarm:AddSection("Left", "Tùy Chọn Farm Gom Quái")
list(W2, {
	{ "BringMob",           "Gom Quái", true },
	{ "AttackM1Fruits",     "Dùng Trái Ác Quỷ Đánh M1", true },
	{ "DoubleAttack",       "Double Attack", true },
	{ "AttackByDragonStorm","Dùng Súng Dragonstorm Đánh" },
	{ "AttackBySoulGuitar", "Dùng Soul Guitar Bắn" },
	{ "AllowAttackPlayers", "Cho Phép Đánh Người Chơi", true },
})
local W3 = SFarm:AddSection("Left", "Cài Đặt Khoảng Cách Kỹ Năng")
S(W3, "Distance_X", "Khoảng cách X", -200, 200, -100)
S(W3, "Distance_Y", "Khoảng cách Y", -200, 200, 15)
S(W3, "Distance_Z", "Khoảng cách Z", -200, 200, 0)

local C1 = SFarm:AddSection("Right", "Cài Đặt Nhân Vật")
list(C1, {
	{ "AutoUseBuso", "Tự Động Sử Dụng Buso", true },
	{ "AutoUseKen",  "Tự Động Sử Dụng Ken", true },
})
local C2 = SFarm:AddSection("Right", "Cài Đặt Kỹ Năng Tộc")
list(C2, {
	{ "AutoTurnOnRaceV3", "Tự Động Bật Tộc V3" },
	{ "AutoTurnOnRaceV4", "Tự Động Bật Tộc V4", true },
})
local C3 = SFarm:AddSection("Right", "Tốc Độ Bay")
list(C3, { { "AutoFlySpeed", "Tự Tính Tốc Độ Bay" } })
S(C3, "FlySpeed", "Tốc Độ Bay", 50, 500, 300)
local C4 = SFarm:AddSection("Right", "Cài Đặt Kỹ Năng")
D(C4, "SelectSkills", "Chọn Kỹ Năng", { "Z,X,C,V", "Z,X,C", "Z,X", "Z" }, "Z,X,C")
list(C4, { { "HoldingSkill", "Giữ Kỹ Năng" } })
S(C4, "Hold_Z", "Giữ Z (giây)", 0, 10, 0)
S(C4, "Hold_X", "Giữ X (giây)", 0, 10, 0)
S(C4, "Hold_C", "Giữ C (giây)", 0, 10, 0)
S(C4, "Hold_V", "Giữ V (giây)", 0, 10, 0)

---------------------------------------------------------------- Farm
local Farm = Window:AddTab("Farm")

local F1 = Farm:AddSection("Left", "Auto Farm Level")
list(F1, {
	{ "AutoFarmLevel",  "Auto Farm Level" },
	{ "AcceptQuestNpc", "Nhận Nhiệm Vụ Tại NPC", true },
})
local F2 = Farm:AddSection("Left", "Farm Bone")
list(F2, {
	{ "AutoFarmBone",   "Farm Bone" },
	{ "FarmQuestBone",  "Nhận Nhiệm Vụ Tại NPC" },
})
local F3 = Farm:AddSection("Left", "Nhiệm Vụ Bí Mật")
list(F3, {
	{ "AutoSecretQuests",       "Tự làm nhiệm vụ bí mật" },
	{ "AutoSecretQuestsSingle", "Tự làm nhiệm vụ bí mật (lẻ)" },
	{ "HopSecretQuestSingle",   "Đổi máy chủ làm quest lẻ" },
	{ "AutoSecretQuestsBoss",   "Tự làm nhiệm vụ bí mật (boss)" },
	{ "AutoSecretBossFight",    "Đánh boss bí mật" },
	{ "HopSecretQuestBoss",     "Đổi máy chủ làm quest boss" },
	{ "AutoEatFruit",           "Tự ăn Trái" },
})
F3:AddInfo("QuestProgress", "Tiến độ nhiệm vụ", "N/A")

local F4 = Farm:AddSection("Right", "Độ Thành Thạo")
D(F4, "SelectMasteryMethod", "Select Method", { "Trái", "Súng", "Võ", "Kiếm" }, "Trái")
S(F4, "Kill_At", "Kill At (%)", 0, 100, 25)
list(F4, {
	{ "AutoFarmMasteryGun",       "Auto Farm Gun Mastery" },
	{ "AutoFarmMasteryFruit",     "Auto Farm Fruit Mastery" },
	{ "AutoFarm600MasteryMelee",  "Tự farm 600 thông thạo võ" },
	{ "AutoFarmInventoryMastery", "Tự farm 600 thông thạo kiếm trong kho" },
})
local F5 = Farm:AddSection("Right", "Nguyên Liệu")
D(F5, "SelectMaterial", "Chọn Nguyên Liệu", { "N/A", "Scrap Metal", "Leather", "Angel Wings", "Magma Ore", "Fish Tail" }, "N/A")
list(F5, { { "AutoFarmMaterials", "Tự Động Farm Nguyên Liệu" } })

local F6 = Farm:AddSection("Left", "Chuyển Biển / Sự Kiện Game")
list(F6, {
	{ "AutoSea2",       "Tự sang Biển 2" },
	{ "AutoSea3",       "Tự sang Biển 3" },
	{ "AutoFarmFactory","Tự làm Factory" },
	{ "AutoPirateRaid", "Tự làm Pirate Raid" },
})
local F7 = Farm:AddSection("Left", "Nhiệm Vụ Dragon")
list(F7, {
	{ "AutoDojoQuest",    "Tự làm nhiệm vụ Dojo Trainer" },
	{ "AutoDragonHunter", "Tự làm nhiệm vụ Dragon Hunter" },
})
local F8 = Farm:AddSection("Left", "Sharkman Master")
list(F8, { { "AutoSharkmanMaster", "Tự lấy Sharkman Master" } })

local F9 = Farm:AddSection("Right", "Berry")
list(F9, {
	{ "AutoFarmBerry", "Tự nhặt Berry" },
	{ "HopFarmBerry",  "Đổi máy chủ tìm Berry" },
})
local F10 = Farm:AddSection("Right", "Chế Tạo Màu Haki")
D(F10, "SelectHakiSkin", "Select Haki Skin to Craft", { "N/A" }, "N/A")
B(F10, "Làm mới danh sách màu Haki", "RefreshHakiColors")
list(F10, {
	{ "CraftAllHaki",      "Chế tạo mọi màu Haki" },
})
F10:AddNote("Chế tạo mọi màu Haki đủ nguyên liệu, bỏ qua mục đã chọn.")
B(F10, "Bắt đầu chế tạo màu Haki", "StartCraftHaki")
list(F10, { { "CollectBerryForHaki", "Nhặt Berry cho màu Haki" } })
F10:AddNote("Hết Berry thì đổi máy chủ, rồi chế tạo tại Barista.")

local F11 = Farm:AddSection("Left", "Farm Rương")
S(F11, "ChestBeforeHop", "Số rương nhặt trước khi đổi máy chủ", 1, 100, 30)
list(F11, {
	{ "HopFarmChest",    "Tự nhặt rương và đổi máy chủ" },
	{ "AllowFastTeleport","Dùng phương pháp dịch chuyển (rủi ro)", true },
	{ "AutoFarmChest",   "Tự nhặt rương" },
})
local F12 = Farm:AddSection("Right", "Farm Ken Haki")
list(F12, {
	{ "AutoFarmKen",     "Farm Ken Haki" },
	{ "AutoKenV2Quest",  "Tự nâng Ken Haki V2" },
	{ "HopFarmKen",      "Farm Ken Haki (đổi máy chủ)" },
})
S(F12, "KenHopDelay", "Chờ đổi máy chủ (giây)", 0, 60, 5)

---------------------------------------------------------------- Boss
local Boss = Window:AddTab("Boss")

local B1 = Boss:AddSection("Left", "Boss Rip Indra")
list(B1, {
	{ "AutoEliteHunter",  "Tự săn Elite Hunter" },
	{ "HopFarmElite",     "Đổi máy chủ săn Elite Hunter" },
	{ "HopChaliceSafe",   "Đổi MC nếu có God's Chalice, về vùng an toàn" },
	{ "AutoTouchPlate",   "Tự chạm bảng màu Haki" },
	{ "AutoSummonRipIndra","Tự triệu hồi Rip Indra" },
	{ "AutoRipIndra",     "Đánh Rip Indra" },
})
B(B1, "Hop Server Near 4h (Sea 3)", "HopNear4hSea3")
local B2 = Boss:AddSection("Left", "Raid Law")
list(B2, {
	{ "BuyChipLawBoss",  "Tự mua chip" },
	{ "AutoFarmLawBoss", "Đánh Law" },
})
local B3 = Boss:AddSection("Left", "Boss Soul Reaper")
list(B3, {
	{ "AutoFarmSoulReaper", "Đánh Soul Reaper" },
	{ "SummonSoulReaper",   "Triệu hồi Soul Reaper" },
})

local B4 = Boss:AddSection("Right", "Boss Dough King")
list(B4, {
	{ "AutoFarmCakePrince", "Đánh Dough King" },
	{ "SummonDoughKing",    "Triệu hồi Dough King" },
	{ "HopFindDoughKing",   "Đổi máy chủ tìm Dough King" },
})
local B5 = Boss:AddSection("Right", "Boss Darkbeard")
list(B5, {
	{ "AutoFarmDarkbeard", "Đánh Darkbeard" },
	{ "SummonDarkbeard",   "Triệu hồi Darkbeard" },
	{ "HopFarmDarkbeard",  "Đổi máy chủ tìm Darkbeard" },
})
B(B5, "Hop Server Near 4h (Sea 2)", "HopNear4hSea2")
local B6 = Boss:AddSection("Right", "Tự Đánh Boss")
D(B6, "SelectBoss", "Select Boss", { "N/A" }, "N/A")
B(B6, "Làm mới danh sách boss", "RefreshBoss")
list(B6, {
	{ "AutoFarmBoss",        "Đánh boss" },
	{ "KillAllBosses",       "Đánh mọi boss" },
	{ "AutoAcceptBossQuest", "Nhận nhiệm vụ boss" },
	{ "HopFindBoss",         "Đổi máy chủ tìm boss" },
})

---------------------------------------------------------------- TRANG 2
local Items = Window:AddTab("Vật Phẩm", "p2")

local I1 = Items:AddSection("Left", "Đổi / Mua")
list(I1, {
	{ "AutoTradeBone",          "Tự đổi xương" },
	{ "AutoBuyLegendarySwrod",  "Tự mua kiếm huyền thoại" },
	{ "AutoBuyHakiColor",       "Tự mua màu Haki" },
	{ "HopLegendaryHaki",       "Đổi MC (màu Haki / kiếm huyền thoại)" },
})
local I2 = Items:AddSection("Left", "Lấy Vật Phẩm")
list(I2, {
	{ "AutoRainbowHaki",  "Tự lấy Rainbow Haki" },
	{ "AutoSoulGuitar",   "Tự lấy Soul Guitar" },
})
D(I2, "HopCDKMethod", "Select Method Hop CDK", { "Hop Server", "Không Hop" }, "Hop Server")
list(I2, {
	{ "AutoCDK",     "Tự lấy CDK" },
	{ "AutoYama",    "Tự lấy Yama" },
	{ "AutoTushita", "Tự lấy Tushita" },
	{ "AutoTTK",     "Tự lấy TTK" },
	{ "AutoSaber",   "Tự lấy Saber" },
})
local I3 = Items:AddSection("Right", "Vật Phẩm Khác")
list(I3, {
	{ "AutoCraftSharkAnchor", "Tự chế tạo Shark Anchor" },
	{ "AutoYoruMini",         "Tự lấy Yoru Mini" },
})
I3:AddNote("Cần đủ 3 màu Haki huyền thoại. Script sẽ nhặt rương, săn Elite Hunter tìm Chalice, rồi triệu hồi và đánh Rip Indra.")
local I4 = Items:AddSection("Right", "Nâng Cấp Vũ Khí")
list(I4, {
	{ "AutoUpgradeSwordInventory", "Tự nâng cấp kiếm trong kho" },
	{ "AutoUpgradeGunInventory",   "Tự nâng cấp súng trong kho" },
})

---------------------------------------------------------------- Sự Kiện Biển
local Sea = Window:AddTab("Sự Kiện Biển", "p2")

local S1 = Sea:AddSection("Left", "Farm Sự Kiện Biển")
list(S1, { { "AutoFarmSeaEvent", "Tự Động Farm Sự Kiện Biển" } })
D(S1, "SelectZone",     "Chọn Khu Vực", { "Zone 1", "Zone 2", "Zone 3", "Zone 4", "Zone 5", "Zone 6" }, "Zone 1")
D(S1, "SelectSeaEvent", "Chọn Quái", { "Sea Beast", "Terrorshark", "Piranha", "Fish Crew", "Ghost Ship" }, "Sea Beast")
local S2 = Sea:AddSection("Left", "Vũ Khí Sự Kiện Biển")
list(S2, { { "SeaUseDragonStorm", "Dùng Dragonstorm cho sự kiện biển" } })
S2:AddNote("Chỉ farm thuyền, cá và Terrorshark.")
list(S2, { { "SeaUseSkullGuitar", "Dùng M1 Skull Guitar cho sự kiện biển" } })
S2:AddNote("Chỉ farm thuyền và Sea Beast.")
list(S2, { { "AutoSwapDragonSkull", "Tự đổi Dragonstorm và Skull Guitar" } })
S2:AddNote("Dùng Dragonstorm đánh thuyền, cá và Terrorshark; dùng Skull Guitar đánh Sea Beast.")
list(S2, { { "SwapDragonOnBoat", "Tự đổi sang Dragonstorm khi đánh thuyền" },
           { "SeaUseM1Fruit",    "Dùng M1 Trái cho sự kiện biển", true } })
local S3 = Sea:AddSection("Left", "Thuyền / Né Skill")
list(S3, { { "AutoResetBuyBoat", "Hồi sinh nhân vật để mua thuyền" } })
S3:AddNote("Nếu xuất hiện ở Tiki, nhân vật sẽ hồi sinh để mua thuyền.")
list(S3, {
	{ "EscapeTerrorShark", "Tự né kỹ năng Terrorshark" },
	{ "EscapeSeaBeast",    "Tự né kỹ năng Sea Beast", true },
	{ "EscapeKameha",      "Chỉ né Kameha và Waterbeam" },
	{ "EscapeRoughSea",    "Chuyển thuyền sang vị trí khác khi biển động", true },
	{ "TweenUntilSeaEvent","Cho thuyền bay đến khi gặp sự kiện biển" },
	{ "StopBoatToFight",   "Gặp sự kiện biển sẽ dừng thuyền để đánh" },
})
S(S3, "ReturnDistanceKm", "Quay về khi đi quá (km)", 1, 50, 10)

local S4 = Sea:AddSection("Right", "Cùng Bạn Bè")
D(S4, "SelectFriend", "Select Friend", { "N/A" }, "N/A")
B(S4, "Làm mới danh sách bạn", "RefreshFriends")
list(S4, { { "AutoSeaWithFriend", "Làm sự kiện biển cùng bạn" } })
local S5 = Sea:AddSection("Right", "Sửa Thuyền")
list(S5, {
	{ "AutoRepairBoat", "Tự sửa thuyền", true },
})
S(S5, "BoatRepairHealth", "Sửa thuyền khi máu dưới (%)", 0, 100, 50)
list(S5, { { "AutoShipwright", "Tự lấy Shipwright" } })
local S6 = Sea:AddSection("Right", "Mirage")
list(S6, {
	{ "AutoFindMirageIsland", "Tự tìm Mirage" },
})
local S7 = Sea:AddSection("Right", "Sự Kiện Kitsune")
list(S7, {
	{ "TeleportKitsuneIsland", "Đến Đảo Kitsune" },
	{ "HopKitsune",            "Đổi MC (đêm tới / gần trăng tròn > 2 phút)" },
	{ "AutoFindKitsuneIsland", "Tự tạo Đảo Kitsune" },
	{ "AutoSummonSoulEmber",   "Tự triệu hồi Soul Ember" },
	{ "AutoCollectAzureEmber", "Tự nhặt Soul Ember" },
})
S(S7, "AzureEmberCount", "Số Azure Ember", 1, 50, 10)
list(S7, { { "AutoTradeAzureEmber", "Tự đổi Azure Ember" } })

---------------------------------------------------------------- Leviathan
local Levi = Window:AddTab("Leviathan", "p2")

local L1 = Levi:AddSection("Left", "Sự Kiện Leviathan")
B(L1, "Mua tin từ Spy", "BuySpy")
B(L1, "Đưa thuyền đến vị trí hiện tại", "TeleportBoatHere")
list(L1, {
	{ "AutoTradeSpy",     "Tự mua tin từ Spy" },
	{ "AutoBuyBeastBoat", "Tự mua thuyền Beast Hunter" },
})
local L2 = Levi:AddSection("Left", "Tìm Leviathan")
D(L2, "SelectOwnerBoatFind", "Select Owner Boat Find Leviathan", { "N/A" }, "N/A")
B(L2, "Làm mới danh sách người chơi", "RefreshPlayersFind")
list(L2, {
	{ "MultiFindLeviathan",    "Tìm Leviathan nhiều tài khoản" },
	{ "AutoFindLeviathanGate", "Tự tìm Leviathan" },
	{ "AutoDestroyRock",       "Phá đá" },
	{ "AutoOpenLeviathanGate", "Tự khởi động Leviathan" },
	{ "AutoDestroyIDK",        "Tự phá IDK" },
})
local L3 = Levi:AddSection("Left", "Đánh Nhiều Đốt")
list(L3, { { "LeviathanSegmentDamage", "Đánh nhiều đốt Leviathan" } })
L3:AddNote("Hãy bật số sát thương để tính sát thương lên từng đốt. Hãy bật đánh nhiều đốt trước.")
S(L3, "LeviathanDamagePerSegment", "Mức sát thương nhiều đốt", 0, 100000, 30000)

local L4 = Levi:AddSection("Right", "Đánh Leviathan")
list(L4, {
	{ "AutoKillLeviathan", "Tự đánh Leviathan" },
	{ "LeviUseM1Fruit",    "Dùng M1 Trái đánh Leviathan" },
	{ "LeviUseDragonStorm","Dùng Dragonstorm đánh Leviathan" },
	{ "LeviUseSkullGuitar","Dùng M1 Skull Guitar đánh Leviathan" },
})
local L5 = Levi:AddSection("Right", "Bắn Tim Leviathan")
D(L5, "SelectOwnerBoatHeart", "Select Owner Boat Beast Hunter Shoot Heart", { "N/A" }, "N/A")
B(L5, "Làm mới danh sách người chơi", "RefreshPlayersHeart")
list(L5, {
	{ "UseOwnBeastHunter",      "Dùng thuyền Beast Hunter của bạn" },
	{ "AutoShootLeviathanHeart","Tự bắn tim Leviathan" },
})
local L6 = Levi:AddSection("Right", "Frozen Dimension")
list(L6, {
	{ "TeleportFrozenDimension", "Đến Frozen Dimension" },
	{ "TweenBoatFrozen",         "Cho thuyền bay đến Frozen Dimension" },
})

---------------------------------------------------------------- Thuyền
local Boat = Window:AddTab("Thuyền", "p2")
local BT1 = Boat:AddSection("Left", "Lái Thuyền")
list(BT1, {
	{ "AutoSpeedBoat",  "Tốc độ thuyền tự lái" },
	{ "DriveBoatTiki",  "Lái thuyền đến Tiki" },
	{ "DriveBoatHydra", "Lái thuyền đến Hydra" },
	{ "ChangeBoatSpeed","Đổi tốc độ thuyền" },
})
S(BT1, "AutoSpeedBoatValue", "Tốc độ thuyền tự lái", 50, 500, 300)
S(BT1, "BoatSpeed",          "Tốc độ thuyền",        50, 500, 200)
S(BT1, "BoatTurnSpeed",      "Tốc độ xoay thuyền",   1, 100, 20)
local BT2 = Boat:AddSection("Right", "Thuyền Bay / Bảo Vệ")
list(BT2, {
	{ "FlyBoat",       "Thuyền bay" },
	{ "KeepAltitude",  "Giữ độ cao" },
	{ "BoatProtect",   "Bảo vệ thuyền" },
	{ "FastTweenBoat", "Thuyền bay nhanh (rủi ro)" },
})
S(BT2, "FlyBoatSpeed",       "Tốc độ thuyền bay", 50, 500, 245)
S(BT2, "FlyBoatHeight",      "Độ cao bay",        10, 300, 100)
S(BT2, "BoatProtectHeight",  "Độ cao bảo vệ thuyền", 10, 400, 300)
S(BT2, "FastTweenBoatSpeed", "Tốc độ thuyền bay nhanh", 50, 500, 300)

---------------------------------------------------------------- TRANG 3
local Pre = Window:AddTab("Đảo Tiền Sử", "p3")
local P1 = Pre:AddSection("Left", "Vũ Khí / Phương Pháp")
D(P1, "SelectWeaponKillGolem", "Select Weapon Kill Golem", WEAPONS, "Võ")
D(P1, "SelectWeaponFixLava",   "Select Weapons Fix Lava", WEAPONS, "Võ")
D(P1, "SelectMethodKillGolem", "Select Method Kill Golem", { "Đánh thường", "Instant Kill" }, "Đánh thường")
list(P1, { { "InstantKillRelicGolem", "Giết Golem tức thì" } })
local P2 = Pre:AddSection("Left", "Farm Núi Lửa")
list(P2, {
	{ "AutoCraftVolcanicMagnet", "Tự chế tạo Volcanic Magnet" },
	{ "AutoCollectBone",         "Tự nhặt xương" },
	{ "AutoCollectEgg",          "Tự nhặt trứng" },
})
local P3 = Pre:AddSection("Right", "Sự Kiện Đảo Tiền Sử")
list(P3, {
	{ "AutoFindPrehistoricEventIsland", "Tự tìm Đảo Tiền Sử" },
	{ "AutoRelicEvent",                 "Tự làm sự kiện Đảo Tiền Sử" },
	{ "AutoFullyPrehistoric",           "Tự mở sự kiện, đánh Golem, sửa núi lửa" },
})
local P4 = Pre:AddSection("Right", "Hoàn Thành Núi Lửa")
list(P4, {
	{ "SkipCraftMagnet",  "Bỏ chế tạo Volcanic Magnet (đã đủ)" },
	{ "SkipCollectBone",  "Bỏ nhặt xương (đã đủ)" },
	{ "FinishPrehistoric","Hoàn thành sự kiện Đảo Tiền Sử" },
})

local FRd = Window:AddTab("Trái & Raid", "p3")
local R1 = FRd:AddSection("Left", "Trái Ác Quỷ")
list(R1, {
	{ "AutoRandomFruit",  "Trái ác quỷ ngẫu nhiên" },
	{ "AutoStoreFruit",   "Cửa hàng trái cây tự động" },
	{ "AutoCloseGachaUI", "Tự động đóng giao diện Gacha" },
	{ "AutoAwakeFruit",   "Tự động đánh thức trái cây" },
})
local R2 = FRd:AddSection("Right", "Raid")
D(R2, "SelectRaid", "Select Raid", { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand" }, "Flame")
list(R2, {
	{ "BuyFruitLowBeli",   "Nhận trái cây trong kho ở mức thấp Beli" },
	{ "AutoStartRaid",     "Tự động đột kích" },
	{ "InstantKillRaid45", "Instant Kill Đảo 4-5 Đột kích" },
})

local RaceT = Window:AddTab("Chủng Tộc", "p3")
local RC1 = RaceT:AddSection("Left", "Draco")
list(RC1, {
	{ "AutoTrainDracoV2V3",   "Tự nâng cấp tộc V2-V3 Draco" },
	{ "AutoTrainDracoQuest",  "Tự làm nhiệm vụ Draco" },
	{ "AutoFinishDracoTrial", "Tự thử nghiệm Draco" },
	{ "AutoFullyDracoTrial",  "Thử nghiệm đầy đủ Draco" },
	{ "AutoChooseGearDraco",  "Tự mua Gear Draco" },
})
RC1:AddNote("Draco: You have yet to achieve greatness.")
local RC2 = RaceT:AddSection("Left", "Tộc V2 / V3")
list(RC2, {
	{ "AutoRaceV2",      "Tự nâng cấp tộc V2-V3" },
	{ "AutoCyborgRace",  "Tự nhận Cyborg" },
	{ "AutoCyborgChest", "Tự nhận Cyborg (nhặt rương)" },
	{ "AutoGhoulRace",   "Tự nhận Ghoul" },
	{ "NoFrog",          "Không có ếch" },
})
local RC3 = RaceT:AddSection("Right", "Tộc V4")
list(RC3, {
	{ "AutoBuyGear",          "Tự mua thiết bị" },
	{ "TeleportAncientClock", "Dịch chuyển Đồng hồ cổ đại" },
	{ "AutoChooseGear",       "Tự chọn bánh răng" },
	{ "AutoFinishTrain",      "Tự hoàn thành nhiệm vụ tàu" },
	{ "StackTrainTrial",      "Xếp chồng tàu với thử nghiệm tộc" },
	{ "AutoPullLever",        "Cần kéo tự động" },
})
D(RC3, "SelectGearV4", "Select Gear V4", { "Omega", "Alpha", "Beta", "Gamma" }, "Omega")
local RC4 = RaceT:AddSection("Right", "Thử Nghiệm")
D(RC4, "SelectPlayersMulti", "Select Players Multi", { "N/A" }, "N/A")
list(RC4, {
	{ "MultiTrial",         "Nhiều thử nghiệm" },
	{ "AutoResetCharacter", "Tự đặt lại ký tự" },
	{ "AutoFinishTrial",    "Tự dùng thử" },
	{ "AutoTurnOnRaceV3Door","Tự bật V3 gần cửa" },
})

local Shop = Window:AddTab("Shop", "p3")
local SH1 = Shop:AddSection("Left", "Đổi / Mua")
for _, n in ipairs({ "Đổi mã", "Mua khóa đá lửa kép", "Mua pháo", "Cuộc đua lại", "Mua Cyborg đua", "Mua ma cà rồng đua" }) do
	B(SH1, n)
end
local SH2 = Shop:AddSection("Left", "Abilities Shop")
B(SH2, "Skyjump ($10,000)")
B(SH2, "Buso Haki ($25,000)")
B(SH2, "Soru ($100,000)")
B(SH2, "Haki quan sát ($750,000)")
local SH3 = Shop:AddSection("Right", "Võ")
for _, n in ipairs({
	"Võ Chân Đen", "Điện", "Karate Người Cá", "Hơi Thở Rồng", "Siêu Nhân", "Bước Chết",
	"Móng Vuốt Điện", "Karate Cá Mập", "Nhà Rồng", "Thiên Chúa Con Người", "Nghệ Thuật Lạc Quan",
}) do
	B(SH3, n)
end

---------------------------------------------------------------- TRANG 4
local Server = Window:AddTab("Server", "p4")
local SV1 = Server:AddSection("Left", "Tham Gia")
SV1:AddInput("JobId", "Job Id", "Dán Job Id...")
SV1:AddButton("Tham gia Job Id", function()
	local h = Handlers.JoinJobId
	if h then h(Library.Flags.JobId) else print("join", Library.Flags.JobId) end
end)
SV1:AddButton("Sao chép Job Id", function()
	if setclipboard then setclipboard(tostring(game.JobId)) end
end)
local SV2 = Server:AddSection("Right", "Đổi Máy Chủ")
B(SV2, "Server Hop")
B(SV2, "Server Hop (ít người hơn)")
B(SV2, "Vào lại máy chủ")

local LP = Window:AddTab("LocalPlayer", "p4")
local LP1 = LP:AddSection("Left", "Người Chơi")
list(LP1, {
	{ "AutoTweenSpeed",  "Dùng Tween", true },
	{ "FixGameUIButton", "Sửa lỗi nút UI trò chơi" },
	{ "LoadConfigWeb",   "Tải cấu hình trong Web" },
	{ "ShowItems",       "Hiển thị mục" },
})
B(LP1, "Mở cửa hàng trái ác quỷ")
B(LP1, "Mở cửa hàng trái ác quỷ Mirage")
local LP2 = LP:AddSection("Left", "Thống Kê")
D(LP2, "SelectStats", "Select Stats", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "Melee")
list(LP2, { { "AutoStats", "Thống kê tự động", true } })
S(LP2, "StatPoints", "Points", 1, 100, 1)
local LP3 = LP:AddSection("Right", "Dịch Chuyển")
D(LP3, "SelectNpc", "Select Npc", { "N/A" }, "N/A")
B(LP3, "Dịch chuyển đến Npc")
D(LP3, "SelectIsland", "Select Island", { "N/A", "Starter", "Middle Town" }, "N/A")
B(LP3, "Dịch chuyển đến đảo")
B(LP3, "Dịch chuyển Mirage")
B(LP3, "Dịch chuyển Đảo Tiền Sử")

local Visuals = Window:AddTab("Hiển Thị", "p4")
local VL = Visuals:AddSection("Left", "ESP")
list(VL, {
	{ "ESP_Players",    "ESP Người chơi" },
	{ "ESP_Island",     "ESP Đảo" },
	{ "ESP_DevilFruit", "ESP Trái ác quỷ", true },
	{ "ESP_Berry",      "ESP Berry" },
	{ "ESP_Gear",       "ESP Gear" },
	{ "ESP_CursedSeed", "ESP Cursed Seed" },
})
local VR = Visuals:AddSection("Right", "Màn Hình")
list(VR, {
	{ "FPSBoost",    "Tăng FPS", true },
	{ "BlackScreen", "Màn hình đen" },
	{ "FullBright",  "Full Bright" },
})
B(VR, "Ẩn / Hiện Chat")

local Cfg = Window:AddTab("Config", "p4")
local CS = Cfg:AddSection("Left", "Config")
CS:AddButton("Lưu Config",  function() Library:SaveConfig("MaruStyle") end)
CS:AddButton("Tải Config",  function() Library:LoadConfig("MaruStyle") end)
local CW = Cfg:AddSection("Right", "Webhook")
CW:AddInput("FruitWebhookURL", "Webhook URL", "https://...")
list(CW, {
	{ "AutoFindFruitWebhook",   "Webhook khi tìm thấy trái" },
	{ "AutoRandomFruitWebhook", "Webhook random trái" },
})

return Library
