--[[ Obito Uchiha · Blox Fruits · Menu kiểu điện thoại - BẢN ĐÃ DỌN VÀ SỬA NỀN TẢNG
  * Thanh tab tròn có icon, ô tìm kiếm (tìm xuyên mọi tab) + "Đang bật: N", nút Cấu hình / Đặt lại / thu gọn
  * Cấu hình lưu ở ObitoUchiha/BloxFruits.txt (Khóa:giá trị)
  * Gắn logic:   Library:OnChange("TênKhóa", function(v) ... end)   hoặc đọc  getgenv().ObitoFlags.TênKhóa
  * Menu chỉ còn mục có logic trong file. Có logic KHÔNG có nghĩa là đã được kiểm chứng trong game.
]]
local Players, UIS, TweenService, RunService = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("RunService")
local HttpService, Lighting, TeleportService = game:GetService("HttpService"), game:GetService("Lighting"), game:GetService("TeleportService")
local LP = Players.LocalPlayer
local TextService = game:GetService("TextService")
local SEA = (game.PlaceId == 2753915549 and 1) or (game.PlaceId == 4442272183 and 2) or (game.PlaceId == 7449423635 and 3) or 0

local LOGO   = "rbxassetid://106812861411226"
local FOLDER, FILE = "ObitoUchiha", "ObitoUchiha/BloxFruits.txt"
local genv = (type(getgenv) == "function" and getgenv()) or _G
if genv.ObitoUchihaUI and genv.ObitoUchihaUI.Destroy then pcall(genv.ObitoUchihaUI.Destroy, genv.ObitoUchihaUI) end

------------------------------------------------------------------ MÀU
local C = {
	Bg = Color3.fromRGB(21, 22, 25), Card = Color3.fromRGB(29, 30, 34), Row = Color3.fromRGB(29, 30, 34),
	Pill = Color3.fromRGB(44, 45, 50), Off = Color3.fromRGB(44, 45, 50), Stroke = Color3.fromRGB(58, 59, 65),
	Text = Color3.fromRGB(240, 240, 240), Sub = Color3.fromRGB(138, 140, 147), Cyan = Color3.fromRGB(110, 220, 195),
	Link = Color3.fromRGB(240, 240, 240), Accent = Color3.fromRGB(235, 220, 170), OnRow = Color3.fromRGB(52, 48, 37),
	Dark = Color3.fromRGB(28, 27, 22),
}
local THEMES = {
	["Vàng Kem"] = Color3.fromRGB(235, 220, 170),
	["Obito Blue"] = Color3.fromRGB(60, 140, 255), ["Obito Cam"] = Color3.fromRGB(238, 157, 86),
	["Obito Xanh Lá"] = Color3.fromRGB(80, 200, 120), ["Obito Tím"] = Color3.fromRGB(160, 110, 255),
}

------------------------------------------------------------------ LÕI
local Library = { Flags = {}, Defaults = {}, Errors = {}, _setters = {}, _listeners = {}, _conns = {}, _tabs = {}, _rows = {}, _secs = {}, _refresh = {}, _dd = {}, _toggles = {}, _cleanups = {} }
genv.ObitoFlags = Library.Flags
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function tween(o, t, p) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play() end
local function connect(sig, fn) local c = sig:Connect(fn); Library._conns[#Library._conns + 1] = c; return c end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end

-- string.lower chỉ hạ chữ ASCII: thêm bảng chữ hoa tiếng Việt để gõ "đảo" tìm ra "Đảo"
local VN_LOWER = {}
do
	local upper = "ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬĐÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴ"
	local lower = "àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ"
	local lows = {}
	for ch in lower:gmatch(utf8.charpattern) do lows[#lows + 1] = ch end
	local i = 0
	for ch in upper:gmatch(utf8.charpattern) do i = i + 1; VN_LOWER[ch] = lows[i] end
end
local function vnLower(s) return (string.lower(s):gsub(utf8.charpattern, VN_LOWER)) end

-- file cấu hình
local canFile = (type(writefile) == "function" and type(readfile) == "function")
local TRANSIENT = { TeleportToIsland = true, TeleportToNPC = true } -- hành động một lần: không lưu, tránh vừa vào game đã tự bay
local DYNAMIC = { TPIsland = true, TPNpc = true } -- danh sách nạp sau nên không kiểm tra giá trị
local autosave, closed = true, false
local function ensureFolder()
	pcall(function() if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(FOLDER) then makefolder(FOLDER) end end)
end
-- trả về (bảng, lỗi)
local function readSaved()
	if not canFile then return {}, "Executor không hỗ trợ đọc/ghi file" end
	ensureFolder()
	if type(isfile) == "function" then
		local ok, exists = pcall(isfile, FILE)
		if ok and not exists then return {}, "Chưa có file cấu hình" end
	end
	local ok, raw = pcall(readfile, FILE)
	if not ok or type(raw) ~= "string" then return {}, "Không đọc được file: " .. tostring(raw) end
	local t = {}
	for line in string.gmatch(raw, "[^\r\n]+") do
		if line:sub(1, 1) ~= "#" then local k, v = line:match("^([^:]+):(.*)$"); if k then t[k] = v end end
	end
	t.Game, t.Version = nil, nil
	return t
end
local saved = readSaved()
-- tắt tự tải => dùng mặc định và GIỮ NGUYÊN file đã lưu (chỉ ghi lại khi bấm Lưu / Tải)
if saved.AutoLoad == "false" then saved, autosave = { AutoLoad = "false" }, false end
local function serialize(values)
	local keys = {}
	for k in pairs(values) do if not TRANSIENT[k] then keys[#keys + 1] = k end end
	table.sort(keys)
	local out = { "# Obito Uchiha config - one setting per line, Key:value", "Game:BloxFruits", "Version:1" }
	for _, k in ipairs(keys) do out[#out + 1] = k .. ":" .. tostring(values[k]) end
	return table.concat(out, "\n")
end
local function writeConfig(values)
	if not canFile then return false, "Executor không hỗ trợ ghi file" end
	ensureFolder()
	local ok, err = pcall(writefile, FILE, serialize(values))
	if not ok then return false, tostring(err) end
	return true
end
Library.ConfigStatus = (not canFile and "Executor không hỗ trợ ghi file")
	or (not autosave and "Tự tải đang TẮT: không tự lưu, file cũ được giữ nguyên. Bấm Lưu hoặc Tải.")
	or "Tự lưu đang bật"
local saveQueued, saveWarned = false, false
function Library:Save(now)
	if now then
		local ok, err = writeConfig(self.Flags)
		if ok then autosave = true; self.ConfigStatus = "Đã lưu lúc " .. os.date("%H:%M:%S")
		else self.ConfigStatus = "Lỗi ghi file: " .. err end
		return ok, err
	end
	if saveQueued or closed or not autosave or not canFile then return end
	saveQueued = true
	task.delay(1, function()
		saveQueued = false
		if closed or not autosave then return end
		local ok, err = writeConfig(self.Flags)
		if ok then
			self.ConfigStatus, saveWarned = "Đã tự lưu lúc " .. os.date("%H:%M:%S"), false
		else
			self.ConfigStatus = "Lỗi ghi file: " .. err
			if not saveWarned then saveWarned = true; self:Notify("Cấu hình", "Không tự lưu được: " .. err, 5) end
		end
	end)
end
local function restore(key, default)
	local s = saved[key]
	if s == nil or TRANSIENT[key] then return default end
	if type(default) == "boolean" then return s == "true" end
	if type(default) == "number" then return tonumber(s) or default end
	return s
end

local countLabel
local function updateCount()
	if not countLabel then return end
	local n = 0
	for k in pairs(Library._toggles) do if Library.Flags[k] == true then n = n + 1 end end
	countLabel.Text = "Đang bật: " .. n
end
local errAt = {}
-- ghi lại lỗi và báo lên màn hình (mỗi nguồn tối đa 1 thông báo / 20 giây)
function Library:ReportError(key, err)
	err = tostring(err)
	self.Errors[key] = err
	warn("[Obito] " .. key .. ": " .. err)
	if self.Notify and tick() - (errAt[key] or 0) > 20 then
		errAt[key] = tick()
		self:Notify("Lỗi " .. key, err, 5)
	end
end
local function safe(key, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then Library:ReportError(key, err) end
end
local function fire(key, v)
	Library.Flags[key] = v
	Library.Errors[key] = nil
	Library:Save()
	updateCount()
	for _, fn in ipairs(Library._listeners[key] or {}) do task.spawn(safe, key, fn, v) end
end
function Library:OnChange(key, fn)
	self._listeners[key] = self._listeners[key] or {}
	table.insert(self._listeners[key], fn)
	if self.Flags[key] ~= nil then task.spawn(safe, key, fn, self.Flags[key]) end
end
function Library:Set(key, v) if self._setters[key] then self._setters[key](v) end end

------------------------------------------------------------------ GUI GỐC (bố cục ngang: thanh bên + lưới 2 cột)
local gui = new("ScreenGui", { Name = "ObitoUchihaMobile", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, IgnoreGuiInset = true })
local okP = pcall(function() gui.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") end)
if not okP or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local WIN_W, WIN_H = 760, 480
local TAB_NAMES = { race = "Tộc & Haki", shop = "Cửa Hàng",
	home = "Trang chủ", settings = "Cài đặt farm", farm = "Farm", boss = "Boss", raid = "Raid", tp = "Dịch chuyển",
	fruit = "Trái ác quỷ", esp = "ESP", pvp = "Nhân vật", cfg = "Giao diện",
}
local function label(parent, text, size, color, props)
	local l = new("TextLabel", { BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function stroke(o) return new("UIStroke", { Color = C.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function hlist(o, pad) new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, pad), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, o) end
local function scroller(parent, props)
	local f = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Stroke, CanvasSize = UDim2.new() }, parent)
	for k, v in pairs(props) do f[k] = v end
	return f
end

local main = new("Frame", {
	Size = UDim2.fromOffset(WIN_W, WIN_H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = C.Bg, BackgroundTransparency = 0.04, BorderSizePixel = 0, ClipsDescendants = true,
}, gui)
corner(main, 16); stroke(main)
local uiscale = new("UIScale", { Scale = 1 }, main)
local collapsed, visible = false, true
local function layout()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local limit = math.min((vp.X - 16) / WIN_W, (vp.Y - 16) / WIN_H) -- cỡ menu không được vượt màn hình
	uiscale.Scale = math.min(math.min(1, limit) * math.clamp((Library.Flags.MenuScale or 100) / 100, 0.6, 1.4), limit)
	main.Size = UDim2.fromOffset(WIN_W, collapsed and 52 or WIN_H)
end
if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), layout) end
local function setVisible(v) visible = v; main.Visible = v end
function Library:Toggle() setVisible(not visible) end

-- thanh tiêu đề (kéo để di chuyển)
local titleBar = new("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true }, main)
new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 51), BackgroundColor3 = C.Stroke, BorderSizePixel = 0 }, titleBar)
local logoBtn = new("ImageButton", { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(12, 10), BackgroundColor3 = C.Accent, Image = LOGO, ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, BorderSizePixel = 0 }, titleBar)
corner(logoBtn, 8)
label(titleBar, "Obito Uchiha", 15, C.Text, { Size = UDim2.fromOffset(110, 52), Position = UDim2.fromOffset(54, 0), Font = Enum.Font.GothamBold })
corner(label(titleBar, "Mobile", 11, C.Accent, { Size = UDim2.fromOffset(50, 22), Position = UDim2.fromOffset(166, 15), BackgroundTransparency = 0, BackgroundColor3 = C.OnRow, TextXAlignment = Enum.TextXAlignment.Center }), 11)
label(titleBar, "|   Blox Fruits", 12, C.Sub, { Size = UDim2.fromOffset(140, 52), Position = UDim2.fromOffset(228, 0) })
countLabel = label(titleBar, "Đang bật: 0", 12, C.Cyan, { Size = UDim2.fromOffset(110, 28), Position = UDim2.new(1, -266, 0, 12), TextXAlignment = Enum.TextXAlignment.Center })
corner(countLabel, 14); stroke(countLabel)
local stats = label(titleBar, "", 11, C.Sub, { Size = UDim2.fromOffset(100, 52), Position = UDim2.new(1, -148, 0, 0), Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Right })
do
	local frames, last = 0, os.clock()
	connect(RunService.RenderStepped, function()
		frames = frames + 1
		local dt = os.clock() - last
		if dt >= 1 then
			local ok, ping = pcall(function() return LP:GetNetworkPing() * 1000 end)
			stats.Text = math.floor(frames / dt + 0.5) .. " fps  " .. (ok and math.floor(ping) or 0) .. " ms"
			frames, last = 0, os.clock()
		end
	end)
end
local minBtn = new("TextButton", { Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -40, 0, 11), BackgroundColor3 = C.Card, AutoButtonColor = false, Text = "–", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Text, BorderSizePixel = 0 }, titleBar)
corner(minBtn, 15); stroke(minBtn)
do
	local dragging, sp, si
	connect(titleBar.InputBegan, function(i) if isPress(i) then dragging, sp, si = true, main.Position, i.Position end end)
	connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - si
			main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
		end
	end)
	connect(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
end

local body = new("Frame", { Size = UDim2.new(1, 0, 1, -52), Position = UDim2.fromOffset(0, 52), BackgroundTransparency = 1 }, main)
connect(minBtn.MouseButton1Click, function()
	collapsed = not collapsed
	body.Visible = not collapsed
	minBtn.Text = collapsed and "+" or "–"
	layout()
end)

-- thanh bên
local side = new("Frame", { Size = UDim2.new(0, 176, 1, 0), BackgroundTransparency = 1 }, body)
new("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Stroke, BorderSizePixel = 0 }, side)
local searchBox = new("TextBox", {
	Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = C.Card, BorderSizePixel = 0, Text = "", ClearTextOnFocus = false,
	PlaceholderText = "⌕  Tìm nhanh...", PlaceholderColor3 = C.Sub, TextColor3 = C.Text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
}, side)
corner(searchBox, 17); stroke(searchBox)
new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8) }, searchBox)
label(side, "Danh mục", 11, C.Sub, { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(16, 52) })
local tabBar = scroller(side, { Size = UDim2.new(1, -16, 1, -116), Position = UDim2.fromOffset(8, 74), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y })
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)
label(side, "Ẩn / hiện menu", 11, C.Sub, { Size = UDim2.fromOffset(90, 26), Position = UDim2.new(0, 12, 1, -34) })
local keyHint = label(side, "LCtrl", 10, C.Sub, { Size = UDim2.fromOffset(60, 24), Position = UDim2.new(1, -70, 1, -33), Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Center })
corner(keyHint, 6); stroke(keyHint)

-- phần phải: tiêu đề trang, nút, tab phụ, nội dung
local right = new("Frame", { Size = UDim2.new(1, -176, 1, 0), Position = UDim2.fromOffset(176, 0), BackgroundTransparency = 1 }, body)
local pageTitle = label(right, "", 17, C.Text, { Size = UDim2.new(1, -240, 0, 22), Position = UDim2.fromOffset(16, 10), Font = Enum.Font.GothamBold })
local pageDesc = label(right, "", 11, C.Sub, { Size = UDim2.new(1, -240, 0, 16), Position = UDim2.fromOffset(16, 33) })
local chipRow = new("Frame", { Size = UDim2.fromOffset(210, 30), Position = UDim2.new(1, -222, 0, 14), BackgroundTransparency = 1 }, right)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
local function chip(text, w, cb)
	local b = new("TextButton", { Size = UDim2.fromOffset(w, 30), BackgroundColor3 = C.Card, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Text, BorderSizePixel = 0 }, chipRow)
	corner(b, 15); stroke(b)
	connect(b.MouseButton1Click, cb)
	return b
end
new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 58), BackgroundColor3 = C.Stroke, BorderSizePixel = 0 }, right)
local subBar = scroller(right, { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 64), ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X })
hlist(subBar, 4)
local content = scroller(right, { Size = UDim2.new(1, -16, 1, -108), Position = UDim2.fromOffset(8, 102), ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y })
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, content)
new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6) }, content)

------------------------------------------------------------------ TAB
local activeTab
local function applyFilter()
	local q = vnLower(((searchBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")))
	local searching = q ~= ""
	for _, t in ipairs(Library._tabs) do t.page.Visible = searching or (t == activeTab) end
	for _, r in ipairs(Library._rows) do r.frame.Visible = (not searching) or (string.find(r.text, q, 1, true) ~= nil) end
	for _, s in ipairs(Library._secs) do
		local any = searching or s.tab.sub == nil or s.tab.sub == s
		if searching then
			any = false
			for _, r in ipairs(s.rows) do if r.frame.Visible then any = true break end end
		end
		s.wrap.Visible = any
		s.body.Visible = searching or not s.closed
	end
end
local function buildSubTabs(t)
	for _, c in ipairs(subBar:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local function pill(text, sec, order)
		local on = t.sub == sec
		local b = new("TextButton", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = on and C.Pill or C.Card, AutoButtonColor = false, Text = text, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = on and C.Text or C.Sub, BorderSizePixel = 0, LayoutOrder = order }, subBar)
		corner(b, 13); stroke(b)
		new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, b)
		b.MouseButton1Click:Connect(function() t.sub = sec; buildSubTabs(t); applyFilter(); content.CanvasPosition = Vector2.new(0, 0) end)
	end
	pill("Tất cả", nil, 0)
	for i, s in ipairs(t.secs) do pill(s.title, s, i) end
end
local function selectTab(t)
	activeTab = t
	for _, x in ipairs(Library._tabs) do
		x.btn.BackgroundTransparency = (x == t) and 0 or 1
		x.bar.Visible = x == t
	end
	pageTitle.Text = t.name
	pageDesc.Text = #t.secs .. " nhóm chức năng"
	buildSubTabs(t)
	applyFilter()
	content.CanvasPosition = Vector2.new(0, 0)
end
connect(searchBox:GetPropertyChangedSignal("Text"), applyFilter)
connect(logoBtn.MouseButton1Click, function() setVisible(false) end)
-- số công tắc đang bật trên từng tab
connect(countLabel:GetPropertyChangedSignal("Text"), function()
	for _, t in ipairs(Library._tabs) do
		local n = 0
		for _, k in ipairs(t.keys) do if Library.Flags[k] == true then n = n + 1 end end
		t.badge.Text = tostring(n); t.badge.Visible = n > 0
	end
end)

local Section = {}
Section.__index = Section

function Library:AddTab(id, icon)
	local name = TAB_NAMES[id] or id
	local order = #Library._tabs + 1
	local btn = new("TextButton", { Size = UDim2.new(1, -4, 0, 34), BackgroundColor3 = C.Pill, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", LayoutOrder = order, BorderSizePixel = 0 }, tabBar)
	corner(btn, 9)
	local bar = new("Frame", { Size = UDim2.new(0, 2, 1, -14), Position = UDim2.fromOffset(0, 7), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false }, btn)
	label(btn, icon, 13, C.Text, { Size = UDim2.fromOffset(22, 34), Position = UDim2.fromOffset(8, 0), TextXAlignment = Enum.TextXAlignment.Center })
	label(btn, name, 12, C.Text, { Size = UDim2.new(1, -62, 1, 0), Position = UDim2.fromOffset(36, 0) })
	local badge = label(btn, "0", 10, C.Accent, { Size = UDim2.fromOffset(22, 18), Position = UDim2.new(1, -28, 0.5, -9), BackgroundTransparency = 0, BackgroundColor3 = C.OnRow, TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
	corner(badge, 9)
	local page = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = order }, content)
	local t = { id = id, name = name, btn = btn, bar = bar, badge = badge, page = page, order = 0, secs = {}, keys = {}, cols = {}, load = { 0, 0 } }
	for i = 1, 2 do
		t.cols[i] = new("Frame", { Size = UDim2.new(0.5, -5, 0, 0), Position = UDim2.new((i - 1) * 0.5, (i - 1) * 5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, page)
		new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, t.cols[i])
	end
	Library._tabs[order] = t
	connect(btn.MouseButton1Click, function() selectTab(t) end)
	return t
end

function Library:AddSection(tab, icon, title, count)
	tab.order = tab.order + 1
	local col = (tab.load[1] <= tab.load[2]) and 1 or 2
	tab.load[col] = tab.load[col] + (count or 1) + 1
	local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Card, BorderSizePixel = 0, LayoutOrder = tab.order }, tab.cols[col])
	corner(wrap, 12); stroke(wrap)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, wrap)
	local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", LayoutOrder = 1 }, wrap)
	label(head, title, 12, C.Text, { Size = UDim2.new(1, -78, 1, 0), Position = UDim2.fromOffset(12, 0), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
	local info = label(head, (count or 0) .. " mục ⌄", 10, C.Sub, { Size = UDim2.fromOffset(60, 34), Position = UDim2.new(1, -70, 0, 0), Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Right })
	new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Stroke, BorderSizePixel = 0 }, head)
	local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, wrap)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, card)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	local s = setmetatable({ card = card, body = card, wrap = wrap, title = title, rows = {}, n = 0, tab = tab }, Section)
	connect(head.MouseButton1Click, function()
		s.closed = not s.closed
		card.Visible = not s.closed
		info.Text = (count or 0) .. (s.closed and " mục ›" or " mục ⌄")
	end)
	tab.secs[#tab.secs + 1] = s
	Library._secs[#Library._secs + 1] = s
	return s
end

local function mkRow(sec, h, searchText)
	sec.n = sec.n + 1
	local r = new("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.Row, BorderSizePixel = 0, LayoutOrder = sec.n }, sec.card)
	corner(r, 9)
	local rec = { frame = r, text = vnLower(searchText or "") }
	sec.rows[#sec.rows + 1] = rec
	Library._rows[#Library._rows + 1] = rec
	return r
end
local function rowLabel(r, text, rightW)
	return label(r, text, 12, C.Text, { Size = UDim2.new(1, -(rightW or 60), 1, 0), Position = UDim2.fromOffset(10, 0), TextWrapped = true })
end

function Section:AddToggle(key, text, default)
	local r = mkRow(self, 44, text); rowLabel(r, text, 64)
	local sw = new("TextButton", { Size = UDim2.fromOffset(40, 22), Position = UDim2.new(1, -48, 0.5, -11), BackgroundColor3 = C.Off, AutoButtonColor = false, Text = "", BorderSizePixel = 0 }, r)
	corner(sw, 11); stroke(sw)
	local dot = new("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = C.Text, BorderSizePixel = 0 }, sw)
	corner(dot, 8)
	local function paint()
		local v = Library.Flags[key] == true
		sw.BackgroundColor3 = v and C.Accent or C.Off
		r.BackgroundColor3 = v and C.OnRow or C.Row
		dot.BackgroundColor3 = v and C.Dark or C.Sub
		dot.Position = UDim2.fromOffset(v and 21 or 3, 3)
	end
	local function set(v) Library.Flags[key] = v and true or false; paint(); fire(key, v and true or false) end
	connect(sw.MouseButton1Click, function() set(not Library.Flags[key]) end)
	self.tab.keys[#self.tab.keys + 1] = key
	Library._setters[key] = set; Library.Defaults[key] = default or false; Library._toggles[key] = true
	Library._refresh[#Library._refresh + 1] = paint
	Library.Flags[key] = restore(key, default or false); paint(); fire(key, Library.Flags[key])
end

function Section:AddSlider(key, text, min, max, default)
	local r = mkRow(self, 58, text)
	new("TextLabel", { Size = UDim2.new(0.75, -10, 0, 28), Position = UDim2.fromOffset(10, 4), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, r)
	local val = new("TextLabel", { Size = UDim2.new(0.3, -14, 0, 28), Position = UDim2.new(0.7, 0, 0, 4), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right }, r)
	local bar = new("Frame", { Size = UDim2.new(1, -36, 0, 6), Position = UDim2.new(0, 18, 0, 42), BackgroundColor3 = C.Pill, BorderSizePixel = 0 }, r)
	corner(bar, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Accent, BorderSizePixel = 0 }, bar)
	corner(fill, 3)
	local knob = new("Frame", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, bar)
	corner(knob, 10)
	local function paint() fill.BackgroundColor3 = C.Accent end
	local function set(v)
		v = math.clamp(math.floor(v + 0.5), min, max)
		local a = (max > min) and (v - min) / (max - min) or 0
		fill.Size = UDim2.fromScale(a, 1); knob.Position = UDim2.fromScale(a, 0.5); val.Text = tostring(v)
		fire(key, v)
	end
	local sliding = false
	local function fromX(x) set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)) end
	-- chỉ vùng quanh thanh trượt nhận chạm: vuốt để cuộn trang không còn làm đổi giá trị
	local hit = new("TextButton", { Size = UDim2.new(1, -12, 0, 30), Position = UDim2.new(0, 6, 0, 28), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2 }, r)
	connect(hit.InputBegan, function(i) if isPress(i) then sliding = true; content.ScrollingEnabled = false; fromX(i.Position.X) end end)
	connect(UIS.InputChanged, function(i) if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end end)
	connect(UIS.InputEnded, function(i) if sliding and isPress(i) then sliding = false; content.ScrollingEnabled = true end end)
	Library._setters[key] = set; Library.Defaults[key] = (default ~= nil) and default or min
	Library._refresh[#Library._refresh + 1] = paint
	set(restore(key, (default ~= nil) and default or min))
end

-- ô chọn: single hoặc multi (chọn nhiều, lưu dạng "Z,X,C")
function Section:AddDropdown(key, text, options, default, multi)
	local r = mkRow(self, 62, text); rowLabel(r, text, 20).Size = UDim2.new(1, -20, 0, 26)
	local btn = new("TextButton", {
		Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 27), BackgroundColor3 = C.Pill, AutoButtonColor = false,
		Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.Text, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0,
	}, r)
	corner(btn, 8)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 26) }, btn)
	new("TextLabel", { Size = UDim2.fromOffset(24, 30), Position = UDim2.new(1, 22, 0, 0), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Text = "⌄", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Sub }, btn)
	self.n = self.n + 1
	local list = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Row, Visible = false, LayoutOrder = self.n, BorderSizePixel = 0 }, self.card)
	corner(list, 10)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local picked, marks = {}, {}
	local function csv() local t = {}; for _, o in ipairs(options) do if picked[tostring(o)] then t[#t + 1] = tostring(o) end end; return table.concat(t, ",") end
	local function show()
		if multi then
			local n = 0; for _ in pairs(picked) do n = n + 1 end
			btn.Text = (n == 0) and "Không" or ("Đã chọn " .. n)
		end
	end
	local function set(v)
		if multi then
			picked = {}
			for part in string.gmatch(tostring(v), "[^,]+") do picked[part] = true end
			for o, m in pairs(marks) do m.Visible = picked[o] == true end
			show(); fire(key, csv())
		else
			v = tostring(v)
			-- giá trị lạ (file cũ hoặc sửa tay) thì về mặc định
			if not DYNAMIC[key] and not table.find(options, v) then v = Library.Defaults[key] end
			btn.Text = v
			for o, m in pairs(marks) do m.Visible = (o == v) end
			list.Visible = false
			fire(key, v)
		end
	end
	local function build(opts)
		options = opts
		for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		marks = {}
		for i, opt in ipairs(opts) do
			local o = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "   " .. tostring(opt), Font = Enum.Font.Gotham, TextSize = 14,
				TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, AutoButtonColor = false,
			}, list)
			marks[tostring(opt)] = new("TextLabel", { Size = UDim2.fromOffset(30, 38), Position = UDim2.new(1, -36, 0, 0), BackgroundTransparency = 1, Text = "✓", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.Accent, Visible = false }, o)
			connect(o.MouseButton1Click, function()
				if multi then picked[tostring(opt)] = not picked[tostring(opt)] or nil; marks[tostring(opt)].Visible = picked[tostring(opt)] == true; show(); fire(key, csv())
				else set(opt) end
			end)
		end
	end
	build(options)
	connect(btn.MouseButton1Click, function() list.Visible = not list.Visible end)
	Library._setters[key] = set
	local def = default
	if def == nil then def = multi and "" or options[1] end
	Library.Defaults[key] = def
	set(restore(key, def))
	Library._dd[key] = function(opts, keep)
		build(opts)
		local cur = Library.Flags[key]
		if multi then set(cur) elseif not table.find(opts, cur) then set(keep or opts[1] or "Không") else set(cur) end
	end
end

function Section:AddInput(key, text, default)
	local r = mkRow(self, 44, text); rowLabel(r, text, 110)
	local box = new("TextBox", {
		Size = UDim2.fromOffset(84, 30), Position = UDim2.new(1, -98, 0.5, -15), BackgroundTransparency = 1, Text = tostring(default), ClearTextOnFocus = false,
		Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right,
	}, r)
	local function set(v) v = tonumber(v) or default; box.Text = tostring(v); fire(key, v) end
	connect(box.FocusLost, function() set(box.Text) end)
	Library._setters[key] = set; Library.Defaults[key] = default
	set(restore(key, default))
end

function Section:AddLink(title, desc, fn)
	self.n = self.n + 1
	local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Row, AutoButtonColor = false, Text = "", LayoutOrder = self.n, BorderSizePixel = 0 }, self.card)
	corner(b, 10)
	local inner = new("Frame", { Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, b)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9) }, inner)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, inner)
	new("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Link, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 1 }, inner)
	if desc and desc ~= "" then
		new("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 2 }, inner)
	end
	new("TextLabel", { Size = UDim2.fromOffset(24, 30), Position = UDim2.new(1, -32, 0.5, -15), BackgroundTransparency = 1, Text = "›", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = C.Sub }, b)
	local rec = { frame = b, text = vnLower(title .. " " .. (desc or "")) }
	self.rows[#self.rows + 1] = rec; Library._rows[#Library._rows + 1] = rec
	connect(b.MouseButton1Down, function() tween(b, 0.08, { BackgroundColor3 = C.Pill }) end)
	connect(b.MouseButton1Up, function() tween(b, 0.15, { BackgroundColor3 = C.Row }) end)
	connect(b.MouseLeave, function() tween(b, 0.15, { BackgroundColor3 = C.Row }) end)
	connect(b.MouseButton1Click, function() if fn then task.spawn(fn) end end)
end

local function every(sec, fn)
	task.spawn(function() while gui.Parent do pcall(fn); task.wait(1.5) end end)
end
function Section:AddInfo(text, getter)
	local r = mkRow(self, 44, text); rowLabel(r, text, 150)
	local v = new("TextLabel", { Size = UDim2.new(0, 140, 1, 0), Position = UDim2.new(1, -154, 0, 0), BackgroundTransparency = 1, Text = "—", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, r)
	every(self, function() if visible then local ok, s = pcall(getter); v.Text = (not ok and "Lỗi đọc") or (s ~= nil and tostring(s)) or "—" end end)
end
function Section:AddStatus(title, getter)
	local r = mkRow(self, 0, title)
	r.AutomaticSize = Enum.AutomaticSize.Y
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9) }, r)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, r)
	new("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1 }, r)
	local d = new("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "—", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 2 }, r)
	every(self, function() if visible then local ok, s = pcall(getter); d.Text = (not ok and ("Lỗi: " .. tostring(s))) or (s and tostring(s)) or "—" end end)
end
-- công tắc có thanh tiến độ (Lightning V2 / Control V2 ...)
function Section:AddProgress(key, text, getter)
	self:AddToggle(key, text, false)
	local rec = self.rows[#self.rows]
	rec.frame.Size = UDim2.new(1, 0, 0, 74)
	local lbl = rec.frame:FindFirstChildOfClass("TextLabel"); if lbl then lbl.Size = UDim2.new(1, -64, 0, 40) end
	new("TextLabel", { Size = UDim2.fromOffset(80, 20), Position = UDim2.fromOffset(14, 40), BackgroundTransparency = 1, Text = "Status", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left }, rec.frame)
	local pct = new("TextLabel", { Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -74, 0, 40), BackgroundTransparency = 1, Text = "0%", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right }, rec.frame)
	local bar = new("Frame", { Size = UDim2.new(1, -28, 0, 4), Position = UDim2.new(0, 14, 0, 62), BackgroundColor3 = C.Pill, BorderSizePixel = 0 }, rec.frame)
	corner(bar, 2)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Accent, BorderSizePixel = 0 }, bar)
	corner(fill, 2)
	every(self, function() local p = math.clamp(tonumber(getter()) or 0, 0, 100); pct.Text = math.floor(p) .. "%"; fill.Size = UDim2.fromScale(p / 100, 1) end)
end

------------------------------------------------------------------ THÔNG BÁO (góc dưới phải, mờ dần + trượt)
local toastHolder = new("Frame", { Size = UDim2.fromOffset(340, 400), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastN = 0
function Library:Notify(title, text, dur)
	if closed then return end
	toastN = toastN + 1
	text = tostring(text or "")
	-- đo chữ để thông báo lỗi dài không bị cắt mất
	local ok, size = pcall(function() return TextService:GetTextSize(text, 13, Enum.Font.Gotham, Vector2.new(264, 400)) end)
	local textH = math.clamp(ok and size.Y + 4 or 40, 22, 96)
	local h = math.max(64, 40 + textH)
	local wrap = new("Frame", { Size = UDim2.fromOffset(340, h), BackgroundTransparency = 1, LayoutOrder = toastN }, toastHolder)
	local card = new("CanvasGroup", { Size = UDim2.fromOffset(340, h), Position = UDim2.fromOffset(0, 28), BackgroundColor3 = Color3.fromRGB(18, 18, 20), BackgroundTransparency = 0.1, GroupTransparency = 1, BorderSizePixel = 0 }, wrap)
	corner(card, 12)
	new("UIStroke", { Color = C.Stroke, Thickness = 1 }, card)
	corner(new("ImageLabel", { Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = LOGO, ScaleType = Enum.ScaleType.Crop }, card), 18)
	new("TextLabel", { Size = UDim2.new(1, -66, 0, 22), Position = UDim2.fromOffset(60, 9), BackgroundTransparency = 1, Text = title or "Obito Uchiha", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left }, card)
	new("TextLabel", { Size = UDim2.new(1, -66, 0, textH), Position = UDim2.fromOffset(60, 31), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }):Play()
	task.delay(dur or 3, function()
		if not wrap.Parent then return end
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(0, 18), GroupTransparency = 1 }):Play()
		task.wait(0.32)
		if wrap.Parent then TweenService:Create(wrap, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(340, 0) }):Play() end
		task.wait(0.3)
		if wrap.Parent then wrap:Destroy() end
	end)
end

------------------------------------------------------------------ LOGO NỔI (không viền, kéo được)
local floatBtn = new("ImageButton", { Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(14, 110), BackgroundColor3 = C.Bg, Image = LOGO, ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, BorderSizePixel = 0 }, gui)
corner(floatBtn, 25)
new("UIStroke", { Color = C.Accent, Thickness = 2 }, floatBtn)
do
	local down, moved, sp, si
	connect(floatBtn.InputBegan, function(i) if isPress(i) then down, moved, sp, si = true, false, floatBtn.Position, i.Position end end)
	connect(UIS.InputChanged, function(i)
		if down and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - si
			if d.Magnitude > 6 then moved = true end
			if moved then floatBtn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end
		end
	end)
	connect(UIS.InputEnded, function(i) if down and isPress(i) then down = false; if not moved then Library:Toggle() end end end)
end

------------------------------------------------------------------ HÀM THẬT (bay, dịch chuyển, server)
local function char() return LP.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function dataVal(n) local d = LP:FindFirstChild("Data"); local v = d and d:FindFirstChild(n); return v and v.Value end

local curTween
local function stopFly()
	local t = curTween
	curTween = nil
	if t then pcall(function() t:Cancel() end) end
end
-- chỉ BAY (tween tuyến tính theo tốc độ bay), không dịch chuyển tức thời. done(đã_tới_nơi)
local function flyTo(cf, done)
	local r = hrp(); if not r then return nil end
	stopFly()
	local sp = math.max(Library.Flags.FlySpeed or 175, 20)
	local dist = (r.Position - cf.Position).Magnitude
	local mine = TweenService:Create(r, TweenInfo.new(dist / sp, Enum.EasingStyle.Linear), { CFrame = cf })
	curTween = mine
	mine.Completed:Connect(function(state)
		if curTween == mine then curTween = nil end
		if done then done(state == Enum.PlaybackState.Completed) end
	end)
	mine:Play()
	return mine
end
local function listNames(folder)
	local t = {}
	if folder then for _, c in ipairs(folder:GetChildren()) do t[#t + 1] = c.Name end end
	table.sort(t)
	if #t == 0 then t[1] = "Không" end
	return t
end
local function mapFolder() return workspace:FindFirstChild("Map") end
local function npcFolder() return workspace:FindFirstChild("NPCs") end
local function pivotOf(inst)
	if inst:IsA("BasePart") then return inst.CFrame end
	if inst:IsA("Model") then
		local cf = inst:GetPivot()
		-- model rỗng (chưa tải) trả về gốc toạ độ: coi là không hợp lệ
		if cf.Position.Magnitude > 1 or inst:FindFirstChildWhichIsA("BasePart", true) then return cf end
	end
end

local function commF(arg)
	local ok, err = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(arg) end)
	Library:Notify("Dịch chuyển", ok and "Đã gửi yêu cầu chuyển biển (game có thể từ chối nếu chưa đủ cấp)" or ("Lỗi: " .. tostring(err)), 4)
end

-- server đã vào được nhớ 30 phút (ghi file vì script mất bộ nhớ sau khi đổi server)
local SERVERS_FILE = FOLDER .. "/servers.txt"
local visited, hopping = {}, false
if canFile then
	pcall(function()
		for id, at in string.gmatch(readfile(SERVERS_FILE), "([^%s]+) (%d+)") do
			if os.time() - tonumber(at) < 1800 then visited[id] = tonumber(at) end
		end
	end)
end
local function saveVisited()
	if not canFile then return end
	local out = {}
	for id, at in pairs(visited) do out[#out + 1] = id .. " " .. at end
	ensureFolder()
	pcall(writefile, SERVERS_FILE, table.concat(out, "\n"))
end
local function fetchServers(order, cursor)
	local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100"):format(game.PlaceId, order)
	if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end
	local why
	for attempt = 1, 3 do
		local ok, res = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
		if ok and type(res) == "table" and type(res.data) == "table" then return res end
		if not ok then why = tostring(res)
		else why = (type(res) == "table" and res.errors and res.errors[1] and res.errors[1].message) or "phản hồi không hợp lệ" end
		if attempt < 3 then task.wait(attempt * 2) end
	end
	return nil, tostring(why)
end
local function hop(order)
	if hopping then Library:Notify("Server", "Đang tìm hoặc chuyển server rồi, chờ chút…", 3) return end
	hopping = true
	Library:Notify("Server", "Đang tìm server…", 3)
	task.spawn(function()
		visited[game.JobId] = os.time()
		local cursor, skipped = nil, 0
		for _ = 1, 5 do -- tối đa 5 trang (500 server)
			local res, why = fetchServers(order, cursor)
			if closed then return end
			if not res then hopping = false; Library:Notify("Server", "Không lấy được danh sách: " .. why, 6) return end
			for _, s in ipairs(res.data) do
				if s.id ~= game.JobId and (tonumber(s.playing) or math.huge) < (tonumber(s.maxPlayers) or 0) then
					if visited[s.id] then
						skipped = skipped + 1
					else
						visited[s.id] = os.time(); saveVisited()
						local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
						if ok then
							Library:Notify("Server", "Đang chuyển sang server " .. s.playing .. "/" .. s.maxPlayers .. " người", 4)
							task.delay(15, function() hopping = false end)
						else hopping = false; Library:Notify("Server", "Không chuyển được: " .. tostring(err), 6) end
						return
					end
				end
			end
			cursor = res.nextPageCursor
			if type(cursor) ~= "string" then break end
		end
		hopping = false
		if skipped > 0 then
			table.clear(visited); saveVisited()
			Library:Notify("Server", "Đã vào hết server còn chỗ - đã xoá lịch sử, bấm lại", 5)
		else
			Library:Notify("Server", "Không có server nào còn chỗ", 4)
		end
	end)
end
connect(TeleportService.TeleportInitFailed, function(player, _, message)
	if player ~= LP then return end
	hopping = false
	Library:Notify("Server", "Vào server thất bại: " .. tostring(message), 6)
end)
local function rejoin()
	local ok, err = pcall(function()
		if #Players:GetPlayers() > 1 then TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
		else TeleportService:Teleport(game.PlaceId, LP) end
	end)
	Library:Notify("Server", ok and "Đang vào lại…" or ("Không vào lại được: " .. tostring(err)), 4)
end

-- vòng lặp nền: một lỗi không còn làm vòng lặp chết âm thầm trong khi công tắc vẫn sáng
local function loop(key, interval, fn)
	task.spawn(function()
		while gui.Parent do
			local ok, err = pcall(fn)
			if ok then Library.Errors[key] = nil else Library:ReportError(key, err) end
			task.wait(interval)
		end
	end)
end

------------------------------------------------------------------ DỌN DẸP (đăng ký sớm: chạy lại script giữa chừng vẫn gỡ được bản cũ)
function Library:Destroy()
	if closed then return end
	-- ghi cấu hình TRƯỚC khi tắt công tắc, rồi khoá lại để không bị ghi đè bằng trạng thái đã tắt
	if autosave then writeConfig(self.Flags) end
	closed = true
	-- tắt mọi công tắc (khôi phục ánh sáng, dừng bay, xoá ESP...) trước khi gỡ menu
	for k in pairs(self._toggles) do
		self.Flags[k] = false
		for _, fn in ipairs(self._listeners[k] or {}) do pcall(fn, false) end
	end
	for _, fn in ipairs(self._cleanups) do pcall(fn) end
	for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
	stopFly()
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	pcall(function() local vu = game:GetService("VirtualUser"); vu:CaptureController(); vu:Button1Up(Vector2.new(1280, 672)) end) -- nhả nút chuột ảo
	if gui then gui:Destroy() end
	genv.ObitoUchihaUI = nil
end
genv.ObitoUchihaUI = Library

------------------------------------------------------------------ ĐỊNH NGHĨA MENU (khóa theo file config mẫu)
local T = function(k, t, d) return { "T", k, t, d } end
local S = function(k, t, a, b, d) return { "S", k, t, a, b, d } end
local D = function(k, t, o, d) return { "D", k, t, o, d } end
local M = function(k, t, o, d) return { "M", k, t, o, d } end
local I = function(k, t, d) return { "I", k, t, d } end
local L = function(t, d, f) return { "L", t, d, f } end
local N = function(t, g) return { "N", t, g } end
local Z = function(t, g) return { "Z", t, g } end
local P = function(k, t, g) return { "P", k, t, g } end
local WEAPONS = { "Melee", "Sword", "Gun", "Blox Fruit" }

-- mua đồ trong shop (chỉ chạy khi bấm nút)
local function buy(label, ...)
	local a = table.pack(...)
	local ok, r = pcall(function() return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(table.unpack(a, 1, a.n)) end)
	Library:Notify("Cửa hàng", label .. (ok and (" → server trả về: " .. tostring(r)) or (" lỗi: " .. tostring(r))), 4)
end

local DEF = {
	{ id = "home", icon = "🏠", sections = {
		{ "📊", "Thống Kê Máy Chủ", {
			N("Place Id", function() return game.PlaceId end),
			N("Biển", function() return SEA > 0 and ("Biển " .. SEA) or "Không rõ" end),
			N("Players", function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end),
			N("Thời Gian Phiên", function() local t = math.floor(time()); return string.format("%d phút %d giây", t // 60, t % 60) end),
		} },
		{ "👤", "Thống Kê Nhân Vật", {
			N("Cấp Độ", function() return dataVal("Level") end),
			N("Tộc", function() return dataVal("Race") end),
			N("Beli", function() return dataVal("Beli") end),
			N("Fragments", function() return dataVal("Fragments") end),
			N("Điểm Chưa Cộng", function() return dataVal("Points") end),
			N("Máu", function() local h = hum(); return h and (math.floor(h.Health) .. " / " .. math.floor(h.MaxHealth)) end),
		} },
		{ "🧾", "Trạng Thái Chức Năng", { Z("Đang bật / lỗi", function() return Library.FeatureReport and Library.FeatureReport() or "—" end) } },
		{ "⭐", "Sự Kiện", {
			N("Mystic Island", function() local m = mapFolder(); return (m and m:FindFirstChild("MysticIsland")) and "Đang có" or "Chưa có" end),
			N("Prehistoric Island", function() local m = mapFolder(); return (m and m:FindFirstChild("PrehistoricIsland")) and "Đang có" or "Chưa có" end),
		} },
	} },
	{ id = "settings", icon = "🎚", sections = {
		{ "📍", "Di Chuyển", { S("FlySpeed", "Tốc Độ Bay", 50, 350, 175), T("Fly", "Bay (Điều Khiển Bằng Joystick)", false) } },
		{ "⚔", "Cài Đặt Vũ Khí", {
			D("FarmWeapon", "Chọn Vũ Khí", WEAPONS, "Melee"), T("AutoClick", "Auto Click", false),
			T("FastAttack", "Fast Attack (Võ / Kiếm, chỉ quái)", false), S("AttackRange", "Tầm Fast Attack", 20, 60, 55),
		} },
		{ "🧍", "Cài Đặt Nhân Vật", {
			T("AutoUseBuso", "Tự Động Sử Dụng Buso", true), T("AutoUseKen", "Tự Động Sử Dụng Ken (gửi phím E)", false),
			T("AutoStats", "Tự Động Cộng Điểm", false), D("StatTarget", "Cộng Điểm Vào", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "Melee"),
		} },
		{ "📏", "Khoảng Cách Đứng Đánh", { S("Distance_Y", "Khoảng Cách Y", -50, 100, 15) } },
		{ "🧲", "Gom Quái", { T("BringMob", "Gom Quái", true), S("BringMobCount", "Số Quái Gom", 1, 40, 8) } },
	} },
	{ id = "race", icon = "🧬", sections = {
		{ "🧬", "Tộc & Haki", {
			T("AutoTurnOnV3", "Tự Bật Tộc V3", false), T("AutoTurnOnV4", "Tự Bật Tộc V4 (phím Y)", false),
			T("AutoBuyHakiColor", "Tự Mua Màu Haki", false), T("Noclip", "Đi Xuyên Tường", false),
		} },
	} },
	{ id = "shop", icon = "🛒", sections = {
		{ "🥊", "Mua Võ", {
			L("Superhuman", "Mua võ Superhuman.", function() buy("Superhuman", "BuySuperhuman") end),
			L("Death Step", "Mua võ Death Step.", function() buy("Death Step", "BuyDeathStep") end),
			L("Sharkman Karate", "Mua võ Sharkman Karate.", function() buy("Sharkman Karate", "BuySharkmanKarate") end),
			L("Electric Claw", "Mua võ Electric Claw.", function() buy("Electric Claw", "BuyElectricClaw") end),
			L("Dragon Talon", "Mua võ Dragon Talon.", function() buy("Dragon Talon", "BuyDragonTalon") end),
			L("Godhuman", "Mua võ Godhuman.", function() buy("Godhuman", "BuyGodhuman") end),
		} },
		{ "✨", "Kỹ Năng", {
			L("Air Jump (Geppo)", "Giá 10.000 Beli.", function() buy("Geppo", "BuyHaki", "Geppo") end),
			L("Buso Haki", "Giá 25.000 Beli.", function() buy("Buso", "BuyHaki", "Buso") end),
			L("Soru", "Giá 100.000 Beli.", function() buy("Soru", "BuyHaki", "Soru") end),
		} },
	} },
	{ id = "farm", icon = "⚔", sections = {
		{ "⚔", "Farm", {
			T("AutoFarmLevel", "Tự Động Farm Cấp Độ", false), T("AutoKillMonster", "Tự Động Đánh Quái Gần Nhất", false),
			T("AutoFarmBone", "Farm Bone", false), T("AutoRandomBone", "Random Bone Tự Động", false),
		} },
		{ "🧺", "Rương", { T("AutoFarmChest", "Nhặt Rương", false), T("HopFarmChest", "Đổi Server Khi Hết Rương", false) } },
	} },
	{ id = "boss", icon = "💀", sections = {
		{ "👑", "Tyrant", { T("AutoFarmTyrant", "Auto Farm Tyrant", false), T("HopFindTyrant", "Hop Find Tyrant", false) } },
		{ "🎂", "Cake Prince", { T("AutoFarmCakePrince", "Auto Farm Cake Prince", false) } },
		{ "👊", "Boss Indra", { T("AutoRipIndra", "Tự Động Rip Indra", false), T("FarmEliteIndra", "Farm Elite + Indra", false), T("HopFarmEliteIndra", "Đổi Server Tìm Indra", false) } },
		{ "🏹", "Elite & Khác", {
			T("AutoEliteHunter", "Tự Động Elite Hunter", false), T("HopFarmElite", "Đổi Server Tìm Elite", false),
			T("AutoFarmDarkbeard", "Farm Darkbeard", false), T("HopFarmDarkbeard", "Đổi Server Tìm Darkbeard", false),
			T("AutoFarmSoulReaper", "Farm Soul Reaper", false), T("HopFarmSoulReaper", "Đổi Server Tìm Soul Reaper", false),
			T("AutoFarmLawBoss", "Farm Boss Law", false), T("AutoFarmSeaEvent", "Đánh Terror Shark", false),
		} },
	} },
	{ id = "raid", icon = "🔥", sections = {
		{ "⚔", "Raid", {
			D("RaidChip", "Chọn Chip Raid", { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }, "Flame"), T("AutoBuyChip", "Tự Động Mua Chip Raid", false),
			T("AutoStartRaid", "Tự Động Bắt Đầu Raid", false), T("AutoFarmRaid", "Tự Động Farm Raid", false), T("AutoAwakeFruit", "Tự Động Thức Tỉnh Trái Ác Quỷ", false),
		} },
	} },
	{ id = "tp", icon = "📍", sections = {
		{ "📍", "Dịch Chuyển Biển", {
			L("Dịch Chuyển Đến Biển 1", "Dịch chuyển bạn đến Biển 1.", function() commF("TravelMain") end),
			L("Dịch Chuyển Đến Biển 2", "Dịch chuyển bạn đến Biển 2.", function() commF("TravelDressrosa") end),
			L("Dịch Chuyển Đến Biển 3", "Dịch chuyển bạn đến Biển 3.", function() commF("TravelZou") end),
		} },
		{ "🏝", "Dịch Chuyển Đảo", {
			D("TPIsland", "Chọn Đảo", { "Không" }, "Không"), T("TeleportToIsland", "Dịch Chuyển Đến Đảo (Bay)", false),
			L("Làm Mới Danh Sách Đảo", "Cập nhật danh sách đảo hiện có.", function() if Library._dd.TPIsland then Library._dd.TPIsland(listNames(mapFolder())) end end),
		} },
		{ "🧑", "Dịch Chuyển Đến NPC", {
			D("TPNpc", "Chọn NPC", { "Không" }, "Không"), T("TeleportToNPC", "Dịch Chuyển Đến NPC (Bay)", false),
			L("Làm Mới Danh Sách NPC", "Cập nhật danh sách NPC có thể chọn.", function() if Library._dd.TPNpc then Library._dd.TPNpc(listNames(npcFolder())) end end),
		} },
		{ "🖥", "Server", {
			L("Vào Lại Server", "Vào lại server hiện tại (nếu chỉ còn mình bạn thì vào server mới).", rejoin),
			L("Nhảy Server", "Nhảy sang server khác.", function() hop("Desc") end),
			L("Đổi Sang Máy Chủ Ít Người", "Tìm máy chủ có ít người chơi nhất.", function() hop("Asc") end),
			L("Dừng Dịch Chuyển", "Dừng bay từ nút dịch chuyển.", function() stopFly(); Library:Set("TeleportToIsland", false); Library:Set("TeleportToNPC", false) end),
		} },
	} },
	{ id = "fruit", icon = "🍎", sections = {
		{ "🍎", "Trái Ác Quỷ", {
			T("AutoRandomFruit", "Random Trái Ác Quỷ", false), T("AutoStoreFruit", "Tự Cất Trái", false), T("AutoUnstoreFruit", "Tự Lấy Trái Ra", false),
			T("AutoFindFruit", "Tự Động Tìm Trái", false), T("HopFindFruit", "Đổi Server Tìm Trái", false),
		} },
	} },
	{ id = "esp", icon = "👁", sections = {
		{ "👁", "ESP", { T("ESP_Players", "ESP Người Chơi", false), T("ESP_Island", "ESP Đảo", false), T("ESP_DevilFruit", "ESP Trái Ác Quỷ", true) } },
	} },
	{ id = "pvp", icon = "🌀", sections = {
		{ "🌀", "Tốc Độ & Nhảy", {
			I("InputWalkSpeed", "Input WalkSpeed", 16), T("ChangeWalkSpeed", "Change WalkSpeed", false),
			I("InputJumpPower", "Input JumpPower", 50), T("ChangeJumpPower", "Change JumpPower", false),
			T("WalkOnWater", "Walk On Water", false), T("InfGeppo", "Nhảy Vô Hạn (Geppo)", false),
		} },
	} },
	{ id = "cfg", icon = "☀", sections = {
		{ "🎨", "Giao Diện", {
			D("InterfaceTheme", "Màu Giao Diện", { "Vàng Kem", "Obito Blue", "Obito Cam", "Obito Xanh Lá", "Obito Tím" }, "Vàng Kem"),
			S("MenuScale", "Cỡ Menu (%)", 60, 140, 100),
			D("MenuKeybind", "Phím Mở / Đóng Menu", { "LeftControl", "RightControl", "RightShift", "LeftAlt", "Insert", "Home", "K", "M" }, "LeftControl"),
		} },
		{ "⚙", "Hệ Thống", {
			T("AutoLoad", "Tự Tải Cấu Hình Khi Vào", true), T("AutoRejoin", "Tự Vào Lại Khi Mất Kết Nối", false), T("HideRain", "Ẩn Mưa", false), T("NoFog", "Xoá Sương Mù", false), T("FPSBoost", "Tăng FPS", true), T("BlackScreen", "Màn Hình Đen (Tiết Kiệm Pin)", false), T("FullBright", "Sáng Toàn Bản Đồ", false),
			Z("Trạng Thái Cấu Hình", function() return Library.ConfigStatus end),
			L("Hủy Menu (Tắt Hoàn Toàn)", "Tắt menu và gỡ mọi chức năng đang chạy.", function() Library:Destroy() end),
		} },
	} },
}

for _, tdef in ipairs(DEF) do
	local tab = Library:AddTab(tdef.id, tdef.icon)
	for _, sdef in ipairs(tdef.sections) do
		local sec = Library:AddSection(tab, sdef[1], sdef[2], #sdef[3])
		for _, it in ipairs(sdef[3]) do
			local k = it[1]
			if k == "T" then sec:AddToggle(it[2], it[3], it[4])
			elseif k == "S" then sec:AddSlider(it[2], it[3], it[4], it[5], it[6])
			elseif k == "D" then sec:AddDropdown(it[2], it[3], it[4], it[5], false)
			elseif k == "M" then sec:AddDropdown(it[2], it[3], it[4], it[5], true)
			elseif k == "I" then sec:AddInput(it[2], it[3], it[4])
			elseif k == "L" then sec:AddLink(it[2], it[3], it[4])
			elseif k == "N" then sec:AddInfo(it[2], it[3])
			elseif k == "Z" then sec:AddStatus(it[2], it[3])
			elseif k == "P" then sec:AddProgress(it[2], it[3], it[4]) end
		end
	end
end
selectTab(Library._tabs[1])

-- danh sách đảo / NPC lấy lúc đầu
task.defer(function()
	if Library._dd.TPIsland then Library._dd.TPIsland(listNames(mapFolder()), Library.Flags.TPIsland) end
	if Library._dd.TPNpc then Library._dd.TPNpc(listNames(npcFolder()), Library.Flags.TPNpc) end
end)

------------------------------------------------------------------ CHIP: Cấu hình / Đặt lại / thu gọn + bảng cấu hình
local cfgPanel = new("Frame", { Size = UDim2.fromOffset(260, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(1, -272, 0, 100), BackgroundColor3 = C.Card, Visible = false, ZIndex = 5, BorderSizePixel = 0 }, main)
corner(cfgPanel, 14)
new("UIStroke", { Color = C.Stroke, Thickness = 1 }, cfgPanel)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) }, cfgPanel)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, cfgPanel)
new("TextLabel", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "Cấu Hình", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Text, ZIndex = 5, LayoutOrder = 0 }, cfgPanel)
local function cfgBtn(text, order, fn)
	local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.Row, AutoButtonColor = true, Text = text, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = C.Text, ZIndex = 5, LayoutOrder = order, BorderSizePixel = 0 }, cfgPanel)
	corner(b, 10)
	connect(b.MouseButton1Click, fn)
end
cfgBtn("💾  Lưu Cấu Hình", 1, function()
	local ok, err = Library:Save(true)
	Library:Notify("Cấu hình", ok and ("Đã lưu " .. FILE) or ("Lưu thất bại: " .. tostring(err)), 4)
end)
cfgBtn("📂  Tải Cấu Hình", 2, function()
	local s, err = readSaved()
	if err then Library:Notify("Cấu hình", err, 4) return end
	local n = 0
	for k, v in pairs(s) do
		if Library._setters[k] and not TRANSIENT[k] then
			local d = Library.Defaults[k]
			local val = v
			if type(d) == "boolean" then val = (v == "true") elseif type(d) == "number" then val = tonumber(v) or d end
			Library._setters[k](val); n = n + 1
		end
	end
	autosave = true -- menu đã khớp với file
	Library:Save()
	Library:Notify("Cấu hình", "Đã tải " .. n .. " mục", 3)
end)
cfgBtn("📋  Sao Chép Cấu Hình", 3, function()
	if type(setclipboard) ~= "function" then Library:Notify("Cấu hình", "Executor không hỗ trợ clipboard", 3) return end
	local ok, err = pcall(setclipboard, serialize(Library.Flags))
	Library:Notify("Cấu hình", ok and "Đã sao chép vào clipboard" or ("Lỗi: " .. tostring(err)), 3)
end)
cfgBtn("🩺  Báo Cáo Chẩn Đoán", 4, function() if Library.Diagnose then Library.Diagnose() end end)
cfgBtn("✕  Đóng", 5, function() cfgPanel.Visible = false end)

chip("⇅ Cấu hình", 96, function() cfgPanel.Visible = not cfgPanel.Visible end)
chip("↺ Đặt lại", 84, function()
	for k, v in pairs(Library.Defaults) do if Library._setters[k] then Library._setters[k](v) end end
	Library:Notify("Cấu hình", "Đã đặt lại về mặc định", 3)
end)
------------------------------------------------------------------ CHỨC NĂNG THẬT
Library:OnChange("MenuScale", function() layout() end)
Library:OnChange("MenuKeybind", function(v) keyHint.Text = (tostring(v):gsub("Left", "L"):gsub("Right", "R"):gsub("Control", "Ctrl")) end)
Library:OnChange("InterfaceTheme", function(v)
	C.Accent = THEMES[v] or C.Accent
	logoBtn.BackgroundColor3 = C.Accent
	for _, t in ipairs(Library._tabs) do t.bar.BackgroundColor3 = C.Accent; t.badge.TextColor3 = C.Accent end
	for _, f in ipairs(Library._refresh) do pcall(f) end
end)
connect(UIS.InputBegan, function(i, gp)
	if gp or UIS:GetFocusedTextBox() then return end
	local ok, code = pcall(function() return Enum.KeyCode[Library.Flags.MenuKeybind or "LeftControl"] end)
	if ok and code and i.KeyCode == code then Library:Toggle() end
end)

-- tắt tự tải thì không tự lưu, nhưng riêng lựa chọn AutoLoad vẫn phải được ghi nhớ
Library:OnChange("AutoLoad", function(on)
	if autosave or closed then return end
	Library.ConfigStatus = on and "Đã bật lại Tự tải cho lần sau. Phiên này chưa tự lưu: bấm Lưu hoặc Tải."
		or "Tự tải đang TẮT: không tự lưu, file cũ được giữ nguyên. Bấm Lưu hoặc Tải."
	local t, err = readSaved()
	if err or t.AutoLoad == tostring(on) then return end
	t.AutoLoad = tostring(on)
	local ok, why = writeConfig(t)
	if not ok then Library:ReportError("AutoLoad", why) end
end)

-- bay tới đảo / NPC (chỉ bay, xong tự tắt công tắc). Tắt công tắc giữa chừng sẽ dừng bay.
local function flyToggle(key, kind, getFolder, selKey, offset)
	local token, mine = 0, nil
	Library:OnChange(key, function(on)
		token = token + 1
		local my = token
		if not on then
			if mine and curTween == mine then stopFly() end
			mine = nil
			return
		end
		local function fail(msg) Library:Notify("Dịch chuyển", msg, 4); Library:Set(key, false) end
		local name, folder = tostring(Library.Flags[selKey]), getFolder()
		if name == "Không" then return fail("Chưa chọn " .. kind) end
		if not folder then return fail("Map chưa có danh sách " .. kind .. " (chưa tải xong?)") end
		local inst = folder:FindFirstChild(name)
		if not inst then return fail(kind .. " '" .. name .. "' không còn trên map - bấm Làm mới danh sách") end
		local pv = pivotOf(inst)
		if not pv then return fail(kind .. " '" .. name .. "' chưa có vị trí hợp lệ (có thể chưa tải)") end
		mine = flyTo(offset(pv), function(arrived)
			if my ~= token then return end
			mine = nil
			Library:Notify("Dịch chuyển", arrived and ("Đã tới " .. name) or "Đã dừng bay", 3)
			Library:Set(key, false)
		end)
		if not mine then return fail("Nhân vật chưa sẵn sàng") end
		Library:Notify("Dịch chuyển", "Đang bay tới " .. name, 3)
	end)
end
flyToggle("TeleportToIsland", "đảo", mapFolder, "TPIsland", function(pv) return pv + Vector3.new(0, 200, 0) end)
flyToggle("TeleportToNPC", "NPC", npcFolder, "TPNpc", function(pv) return pv * CFrame.new(0, 3, 6) end)

-- hiển thị
do
	local backup
	local function applyFB()
		Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = 2, 14, 1e5, false
		Lighting.Ambient = Color3.new(1, 1, 1)
	end
	Library:OnChange("FullBright", function(on)
		if on then
			backup = backup or { Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient }
			applyFB()
		elseif backup then
			Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient = table.unpack(backup)
			backup = nil -- lần bật sau lưu lại ánh sáng mới nhất
		end
	end)
	-- game (đổi ngày/đêm, sương mù) có thể ghi đè ánh sáng: giữ lại khi công tắc còn bật
	loop("FullBright", 0.5, function()
		if Library.Flags.FullBright and backup and (Lighting.ClockTime ~= 14 or Lighting.FogEnd < 1e5 or Lighting.GlobalShadows) then applyFB() end
	end)
end
do
	local origQuality
	Library:OnChange("FPSBoost", function(on)
		local ok, err = pcall(function()
			local r = settings().Rendering
			if on then
				origQuality = origQuality or r.QualityLevel
				r.QualityLevel = Enum.QualityLevel.Level01
			elseif origQuality then
				r.QualityLevel = origQuality
				origQuality = nil
			end
		end)
		if not ok and on then Library:Set("FPSBoost", false); Library:ReportError("FPSBoost", "Executor không cho đổi đồ hoạ: " .. tostring(err)) end
	end)
end
Library:OnChange("BlackScreen", function(on)
	local ok, err = pcall(function() RunService:Set3dRenderingEnabled(not on) end)
	if not ok and on then Library:Set("BlackScreen", false); Library:ReportError("BlackScreen", err) end
end)

-- Geppo
connect(UIS.JumpRequest, function()
	if Library.Flags.InfGeppo then local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)

-- ESP người chơi (Highlight)
do
	local hl = {}
	local function clear() for p, h in pairs(hl) do h:Destroy(); hl[p] = nil end end
	Library._cleanups[#Library._cleanups + 1] = clear
	loop("ESP_Players", 1, function()
		if Library.Flags.ESP_Players then
			for p, h in pairs(hl) do if not p.Parent then h:Destroy(); hl[p] = nil end end -- người đã rời server
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and p.Character and (not hl[p] or hl[p].Parent ~= p.Character) then
					if hl[p] then hl[p]:Destroy() end
					hl[p] = new("Highlight", { FillColor = C.Accent, FillTransparency = 0.6, OutlineColor = Color3.new(1, 1, 1) }, p.Character)
				end
			end
		elseif next(hl) then clear() end
	end)
end

-- bay + tốc độ + nhảy + đi trên nước
do
	local bv, plat, defWS, defJP, defUseJP = nil, nil, nil, nil, nil
	local function cleanupMovement()
		if bv then bv:Destroy(); bv = nil end
		if plat then plat:Destroy(); plat = nil end
		local h = hum()
		if h then
			if defWS ~= nil then h.WalkSpeed = defWS end
			if defJP ~= nil then h.JumpPower = defJP; h.UseJumpPower = defUseJP end
		end
		defWS, defJP, defUseJP = nil, nil, nil
	end
	Library._cleanups[#Library._cleanups + 1] = cleanupMovement
	-- nhân vật mới có chỉ số gốc riêng; bỏ các lực/platform gắn với nhân vật cũ
	connect(LP.CharacterAdded, function()
		if bv then bv:Destroy(); bv = nil end
		if plat then plat:Destroy(); plat = nil end
		defWS, defJP, defUseJP = nil, nil, nil
	end)
	Library:OnChange("WalkOnWater", function(on)
		if not on and plat then plat:Destroy(); plat = nil end
	end)
	Library:OnChange("Fly", function(on)
		if not on and bv then bv:Destroy(); bv = nil end
	end)
	Library:OnChange("ChangeWalkSpeed", function(on)
		if not on and defWS ~= nil then local h = hum(); if h then h.WalkSpeed = defWS end; defWS = nil end
	end)
	Library:OnChange("ChangeJumpPower", function(on)
		if not on and defJP ~= nil then local h = hum(); if h then h.JumpPower = defJP; h.UseJumpPower = defUseJP end; defJP, defUseJP = nil, nil end
	end)
	connect(RunService.Heartbeat, function()
		local r, h = hrp(), hum()
		if not (r and h) then return end
		if Library.Flags.Fly then
			if not bv or bv.Parent ~= r then
				if bv then bv:Destroy() end
				bv = new("BodyVelocity", { MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero }, r)
			end
			local camera = workspace.CurrentCamera
			if not camera then bv.Velocity = Vector3.zero; return end
			local cf = camera.CFrame
			local m = h.MoveDirection
			local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			local rgt = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
			local f = (fwd.Magnitude > 0) and m:Dot(fwd.Unit) or 0
			local rr = (rgt.Magnitude > 0) and m:Dot(rgt.Unit) or 0
			bv.Velocity = (cf.LookVector * f + cf.RightVector * rr) * (Library.Flags.FlySpeed or 175)
		elseif bv then bv:Destroy(); bv = nil end

		if Library.Flags.ChangeWalkSpeed then
			if defWS == nil then defWS = h.WalkSpeed end
			h.WalkSpeed = Library.Flags.InputWalkSpeed or 16
		elseif defWS ~= nil then h.WalkSpeed = defWS; defWS = nil end
		if Library.Flags.ChangeJumpPower then
			if defJP == nil then defJP, defUseJP = h.JumpPower, h.UseJumpPower end
			h.UseJumpPower = true; h.JumpPower = Library.Flags.InputJumpPower or 50
		elseif defJP ~= nil then h.JumpPower = defJP; h.UseJumpPower = defUseJP; defJP, defUseJP = nil, nil end

		if Library.Flags.WalkOnWater then
			local m = mapFolder(); local base = m and m:FindFirstChild("WaterBase-Plane")
			if base and base:IsA("BasePart") then
				local y = base.Position.Y + base.Size.Y / 2
				if not plat or not plat.Parent then plat = new("Part", { Size = Vector3.new(14, 1, 14), Anchored = true, Transparency = 1, CanCollide = true }, workspace) end
				if r.Position.Y < y + 10 then plat.Position = Vector3.new(r.Position.X, y - 0.5, r.Position.Z) else plat.Position = Vector3.new(0, -1e4, 0) end
			end
		elseif plat then plat:Destroy(); plat = nil end
	end)
	Library:OnChange("WalkOnWater", function(on)
		local m = mapFolder()
		if on and not (m and m:FindFirstChild("WaterBase-Plane")) then Library:Notify("Walk On Water", "Chưa thấy mặt nước (Map.WaterBase-Plane) nên chưa hoạt động", 4) end
	end)
end


-- ===== CHỨC NĂNG BỔ SUNG (thử nghiệm, phụ thuộc cấu trúc game Blox Fruits) =====
local RS = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local function commQuiet(...)
	local a = table.pack(...)
	local ok, r = pcall(function() return RS.Remotes.CommF_:InvokeServer(table.unpack(a, 1, a.n)) end)
	local key = "Remote " .. tostring(a[1])
	if not ok then Library:ReportError(key, r) return nil end
	Library.Errors[key] = nil
	return r
end
-- chống AFK
connect(LP.Idled, function() pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end)

-- Tự bật Buso
loop("AutoUseBuso", 2, function()
	if Library.Flags.AutoUseBuso then
		local c = char()
		if c and not c:FindFirstChild("HasBuso") then commQuiet("Buso") end
	end
end)

-- Random trái ác quỷ
loop("AutoRandomFruit", 1, function()
	if Library.Flags.AutoRandomFruit then commQuiet("Cousin", "Buy"); task.wait(3) end
end)

-- Đánh quái gần nhất: bay lên trên đầu quái + cầm vũ khí đã chọn + click
local function nearestEnemy()
	local r, best, bd = hrp(), nil, math.huge
	local folder = workspace:FindFirstChild("Enemies")
	if not (r and folder) then return end
	for _, e in ipairs(folder:GetChildren()) do
		local h, er = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
		if h and er and h.Health > 0 then
			local d = (er.Position - r.Position).Magnitude
			if d < bd then best, bd = e, d end
		end
	end
	return best
end
local function equipWeapon()
	local c, h = char(), hum()
	if not (c and h) then return end
	for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.ToolTip == Library.Flags.FarmWeapon then return end end
	for _, t in ipairs(LP.Backpack:GetChildren()) do
		if t:IsA("Tool") and t.ToolTip == Library.Flags.FarmWeapon then h:EquipTool(t) return end
	end
end
-- ===== AUTO CLICK + FAST ATTACK =====
local lastSwing = 0
local function clickOnce()
	if tick() - lastSwing < 0.1 or UIS:GetFocusedTextBox() then return end
	lastSwing = tick()
	local c = char()
	local tool = c and c:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool:Activate() end) end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(1280, 672))
		VirtualUser:Button1Up(Vector2.new(1280, 672))
	end)
end
loop("AutoClick", 0.1, function()
	if Library.Flags.AutoClick then clickOnce() end
end)

do
	local regAttack, regHit
	local function findRemotes()
		local m = RS:FindFirstChild("Modules")
		local net = m and m:FindFirstChild("Net")
		regAttack = net and net:FindFirstChild("RE/RegisterAttack")
		regHit = net and net:FindFirstChild("RE/RegisterHit")
		return regAttack and regHit
	end
	local HIT_PARTS = { "RightLowerArm", "RightUpperArm", "LeftLowerArm", "LeftUpperArm", "RightHand", "LeftHand", "HumanoidRootPart" }
	local warned = false
	loop("FastAttack", 0.12, function()
		if not Library.Flags.FastAttack then warned = false return end
		if not findRemotes() then
			if not warned then warned = true; Library:Notify("Fast Attack", "Không thấy remote RegisterAttack / RegisterHit (game có thể đã đổi)", 6) end
			return
		end
		local c, r, h = char(), hrp(), hum()
		local tool = c and c:FindFirstChildOfClass("Tool")
		local folder = workspace:FindFirstChild("Enemies")
		if not (r and h and h.Health > 0 and tool and folder) then return end
		if tool.ToolTip ~= "Melee" and tool.ToolTip ~= "Sword" then return end
		local range, targets, first = Library.Flags.AttackRange or 55, {}, nil
		for _, mob in ipairs(folder:GetChildren()) do
			local mh, mr = mob:FindFirstChildOfClass("Humanoid"), mob:FindFirstChild("HumanoidRootPart")
			if mh and mr and mh.Health > 0 and (mr.Position - r.Position).Magnitude <= range then
				local part
				for _, n in ipairs(HIT_PARTS) do part = mob:FindFirstChild(n); if part then break end end
				part = part or mr
				targets[#targets + 1] = { mob, part }
				first = first or part
				if #targets >= 30 then break end
			end
		end
		if not first then return end
		regAttack:FireServer(0)
		regHit:FireServer(first, targets)
	end)
end

connect(RunService.Heartbeat, function()
	if not Library.Flags.AutoKillMonster then return end
	local r = hrp(); if not r then return end
	local e = nearestEnemy(); if not e then return end
	local er = e:FindFirstChild("HumanoidRootPart")
	equipWeapon()
	local up = math.max(Library.Flags.Distance_Y or 15, 5)
	r.CFrame = CFrame.new(er.Position + Vector3.new(0, up, 0), er.Position)
	r.AssemblyLinearVelocity = Vector3.zero
	clickOnce()
end)

-- ESP trái ác quỷ rơi trên map (Highlight)
do
	local marks = {}
	local function clear() for o, h in pairs(marks) do h:Destroy(); marks[o] = nil end end
	Library._cleanups[#Library._cleanups + 1] = clear
	loop("ESP_DevilFruit", 1.5, function()
		if Library.Flags.ESP_DevilFruit then
			for _, o in ipairs(workspace:GetChildren()) do
				if (o:IsA("Tool") or o:IsA("Model")) and string.find(o.Name, "Fruit") and not marks[o] then
					marks[o] = new("Highlight", { FillColor = Color3.fromRGB(255, 200, 60), FillTransparency = 0.4, OutlineColor = Color3.new(1, 1, 1), DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, o)
				end
			end
			for o, h in pairs(marks) do if not o.Parent then h:Destroy(); marks[o] = nil end end
		elseif next(marks) then clear() end
	end)
end


-- ===== AUTO FARM LEVEL + AUTO RAID =====
-- Dữ liệu quest ghi theo trí nhớ (tên quest / chỉ số / tọa độ NPC), CHƯA kiểm chứng trong game.
local V3 = Vector3.new
local QUESTS = {
	[1] = {
		{0, "Bandit", "BanditQuest1", 1, V3(1059, 17, 1550)}, {15, "Monkey", "JungleQuest", 1, V3(-1598, 37, 153)},
		{20, "Gorilla", "JungleQuest", 2, V3(-1598, 37, 153)}, {30, "Pirate", "BuggyQuest1", 1, V3(-1141, 4, 3831)},
		{40, "Brute", "BuggyQuest1", 2, V3(-1141, 4, 3831)}, {60, "Desert Bandit", "DesertQuest", 1, V3(894, 5, 4392)},
		{75, "Desert Officer", "DesertQuest", 2, V3(894, 5, 4392)}, {90, "Snow Bandit", "SnowQuest", 1, V3(1389, 87, -1297)},
		{100, "Snowman", "SnowQuest", 2, V3(1389, 87, -1297)}, {120, "Chief Petty Officer", "MarineQuest2", 1, V3(-5039, 27, 4324)},
		{150, "Sky Bandit", "SkyQuest", 1, V3(-4839, 717, -2619)}, {175, "Dark Master", "SkyQuest", 2, V3(-4839, 717, -2619)},
		{190, "Prisoner", "PrisonerQuest", 1, V3(5308, 1, 475)}, {210, "Dangerous Prisoner", "PrisonerQuest", 2, V3(5308, 1, 475)},
		{250, "Toga Warrior", "ColosseumQuest", 1, V3(-1580, 6, -2986)}, {275, "Gladiator", "ColosseumQuest", 2, V3(-1580, 6, -2986)},
		{300, "Military Soldier", "MagmaQuest", 1, V3(-5313, 10, 8515)}, {325, "Military Spy", "MagmaQuest", 2, V3(-5313, 10, 8515)},
		{375, "Fishman Warrior", "FishmanQuest", 1, V3(61122, 18, 1567)}, {400, "Fishman Commando", "FishmanQuest", 2, V3(61122, 18, 1567)},
		{450, "God's Guard", "SkyExp1Quest", 1, V3(-4721, 845, -1951)}, {475, "Shanda", "SkyExp1Quest", 2, V3(-4721, 845, -1951)},
		{525, "Royal Squad", "SkyExp2Quest", 1, V3(-7906, 5545, -380)}, {550, "Royal Soldier", "SkyExp2Quest", 2, V3(-7906, 5545, -380)},
		{625, "Galley Pirate", "FountainQuest", 1, V3(5258, 39, 4052)}, {650, "Galley Captain", "FountainQuest", 2, V3(5258, 39, 4052)},
	},
	[2] = {
		{700, "Raider", "Area1Quest", 1, V3(-427, 73, 1835)}, {725, "Mercenary", "Area1Quest", 2, V3(-427, 73, 1835)},
		{775, "Swan Pirate", "Area2Quest", 1, V3(635, 73, 919)}, {800, "Factory Staff", "Area2Quest", 2, V3(635, 73, 919)},
		{875, "Marine Lieutenant", "MarineQuest3", 1, V3(-2440, 73, -3217)}, {900, "Marine Captain", "MarineQuest3", 2, V3(-2440, 73, -3217)},
		{950, "Zombie", "ZombieQuest", 1, V3(-5497, 48, -795)}, {975, "Vampire", "ZombieQuest", 2, V3(-5497, 48, -795)},
		{1000, "Snow Trooper", "SnowMountainQuest", 1, V3(609, 401, -5372)}, {1050, "Winter Warrior", "SnowMountainQuest", 2, V3(609, 401, -5372)},
		{1100, "Lab Subordinate", "IceSideQuest", 1, V3(-6064, 15, -4902)}, {1125, "Horned Warrior", "IceSideQuest", 2, V3(-6064, 15, -4902)},
		{1175, "Magma Ninja", "FireSideQuest", 1, V3(-5428, 15, -5299)}, {1200, "Lava Pirate", "FireSideQuest", 2, V3(-5428, 15, -5299)},
		{1250, "Ship Deckhand", "ShipQuest1", 1, V3(1037, 125, 32911)}, {1275, "Ship Engineer", "ShipQuest1", 2, V3(1037, 125, 32911)},
		{1300, "Ship Steward", "ShipQuest2", 1, V3(968, 125, 33244)}, {1325, "Ship Officer", "ShipQuest2", 2, V3(968, 125, 33244)},
		{1350, "Arctic Warrior", "FrostQuest", 1, V3(5669, 28, -6482)}, {1375, "Snow Lurker", "FrostQuest", 2, V3(5669, 28, -6482)},
		{1425, "Sea Soldier", "ForgottenQuest", 1, V3(-3054, 236, -10147)}, {1450, "Water Fighter", "ForgottenQuest", 2, V3(-3054, 236, -10147)},
	},
	[3] = {
		{1500, "Pirate Millionaire", "PiratePortQuest", 1, V3(-290, 43, 5577)}, {1525, "Pistol Billionaire", "PiratePortQuest", 2, V3(-290, 43, 5577)},
		{1575, "Dragon Crew Warrior", "AmazonQuest", 1, V3(5832, 51, -1101)}, {1600, "Dragon Crew Archer", "AmazonQuest", 2, V3(5832, 51, -1101)},
		{1625, "Female Islander", "AmazonQuest2", 1, V3(5448, 602, 751)}, {1650, "Giant Islander", "AmazonQuest2", 2, V3(5448, 602, 751)},
		{1700, "Marine Commodore", "MarineTreeIsland", 1, V3(2180, 29, -6738)}, {1725, "Marine Rear Admiral", "MarineTreeIsland", 2, V3(2180, 29, -6738)},
		{1775, "Fishman Raider", "DeepForestIsland3", 1, V3(-10582, 331, -8757)}, {1800, "Fishman Captain", "DeepForestIsland3", 2, V3(-10582, 331, -8757)},
		{1825, "Forest Pirate", "DeepForestIsland", 1, V3(-13232, 333, -7631)}, {1850, "Mythological Pirate", "DeepForestIsland", 2, V3(-13232, 333, -7631)},
		{1900, "Jungle Pirate", "DeepForestIsland2", 1, V3(-12682, 391, -9901)}, {1925, "Musketeer Pirate", "DeepForestIsland2", 2, V3(-12682, 391, -9901)},
		{1975, "Reborn Skeleton", "HauntedQuest1", 1, V3(-9479, 141, 5566)}, {2000, "Living Zombie", "HauntedQuest1", 2, V3(-9479, 141, 5566)},
		{2025, "Demonic Soul", "HauntedQuest2", 1, V3(-9516, 172, 6078)}, {2050, "Posessed Mummy", "HauntedQuest2", 2, V3(-9516, 172, 6078)},
		{2075, "Peanut Scout", "NutsIslandQuest", 1, V3(-2105, 38, -10194)}, {2100, "Peanut President", "NutsIslandQuest", 2, V3(-2105, 38, -10194)},
		{2125, "Ice Cream Chef", "IceCreamIslandQuest", 1, V3(-820, 65, -10965)}, {2150, "Ice Cream Commander", "IceCreamIslandQuest", 2, V3(-820, 65, -10965)},
		{2200, "Cookie Crafter", "CakeQuest1", 1, V3(-2022, 37, -12029)}, {2225, "Cake Guard", "CakeQuest1", 2, V3(-2022, 37, -12029)},
		{2250, "Baking Staff", "CakeQuest2", 1, V3(-1928, 37, -12842)}, {2275, "Head Baker", "CakeQuest2", 2, V3(-1928, 37, -12842)},
		{2300, "Cocoa Warrior", "ChocQuest1", 1, V3(233, 29, -12201)}, {2325, "Chocolate Bar Battler", "ChocQuest1", 2, V3(233, 29, -12201)},
		{2350, "Sweet Thief", "ChocQuest2", 1, V3(150, 25, -12775)}, {2375, "Candy Rebel", "ChocQuest2", 2, V3(150, 25, -12775)},
		{2400, "Candy Pirate", "CandyQuest1", 1, V3(-1150, 20, -14446)}, {2425, "Snow Demon", "CandyQuest1", 2, V3(-1150, 20, -14446)},
	},
}

local farmMob = nil
-- Đối chiếu bảng quest với module ReplicatedStorage.Quests của game: sửa cấp độ/tên quái, bỏ quest không tồn tại
do
	local ok, mod = pcall(function() return require(RS:WaitForChild("Quests", 5)) end)
	if ok and type(mod) == "table" then
		local good, bad = 0, 0
		Library.QuestCheck = { found = true, invalid = {} }
		for _, list in pairs(QUESTS) do
			for _, q in ipairs(list) do
				local qd = mod[q[3]] and mod[q[3]][q[4]]
				local mobName
				if type(qd) == "table" and type(qd.Task) == "table" then mobName = next(qd.Task) end
				if mobName then
					q[2] = mobName
					if type(qd.LevelReq) == "number" then q[1] = qd.LevelReq end
					good = good + 1
				else
					q.invalid = true; bad = bad + 1
					table.insert(Library.QuestCheck.invalid, q[3] .. "#" .. q[4] .. " (" .. q[2] .. ")")
				end
			end
			table.sort(list, function(x, y) return x[1] < y[1] end)
		end
		Library.QuestCheck.good, Library.QuestCheck.bad = good, bad
		Library:Notify("Farm Level", ("Quest khớp game: %d, bỏ qua: %d"):format(good, bad), 5)
	else
		Library.QuestCheck = { found = false, err = tostring(mod) }
		Library:Notify("Farm Level", "Không đọc được module Quests, dùng dữ liệu cũ (chưa kiểm chứng)", 5)
	end
end
if closed then return Library end -- menu bị gỡ trong lúc chờ module Quests
pcall(function()
	if type(sethiddenproperty) ~= "function" then return end
	local old = type(gethiddenproperty) == "function" and gethiddenproperty(LP, "SimulationRadius")
	sethiddenproperty(LP, "SimulationRadius", math.huge)
	if old then Library._cleanups[#Library._cleanups + 1] = function() sethiddenproperty(LP, "SimulationRadius", old) end end
end)

-- bay và chờ tới nơi; dừng nếu công tắc bị tắt
local function flyWait(cf, flag, maxT)
	local fin = false
	if not flyTo(cf, function() fin = true end) then return false end
	local t = 0
	repeat task.wait(0.1); t = t + 0.1 until fin or not Library.Flags[flag] or t > (maxT or 120)
	if not fin or not Library.Flags[flag] then stopFly() end
	local r = hrp()
	return r ~= nil and (r.Position - cf.Position).Magnitude < 30
end
local function matchMob(n, mob) return n == mob or n:sub(1, #mob + 2) == mob .. " [" end
local function findMob(mob)
	local r, best, bd = hrp(), nil, math.huge
	local folder = workspace:FindFirstChild("Enemies")
	if not (r and folder) then return end
	for _, e in ipairs(folder:GetChildren()) do
		local h, er = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
		if h and er and h.Health > 0 and matchMob(e.Name, mob) then
			local d = (er.Position - r.Position).Magnitude
			if d < bd then best, bd = e, d end
		end
	end
	return best
end
local function spawnPos(mob)
	local wo = workspace:FindFirstChild("_WorldOrigin")
	local f = wo and wo:FindFirstChild("EnemySpawns")
	if not f then return end
	for _, c in ipairs(f:GetChildren()) do if matchMob(c.Name, mob) and c:IsA("BasePart") then return c.Position end end
end
local function questActive(mob)
	local ok, res = pcall(function()
		local q = LP.PlayerGui.Main.Quest
		return q.Visible and string.find(q.Container.QuestTitle.Title.Text, mob, 1, true) ~= nil
	end)
	return ok and res == true
end
local function questVisible() local ok, v = pcall(function() return LP.PlayerGui.Main.Quest.Visible end); return ok and v end
local function pickQuest()
	local lv, list, best = dataVal("Level") or 1, QUESTS[SEA], nil
	if not list then return end
	for _, q in ipairs(list) do if not q.invalid and q[1] <= lv then best = q end end
	return best
end

local noQuestWarned, startFails, questRetryAt = false, 0, 0
local function farmLevelStep()
	if tick() < questRetryAt then
		task.wait(math.min(1, questRetryAt - tick()))
		return
	end
	local q = pickQuest()
	if not q then
		if not noQuestWarned then noQuestWarned = true; Library:Notify("Farm Level", "Không có quest hợp lệ cho cấp độ/biển này", 4) end
		task.wait(3) return
	end
	local mob, qname, qi, qpos = q[2], q[3], q[4], q[5]
	local r = hrp(); if not r then task.wait(1) return end
	if not questActive(mob) then
		farmMob = nil
		if questVisible() then commQuiet("AbandonQuest"); task.wait(0.5) end
		if (r.Position - qpos).Magnitude > 40 then
			if not flyWait(CFrame.new(qpos + V3(0, 3, 0)), "AutoFarmLevel", 180) then return end
		end
		commQuiet("StartQuest", qname, qi)
		task.wait(1)
		if questActive(mob) then
			startFails, questRetryAt = 0, 0
		else
			startFails = startFails + 1
			if startFails >= 4 then
				startFails = 0
				questRetryAt = tick() + 12
				Library:Notify("Farm Level", "NPC chưa xác nhận nhiệm vụ " .. qname .. ". Tạm chờ 12 giây rồi thử lại; Auto Farm vẫn bật.", 6)
			end
		end
		return
	end
	local e = findMob(mob)
	if e then
		farmMob = e
		local h, er = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
		local up = math.max(Library.Flags.Distance_Y or 15, 5)
		if er and (r.Position - er.Position).Magnitude > 120 then
			if not flyWait(CFrame.new(er.Position + V3(0, up, 0)), "AutoFarmLevel", 120) then return end
		end
		local t = 0
		while Library.Flags.AutoFarmLevel and h and h.Health > 0 and e.Parent and t < 30 and questActive(mob) do task.wait(0.2); t = t + 0.2 end
	else
		farmMob = nil
		local sp = spawnPos(mob) or qpos
		flyWait(CFrame.new(sp + V3(0, 40, 0)), "AutoFarmLevel", 120)
		task.wait(1.5)
	end
end
task.spawn(function()
	while gui.Parent do
		if Library.Flags.AutoFarmLevel then
			local ok, err = pcall(farmLevelStep)
			if ok then Library.Errors.AutoFarmLevel = nil else Library:ReportError("AutoFarmLevel", err); task.wait(1) end
			task.wait(0.2)
		else
			if not Library.Flags.AutoFarmRaid then farmMob = nil end
			noQuestWarned = false
			startFails, questRetryAt = 0, 0
			task.wait(0.5)
		end
	end
end)

-- giữ vị trí trên đầu quái, gom quái, đánh
local lastClick = 0
local FARM_KEYS = { AutoFarmLevel = true, AutoFarmRaid = true }
connect(RunService.Heartbeat, function()
	local active = false
	for k in pairs(FARM_KEYS) do if Library.Flags[k] then active = true break end end
	if not active or not farmMob then return end
	local r = hrp()
	local er = farmMob:FindFirstChild("HumanoidRootPart")
	local h = farmMob:FindFirstChildOfClass("Humanoid")
	if not (r and er and h and h.Health > 0) then return end
	equipWeapon()
	local up = math.max(Library.Flags.Distance_Y or 15, 5)
	r.CFrame = CFrame.new(er.Position + V3(0, up, 0), er.Position)
	r.AssemblyLinearVelocity = V3(0, 0, 0)
	if Library.Flags.BringMob then
		local n, cap = 0, Library.Flags.BringMobCount or 8
		for _, o in ipairs(workspace.Enemies:GetChildren()) do
			if n >= cap then break end
			local oh, orr = o:FindFirstChildOfClass("Humanoid"), o:FindFirstChild("HumanoidRootPart")
			if o ~= farmMob and oh and orr and oh.Health > 0 and o.Name == farmMob.Name and (orr.Position - er.Position).Magnitude < 350 then
				orr.CFrame = er.CFrame; orr.CanCollide = false; n = n + 1
			end
		end
	end
	if tick() - lastClick > 0.12 then
		lastClick = tick()
		clickOnce()
	end
end)

-- ===== AUTO RAID =====
local function raidIslands()
	local t = {}
	local wo = workspace:FindFirstChild("_WorldOrigin")
	local loc = wo and wo:FindFirstChild("Locations")
	if loc then for _, c in ipairs(loc:GetChildren()) do local n = tonumber(c.Name:match("^Island (%d)")); if n then t[n] = c end end end
	return t
end
local function raidActive() return next(raidIslands()) ~= nil end
local function findChip()
	local c = char()
	local t = c and c:FindFirstChild("Special Microchip") or LP.Backpack:FindFirstChild("Special Microchip")
	return t
end
local function pressSummon()
	local m = mapFolder(); if not m then return false end
	local holder
	if SEA == 2 then local ci = m:FindFirstChild("CircleIsland"); holder = ci and ci:FindFirstChild("RaidSummon")
	else local bc = m:FindFirstChild("Boat Castle"); holder = bc and bc:FindFirstChild("RaidSummon2") end
	local btn = holder and holder:FindFirstChild("Button")
	local main = btn and btn:FindFirstChild("Main")
	local cd = main and main:FindFirstChild("ClickDetector")
	if not (cd and type(fireclickdetector) == "function") then return false end
	local r = hrp()
	if r and (r.Position - main.Position).Magnitude > 40 then
		if not flyWait(CFrame.new(main.Position + V3(0, 6, 0)), "AutoStartRaid", 120) then return false end
	end
	fireclickdetector(cd)
	return true
end
local raidIdx, lastAwaken = 1, 0
local function raidStep()
	local active = raidActive()
	if not active then raidIdx = 1; if Library.Flags.AutoFarmRaid and not Library.Flags.AutoFarmLevel then farmMob = nil end end
	if Library.Flags.AutoBuyChip and not active and not findChip() then
		commQuiet("RaidsNpc", "Select", Library.Flags.RaidChip or "Flame")
		task.wait(1.5)
	end
	if Library.Flags.AutoStartRaid and not active then
		local chip = findChip()
		if chip then
			local h = hum(); if h and chip.Parent ~= char() then h:EquipTool(chip) end
			if pressSummon() then task.wait(4) end
		end
	end
	if Library.Flags.AutoFarmRaid and active then
		local e = nearestEnemy()
		if e then
			farmMob = e
			local h = e:FindFirstChildOfClass("Humanoid")
			local t = 0
			while Library.Flags.AutoFarmRaid and h and h.Health > 0 and e.Parent and t < 20 do task.wait(0.2); t = t + 0.2 end
		else
			farmMob = nil
			local isl = raidIslands()
			local part = isl[raidIdx] or isl[1]
			local pv = part and pivotOf(part)
			if pv then flyWait(pv + V3(0, 60, 0), "AutoFarmRaid", 40) end
			task.wait(2)
			if not nearestEnemy() then raidIdx = math.min(raidIdx + 1, 5) end
		end
	end
	if Library.Flags.AutoAwakeFruit and not active and tick() - lastAwaken > 10 then
		lastAwaken = tick()
		commQuiet("Awakener", "Check"); commQuiet("Awakener", "Awaken")
	end
end
task.spawn(function()
	while gui.Parent do
		if Library.Flags.AutoBuyChip or Library.Flags.AutoStartRaid or Library.Flags.AutoFarmRaid or Library.Flags.AutoAwakeFruit then
			local ok, err = pcall(raidStep)
			if ok then Library.Errors.Raid = nil else Library:ReportError("Raid", err); task.wait(1) end
		end
		task.wait(0.5)
	end
end)


-- ===== KHUNG CHỨC NĂNG: kiểm tra điều kiện, pcall, tắt là dừng, trạng thái thật =====
Library.Features = {}
local function featFail(key, msg)
	local F = Library.Features[key]
	F.Enabled, F.Error, F.Status = false, tostring(msg), "Lỗi: " .. tostring(msg)
	warn("[Obito] " .. key .. ": " .. tostring(msg))
	Library:Notify("Lỗi " .. key, tostring(msg), 5)
	Library:Set(key, false)
end
-- def = { check = fn -> ok, msg ; step = fn -> chuỗi trạng thái ; interval ; onStop }
function Library:Feature(key, def)
	local F = { Enabled = false, Status = "Chưa khởi tạo", Error = nil, token = 0 }
	self.Features[key] = F
	self:OnChange(key, function(on)
		F.token = F.token + 1
		local my = F.token
		if not on then
			F.Enabled = false
			if F.Error == nil then F.Status = "Đã tắt" end
			if def.onStop then pcall(def.onStop) end
			return
		end
		F.Enabled, F.Error, F.Status = true, nil, "Đang khởi tạo"
		if def.check then
			local ok, good, msg = pcall(def.check)
			if not ok then featFail(key, good) return end
			if not good then featFail(key, msg or "Không đủ điều kiện") return end
		end
		F.Status = "Đang chạy"
		task.spawn(function()
			local errs = 0
			while gui.Parent and F.token == my and Library.Flags[key] do
				local ok, res = pcall(def.step, F)
				if ok then
					errs = 0
					if F.token == my and res then F.Status = tostring(res) end
				else
					errs = errs + 1
					F.Status = "Lỗi tạm thời (" .. errs .. "/5): " .. tostring(res)
					if errs >= 5 then featFail(key, res) return end
				end
				task.wait(def.interval or 1)
			end
		end)
	end)
end

-- ----- tìm / đánh boss theo tên (dùng chung engine farmMob) -----
local function findEnemyNamed(names)
	local r, best, bd = hrp(), nil, math.huge
	local folder = workspace:FindFirstChild("Enemies")
	if not (r and folder) then return end
	for _, e in ipairs(folder:GetChildren()) do
		local h, er = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
		if h and er and h.Health > 0 then
			for _, n in ipairs(names) do
				if matchMob(e.Name, n) then
					local d = (er.Position - r.Position).Magnitude
					if d < bd then best, bd = e, d end
					break
				end
			end
		end
	end
	return best
end
local lastHop = 0
local function hopMaybe() if tick() - lastHop > 25 then lastHop = tick(); hop("Desc") end end
local function huntFeature(key, label, names, opts)
	opts = opts or {}
	FARM_KEYS[key] = true
	Library:Feature(key, {
		interval = 0.5,
		check = function()
			if opts.sea and SEA ~= opts.sea then return false, "Cần ở Biển " .. opts.sea end
			return true
		end,
		step = function()
			local e = findEnemyNamed(names)
			local r = hrp()
			if not r then return "Chờ nhân vật" end
			if not e then
				farmMob = nil
				if opts.spawn then
					for _, n in ipairs(names) do
						local sp = spawnPos(n)
						if sp then flyWait(CFrame.new(sp + V3(0, 40, 0)), key, 90); return "Đang bay tới điểm spawn " .. n end
					end
				end
				if opts.hop and Library.Flags[opts.hop] then hopMaybe(); return "Không thấy " .. label .. " - đang đổi server" end
				return "Không thấy " .. label .. " trong server"
			end
			local er, h = e:FindFirstChild("HumanoidRootPart"), e:FindFirstChildOfClass("Humanoid")
			if (r.Position - er.Position).Magnitude > 120 then
				flyWait(CFrame.new(er.Position + V3(0, math.max(Library.Flags.Distance_Y or 15, 5), 0)), key, 120)
				return "Đang bay tới " .. e.Name
			end
			farmMob = e
			local t = 0
			while Library.Flags[key] and h.Health > 0 and e.Parent and t < 20 do task.wait(0.2); t = t + 0.2 end
			return "Đang đánh " .. e.Name
		end,
		onStop = function() farmMob = nil end,
	})
end
local ELITES = { "Deandre", "Diablo", "Urban" }
huntFeature("AutoFarmTyrant", "Tyrant of the Skies", { "Tyrant of the Skies" }, { hop = "HopFindTyrant" })
huntFeature("AutoFarmCakePrince", "Cake Prince", { "Cake Prince", "Dough King" })
huntFeature("AutoRipIndra", "rip_indra", { "rip_indra True Form", "rip_indra" })
huntFeature("FarmEliteIndra", "Elite/Indra", { "Deandre", "Diablo", "Urban", "rip_indra True Form", "rip_indra" }, { hop = "HopFarmEliteIndra" })
huntFeature("AutoEliteHunter", "Elite Boss", ELITES, { hop = "HopFarmElite" })
huntFeature("AutoFarmDarkbeard", "Darkbeard", { "Darkbeard" }, { hop = "HopFarmDarkbeard" })
huntFeature("AutoFarmSoulReaper", "Soul Reaper", { "Soul Reaper" }, { hop = "HopFarmSoulReaper" })
huntFeature("AutoFarmLawBoss", "Order (Law)", { "Order" })
huntFeature("AutoFarmSeaEvent", "Terror Shark", { "Terrorshark", "Terror Shark" })
huntFeature("AutoFarmBone", "quái Bone", { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }, { sea = 3, spawn = true })

-- ----- Bone ngẫu nhiên (trả về kết quả thật của server) -----
Library:Feature("AutoRandomBone", {
	interval = 3,
	check = function() if SEA ~= 3 then return false, "Cần ở Biển 3" end return true end,
	step = function() return "Kết quả server: " .. tostring(commQuiet("Bones", "Buy", 1, 1)) end,
})

-- ----- Nhặt rương (tag _ChestTagged) -----
local CollectionService = game:GetService("CollectionService")
do
	local visited = {}
	Library:Feature("AutoFarmChest", {
		interval = 0.3,
		step = function()
			local r = hrp(); if not r then return "Chờ nhân vật" end
			local best, bpos, bd = nil, nil, math.huge
			for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
				if c:IsDescendantOf(workspace) and not (visited[c] and tick() - visited[c] < 90) then
					local pv = pivotOf(c)
					if pv then
						local d = (pv.Position - r.Position).Magnitude
						if d < bd then best, bpos, bd = c, pv.Position, d end
					end
				end
			end
			if not best then
				if Library.Flags.HopFarmChest then hopMaybe(); return "Hết rương - đang đổi server" end
				return "Không thấy rương (tag _ChestTagged)"
			end
			flyWait(CFrame.new(bpos + V3(0, 3, 0)), "AutoFarmChest", 90)
			local r2 = hrp()
			if r2 and (r2.Position - bpos).Magnitude < 40 then r2.CFrame = CFrame.new(bpos) end
			task.wait(0.5)
			visited[best] = tick()
			return "Đã tới rương " .. best.Name .. " (nhặt được hay chưa: chưa xác minh)"
		end,
	})
end

-- ----- Trái ác quỷ: tìm / cất / lấy ra -----
local function worldFruits()
	local t = {}
	for _, o in ipairs(workspace:GetChildren()) do
		if (o:IsA("Tool") or o:IsA("Model")) and string.find(o.Name, "Fruit") then
			local hd = o:FindFirstChild("Handle"); if hd then t[#t + 1] = hd end
		end
	end
	return t
end
Library:Feature("AutoFindFruit", {
	interval = 1,
	step = function()
		local r = hrp(); if not r then return "Chờ nhân vật" end
		local best, bd = nil, math.huge
		for _, hd in ipairs(worldFruits()) do
			local d = (hd.Position - r.Position).Magnitude
			if d < bd then best, bd = hd, d end
		end
		if not best then return "Không có trái nào trên map" end
		flyWait(CFrame.new(best.Position + V3(0, 3, 0)), "AutoFindFruit", 120)
		local r2 = hrp()
		if r2 and best.Parent and (r2.Position - best.Position).Magnitude < 40 then r2.CFrame = best.CFrame end
		return "Đã tới " .. tostring(best.Parent and best.Parent.Name) .. " (nhặt được hay chưa: chưa xác minh)"
	end,
})
loop("HopFindFruit", 5, function()
	if Library.Flags.HopFindFruit and #worldFruits() == 0 then hopMaybe() end
end)
local function fruitTools()
	local t = {}
	local c = char()
	for _, src in ipairs({ LP.Backpack, c }) do
		if src then for _, o in ipairs(src:GetChildren()) do
			if o:IsA("Tool") and (o:GetAttribute("OriginalName") or string.find(o.Name, "Fruit")) then t[#t + 1] = o end
		end end
	end
	return t
end
Library:Feature("AutoStoreFruit", {
	interval = 3,
	step = function()
		local t = fruitTools()
		if #t == 0 then return "Không có trái trong túi" end
		local f = t[1]
		local res = commQuiet("StoreFruit", f:GetAttribute("OriginalName") or f.Name, f)
		return "Cất " .. f.Name .. " -> server trả về: " .. tostring(res)
	end,
})
Library:Feature("AutoUnstoreFruit", {
	interval = 4,
	step = function()
		local inv = commQuiet("getInventoryFruits")
		if type(inv) ~= "table" or #inv == 0 then return "Kho không có trái (hoặc remote không trả dữ liệu)" end
		local e = inv[1]
		local name = type(e) == "table" and e.Name or e
		return "Lấy " .. tostring(name) .. " -> server trả về: " .. tostring(commQuiet("LoadFruit", name))
	end,
})
-- cất và lấy ra cùng lúc sẽ lặp vô tận: bật cái này thì tắt cái kia
Library:OnChange("AutoStoreFruit", function(on) if on and Library.Flags.AutoUnstoreFruit then Library:Set("AutoUnstoreFruit", false) end end)
Library:OnChange("AutoUnstoreFruit", function(on) if on and Library.Flags.AutoStoreFruit then Library:Set("AutoStoreFruit", false) end end)

-- ----- Cộng điểm (xác minh bằng việc điểm giảm) -----
Library:Feature("AutoStats", {
	interval = 2,
	step = function()
		local pts = dataVal("Points")
		if type(pts) ~= "number" then return "Không đọc được Data.Points" end
		if pts <= 0 then return "Không còn điểm" end
		commQuiet("AddPoint", Library.Flags.StatTarget or "Melee", pts)
		task.wait(0.6)
		local after = dataVal("Points")
		if type(after) == "number" and after < pts then return ("Đã cộng %d điểm vào %s"):format(pts - after, tostring(Library.Flags.StatTarget)) end
		return "Gửi lệnh nhưng điểm không giảm (remote có thể đã đổi)"
	end,
})
-- ----- Ken: gửi phím E mỗi lần hồi sinh (không xác minh được trạng thái Ken) -----
do
	local lastChar
	Library:Feature("AutoUseKen", {
		interval = 2,
		check = function() return pcall(function() return game:GetService("VirtualInputManager") end) end,
		step = function()
			local c = char()
			if c and c ~= lastChar then
				lastChar = c
				task.wait(3)
				local VIM = game:GetService("VirtualInputManager")
				VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game); task.wait(0.1); VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
				return "Đã gửi phím E (chưa xác minh được Ken đã bật)"
			end
		end,
		onStop = function() lastChar = nil end,
	})
end

-- ----- ESP đảo (BillboardGui, cập nhật khoảng cách) -----
do
	local tags = {}
	local function clear() for o, b in pairs(tags) do b:Destroy(); tags[o] = nil end end
	Library:Feature("ESP_Island", {
		interval = 1,
		step = function()
			local wo = workspace:FindFirstChild("_WorldOrigin")
			local loc = wo and wo:FindFirstChild("Locations")
			if not loc then return "Không thấy _WorldOrigin.Locations" end
			local r, n = hrp(), 0
			for _, p in ipairs(loc:GetChildren()) do
				if p:IsA("BasePart") then
					n = n + 1
					local b = tags[p]
					if not b or not b.Parent then
						b = new("BillboardGui", { Adornee = p, Size = UDim2.fromOffset(180, 22), AlwaysOnTop = true, StudsOffset = Vector3.new(0, 20, 0) }, gui)
						new("TextLabel", { Name = "L", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4 }, b)
						tags[p] = b
					end
					b.L.Text = p.Name .. (r and (" [" .. math.floor((p.Position - r.Position).Magnitude) .. "m]") or "")
				end
			end
			return "Đang hiển thị " .. n .. " đảo"
		end,
		onStop = clear,
	})
	Library._cleanups[#Library._cleanups + 1] = clear
end

-- ===== BỔ SUNG THEO HALLOWIN v22.8 =====
do
	local GuiService = game:GetService("GuiService")
	connect(GuiService.ErrorMessageChanged, function()
		if not Library.Flags.AutoRejoin or hopping or GuiService:GetErrorMessage() == "" then return end
		task.wait(2)
		if closed then return end
		local ok, err = pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
		if not ok then Library:ReportError("AutoRejoin", err) end
	end)

	-- ẩn mưa (tắt thì trả lại như cũ)
	local saved, conns, rainOn = {}, {}, false
	local function hide(d)
		local n = d.Name:lower()
		if not (n:find("rain", 1, true) or n:find("drizzle", 1, true)) then return end
		if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
			if saved[d] == nil then saved[d] = d.Enabled end
			d.Enabled = false
		elseif d:IsA("Sound") then
			if saved[d] == nil then saved[d] = d.Volume end
			d.Volume = 0
		end
	end
	Library:OnChange("HideRain", function(on)
		if on == rainOn then return end
		rainOn = on
		if on then
			local n = 0
			for _, root in ipairs({ workspace, Lighting }) do
				conns[#conns + 1] = root.DescendantAdded:Connect(function(d) pcall(hide, d) end)
			end
			for _, root in ipairs({ workspace, Lighting }) do
				for _, d in ipairs(root:GetDescendants()) do
					if not rainOn then return end
					pcall(hide, d)
					n = n + 1
					if n % 400 == 0 then task.wait() end
				end
			end
		else
			for _, c in ipairs(conns) do c:Disconnect() end
			table.clear(conns)
			for d, v in pairs(saved) do
				pcall(function() if d:IsA("Sound") then d.Volume = v else d.Enabled = v end end)
			end
			table.clear(saved)
		end
	end)

	-- xoá sương mù
	local fog
	loop("NoFog", 0.5, function()
		if not Library.Flags.NoFog then return end
		fog = fog or { Lighting.FogStart, Lighting.FogEnd, {} }
		Lighting.FogStart, Lighting.FogEnd = 1e9, 1e9
		for _, a in ipairs(Lighting:GetChildren()) do
			if a:IsA("Atmosphere") then
				fog[3][a] = fog[3][a] or { a.Density, a.Haze }
				a.Density, a.Haze = 0, 0
			end
		end
	end)
	Library:OnChange("NoFog", function(on)
		if on or not fog then return end
		Lighting.FogStart, Lighting.FogEnd = fog[1], fog[2]
		for a, v in pairs(fog[3]) do
			if a and a.Parent then pcall(function() a.Density, a.Haze = v[1], v[2] end) end
		end
		fog = nil
	end)

	-- đi xuyên tường: lưu đúng trạng thái gốc để không bật va chạm nhầm cho phụ kiện/part vốn CanCollide=false
	local parts = {}
	local function restoreNoclip()
		for p, original in pairs(parts) do
			if p and p.Parent then pcall(function() p.CanCollide = original end) end
		end
		table.clear(parts)
	end
	connect(RunService.Stepped, function()
		if not Library.Flags.Noclip then return end
		local c = char(); if not c then return end
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then
				if parts[p] == nil then parts[p] = p.CanCollide end
				if p.CanCollide then p.CanCollide = false end
			end
		end
	end)
	Library:OnChange("Noclip", function(on)
		if not on then restoreNoclip() end
	end)
	connect(LP.CharacterAdded, function() restoreNoclip() end)
	Library._cleanups[#Library._cleanups + 1] = restoreNoclip

	-- tộc V3 / V4
	loop("AutoRace", 4, function()
		if not (Library.Flags.AutoTurnOnV3 or Library.Flags.AutoTurnOnV4) then return end
		local c, h = char(), hum()
		if not (c and h and h.Health > 0) or UIS:GetFocusedTextBox() then return end
		local on = c:FindFirstChild("RaceTransformed")
		if on and on.Value then return end
		local energy = c:FindFirstChild("RaceEnergy")
		if Library.Flags.AutoTurnOnV4 and energy and energy.Value >= 1 then
			local VIM = game:GetService("VirtualInputManager")
			VIM:SendKeyEvent(true, Enum.KeyCode.Y, false, game); task.wait(0.1); VIM:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
		elseif Library.Flags.AutoTurnOnV3 then
			game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("ActivateAbility")
		end
	end)

	loop("AutoBuyHakiColor", 30, function()
		if Library.Flags.AutoBuyHakiColor then commQuiet("ColorsDealer", "2") end
	end)
end

-- ----- Bảng kiểm tra trạng thái TOÀN BỘ công tắc -----
do
	Library.FeatureReport = function()
		local lines, enabled, failed, unverified = {}, 0, 0, 0
		local keys = {}
		for key in pairs(Library._toggles) do keys[#keys + 1] = key end
		table.sort(keys)
		for _, key in ipairs(keys) do
			local F, err = Library.Features and Library.Features[key], Library.Errors[key]
			local on = Library.Flags[key] == true
			local status
			if err or (F and F.Error) then
				failed = failed + 1
				status = "LỖI: " .. tostring(err or F.Error)
			elseif not on then
				status = "TẮT"
			elseif F then
				enabled = enabled + 1
				status = tostring(F.Status or "ĐANG CHẠY")
			else
				enabled, unverified = enabled + 1, unverified + 1
				status = "ĐANG BẬT - CHƯA XÁC MINH KẾT QUẢ TRONG GAME"
			end
			lines[#lines + 1] = (on and "[ON] " or "[OFF] ") .. key .. ": " .. status
		end
		table.insert(lines, 1, ("Tổng: %d công tắc | Bật: %d | Lỗi: %d | Chưa xác minh: %d"):format(#keys, enabled, failed, unverified))
		return table.concat(lines, "\n")
	end
end


-- ===== BÁO CÁO CHẨN ĐOÁN (bước 1: thu dữ liệu thật từ game để sửa đúng chỗ) =====
do
	local logs = {}
	pcall(function()
		connect(game:GetService("LogService").MessageOut, function(msg)
			if string.find(msg, "[Obito]", 1, true) then logs[#logs + 1] = msg; if #logs > 30 then table.remove(logs, 1) end end
		end)
	end)
	local function try(fn) local ok, v = pcall(fn); return ok and v or ("lỗi: " .. tostring(v)) end
	function Library.Diagnose()
		local L = {}
		local function add(t) L[#L + 1] = t end
		add("=== OBITO DIAGNOSTIC ===")
		add("PlaceId: " .. game.PlaceId .. " | Biển: " .. SEA .. " | Level: " .. tostring(dataVal("Level")))
		add("Executor: " .. tostring(try(function() return identifyexecutor() end)))
		add(("Hỗ trợ: fireclickdetector=%s sethiddenproperty=%s setclipboard=%s writefile=%s gethui=%s"):format(
			tostring(type(fireclickdetector) == "function"), tostring(type(sethiddenproperty) == "function"),
			tostring(type(setclipboard) == "function"), tostring(canFile), tostring(type(gethui) == "function")))
		add("Remotes.CommF_: " .. tostring(try(function() return RS.Remotes.CommF_.ClassName end)))
		local qc = Library.QuestCheck
		if qc and qc.found then
			add(("Module Quests: có | khớp %d, bỏ qua %d"):format(qc.good or 0, qc.bad or 0))
			if #qc.invalid > 0 then add("Quest không khớp: " .. table.concat(qc.invalid, ", ")) end
		else add("Module Quests: KHÔNG đọc được " .. tostring(qc and qc.err or "")) end
		local q = pickQuest()
		add("Quest sẽ dùng: " .. (q and (q[3] .. "#" .. q[4] .. " mob=" .. q[2] .. " tại " .. tostring(q[5])) or "không có"))
		local en = workspace:FindFirstChild("Enemies")
		if en then
			local names, n = {}, 0
			for _, e in ipairs(en:GetChildren()) do names[e.Name] = (names[e.Name] or 0) + 1; n = n + 1 end
			local t = {}; for k, v in pairs(names) do t[#t + 1] = k .. "x" .. v end; table.sort(t)
			add("workspace.Enemies: " .. n .. " quái: " .. table.concat(t, ", "))
		else add("workspace.Enemies: KHÔNG có") end
		local wo = workspace:FindFirstChild("_WorldOrigin")
		add("_WorldOrigin: " .. tostring(wo ~= nil) .. " | Locations: " .. tostring(wo and wo:FindFirstChild("Locations") ~= nil) .. " | EnemySpawns: " .. tostring(wo and wo:FindFirstChild("EnemySpawns") ~= nil))
		add("Rương (_ChestTagged): " .. tostring(try(function() return #CollectionService:GetTagged("_ChestTagged") end)))
		add("Trái trên map: " .. tostring(try(function() return #worldFruits() end)))
		add("Map.WaterBase-Plane: " .. tostring(try(function() return mapFolder():FindFirstChild("WaterBase-Plane") ~= nil end)))
		add("Quest UI (PlayerGui.Main.Quest): " .. tostring(try(function() return LP.PlayerGui.Main.Quest.ClassName end)))
		add("Data.Points: " .. tostring(dataVal("Points")))
		add("--- Chức năng đang bật / lỗi ---")
		add(Library.FeatureReport and Library.FeatureReport() or "—")
		for k, F in pairs(Library.Features) do if F.Error then add("LỖI " .. k .. ": " .. tostring(F.Error)) end end
		add("--- Log [Obito] gần nhất ---")
		for _, m in ipairs(logs) do add(m) end
		local text = table.concat(L, "\n")
		if type(setclipboard) == "function" and pcall(setclipboard, text) then Library:Notify("Chẩn đoán", "Đã sao chép báo cáo - dán vào chat", 4)
		else Library:Notify("Chẩn đoán", "Không sao chép được - xem console/file", 4) end
		if canFile then pcall(writefile, FOLDER .. "/diagnostic.txt", text) end
		print(text)
	end
end

------------------------------------------------------------------ KHỞI ĐỘNG
layout()
updateCount()
if not autosave then Library:Notify("Cấu hình", "Tự tải đang tắt: file đã lưu được giữ nguyên, bấm Tải khi cần", 5) end
Library:Notify("Obito Uchiha", "Đã tải menu thành công", 3)
return Library
