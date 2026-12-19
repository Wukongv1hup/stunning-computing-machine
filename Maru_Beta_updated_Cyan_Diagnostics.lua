-- WOKONG MARU + HALOWIN INTEGRATION
-- Maru UI is the only visible menu. Halowin runtime is embedded with its own menu hidden.
-- Tested for source assembly only; Roblox/executor runtime behavior must be verified in-game.
local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.__WOKONG_MARU_HALOWIN_RUNNING then
    warn("[WOKONG] Script is already running.")
    return
end
ENV.__WOKONG_MARU_HALOWIN_RUNNING = true

local function safeRun(label, source)
    local loader = loadstring or load
    if type(loader) ~= "function" then
        error("[WOKONG] loadstring/load is unavailable; cannot start " .. label)
    end
    local fn, compileErr = loader(source)
    if not fn then error("[WOKONG] " .. label .. " compile error: " .. tostring(compileErr)) end
    local ok, result = pcall(fn)
    if not ok then error("[WOKONG] " .. label .. " runtime error: " .. tostring(result)) end
    return result
end

local MARU_SOURCE = [==[
--// MaruStyleUI.lua  v4  -  Giao diện xám tối 2 cột như video mẫu (tab dạng viên thuốc, công tắc tròn ✓ xanh)
--// Logo: rbxassetid://125616601232480
--// Maru Hub UI + cấu hình Key:value.
--// Bố cục, kích thước, vị trí và thứ tự tab được giữ nguyên từ file gốc.
--// Các giá trị config chỉ là dữ liệu; không tự thực thi aimbot/exploit/auto-farm.

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")

local LOGO = "rbxassetid://125616601232480"
local LANGUAGE = "English"   -- "English" (mặc định) | "Vietnamese" (tiếng Việt)
local COLUMNS = 2   -- 2 = hai cột như video mẫu (mặc định) | 1 = một cột
local WIN_W = (COLUMNS == 1) and 420 or 540
local WIN_H = (COLUMNS == 1) and 340 or 320

local THEME = {
	Bg      = Color3.fromRGB(22, 22, 24),    -- nền cửa sổ (xám đen)
	Column  = Color3.fromRGB(30, 30, 32),    -- nền khung nội dung
	Row     = Color3.fromRGB(46, 46, 49),    -- nền mỗi dòng
	Stroke  = Color3.fromRGB(56, 56, 60),    -- viền xám
	Text    = Color3.fromRGB(236, 236, 238),
	SubText = Color3.fromRGB(176, 176, 180),
	Accent  = Color3.fromRGB(0, 170, 255),   -- xanh cyan (✓, thanh trượt, người phát sáng)
	Off     = Color3.fromRGB(86, 86, 90),
	TabOff  = Color3.fromRGB(58, 58, 62),
	TabOn   = Color3.fromRGB(205, 205, 209),
	TabOnText = Color3.fromRGB(28, 28, 30),
	Button  = Color3.fromRGB(58, 58, 62),
}


local TAB_ICONS = {
	["Hình Ảnh"]="🖼", ["Webhook"]="🔔",
	["Combat"]="⚔️", ["Tiện Ích"]="🧰",
	["Trang Chủ"]="🏠", ["Cài Đặt Farm"]="⚙️", ["Farm"]="🌾", ["Boss"]="☠️",
	["Vật Phẩm"]="🎒", ["Sự Kiện Biển"]="🌊", ["Leviathan"]="🐉", ["Thuyền"]="⛵",
	["Đảo Tiền Sử"]="🌋", ["Trái & Raid"]="🍎", ["Chủng Tộc"]="🧬", ["Shop"]="🛒",
	["Server"]="🌐", ["LocalPlayer"]="👤", ["Hiển Thị"]="👁", ["Config"]="💾",
}
local SEC_ICONS = {
	["Cài Đặt Chung"]="⚙️", ["Aura"]="🌀", ["Màu Tăng Cường"]="🎨", ["Độ Trễ Kỹ Năng"]="⏱",
	["Thu Thập Sự Kiện"]="🌿", ["Hàm Tổng Hợp"]="🧩", ["Địa Điểm"]="📍", ["Tyrant"]="🪽",
	["Hallow Events"]="🎃", ["Cursed Dual Katana"]="🗡", ["Zou"]="🏯", ["Skull Guitar"]="💀",
	["Accessories Quests"]="🎩", ["Phoenix Awaken"]="🔥", ["Players"]="👥", ["Aimbot"]="🎯",
	["Teleport Island"]="🏝", ["Teleport Place"]="📍", ["Image Logo"]="🖼", ["UI"]="🖥",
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

-- Bản dịch tiếng Anh (khóa = chữ tiếng Việt gốc). Đặt LANGUAGE = "Vietnamese" để giữ tiếng Việt.
local EN = {
	["Võ"] = "Melee",
	["Kiếm"] = "Sword",
	["Súng"] = "Gun",
	["Trái"] = "Fruit",
	["Trang Chủ"] = "Home",
	["Thống Kê Máy Chủ"] = "Server Stats",
	["Thời Gian Phiên"] = "Session Time",
	["Tuổi Máy Chủ"] = "Server Age",
	["Trạng Thái"] = "Status",
	["Cài Đặt Farm"] = "Farm Settings",
	["Cài Đặt Chung"] = "General Settings",
	["Tốc độ Tween"] = "Tween Speed",
	["Bật Risky Mode"] = "Enable Risky Mode",
	["Bật HOP"] = "Enable HOP",
	["Bật Fast Attack"] = "Enable Fast Attack",
	["Bật Bypass TP"] = "Enable Bypass TP",
	["Tắt chữ sát thương"] = "Disable Damage Text",
	["Màu Tăng Cường"] = "Enhancement Colors",
	["Cài Đặt Vũ Khí"] = "Weapon Settings",
	["Chọn Vũ Khí"] = "Select Weapon",
	["Tùy Chọn Farm Gom Quái"] = "Mob Farm Options",
	["Gom Quái"] = "Bring Mobs",
	["Dùng Trái Ác Quỷ Đánh M1"] = "Use Devil Fruit M1 Attack",
	["Dùng Súng Dragonstorm Đánh"] = "Attack With Dragonstorm",
	["Dùng Soul Guitar Bắn"] = "Shoot With Soul Guitar",
	["Cho Phép Đánh Người Chơi"] = "Allow Attacking Players",
	["Cài Đặt Khoảng Cách Kỹ Năng"] = "Skill Distance Settings",
	["Khoảng cách X"] = "Distance X",
	["Khoảng cách Y"] = "Distance Y",
	["Khoảng cách Z"] = "Distance Z",
	["Cài Đặt Nhân Vật"] = "Character Settings",
	["Tự Động Sử Dụng Buso"] = "Auto Use Buso",
	["Tự Động Sử Dụng Ken"] = "Auto Use Ken",
	["Cài Đặt Kỹ Năng Tộc"] = "Race Skill Settings",
	["Tự Động Bật Tộc V3"] = "Auto Activate Race V3",
	["Tự Động Bật Tộc V4"] = "Auto Activate Race V4",
	["Tốc Độ Bay"] = "Fly Speed",
	["Tự Tính Tốc Độ Bay"] = "Auto Calculate Fly Speed",
	["Cài Đặt Kỹ Năng"] = "Skill Settings",
	["Chọn Kỹ Năng"] = "Select Skills",
	["Giữ Kỹ Năng"] = "Hold Skills",
	["Giữ Z (giây)"] = "Hold Z (sec)",
	["Giữ X (giây)"] = "Hold X (sec)",
	["Giữ C (giây)"] = "Hold C (sec)",
	["Giữ V (giây)"] = "Hold V (sec)",
	["Độ Trễ Kỹ Năng"] = "Skill Delay",
	["Độ trễ Z (giây)"] = "Delay Z (sec)",
	["Độ trễ X (giây)"] = "Delay X (sec)",
	["Độ trễ C (giây)"] = "Delay C (sec)",
	["Độ trễ V (giây)"] = "Delay V (sec)",
	["Nhận Nhiệm Vụ Tại NPC"] = "Accept Quests At NPC",
	["Nhận Nhiệm Vụ Dressrosa"] = "Accept Dressrosa Quests",
	["Nhận Nhiệm Vụ Zou"] = "Accept Zou Quests",
	["Nhiệm Vụ Bí Mật"] = "Secret Quests",
	["Tự làm nhiệm vụ bí mật"] = "Auto Secret Quests",
	["Tự làm nhiệm vụ bí mật (lẻ)"] = "Auto Secret Quests (Single)",
	["Đổi máy chủ làm quest lẻ"] = "Hop Server For Single Quest",
	["Tự làm nhiệm vụ bí mật (boss)"] = "Auto Secret Quests (Boss)",
	["Đánh boss bí mật"] = "Fight Secret Boss",
	["Đổi máy chủ làm quest boss"] = "Hop Server For Boss Quest",
	["Tự ăn Trái"] = "Auto Eat Fruit",
	["Tiến độ nhiệm vụ"] = "Quest Progress",
	["Độ Thành Thạo"] = "Mastery",
	["Tự farm 600 thông thạo võ"] = "Auto Farm 600 Melee Mastery",
	["Tự farm 600 thông thạo kiếm trong kho"] = "Auto Farm 600 Mastery (Inventory Swords)",
	["Farm Mastery Trái [ Bone ]"] = "Farm Fruit Mastery [ Bone ]",
	["Farm Mastery Súng [ Bone ]"] = "Farm Gun Mastery [ Bone ]",
	["Farm Mastery Trái [ Cake Pirates ]"] = "Farm Fruit Mastery [ Cake Pirates ]",
	["Farm Mastery Súng [ Cake Pirates ]"] = "Farm Gun Mastery [ Cake Pirates ]",
	["Tự farm thông thạo mọi kiếm"] = "Auto Farm All Swords Mastery",
	["Nguyên Liệu"] = "Materials",
	["Chọn Nguyên Liệu"] = "Select Material",
	["Tự Động Farm Nguyên Liệu"] = "Auto Farm Materials",
	["Chuyển Biển / Sự Kiện Game"] = "Sea Travel / Game Events",
	["Tự sang Biển 2"] = "Auto Go To Sea 2",
	["Tự sang Biển 3"] = "Auto Go To Sea 3",
	["Tự làm Factory"] = "Auto Factory",
	["Tự làm Pirate Raid"] = "Auto Pirate Raid",
	["Nhiệm Vụ Dragon"] = "Dragon Quests",
	["Tự làm nhiệm vụ Dojo Trainer"] = "Auto Dojo Trainer Quest",
	["Tự làm nhiệm vụ Dragon Hunter"] = "Auto Dragon Hunter Quest",
	["Tự lấy Sharkman Master"] = "Auto Get Sharkman Master",
	["Thu Thập Sự Kiện"] = "Event Collectibles",
	["Tự nhặt Blaze Ember"] = "Auto Collect Blaze Ember",
	["Tự nhặt Trứng Rồng"] = "Auto Collect Dragon Eggs",
	["Tự nhặt Xương Rồng"] = "Auto Collect Dragon Bones",
	["Tự nhặt Fire Flowers"] = "Auto Collect Fire Flowers",
	["Tự nhặt Berry"] = "Auto Collect Berries",
	["Đổi máy chủ tìm Berry"] = "Hop Server To Find Berries",
	["Chế Tạo Màu Haki"] = "Craft Haki Colors",
	["Làm mới danh sách màu Haki"] = "Refresh Haki Color List",
	["Chế tạo mọi màu Haki"] = "Craft All Haki Colors",
	["Chế tạo mọi màu Haki đủ nguyên liệu, bỏ qua mục đã chọn."] = "Crafts every Haki color you have materials for, ignoring the selected one.",
	["Bắt đầu chế tạo màu Haki"] = "Start Crafting Haki Color",
	["Nhặt Berry cho màu Haki"] = "Collect Berries For Haki Colors",
	["Hết Berry thì đổi máy chủ, rồi chế tạo tại Barista."] = "When out of Berries, hop server, then craft at the Barista.",
	["Farm Rương"] = "Chest Farm",
	["Số rương nhặt trước khi đổi máy chủ"] = "Chests to collect before hopping",
	["Tự nhặt rương và đổi máy chủ"] = "Auto Collect Chests And Hop Server",
	["Dùng phương pháp dịch chuyển (rủi ro)"] = "Use Teleport Method (risky)",
	["Tự nhặt rương"] = "Auto Collect Chests",
	["Tự nâng Ken Haki V2"] = "Auto Upgrade Ken Haki V2",
	["Farm Ken Haki (đổi máy chủ)"] = "Farm Ken Haki (Server Hop)",
	["Chờ đổi máy chủ (giây)"] = "Server hop delay (sec)",
	["Hàm Tổng Hợp"] = "Mix Functions",
	["Tự làm Castle Raid"] = "Auto Castle Raid",
	["Tự săn Elite Hunter"] = "Auto Elite Hunter",
	["Đổi máy chủ săn Elite Hunter"] = "Hop Server For Elite Hunter",
	["Đổi MC nếu có God's Chalice, về vùng an toàn"] = "Hop if God's Chalice found, go to safe zone",
	["Tự chạm bảng màu Haki"] = "Auto Touch Haki Color Plates",
	["Tự triệu hồi Rip Indra"] = "Auto Summon Rip Indra",
	["Đánh Rip Indra"] = "Fight Rip Indra",
	["Đổi MC tìm trăng tròn"] = "Hop Server For Full Moon",
	["Tự khóa camera vào mặt trăng"] = "Auto Lock Camera At Moon",
	["Đổi MC đến khi có God's Chalice"] = "Hop Until God's Chalice Found",
	["Địa Điểm"] = "Places",
	["Tự mua chip"] = "Auto Buy Chip",
	["Đánh Law"] = "Fight Law",
	["Đánh Soul Reaper"] = "Fight Soul Reaper",
	["Triệu hồi Soul Reaper"] = "Summon Soul Reaper",
	["Đánh Dough King"] = "Fight Dough King",
	["Triệu hồi Dough King"] = "Summon Dough King",
	["Đổi máy chủ tìm Dough King"] = "Hop Server To Find Dough King",
	["Nhận nhiệm vụ Cake Prince"] = "Accept Cake Prince Quests",
	["Đánh Darkbeard"] = "Fight Darkbeard",
	["Triệu hồi Darkbeard"] = "Summon Darkbeard",
	["Đổi máy chủ tìm Darkbeard"] = "Hop Server To Find Darkbeard",
	["Tự Đánh Boss"] = "Auto Fight Boss",
	["Làm mới danh sách boss"] = "Refresh Boss List",
	["Đánh boss"] = "Fight Boss",
	["Đánh mọi boss"] = "Fight All Bosses",
	["Nhận nhiệm vụ boss"] = "Accept Boss Quest",
	["Đổi máy chủ tìm boss"] = "Hop Server To Find Boss",
	["Tự đánh Hallow Scythe Boss"] = "Auto Fight Hallow Scythe Boss",
	["Tự đánh Boss Halloween"] = "Auto Fight Halloween Bosses",
	["Tự triệu hồi Halloween"] = "Auto Summon Halloween",
	["Tự nhặt Bí Ngô"] = "Auto Collect Pumpkins",
	["Tự nhận Treat"] = "Auto Claim Treats",
	["Tự quay Gacha Halloween"] = "Auto Halloween Gacha",
	["Đánh quái xuất hiện"] = "Fight Spawned Mobs",
	["Boss: đánh thường"] = "Boss: Normal Attack",
	["Boss: dùng kỹ năng"] = "Boss: Use Skills",
	["Dừng nhặt khi đủ Candy"] = "Stop Collecting At Candy Target",
	["Mục tiêu Candy"] = "Candy Target",
	["Ưu tiên nhặt"] = "Collect Priority",
	["Vũ khí"] = "Weapon",
	["Kiểu đánh Boss"] = "Boss Combat Mode",
	["Chế độ vũ khí"] = "Weapon Mode",
	["Vật Phẩm"] = "Items",
	["Đổi / Mua"] = "Trade / Buy",
	["Tự đổi xương"] = "Auto Trade Bones",
	["Tự mua kiếm huyền thoại"] = "Auto Buy Legendary Sword",
	["Tự mua màu Haki"] = "Auto Buy Haki Color",
	["Đổi MC (màu Haki / kiếm huyền thoại)"] = "Hop Server (Haki Color / Legendary Sword)",
	["Lấy Vật Phẩm"] = "Get Items",
	["Tự lấy Rainbow Haki"] = "Auto Get Rainbow Haki",
	["Tự lấy Soul Guitar"] = "Auto Get Soul Guitar",
	["Không Hop"] = "No Hop",
	["Tự lấy CDK"] = "Auto Get CDK",
	["Tự lấy Yama"] = "Auto Get Yama",
	["Tự lấy Tushita"] = "Auto Get Tushita",
	["Tự lấy TTK"] = "Auto Get TTK",
	["Tự lấy Saber"] = "Auto Get Saber",
	["Vật Phẩm Khác"] = "Other Items",
	["Tự chế tạo Shark Anchor"] = "Auto Craft Shark Anchor",
	["Tự lấy Yoru Mini"] = "Auto Get Yoru Mini",
	["Cần đủ 3 màu Haki huyền thoại. Script sẽ nhặt rương, săn Elite Hunter tìm Chalice, rồi triệu hồi và đánh Rip Indra."] = "Requires all 3 legendary Haki colors. Collects chests, hunts Elite Hunters for a Chalice, then summons and fights Rip Indra.",
	["Nâng Cấp Vũ Khí"] = "Upgrade Weapons",
	["Tự nâng cấp kiếm trong kho"] = "Auto Upgrade Inventory Swords",
	["Tự nâng cấp súng trong kho"] = "Auto Upgrade Inventory Guns",
	["Tự hoàn thành nhiệm vụ Yama"] = "Auto Finish Yama Quests",
	["Tự hoàn thành nhiệm vụ Tushita"] = "Auto Finish Tushita Quests",
	["Tự lấy Cursed Dual Katana"] = "Auto Get Cursed Dual Katana",
	["Tự lấy Cavander"] = "Auto Get Cavander",
	["Tự lấy Buddy Sword"] = "Auto Get Buddy Sword",
	["Tự lấy Skull Guitar"] = "Auto Get Skull Guitar",
	["Tự làm Musketeer Hat"] = "Auto Musketeer Hat",
	["Tự làm Warrior Helmet"] = "Auto Warrior Helmet",
	["Tự hoàn thành Phoenix Awaken"] = "Auto Finish Phoenix Awaken",
	["Sự Kiện Biển"] = "Sea Events",
	["Farm Sự Kiện Biển"] = "Sea Event Farm",
	["Tự Động Farm Sự Kiện Biển"] = "Auto Farm Sea Events",
	["Chọn Khu Vực"] = "Select Zone",
	["Chọn Quái"] = "Select Monster",
	["Vũ Khí Sự Kiện Biển"] = "Sea Event Weapons",
	["Dùng Dragonstorm cho sự kiện biển"] = "Use Dragonstorm For Sea Events",
	["Chỉ farm thuyền, cá và Terrorshark."] = "Only for boats, fish and Terrorshark.",
	["Dùng M1 Skull Guitar cho sự kiện biển"] = "Use Skull Guitar M1 For Sea Events",
	["Chỉ farm thuyền và Sea Beast."] = "Only for boats and Sea Beasts.",
	["Tự đổi Dragonstorm và Skull Guitar"] = "Auto Swap Dragonstorm And Skull Guitar",
	["Dùng Dragonstorm đánh thuyền, cá và Terrorshark; dùng Skull Guitar đánh Sea Beast."] = "Uses Dragonstorm on boats, fish and Terrorshark; Skull Guitar on Sea Beasts.",
	["Tự đổi sang Dragonstorm khi đánh thuyền"] = "Auto Swap To Dragonstorm On Boats",
	["Dùng M1 Trái cho sự kiện biển"] = "Use Fruit M1 For Sea Events",
	["Thuyền / Né Skill"] = "Boat / Dodge Skills",
	["Hồi sinh nhân vật để mua thuyền"] = "Respawn To Buy Boat",
	["Nếu xuất hiện ở Tiki, nhân vật sẽ hồi sinh để mua thuyền."] = "If you spawn at Tiki, your character respawns to buy a boat.",
	["Tự né kỹ năng Terrorshark"] = "Auto Dodge Terrorshark Skills",
	["Tự né kỹ năng Sea Beast"] = "Auto Dodge Sea Beast Skills",
	["Chỉ né Kameha và Waterbeam"] = "Only Dodge Kamehameha And Waterbeam",
	["Chuyển thuyền sang vị trí khác khi biển động"] = "Move Boat Away In Rough Sea",
	["Cho thuyền bay đến khi gặp sự kiện biển"] = "Fly Boat Until A Sea Event Is Found",
	["Gặp sự kiện biển sẽ dừng thuyền để đánh"] = "Stop Boat To Fight When A Sea Event Is Found",
	["Quay về khi đi quá (km)"] = "Return when farther than (km)",
	["Tắt CanCollide thuyền"] = "Disable Boat CanCollide",
	["Chọn Vũ Khí Biển"] = "Select Sea Weapon",
	["Chọn Thuyền"] = "Select Boat",
	["Cùng Bạn Bè"] = "With Friends",
	["Làm mới danh sách bạn"] = "Refresh Friend List",
	["Làm sự kiện biển cùng bạn"] = "Do Sea Events With Friend",
	["Sửa Thuyền"] = "Repair Boat",
	["Tự sửa thuyền"] = "Auto Repair Boat",
	["Sửa thuyền khi máu dưới (%)"] = "Repair boat when health below (%)",
	["Tự lấy Shipwright"] = "Auto Get Shipwright",
	["Tự tìm Mirage"] = "Auto Find Mirage",
	["Sự Kiện Kitsune"] = "Kitsune Event",
	["Đến Đảo Kitsune"] = "Go To Kitsune Island",
	["Đổi MC (đêm tới / gần trăng tròn > 2 phút)"] = "Hop Server (night / near full moon > 2 min)",
	["Tự tạo Đảo Kitsune"] = "Auto Spawn Kitsune Island",
	["Tự triệu hồi Soul Ember"] = "Auto Summon Soul Ember",
	["Tự nhặt Soul Ember"] = "Auto Collect Soul Ember",
	["Số Azure Ember"] = "Azure Ember Count",
	["Tự đổi Azure Ember"] = "Auto Trade Azure Ember",
	["Sự Kiện Leviathan"] = "Leviathan Event",
	["Mua tin từ Spy"] = "Buy Info From Spy",
	["Đưa thuyền đến vị trí hiện tại"] = "Bring Boat To Current Position",
	["Tự mua tin từ Spy"] = "Auto Buy Info From Spy",
	["Tự mua thuyền Beast Hunter"] = "Auto Buy Beast Hunter Boat",
	["Tìm Leviathan"] = "Find Leviathan",
	["Làm mới danh sách người chơi"] = "Refresh Player List",
	["Tìm Leviathan nhiều tài khoản"] = "Find Leviathan (Multi Account)",
	["Tự tìm Leviathan"] = "Auto Find Leviathan",
	["Phá đá"] = "Break Rocks",
	["Tự khởi động Leviathan"] = "Auto Start Leviathan",
	["Tự phá IDK"] = "Auto Break IDK",
	["Đánh Nhiều Đốt"] = "Multi-Segment Attack",
	["Đánh nhiều đốt Leviathan"] = "Attack Leviathan Segments",
	["Hãy bật số sát thương để tính sát thương lên từng đốt. Hãy bật đánh nhiều đốt trước."] = "Turn on damage numbers so damage per segment can be counted. Enable segment attack first.",
	["Mức sát thương nhiều đốt"] = "Segment Damage Amount",
	["Đánh Leviathan"] = "Fight Leviathan",
	["Tự đánh Leviathan"] = "Auto Fight Leviathan",
	["Dùng M1 Trái đánh Leviathan"] = "Use Fruit M1 On Leviathan",
	["Dùng Dragonstorm đánh Leviathan"] = "Use Dragonstorm On Leviathan",
	["Dùng M1 Skull Guitar đánh Leviathan"] = "Use Skull Guitar M1 On Leviathan",
	["Bắn Tim Leviathan"] = "Shoot Leviathan Heart",
	["Dùng thuyền Beast Hunter của bạn"] = "Use Your Own Beast Hunter Boat",
	["Tự bắn tim Leviathan"] = "Auto Shoot Leviathan Heart",
	["Đến Frozen Dimension"] = "Go To Frozen Dimension",
	["Cho thuyền bay đến Frozen Dimension"] = "Fly Boat To Frozen Dimension",
	["Thuyền"] = "Boat",
	["Lái Thuyền"] = "Drive Boat",
	["Tốc độ thuyền tự lái"] = "Auto Drive Boat Speed",
	["Lái thuyền đến Tiki"] = "Drive Boat To Tiki",
	["Lái thuyền đến Hydra"] = "Drive Boat To Hydra",
	["Đổi tốc độ thuyền"] = "Change Boat Speed",
	["Tốc độ thuyền"] = "Boat Speed",
	["Tốc độ xoay thuyền"] = "Boat Turn Speed",
	["Thuyền Bay / Bảo Vệ"] = "Fly Boat / Protect",
	["Thuyền bay"] = "Fly Boat",
	["Giữ độ cao"] = "Keep Altitude",
	["Bảo vệ thuyền"] = "Protect Boat",
	["Thuyền bay nhanh (rủi ro)"] = "Fast Fly Boat (risky)",
	["Tốc độ thuyền bay"] = "Fly Boat Speed",
	["Độ cao bay"] = "Fly Height",
	["Độ cao bảo vệ thuyền"] = "Boat Protect Height",
	["Tốc độ thuyền bay nhanh"] = "Fast Fly Boat Speed",
	["Đảo Tiền Sử"] = "Prehistoric Island",
	["Vũ Khí / Phương Pháp"] = "Weapons / Methods",
	["Đánh thường"] = "Normal Attack",
	["Giết Golem tức thì"] = "Instant Kill Golem",
	["Farm Núi Lửa"] = "Volcano Farm",
	["Tự chế tạo Volcanic Magnet"] = "Auto Craft Volcanic Magnet",
	["Tự nhặt xương"] = "Auto Collect Bones",
	["Tự nhặt trứng"] = "Auto Collect Eggs",
	["Sự Kiện Đảo Tiền Sử"] = "Prehistoric Island Event",
	["Tự tìm Đảo Tiền Sử"] = "Auto Find Prehistoric Island",
	["Tự làm sự kiện Đảo Tiền Sử"] = "Auto Prehistoric Island Event",
	["Tự mở sự kiện, đánh Golem, sửa núi lửa"] = "Auto start event, fight Golem, fix volcano",
	["Hoàn Thành Núi Lửa"] = "Finish Volcano",
	["Bỏ chế tạo Volcanic Magnet (đã đủ)"] = "Skip Crafting Volcanic Magnet (already have)",
	["Bỏ nhặt xương (đã đủ)"] = "Skip Collecting Bones (already have)",
	["Hoàn thành sự kiện Đảo Tiền Sử"] = "Finish Prehistoric Island Event",
	["Trái & Raid"] = "Fruit & Raid",
	["Trái Ác Quỷ"] = "Devil Fruits",
	["Trái ác quỷ ngẫu nhiên"] = "Random Devil Fruit",
	["Cửa hàng trái cây tự động"] = "Auto Store Fruits",
	["Tự động đóng giao diện Gacha"] = "Auto Close Gacha UI",
	["Tự động đánh thức trái cây"] = "Auto Awaken Fruit",
	["Nhận trái cây trong kho ở mức thấp Beli"] = "Take Fruit From Inventory When Beli Is Low",
	["Tự động đột kích"] = "Auto Start Raid",
	["Instant Kill Đảo 4-5 Đột kích"] = "Instant Kill Raid Islands 4-5",
	["Chủng Tộc"] = "Races",
	["Tự nâng cấp tộc V2-V3 Draco"] = "Auto Upgrade Draco Race V2-V3",
	["Tự làm nhiệm vụ Draco"] = "Auto Draco Quests",
	["Tự thử nghiệm Draco"] = "Auto Draco Trial",
	["Thử nghiệm đầy đủ Draco"] = "Full Draco Trial",
	["Tự mua Gear Draco"] = "Auto Buy Draco Gear",
	["Tộc V2 / V3"] = "Race V2 / V3",
	["Tự nâng cấp tộc V2-V3"] = "Auto Upgrade Race V2-V3",
	["Tự nhận Cyborg"] = "Auto Get Cyborg",
	["Tự nhận Cyborg (nhặt rương)"] = "Auto Get Cyborg (Collect Chests)",
	["Tự nhận Ghoul"] = "Auto Get Ghoul",
	["Không có ếch"] = "No Frog",
	["Tộc V4"] = "Race V4",
	["Tự mua thiết bị"] = "Auto Buy Gear",
	["Dịch chuyển Đồng hồ cổ đại"] = "Teleport To Ancient Clock",
	["Tự chọn bánh răng"] = "Auto Choose Gear",
	["Tự hoàn thành nhiệm vụ tàu"] = "Auto Finish Train Quest",
	["Xếp chồng tàu với thử nghiệm tộc"] = "Stack Train With Race Trial",
	["Cần kéo tự động"] = "Auto Pull Lever",
	["Thử Nghiệm"] = "Trials",
	["Nhiều thử nghiệm"] = "Multi Trial",
	["Tự đặt lại ký tự"] = "Auto Reset Character",
	["Tự dùng thử"] = "Auto Finish Trial",
	["Tự bật V3 gần cửa"] = "Auto Activate V3 Near Door",
	["Tự kích hoạt tộc [ Active Helper ]"] = "Auto Activate Race [ Active Helper ]",
	["Tween đến cửa Tộc"] = "Tween To Race Door",
	["Tự đánh người chơi (V4)"] = "Auto Fight Players (V4)",
	["Đổi mã"] = "Redeem Codes",
	["Mua khóa đá lửa kép"] = "Buy Dual Flint Lock",
	["Mua pháo"] = "Buy Cannon",
	["Cuộc đua lại"] = "Reroll Race",
	["Mua Cyborg đua"] = "Buy Cyborg Race",
	["Mua ma cà rồng đua"] = "Buy Vampire Race",
	["Haki quan sát ($750,000)"] = "Observation Haki ($750,000)",
	["Võ Chân Đen"] = "Black Leg",
	["Điện"] = "Electric",
	["Karate Người Cá"] = "Fishman Karate",
	["Hơi Thở Rồng"] = "Dragon Breath",
	["Siêu Nhân"] = "Superhuman",
	["Bước Chết"] = "Death Step",
	["Móng Vuốt Điện"] = "Electric Claw",
	["Karate Cá Mập"] = "Sharkman Karate",
	["Nhà Rồng"] = "Dragon Talon",
	["Thiên Chúa Con Người"] = "Godhuman",
	["Nghệ Thuật Lạc Quan"] = "Sanguine Art",
	["Dán Job Id..."] = "Paste Job Id...",
	["Sao chép Job Id"] = "Copy Job Id",
	["Đổi Máy Chủ"] = "Server Hop",
	["Server Hop (ít người hơn)"] = "Server Hop (Fewer Players)",
	["Vào lại máy chủ"] = "Rejoin Server",
	["Người Chơi"] = "Player",
	["Dùng Tween"] = "Use Tween",
	["Sửa lỗi nút UI trò chơi"] = "Fix Game UI Buttons",
	["Tải cấu hình trong Web"] = "Load Config From Web",
	["Hiển thị mục"] = "Show Items",
	["Mở cửa hàng trái ác quỷ"] = "Open Devil Fruit Shop",
	["Mở cửa hàng trái ác quỷ Mirage"] = "Open Mirage Devil Fruit Shop",
	["Thống Kê"] = "Stats",
	["Thống kê tự động"] = "Auto Stats",
	["Dịch Chuyển"] = "Teleport",
	["Dịch chuyển đến Npc"] = "Teleport To NPC",
	["Dịch chuyển đến đảo"] = "Teleport To Island",
	["Dịch chuyển Mirage"] = "Teleport To Mirage",
	["Dịch chuyển Đảo Tiền Sử"] = "Teleport To Prehistoric Island",
	["Hình Ảnh"] = "Images",
	["ESP Người chơi"] = "ESP Players",
	["ESP Đảo"] = "ESP Islands",
	["ESP Trái ác quỷ"] = "ESP Devil Fruits",
	["Màn Hình"] = "Screen",
	["Tăng FPS"] = "FPS Boost",
	["Màn hình đen"] = "Black Screen",
	["Ẩn / Hiện Chat"] = "Hide / Show Chat",
	["ID hoặc rbxassetid://..."] = "ID or rbxassetid://...",
	["Áp dụng logo"] = "Apply Logo",
	["Gửi thử Webhook"] = "Send Test Webhook",
	["Lưu Config"] = "Save Config",
	["Tải Config"] = "Load Config",
	["Webhook khi tìm thấy trái"] = "Webhook When Fruit Found",
	["Webhook random trái"] = "Webhook Random Fruit",
	["Ẩn tên (Name Mask)"] = "Name Mask",
	["Gửi khi cất trái"] = "Send When Fruit Stored",
	["Gửi khi tìm thấy Leviathan"] = "Send When Leviathan Found",
	["Gửi khi tìm thấy Mystic Island"] = "Send When Mystic Island Found",
	["Gửi khi tìm thấy Đảo Tiền Sử"] = "Send When Prehistoric Island Found",
	["Tiện Ích"] = "Utilities",
}
local function tr(t)
	if LANGUAGE == "English" then return EN[t] or t end
	return t
end

local Library = { Flags = {}, _setters = {}, Info = {}, _logos = {}, _previews = {} }

--// Maru Hub config: Key:value, một thiết lập trên mỗi dòng.
--// Đây chỉ là dữ liệu cấu hình; các mục aimbot/auto-gameplay không có mã thực thi.
Library.ConfigDefaults = {
	['AimbotGun'] = false,
	['AimbotSkill'] = false,
	['AllowAttackPlayers'] = true,
	['AllowFastTeleport'] = true,
	['AttackByDragonStorm'] = false,
	['AttackBySoulGuitar'] = false,
	['AttackM1Fruits'] = true,
	['AutoAcceptAnglerQuest'] = false,
	['AutoAcceptBossQuest'] = false,
	['AutoActiveRaceWithHost'] = false,
	['AutoAwakeFruit'] = false,
	['AutoAwakenedBosses'] = false,
	['AutoBartiloQuest'] = false,
	['AutoBuyBait'] = false,
	['AutoBuyChip'] = false,
	['AutoBuyHakiColor'] = false,
	['AutoBuyLegendarySwrod'] = false,
	['AutoCastleRaid'] = false,
	['AutoCDK'] = false,
	['AutoChooseGear'] = false,
	['AutoChooseGearDraco'] = false,
	['AutoCitizenQuest'] = false,
	['AutoCollectAzureEmber'] = false,
	['AutoCollectBone'] = false,
	['AutoCollectEgg'] = false,
	['AutoCompleteAnglerQuest'] = false,
	['AutoCraftPotions'] = false,
	['AutoCraftRings'] = false,
	['AutoCraftSharkAnchor'] = false,
	['AutoCraftVolcanicMagnet'] = false,
	['AutoCyborgRace'] = false,
	['AutoDarkBladeV2'] = false,
	['AutoDeathStep'] = false,
	['AutoDeliverLeviathanHeart'] = false,
	['AutoDojoQuest'] = false,
	['AutoDragonHunter'] = false,
	['AutoDragonTalon'] = false,
	['AutoDressrosaQuest'] = false,
	['AutoElectricClaw'] = false,
	['AutoEliteHunter'] = false,
	['AutoFarmBerry'] = false,
	['AutoFarmBone'] = false,
	['AutoFarmBoss'] = false,
	['AutoFarmCakePrince'] = false,
	['AutoFarmChest'] = false,
	['AutoFarmDarkbeard'] = false,
	['AutoFarmDungeon'] = false,
	['AutoFarmEctoplasm'] = false,
	['AutoFarmFactory'] = false,
	['AutoFarmInventoryMastery'] = false,
	['AutoFarmKen'] = false,
	['AutoFarmLawBoss'] = false,
	['AutoFarmLevel'] = false,
	['AutoFarmMasteryFruit'] = false,
	['AutoFarmMasteryGun'] = false,
	['AutoFarmMaterials'] = false,
	['AutoFarmSeaEvent'] = false,
	['AutoFarmSoulReaper'] = false,
	['AutoFarmTyrant'] = true,
	['AutoFarmUpgradeMaterials'] = false,
	['AutoFindFruit'] = false,
	['AutoFindFruitWebhook'] = false,
	['AutoFindKitsuneIsland'] = false,
	['AutoFindLeviathanGate'] = false,
	['AutoFindMirageIsland'] = false,
	['AutoFindPrehistoricEventIsland'] = false,
	['AutoFinishDracoTrial'] = false,
	['AutoFinishTrain'] = false,
	['AutoFinishTrial'] = false,
	['AutoFishing'] = false,
	['AutoFishSlapMinigame'] = false,
	['AutoFullyPrehistoric'] = false,
	['AutoGhoulRace'] = false,
	['AutoGhoulRaceHOP'] = false,
	['AutoGodhuman'] = false,
	['AutoHalloweenBosses'] = false,
	['AutoHalloweenGacha'] = false,
	['AutoHalloweenPumpkins'] = false,
	['AutoHalloweenSummon'] = false,
	['AutoHalloweenTreat'] = false,
	['AutoIgniteHydraTorches'] = false,
	['AutoJoinDungeon'] = false,
	['AutoKenV2Quest'] = false,
	['AutoKillAura'] = false,
	['AutoKillLeviathan'] = false,
	['AutoKillMonster'] = false,
	['AutoKillPlayerV4'] = false,
	['AutoKitsuneStatue'] = false,
	['AutoLoad'] = false,
	['AutoMidnightBlade'] = false,
	['AutoOpenLeviathanGate'] = false,
	['AutoPullLever'] = false,
	['AutoRaceV2'] = false,
	['AutoRaceV3'] = false,
	['AutoRainbowHaki'] = false,
	['AutoRandomBone'] = false,
	['AutoRandomFruit'] = false,
	['AutoRandomFruitWebhook'] = false,
	['AutoRandomRings'] = false,
	['AutoReconnectDungeon'] = false,
	['AutoRelicEvent'] = false,
	['AutoRengoku'] = false,
	['AutoRepairBoat'] = true,
	['AutoResetCharacter'] = false,
	['AutoRipIndra'] = false,
	['AutoSaber'] = false,
	['AutoSeaWithFriend'] = false,
	['AutoSecretQuests'] = false,
	['AutoSelectBuff'] = false,
	['AutoSellFish'] = false,
	['AutoSGT'] = false,
	['AutoSharkmanKarate'] = false,
	['AutoShootLeviathanHeart'] = false,
	['AutoSnipeFruit'] = false,
	['AutoSpookyGachaWebhook'] = false,
	['AutoStartRaid'] = false,
	['AutoStats'] = true,
	['AutoStoreFruit'] = false,
	['AutoSuperhuman'] = false,
	['AutoTeleportToDoor'] = false,
	['AutoTouchPlate'] = false,
	['AutoTPDungeonHub'] = false,
	['AutoTradeAzureEmber'] = false,
	['AutoTradeSpy'] = false,
	['AutoTrainDracoQuest'] = false,
	['AutoTrainDracoV2V3'] = false,
	['AutoTTK'] = false,
	['AutoTurnOnPvP'] = false,
	['AutoTurnOnRaceV3'] = false,
	['AutoTurnOnRaceV4'] = true,
	['AutoTushita'] = false,
	['AutoTweenSpeed'] = true,
	['AutoUnstoreFruit'] = false,
	['AutoUpgradeGunInventory'] = false,
	['AutoUpgradeSwordInventory'] = false,
	['AutoUseBuso'] = true,
	['AutoUseKen'] = true,
	['AutoUsePotions'] = false,
	['AutoUseRodSkill'] = false,
	['AutoYama'] = false,
	['AutoZouQuest'] = false,
	['AwakenedBossHop'] = false,
	['AwakenedBossMode'] = 'Farm Repeatedly',
	['BlackScreen'] = false,
	['BoatRepairHealth'] = 50,
	['BoatRepairNoSeaEvent'] = true,
	['BringMob'] = true,
	['BuyChipLawBoss'] = false,
	['DamageAura'] = false,
	['Distance_X'] = -100,
	['Distance_Y'] = 15,
	['Distance_Z'] = 0,
	['DodgeNoCD'] = false,
	['DojoContinuousSailing'] = true,
	['DoubleAttack'] = true,
	['DracoTrainMode'] = '',
	['DracoV3TerrorSkill'] = 'C,X,Z',
	['DracoV3TerrorWeapon'] = 'Melee',
	['EscapeDungeonSkills'] = true,
	['EscapeRoughSea'] = true,
	['EscapeSeaBeast'] = true,
	['EscapeTerrorShark'] = false,
	['EscapeTyrantSkills'] = true,
	['ESP_Berry'] = false,
	['ESP_CursedSeed'] = false,
	['ESP_DevilFruit'] = true,
	['ESP_Gear'] = false,
	['ESP_Island'] = false,
	['ESP_Players'] = false,
	['FarmEliteIndra'] = false,
	['FarmLevelQuestFly'] = true,
	['FarmQuestBone'] = false,
	['FarmQuestCake'] = false,
	['FindChestFarmDarkbeard'] = false,
	['Fly'] = false,
	['FlyBoat'] = false,
	['FPSBoost'] = true,
	['FruitPrice'] = '',
	['FruitWebhookURL'] = '',
	['FullBright'] = false,
	['HalloweenBossCombatMode'] = 'Farm Settings',
	['HalloweenBossNormalAttack'] = true,
	['HalloweenBossUseSkills'] = false,
	['HalloweenBossWeaponMode'] = 'Rotate Weapons',
	['HalloweenFightSpawns'] = true,
	['HalloweenPumpkinCandyTarget'] = 5000,
	['HalloweenPumpkinPriority'] = 'Cursed Seed First',
	['HalloweenStopPumpkinsAtCandy'] = false,
	['HalloweenWeapon'] = 'Melee',
	['Hold_C'] = 0,
	['Hold_V'] = 0,
	['Hold_X'] = 0,
	['Hold_Z'] = 0,
	['HoldingSkill'] = false,
	['HopFarmBerry'] = false,
	['HopFarmChest'] = false,
	['HopFarmDarkbeard'] = false,
	['HopFarmElite'] = false,
	['HopFarmEliteIndra'] = false,
	['HopFarmSoulReaper'] = false,
	['HopFindFruit'] = false,
	['InfGeppo'] = false,
	['InfSoru'] = false,
	['InstantKillRelicGolem'] = false,
	['InstantTeleportToHubAfterResult'] = false,
	['InterfaceTheme'] = 'Maru Blue',
	['JobId'] = '',
	['Kill_At'] = 25,
	['KillAura'] = false,
	['LeviathanDamagePerSegment'] = 30000,
	['LeviathanHeartDestination'] = 'Tiki',
	['LeviathanSegmentDamage'] = false,
	['LeviFindDirection'] = 'Left',
	['MaruLanguage'] = 'Tiếng Việt',
	['MasteryFlyUp'] = true,
	['MaxPlayersDungeon'] = 2,
	['MenuKeybind'] = 'LeftControl',
	['MobAura'] = false,
	['PartyDungeonEnabled'] = false,
	['PartyDungeonHost'] = '',
	['PartyDungeonMembers'] = '',
}
for key, value in pairs(Library.ConfigDefaults) do
    Library.Flags[key] = value
end

local function parseConfigValue(value)
    if value == "true" then return true end
    if value == "false" then return false end
    local number = tonumber(value)
    if number ~= nil then return number end
    return value
end

function Library:SaveConfig(name)
    if not writefile then return false end
    local keys = {}
    for key in pairs(self.Flags) do
        if key ~= "Game" and key ~= "Version" then table.insert(keys, key) end
    end
    table.sort(keys)
    local lines = { "Game:BloxFruits", "Version:1" }
    for _, key in ipairs(keys) do
        local value = self.Flags[key]
        table.insert(lines, tostring(key) .. ":" .. tostring(value))
    end
    return pcall(writefile, (name or "Maru_Beta") .. ".cfg", table.concat(lines, "\n"))
end

function Library:LoadConfig(name)
    if not (readfile and isfile) then return false end
    local file = (name or "Maru_Beta") .. ".cfg"
    if not isfile(file) then return false end
    local ok, content = pcall(readfile, file)
    if not ok or type(content) ~= "string" then return false end
    for line in content:gmatch("[^\r\n]+") do
        local key, value = line:match("^([^:]+):(.*)$")
        if key and key ~= "Game" and key ~= "Version" then
            local parsed = parseConfigValue(value)
            self.Flags[key] = parsed
            if self._setters[key] then
                self._setters[key](parsed)
            end
        end
    end
    return true
end

-- đổi logo (nút nổi, logo menu và ảnh minh họa) bằng ID số hoặc rbxassetid://...
function Library:SetLogo(id)
	id = (tostring(id or ""):gsub("%s", ""))
	if id == "" then return false end
	if id:match("^%d+$") then id = "rbxassetid://" .. id end
	for _, list in ipairs({ self._logos, self._previews }) do
		for _, o in ipairs(list) do o.Image = id end
	end
	return true
end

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

local function makeDraggable(handle, target, canDrag)
	local dragging, startPos, startInput
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if canDrag and not canDrag() then return end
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

--------------------------------------------------------------------- window
function Library:CreateWindow(title)
	local gui = new("ScreenGui", {
		Name = "MaruBetaUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")

	local main = new("Frame", {
		Size = UDim2.fromOffset(WIN_W, WIN_H), Position = UDim2.new(0.5, -WIN_W // 2, 0.5, -WIN_H // 2),
		BackgroundColor3 = THEME.Bg, BorderSizePixel = 0, ClipsDescendants = true,
	}, gui)
	corner(main, 10); stroke(main)

	-- thanh trên: logo (bấm để đổi nhóm tab) + tab dạng viên thuốc chia đều
	local top = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, main)
	local logoBtn = new("ImageButton", {
		Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(6, 3),
		BackgroundTransparency = 1, Image = LOGO, AutoButtonColor = false,
	}, top)

	local tabBar = new("Frame", {
		Size = UDim2.new(1, -66, 0, 26), Position = UDim2.fromOffset(58, 9), BackgroundTransparency = 1,
	}, top)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)

	local pages = new("Frame", {
		Size = UDim2.new(1, -12, 1, -50), Position = UDim2.fromOffset(6, 46), BackgroundTransparency = 1,
	}, main)

	makeDraggable(top, main)

	-- nút logo nổi để mở/đóng menu
	local floatBtn = new("ImageButton", {
		Size = UDim2.fromOffset(56, 56), Position = UDim2.new(0, 14, 0.3, 0),
		BackgroundColor3 = THEME.Bg, Image = LOGO, AutoButtonColor = false,
	}, gui)
	corner(floatBtn, 11); stroke(floatBtn, THEME.Stroke)
	makeDraggable(floatBtn, floatBtn, function() return Library.Flags.LogoDraggable ~= false end)
	Library._logos = { logoBtn, floatBtn }
	local opened = true
	local function toggleMenu()
		opened = not opened
		main.Visible = opened
	end
	floatBtn.MouseButton1Click:Connect(toggleMenu)
	new("UIScale", { Scale = 1 }, main)
	Library._main, Library._float, Library._toggle = main, floatBtn, toggleMenu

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
				TextColor3 = (x == t) and THEME.TabOnText or THEME.Text,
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
			Text = (TAB_ICONS[name] and (TAB_ICONS[name] .. " ") or "") .. tr(name), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.Text,
			Visible = (g == group), TextTruncate = Enum.TextTruncate.AtEnd,
		}, tabBar)
		corner(btn, 13)

		local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
		local function column(side)
			local c = new("ScrollingFrame", {
				Size = (COLUMNS == 1) and UDim2.fromScale(1, 1) or UDim2.new(0.5, -3, 1, 0),
				Position = (COLUMNS == 1) and UDim2.new() or UDim2.new(side == "Left" and 0 or 0.5, side == "Left" and 0 or 3, 0, 0),
				BackgroundColor3 = THEME.Column, BorderSizePixel = 0, ScrollBarThickness = 2,
				ScrollBarImageColor3 = THEME.Off,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			}, page)
			corner(c, 6)
			new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, c)
			new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 7) }, c)
			return c
		end
		local cols
		if COLUMNS == 1 then
			local only = column("Left")
			cols = { Left = only, Right = only }
		else
			cols = { Left = column("Left"), Right = column("Right") }
		end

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
				Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
				Text = SEC_ICONS[text] and (SEC_ICONS[text] .. "  " .. tr(text) .. "  " .. SEC_ICONS[text]) or tr(text),
				Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.Text,
				LayoutOrder = nextOrder(col),
			}, col)
			local S = {}

			local function row(h)
				local r = new("Frame", {
					Size = UDim2.new(1, 0, 0, h or 28), BackgroundColor3 = THEME.Row, LayoutOrder = nextOrder(col),
					BorderSizePixel = 0,
				}, col)
				corner(r, 5)
				return r
			end
			local function rowLabel(r, txt, w)
				return new("TextLabel", {
					Size = UDim2.new(1, -(w or 50), 1, 0), Position = UDim2.fromOffset(9, 0), BackgroundTransparency = 1,
					Text = tr(txt), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
				}, r)
			end

			-- công tắc: vòng tròn xám (tắt) -> tròn xanh có dấu ✓ (bật)
			function S:AddToggle(flag, text, default, callback)
				local r = row(32); rowLabel(r, text, 56)
				local knob = new("TextButton", {
					Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -32, 0.5, -12),
					BackgroundColor3 = THEME.Off, Text = "", Font = Enum.Font.GothamBold,
					TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				}, r)
				corner(knob, 12)
				local knobStroke = new("UIStroke", {
					Color = THEME.Off, Thickness = 1, Transparency = 0.35
				}, knob)
				local function set(v)
					Library.Flags[flag] = v
					knob.Text = v and "✓" or ""
					knob.TextColor3 = Color3.fromRGB(255, 255, 255)
					tween(knob, 0.15, {
						BackgroundColor3 = v and THEME.Accent or THEME.Off
					})
					tween(knobStroke, 0.15, {
						Color = v and Color3.fromRGB(235, 255, 255) or THEME.Off,
						Transparency = v and 0.05 or 0.35,
						Thickness = v and 1.6 or 1
					})
					if callback then task.spawn(callback, v) end
				end
				knob.MouseButton1Click:Connect(function() set(not Library.Flags[flag]) end)
				Library._setters[flag] = set
				set(default and true or false)
			end

			-- thanh trượt: nhãn trái, giá trị mờ bên phải, thanh xanh dày
			function S:AddSlider(flag, text, min, max, default, callback)
				local r = row(40)
				local lbl = new("TextLabel", {
					Size = UDim2.new(0.7, -10, 0, 18), Position = UDim2.fromOffset(9, 4), BackgroundTransparency = 1,
					Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.Text, Text = tr(text),
					TextXAlignment = Enum.TextXAlignment.Left,
				}, r)
				local val = new("TextLabel", {
					Size = UDim2.new(0.3, -10, 0, 18), Position = UDim2.new(0.7, 0, 0, 4), BackgroundTransparency = 1,
					Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = THEME.Off, Text = "",
					TextXAlignment = Enum.TextXAlignment.Right,
				}, r)
				local bar = new("Frame", {
					Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 26),
					BackgroundColor3 = THEME.Off, BorderSizePixel = 0,
				}, r)
				corner(bar, 4)
				local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, bar)
				corner(fill, 4)
				local knob = new("Frame", {
					Size = UDim2.fromOffset(8, 14), AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
				}, bar)
				corner(knob, 3)
				local function set(v)
					v = math.clamp(math.floor(v + 0.5), min, max)
					Library.Flags[flag] = v
					local a = (v - min) / (max - min)
					fill.Size = UDim2.fromScale(a, 1)
					knob.Position = UDim2.fromScale(a, 0.5)
					val.Text = tostring(v)
					if callback then task.spawn(callback, v) end
				end
				local sliding = false
				local function fromInput(x)
					set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
				end
				r.InputBegan:Connect(function(i)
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

			-- dropdown mở NGAY TRONG cột (đẩy các dòng bên dưới xuống); mục đang chọn có vạch xanh bên trái
			function S:AddDropdown(flag, text, options, default, callback)
				local r = row(30); rowLabel(r, text, 126)
				local btn = new("TextButton", {
					Size = UDim2.new(0, 112, 0, 22), Position = UDim2.new(1, -118, 0.5, -11),
					BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Font = Enum.Font.Gotham,
					TextSize = 10, TextColor3 = THEME.SubText, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
				corner(btn, 5); stroke(btn)
				new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 18) }, btn)
				new("TextLabel", {
					Size = UDim2.fromOffset(16, 22), Position = UDim2.new(1, -2, 0, 0), AnchorPoint = Vector2.new(1, 0),
					BackgroundTransparency = 1, Text = "⌄", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.SubText,
				}, btn)
				local list = new("Frame", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(38, 38, 41), Visible = false, LayoutOrder = nextOrder(col),
				}, col)
				corner(list, 5)
				new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)

				local marks = {}
				local function set(v)
					Library.Flags[flag] = v
					btn.Text = tr(tostring(v))
					for opt, m in pairs(marks) do m.Visible = (opt == v) end
					list.Visible = false
					if callback then task.spawn(callback, v) end
				end
				for i, opt in ipairs(options) do
					local o = new("TextButton", {
						Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "   " .. tr(tostring(opt)),
						Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.Text,
						TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
					}, list)
					marks[opt] = new("Frame", {
						Size = UDim2.new(0, 2, 0, 16), Position = UDim2.new(0, 3, 0.5, -8),
						BackgroundColor3 = THEME.Accent, BorderSizePixel = 0, Visible = false,
					}, o)
					o.MouseButton1Click:Connect(function() set(opt) end)
				end
				btn.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
				Library._setters[flag] = set
				set(default or options[1])
			end

			-- nút xám phẳng (Teleport..., Place...)
			function S:AddButton(text, callback)
				local b = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = THEME.Button, AutoButtonColor = true,
					Text = tr(text), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.Text,
					LayoutOrder = nextOrder(col), BorderSizePixel = 0,
				}, col)
				corner(b, 5)
				b.MouseButton1Click:Connect(function() if callback then task.spawn(callback) end end)
			end

			-- dòng chữ căn giữa (vd: "Killed: 497")
			function S:AddLabel(text)
				return new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = tr(text),
					Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.Text, LayoutOrder = nextOrder(col),
				}, col)
			end

			-- ảnh minh họa (mặc định là logo); đổi cùng logo bằng Library:SetLogo
			function S:AddImage(image, height)
				local r = row(height or 90)
				local img = new("ImageLabel", {
					Size = UDim2.new(1, -16, 1, -12), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1,
					Image = image or LOGO, ScaleType = Enum.ScaleType.Fit,
				}, r)
				table.insert(Library._previews, img)
				return img
			end

			-- dòng trạng thái căn giữa, cập nhật bằng Library:SetInfo(flag, giá trị)
			function S:AddStatus(flag, text, value)
				local lbl = S:AddLabel(tr(text) .. ": " .. tostring(value))
				Library.Info[flag] = function(val) lbl.Text = tr(text) .. ": " .. tostring(val) end
				return lbl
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
					Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.fromOffset(9, 0), BackgroundTransparency = 1,
					Text = tr(text), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = THEME.SubText,
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
				local v = new("TextLabel", {
					Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1,
					Text = tostring(value), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = THEME.Text,
					TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
				}, r)
				Library.Info[flag] = function(val) v.Text = tostring(val) end
				return v
			end

			-- ghi chú nhỏ, tự xuống dòng
			function S:AddNote(text)
				return new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
					Text = tr(text), Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = THEME.SubText,
					TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(col),
				}, new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1, LayoutOrder = nextOrder(col) }, col))
			end

			-- ô nhập chữ
			function S:AddInput(flag, text, placeholder)
				local r = row(30); rowLabel(r, text, 136)
				local box = new("TextBox", {
					Size = UDim2.new(0, 124, 0, 22), Position = UDim2.new(1, -132, 0.5, -11),
					BackgroundColor3 = THEME.Bg, Text = "", PlaceholderText = tr(placeholder or ""),
					PlaceholderColor3 = THEME.SubText, TextColor3 = THEME.Text, Font = Enum.Font.Gotham,
					TextSize = 10, ClearTextOnFocus = false,
				}, r)
				corner(box, 5); stroke(box)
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

local Window = Library:CreateWindow("Maru Beta")

local function T(sec, flag, text, default)
	if Library.ConfigDefaults[flag] ~= nil then default = Library.ConfigDefaults[flag] end
	sec:AddToggle(flag, text, default or false, function(v)
		local h = Handlers[flag]
		if h then h(v) end
	end)
end
local function list(sec, items)
	for _, it in ipairs(items) do T(sec, it[1], it[2], it[3]) end
end
local function D(sec, flag, text, options, default)
	if Library.ConfigDefaults[flag] ~= nil then default = Library.ConfigDefaults[flag] end
	sec:AddDropdown(flag, text, options, default, function(v)
		local h = Handlers[flag]
		if h then h(v) end
	end)
end
local function S(sec, flag, text, min, max, default)
	if type(Library.ConfigDefaults[flag]) == "number" then default = Library.ConfigDefaults[flag] end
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

local ST = SFarm:AddSection("Left", "Cài Đặt Chung")
ST:AddTimer()
S(ST, "TweenSpeed", "Tốc độ Tween", 50, 500, 300)
list(ST, {
	{ "RiskyMode",         "Bật Risky Mode" },
	{ "EnableHop",         "Bật HOP" },
	{ "FastAttack",        "Bật Fast Attack" },
	{ "BypassTP",          "Bật Bypass TP" },
	{ "DisableDamageText", "Tắt chữ sát thương" },
})
local AU = SFarm:AddSection("Left", "Aura")
list(AU, {
	{ "MobAura",    "Mob Aura" },
	{ "KillAura",   "Kill Aura" },
	{ "DamageAura", "Damage Aura" },
})
local EC = SFarm:AddSection("Left", "Màu Tăng Cường")
D(EC, "EnhanceColor", "Select Colors", { "N/A", "Pure Red", "Bright Yellow", "Yellow Sunshine" }, "N/A")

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

local C5 = SFarm:AddSection("Right", "Độ Trễ Kỹ Năng")
S(C5, "SkillDelay_Z", "Độ trễ Z (giây)", 0, 10, 1)
S(C5, "SkillDelay_X", "Độ trễ X (giây)", 0, 10, 1)
S(C5, "SkillDelay_C", "Độ trễ C (giây)", 0, 10, 1)
S(C5, "SkillDelay_V", "Độ trễ V (giây)", 0, 10, 1)

---------------------------------------------------------------- Farm
local Farm = Window:AddTab("Farm")

local F1 = Farm:AddSection("Left", "Auto Farm Level")
list(F1, {
	{ "AutoFarmLevel",  "Auto Farm Level" },
	{ "AcceptQuestNpc", "Nhận Nhiệm Vụ Tại NPC", true },
})
list(F1, {
	{ "AutoDressrosaQuest", "Nhận Nhiệm Vụ Dressrosa" },
	{ "AutoZouQuest",       "Nhận Nhiệm Vụ Zou" },
})
local F2 = Farm:AddSection("Left", "Farm Bone")
F2:AddStatus("BoneCount", "Bones", "N/A")
list(F2, {
	{ "AutoFarmBone",   "Farm Bone" },
	{ "FarmQuestBone",  "Nhận Nhiệm Vụ Tại NPC" },
})
list(F2, {
	{ "AutoRandomBone", "Random Bone Surprise" },
	{ "EnabledPray",    "Pray" },
	{ "EnabledTryLuck", "Try Luck" },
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
list(F4, {
	{ "MasteryFruitBone",         "Farm Mastery Trái [ Bone ]" },
	{ "MasteryGunBone",           "Farm Mastery Súng [ Bone ]" },
	{ "MasteryFruitCake",         "Farm Mastery Trái [ Cake Pirates ]" },
	{ "MasteryGunCake",           "Farm Mastery Súng [ Cake Pirates ]" },
	{ "AutoFarmAllSwordMastery",  "Tự farm thông thạo mọi kiếm" },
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

local FX = Farm:AddSection("Right", "Thu Thập Sự Kiện")
list(FX, {
	{ "AutoCollectBlazeEmber",  "Tự nhặt Blaze Ember" },
	{ "AutoCollectDragonEggs",  "Tự nhặt Trứng Rồng" },
	{ "AutoCollectDragonBones", "Tự nhặt Xương Rồng" },
	{ "AutoCollectFireFlowers", "Tự nhặt Fire Flowers" },
})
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

local FM = Farm:AddSection("Left", "Hàm Tổng Hợp")
list(FM, { { "AutoCastleRaid", "Tự làm Castle Raid" } })

---------------------------------------------------------------- Boss
local Boss = Window:AddTab("Boss")

local B1 = Boss:AddSection("Left", "Boss Rip Indra")
B1:AddStatus("EliteHunterProgress", "Elite Hunter Progress", "N/A")
list(B1, {
	{ "AutoEliteHunter",  "Tự săn Elite Hunter" },
	{ "HopFarmElite",     "Đổi máy chủ săn Elite Hunter" },
	{ "HopChaliceSafe",   "Đổi MC nếu có God's Chalice, về vùng an toàn" },
	{ "AutoTouchPlate",   "Tự chạm bảng màu Haki" },
	{ "AutoSummonRipIndra","Tự triệu hồi Rip Indra" },
	{ "AutoRipIndra",     "Đánh Rip Indra" },
})
list(B1, {
	{ "HopFullMoon",     "Đổi MC tìm trăng tròn" },
	{ "LockCameraMoon",  "Tự khóa camera vào mặt trăng" },
	{ "HopUntilChalice", "Đổi MC đến khi có God's Chalice" },
})
B(B1, "Hop Server Near 4h (Sea 3)", "HopNear4hSea3")
local BP = Boss:AddSection("Left", "Địa Điểm")
B(BP, "Place Indra Spawner", "PlaceIndraSpawner")
B(BP, "Place Holy Torchs",   "PlaceHolyTorchs")
local B2 = Boss:AddSection("Left", "Raid Law")
list(B2, {
	{ "BuyChipLawBoss",  "Tự mua chip" },
	{ "AutoFarmLawBoss", "Đánh Law" },
})
B(B2, "Teleport To Lab Order", "TeleportLabOrder")
local B3 = Boss:AddSection("Left", "Boss Soul Reaper")
list(B3, {
	{ "AutoFarmSoulReaper", "Đánh Soul Reaper" },
	{ "SummonSoulReaper",   "Triệu hồi Soul Reaper" },
})

local B4 = Boss:AddSection("Right", "Boss Dough King")
B4:AddStatus("CakeKilled", "Cake Prince Killed", "N/A")
list(B4, {
	{ "AutoFarmCakePrince", "Đánh Dough King" },
	{ "SummonDoughKing",    "Triệu hồi Dough King" },
	{ "HopFindDoughKing",   "Đổi máy chủ tìm Dough King" },
})
list(B4, { { "FarmQuestCake", "Nhận nhiệm vụ Cake Prince" } })
local BTY = Boss:AddSection("Right", "Tyrant")
BTY:AddStatus("TyrantStatus", "Tyrant Status", "N/A")
list(BTY, { { "AutoFarmTyrant", "Auto Tyrant of the Skies" } })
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

local HW = Boss:AddSection("Left", "Hallow Events")
list(HW, {
	{ "AutoHallowScytheBoss",         "Tự đánh Hallow Scythe Boss" },
	{ "AutoHalloweenBosses",          "Tự đánh Boss Halloween" },
	{ "AutoHalloweenSummon",          "Tự triệu hồi Halloween" },
	{ "AutoHalloweenPumpkins",        "Tự nhặt Bí Ngô" },
	{ "AutoHalloweenTreat",           "Tự nhận Treat" },
	{ "AutoHalloweenGacha",           "Tự quay Gacha Halloween" },
	{ "HalloweenFightSpawns",         "Đánh quái xuất hiện" },
	{ "HalloweenBossNormalAttack",    "Boss: đánh thường" },
	{ "HalloweenBossUseSkills",       "Boss: dùng kỹ năng" },
	{ "HalloweenStopPumpkinsAtCandy", "Dừng nhặt khi đủ Candy" },
})
S(HW, "HalloweenPumpkinCandyTarget", "Mục tiêu Candy", 0, 20000, 5000)
D(HW, "HalloweenPumpkinPriority", "Ưu tiên nhặt", { "Cursed Seed First", "Pumpkin First" }, "Cursed Seed First")
D(HW, "HalloweenWeapon",          "Vũ khí", { "Melee", "Sword", "Gun", "Blox Fruit" }, "Melee")
D(HW, "HalloweenBossCombatMode",  "Kiểu đánh Boss", { "Farm Settings", "Custom" }, "Farm Settings")
D(HW, "HalloweenBossWeaponMode",  "Chế độ vũ khí", { "Rotate Weapons", "Single Weapon" }, "Rotate Weapons")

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
local I5 = Items:AddSection("Left", "Cursed Dual Katana")
list(I5, {
	{ "AutoFinishYamaQuests",    "Tự hoàn thành nhiệm vụ Yama" },
	{ "AutoFinishTushitaQuests", "Tự hoàn thành nhiệm vụ Tushita" },
	{ "AutoGetCursedDualKatana", "Tự lấy Cursed Dual Katana" },
})
local I6 = Items:AddSection("Left", "Zou")
list(I6, {
	{ "AutoCavander",   "Tự lấy Cavander" },
	{ "AutoBuddySword", "Tự lấy Buddy Sword" },
})
local I7 = Items:AddSection("Right", "Skull Guitar")
I7:AddStatus("SkullMoonStatus", "Moon Status", "Wait For Moon")
list(I7, { { "AutoSkullGuitar", "Tự lấy Skull Guitar" } })
local I8 = Items:AddSection("Right", "Accessories Quests")
list(I8, {
	{ "AutoMusketeerHat",  "Tự làm Musketeer Hat" },
	{ "AutoWarriorHelmet", "Tự làm Warrior Helmet" },
})
local I9 = Items:AddSection("Right", "Phoenix Awaken")
list(I9, { { "AutoFinishPhoenixAwaken", "Tự hoàn thành Phoenix Awaken" } })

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
list(S3, { { "DisableBoatCollide", "Tắt CanCollide thuyền" } })
D(S3, "SelectWeaponSea", "Chọn Vũ Khí Biển", { "N/A", "Melee", "Sword", "Gun", "Blox Fruit" }, "N/A")
D(S3, "SelectBoat",      "Chọn Thuyền", { "N/A", "Beast Hunter", "Pirate Sloop", "Pirate Brigade", "The Guardian", "Dinghy" }, "N/A")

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

-- Dungeon: giao diện cấu hình riêng. Các cờ mới chỉ là UI/config cho tới khi
-- có adapter gameplay được xác thực; không tự gửi RemoteEvent hoặc giả lập thành công.
local Dun = Window:AddTab("Dungeon", "p3")
local DJ1 = Dun:AddSection("Left", "Join / Tài Khoản")
D(DJ1, "SelectAccountJoinDungeon", "Select Account Join", { "Account 1", "Account 2", "Account 3" }, "Account 1")
B(DJ1, "Refresh Player", "RefreshPlayerDungeon")
S(DJ1, "MinPlayerJoinDungeon", "Min Player Join Dungeon", 1, 5, 2)
D(DJ1, "SelectDifficultyDungeon", "Select Difficulty", { "Easy", "Normal", "Hard", "Nightmare" }, "Normal")
D(DJ1, "AccountStartDungeon", "Account Start Dungeon", { "Account 1", "Account 2", "Account 3" }, "Account 1")
list(DJ1, {
    { "AutoJoinDungeon", "Auto Join Dungeon" },
})
local DJ2 = Dun:AddSection("Right", "Dungeon Combat / Card")
D(DJ2, "SelectWeaponDungeon", "Select Weapon Dungeon", WEAPONS, "Võ")
S(DJ2, "StopAfterRoomDungeon", "Stop After Room (0 = off)", 0, 20, 0)
D(DJ2, "SelectCardPriorityDungeon", "Select Card Priority",
    { "Damage", "Defense", "Cooldown", "Energy", "Random" }, "Damage")
list(DJ2, {
    { "AutoAttackDungeon", "Auto Attack Dungeon" },
    { "InstantKillBossDungeon", "Instant Kill Boss Dungeon (RISK)" },
    { "AutoPickCardDungeon", "Auto Pick Card Dungeon" },
})
DJ2:AddNote("Auto Attack: dự kiến đánh quái và chuyển tầng. Instant Kill Boss là mục RISK; các nút mới chưa có gameplay adapter.")

-- Bổ sung các mục Fruit và Raid vào tab hiện tại, giữ nguyên tên tab cũ.
local FR3 = FRd:AddSection("Left", "Fruit Drop / Sniper Shop")
D(FR3, "DropPositionFruit", "Drop Position", { "Current Position", "Saved Position" }, "Current Position")
B(FR3, "Save Pos Drop - Click to Save", "SavePosDropFruit")
list(FR3, {
    { "DropFruitWhenInvFull", "Drop Fruit When Inv Full" },
})
FR3:AddNote("Drop Fruit When Inv Full yêu cầu bật Auto Store Fruit và bấm Save Pos Drop trước.")
D(FR3, "BloxFruitSniperShop", "Blox Fruit Sniper Shop",
    { "Portal", "Quake", "Rocket", "Rubber", "Sand", "Shadow", "Diamond", "Dough", "Dragon", "Eagle", "Flame", "Gas" },
    "Portal")
local FR4 = FRd:AddSection("Right", "Lightning V2")
list(FR4, {
    { "AutoEatLightningFruit", "Auto Eat Lightning Fruit" },
})
FR4:AddNote("Status: Off. Up Lightning V2 gồm 4 nghiên cứu: 25 quái bằng M1/TAP; 30 Piranha; 200 lượt sạc Orb/F; ăn Lightning dự phòng sau khi bật nghiên cứu bậc 4.")
local FR5 = FRd:AddSection("Right", "Pain V2")
list(FR5, {
    { "AutoFarmPainMastery500", "Auto Farm Pain Mastery 500" },
    { "AutoFarmPainMaterials", "Auto Material Farm" },
    { "AutoPainQuest1Lava5Min", "Pain Quest 1 - Infernal Endurance (5 min)" },
    { "AutoPainQuest2Orbs10", "Pain Quest 2 - Agony Surge (10 rounds)" },
    { "AutoPainQuest3LightningPlayer", "Pain Quest 3 - Defeat Lightning User" },
    { "AutoPainQuest4Ghosts200", "Pain Quest 4 - Absorb 200-201 Ghosts" },
})
FR5:AddNote("Cần kích hoạt từng nghiên cứu tại Admin Panel trước. Quest 3 cần hạ người chơi dùng Lightning; Server Hop có thể hỗ trợ tìm server.")
local FR6 = FRd:AddSection("Left", "Raid / Multi Raid")
D(FR6, "SelectRaid", "Select Raid", { "Dough", "Flame", "Ice", "Quake", "Light", "Dark" }, "Flame")
D(FR6, "SelectPlayerMultiRaid", "Select Player Multi Raid", { "All", "Player 1", "Player 2" }, "All")
B(FR6, "Refresh Player", "RefreshPlayerMultiRaid")
D(FR6, "AccountBuyChipRaid", "Account Buy Chip", { "Account 1", "Account 2", "Account 3" }, "Account 1")
D(FR6, "AccountPickSlotRaid", "Account Pick Slot Raid", { "Slot 1", "Slot 2", "Slot 3" }, "Slot 1")
list(FR6, {
    { "AutoMultiRaid", "Auto Multi Raid" },
    { "RaidKillAura", "Kill Aura in Raid" },
    { "RaidAutoNextIsland", "Auto Next Island" },
})
FR6:AddNote("Kill Aura / Auto Next Island cần gameplay adapter và xác thực mục tiêu; các cờ giao diện không tự gây sát thương.")

-- Sea Event additions are placed in the existing Sea Event tab, not a renamed tab.
local SeaExtra = Sea -- bổ sung vào tab Sự Kiện Biển có sẵn
local SE1 = SeaExtra:AddSection("Left", "Sea Event")
list(SE1, {
    { "AutoSailSeaDanger", "Auto Sail" },
    { "BoatNoclipSea", "Boat Noclip" },
    { "AutoSeaBeast", "Auto Sea Beast" },
    { "AutoRumblingWaters", "Auto Rumbling Waters (3 Sea Beasts)" },
    { "AutoShipRaid", "Auto Ship Raid / Grand Brigade" },
    { "AutoHauntedShipwreck", "Auto Haunted Shipwreck" },
    { "AutoTerrorShark", "Auto Terror Shark" },
    { "AutoPiranha", "Auto Piranha" },
    { "AutoMirageIsland", "Auto Mirage Island" },
    { "AutoKitsuneIsland", "Auto Kitsune Island / Azure Ember" },
    { "AutoLeviathanKaitun", "Auto Leviathan Kaitun" },
})
local SE2 = SeaExtra:AddSection("Right", "Volcano / Prehistoric")
list(SE2, {
    { "AutoFindPrehistoricIsland", "Auto Find Prehistoric Island" },
    { "AutoStartVolcanoEvent", "Auto Start Volcano Event" },
    { "AutoCompleteVolcanoEvent", "Auto Complete Volcano Event" },
    { "AutoFixLavaPressure", "Auto Fix Lava / Reduce Pressure" },
    { "AutoKillLavaGolem", "Auto Kill Lava Golem" },
    { "AutoCollectDinosaurBones", "Auto Collect Dinosaur Bones" },
    { "AutoCollectDragonEgg", "Auto Collect Dragon Egg" },
    { "AutoCraftFossilExpert", "Auto Crafting - Fossil Expert" },
    { "VolcanoKillAura", "Kill Aura - Lava Golem Priority" },
})
SE2:AddNote("Volcano Kill Aura: ưu tiên Lava Golem, đồng thời xử lý vết nứt áp suất và giữ nhân vật ở vùng an toàn. Cần adapter gameplay đã kiểm chứng.")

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
D(RC4, "SelectHost", "Select Host", { "N/A" }, "N/A")
B(RC4, "Làm mới danh sách người chơi", "RefreshHostList")
list(RC4, {
	{ "AutoActiveRaceWithHost", "Tự kích hoạt tộc [ Active Helper ]" },
	{ "AutoTeleportToDoor",     "Tween đến cửa Tộc" },
	{ "AutoKillPlayerV4",       "Tự đánh người chơi (V4)" },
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

local Visuals = Window:AddTab("Hình Ảnh", "p4")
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
local VI = Visuals:AddSection("Left", "Image Logo")
VI:AddImage(LOGO, 60)
VI:AddInput("ImageLogo", "Image Logo", "ID hoặc rbxassetid://...")
VI:AddButton("Áp dụng logo", function() Library:SetLogo(Library.Flags.ImageLogo) end)
B(VI, "Create Kaitun Pictures [ Full ]", "CreateKaitunFull")
B(VI, "Remove Kaitun Pictures",          "RemoveKaitun")

local WebhookTab = Window:AddTab("Webhook", "p4")
local Cfg = Window:AddTab("Config", "p5")
local CS = Cfg:AddSection("Left", "Config")
CS:AddButton("Lưu Config",  function() Library:SaveConfig("Maru_Beta") end)
CS:AddButton("Tải Config",  function() Library:LoadConfig("Maru_Beta") end)
local CW = WebhookTab:AddSection("Left", "Webhook")
CW:AddImage(LOGO, 50)
CW:AddInput("FruitWebhookURL", "Webhook URL", "https://...")
list(CW, {
	{ "AutoFindFruitWebhook",   "Webhook khi tìm thấy trái" },
	{ "AutoRandomFruitWebhook", "Webhook random trái" },
})
list(CW, {
	{ "TagEveryone",             "Tag everyone" },
	{ "NameMask",                "Ẩn tên (Name Mask)" },
	{ "SendStoredFruit",         "Gửi khi cất trái" },
	{ "SendFindLeviathan",       "Gửi khi tìm thấy Leviathan" },
	{ "SendFindMystic",          "Gửi khi tìm thấy Mystic Island" },
	{ "SendFindPrehistoric",     "Gửi khi tìm thấy Đảo Tiền Sử" },
	{ "AutoSpookyGachaWebhook",  "Webhook Gacha Halloween" },
})
CW:AddButton("Gửi thử Webhook", function()
	local h = Handlers.WebhookTest
	if h then h(Library.Flags.FruitWebhookURL) else print("webhook test") end
end)

---------------------------------------------------------------- TRANG 5
local Combat = Window:AddTab("Combat", "p5")
local CB1 = Combat:AddSection("Left", "Players")
CB1:AddStatus("PlayersCount", "Players", "N/A")
D(CB1, "SelectPlayers", "Select Players", { "N/A" }, "N/A")
B(CB1, "Refresh Players Dropdown", "RefreshPlayersDropdown")
B(CB1, "Bring Players", "BringPlayers")
list(CB1, {
	{ "TeleportPlayer", "Teleport Player" },
	{ "SpectatePlayer", "Spectate Player" },
	{ "AutoFarmPlayer", "Auto Farm Player" },
})
local CB2 = Combat:AddSection("Left", "Aimbot")
CB2:AddStatus("AimbotTarget", "Target", "N/A")
list(CB2, {
	{ "AimbotSkill", "Aimbot Skill" },
	{ "AimbotGun",   "Aimbot Gun" },
})
D(CB2, "AimbotMonsterMethod", "Aimbot Monster Method", { "N/A", "Nearest", "Lowest HP" }, "N/A")
list(CB2, { { "AimbotGunMonsterNearest", "Gun Aimbot Monster Nearest" } })
local CB3 = Combat:AddSection("Right", "Teleport Island")
D(CB3, "SelectIslandTeleport", "Select Island", { "N/A", "Starter", "Middle Town" }, "N/A")
list(CB3, { { "TeleportIsland", "Teleport Island" } })
B(CB3, "Instant TP", "InstantTP")
local CB4 = Combat:AddSection("Right", "Teleport Place")
B(CB4, "Teleport To East Blue",  "TeleportEastBlue")
B(CB4, "Teleport To Dressrosa",  "TeleportDressrosa")
B(CB4, "Teleport To Zou",        "TeleportZou")

local Misc = Window:AddTab("Tiện Ích", "p5")
local M2 = Misc:AddSection("Right", "UI")
B(M2, "Change Position Beli Fragments", "ChangePositionBeli")
B(M2, "Open Inventory",                 "OpenInventory")
B(M2, "Open Awakened Fruits",           "OpenAwakenedFruits")
B(M2, "Open Title Inventory",           "OpenTitleInventory")

---------------------------------------------------------------- Chức năng bổ sung (các key còn thiếu trong config)
-- Trang 6: 4 tab mới chứa toàn bộ công tắc / tuỳ chọn có trong file cấu hình nhưng trước đây chưa có trên menu.
-- Gắn chức năng:  Handlers.TênFlag = function(v) ... end   (giống các mục khác)
do
	local X_EN = {
		["Farm+"] = "Farm+", ["Câu Cá & Craft"] = "Fishing & Craft", ["Dungeon"] = "Dungeon", ["Võ & Biển+"] = "Combat & Sea+",
		["Nhiệm Vụ Thêm"] = "More Quests", ["Trái Ác Quỷ Thêm"] = "More Fruit Options", ["Boss & Hop Thêm"] = "More Boss & Hop",
		["Cấu Hình Thêm"] = "More Settings", ["Câu Cá"] = "Fishing", ["Chế Tạo & Mua"] = "Craft & Buy",
		["Dungeon Chính"] = "Dungeon Main", ["Party Dungeon"] = "Party Dungeon", ["Võ & Kỹ Năng"] = "Styles & Skills",
		["Chủng Tộc & Di Chuyển"] = "Race & Movement", ["Biển & Leviathan"] = "Sea & Leviathan", ["Draco"] = "Draco",
		["Tự nhận nhiệm vụ Angler"] = "Auto Accept Angler Quest", ["Tự hoàn thành nhiệm vụ Angler"] = "Auto Complete Angler Quest",
		["Tự làm nhiệm vụ Bartilo"] = "Auto Bartilo Quest", ["Tự làm nhiệm vụ Citizen"] = "Auto Citizen Quest",
		["Farm Ectoplasm"] = "Farm Ectoplasm", ["Farm nguyên liệu nâng cấp"] = "Farm Upgrade Materials",
		["Tự tìm trái"] = "Auto Find Fruit", ["Tự săn trái (Snipe)"] = "Auto Snipe Fruit", ["Tự lấy trái ra"] = "Auto Unstore Fruit",
		["Hop tìm trái"] = "Hop Find Fruit", ["Tự giết quái"] = "Auto Kill Monster", ["Tự Kill Aura"] = "Auto Kill Aura",
		["Farm Elite Indra"] = "Farm Elite Indra", ["Hop Farm Elite Indra"] = "Hop Farm Elite Indra",
		["Hop Farm Soul Reaper"] = "Hop Farm Soul Reaper", ["Tìm rương khi Farm Darkbeard"] = "Find Chest When Farming Darkbeard",
		["Bay khi làm nhiệm vụ Farm Level"] = "Fly On Farm Level Quest", ["Bay lên khi Farm Mastery"] = "Fly Up On Mastery Farm",
		["Tự đánh Boss thức tỉnh"] = "Auto Awakened Bosses", ["Hop Boss thức tỉnh"] = "Hop Awakened Bosses",
		["Chế độ Boss thức tỉnh"] = "Awakened Boss Mode", ["Tự tải config khi vào"] = "Auto Load Config",
		["Giao diện"] = "Interface Theme", ["Ngôn ngữ Maru"] = "Maru Language", ["Phím mở menu"] = "Menu Keybind",
		["Giá trái (lọc)"] = "Fruit Price Filter",
		["Tự câu cá"] = "Auto Fishing", ["Tự chơi minigame câu cá"] = "Auto Fish Slap Minigame", ["Tự bán cá"] = "Auto Sell Fish",
		["Tự dùng kỹ năng cần câu"] = "Auto Use Rod Skill", ["Tự mua mồi câu"] = "Auto Buy Bait", ["Tự mua Chip"] = "Auto Buy Chip",
		["Tự chế tạo Potion"] = "Auto Craft Potions", ["Tự chế tạo Ring"] = "Auto Craft Rings", ["Tự quay Ring ngẫu nhiên"] = "Auto Random Rings",
		["Tự dùng Potion"] = "Auto Use Potions", ["Tự chọn Buff"] = "Auto Select Buff",
		["Tự Farm Dungeon"] = "Auto Farm Dungeon", ["Tự vào Dungeon"] = "Auto Join Dungeon", ["Tự kết nối lại Dungeon"] = "Auto Reconnect Dungeon",
		["Tự về Hub Dungeon"] = "Auto TP To Dungeon Hub", ["Né kỹ năng Dungeon"] = "Escape Dungeon Skills", ["Né kỹ năng Tyrant"] = "Escape Tyrant Skills",
		["Về Hub ngay sau kết quả"] = "Instant TP To Hub After Result", ["Bật Party Dungeon"] = "Party Dungeon Enabled",
		["Host Party"] = "Party Host", ["Thành viên Party"] = "Party Members", ["Số người tối đa"] = "Max Players",
		["Tự học Dark Blade V2"] = "Auto Dark Blade V2", ["Tự học Death Step"] = "Auto Death Step", ["Tự học Electric Claw"] = "Auto Electric Claw",
		["Tự học Dragon Talon"] = "Auto Dragon Talon", ["Tự học Superhuman"] = "Auto Superhuman", ["Tự học Godhuman"] = "Auto Godhuman",
		["Tự học Sharkman Karate"] = "Auto Sharkman Karate", ["Tự làm Saber Expert (SGT)"] = "Auto SGT", ["Tự lấy Midnight Blade"] = "Auto Midnight Blade",
		["Tự làm Rengoku"] = "Auto Rengoku", ["Tự làm Race V3"] = "Auto Race V3", ["Tự làm Ghoul Race (Hop)"] = "Auto Ghoul Race HOP",
		["Tự bật PvP"] = "Auto Turn On PvP", ["Không hồi chiêu né"] = "Dodge No Cooldown", ["Geppo vô hạn"] = "Infinite Geppo", ["Soru vô hạn"] = "Infinite Soru",
		["Tự làm Kitsune Statue"] = "Auto Kitsune Statue", ["Tự đốt đuốc Hydra"] = "Auto Ignite Hydra Torches", ["Tự giao tim Leviathan"] = "Auto Deliver Leviathan Heart",
		["Điểm giao tim Leviathan"] = "Leviathan Heart Destination", ["Hướng tìm Leviathan"] = "Leviathan Find Direction",
		["Dojo đi biển liên tục"] = "Dojo Continuous Sailing", ["Sửa thuyền khi không có sự kiện biển"] = "Repair Boat Without Sea Event",
		["Chế độ luyện Draco"] = "Draco Train Mode", ["Kỹ năng Draco V3 Terror"] = "Draco V3 Terror Skills", ["Vũ khí Draco V3 Terror"] = "Draco V3 Terror Weapon",
	}
	for k, v in pairs(X_EN) do EN[k] = v end
	TAB_ICONS["Farm+"] = "🌾"; TAB_ICONS["Câu Cá & Craft"] = "🎣"; TAB_ICONS["Dungeon"] = "🏰"; TAB_ICONS["Võ & Biển+"] = "🥋"

	local function input(sec, flag, text, placeholder)
		sec:AddInput(flag, text, placeholder)
		local d = Library.ConfigDefaults[flag]
		if d ~= nil and Library._setters[flag] then Library._setters[flag](d) end
	end

	-------- Tab 1: Farm+
	local X1 = Window:AddTab("Farm+", "p6")
	local a1 = X1:AddSection("Left", "Nhiệm Vụ Thêm")
	list(a1, {
		{ "AutoAcceptAnglerQuest",   "Tự nhận nhiệm vụ Angler" },
		{ "AutoCompleteAnglerQuest", "Tự hoàn thành nhiệm vụ Angler" },
		{ "AutoBartiloQuest",        "Tự làm nhiệm vụ Bartilo" },
		{ "AutoCitizenQuest",        "Tự làm nhiệm vụ Citizen" },
		{ "AutoFarmEctoplasm",       "Farm Ectoplasm" },
		{ "AutoFarmUpgradeMaterials","Farm nguyên liệu nâng cấp" },
		{ "AutoKillMonster",         "Tự giết quái" },
		{ "AutoKillAura",            "Tự Kill Aura" },
		{ "FarmLevelQuestFly",       "Bay khi làm nhiệm vụ Farm Level" },
		{ "MasteryFlyUp",            "Bay lên khi Farm Mastery" },
	})
	local a2 = X1:AddSection("Right", "Trái Ác Quỷ Thêm")
	list(a2, {
		{ "AutoFindFruit",   "Tự tìm trái" },
		{ "AutoSnipeFruit",  "Tự săn trái (Snipe)" },
		{ "AutoUnstoreFruit","Tự lấy trái ra" },
		{ "HopFindFruit",    "Hop tìm trái" },
	})
	local a3 = X1:AddSection("Right", "Boss & Hop Thêm")
	list(a3, {
		{ "FarmEliteIndra",          "Farm Elite Indra" },
		{ "HopFarmEliteIndra",       "Hop Farm Elite Indra" },
		{ "HopFarmSoulReaper",       "Hop Farm Soul Reaper" },
		{ "FindChestFarmDarkbeard",  "Tìm rương khi Farm Darkbeard" },
		{ "AutoAwakenedBosses",      "Tự đánh Boss thức tỉnh" },
		{ "AwakenedBossHop",         "Hop Boss thức tỉnh" },
	})
	D(a3, "AwakenedBossMode", "Chế độ Boss thức tỉnh", { "Farm Repeatedly", "Farm Once" }, "Farm Repeatedly")
	local a4 = X1:AddSection("Right", "Cấu Hình Thêm")
	T(a4, "AutoLoad", "Tự tải config khi vào")
	D(a4, "InterfaceTheme", "Giao diện", { "Maru Blue", "Dark", "Light" }, "Maru Blue")
	D(a4, "MaruLanguage", "Ngôn ngữ Maru", { "Tiếng Việt", "English" }, "Tiếng Việt")
	input(a4, "MenuKeybind", "Phím mở menu", "LeftControl")
	input(a4, "FruitPrice", "Giá trái (lọc)", "VD: 1000000")

	-------- Tab 2: Câu Cá & Craft
	local X2 = Window:AddTab("Câu Cá & Craft", "p6")
	local b1 = X2:AddSection("Left", "Câu Cá")
	list(b1, {
		{ "AutoFishing",          "Tự câu cá" },
		{ "AutoFishSlapMinigame", "Tự chơi minigame câu cá" },
		{ "AutoSellFish",         "Tự bán cá" },
		{ "AutoUseRodSkill",      "Tự dùng kỹ năng cần câu" },
		{ "AutoBuyBait",          "Tự mua mồi câu" },
	})
	local b2 = X2:AddSection("Right", "Chế Tạo & Mua")
	list(b2, {
		{ "AutoBuyChip",      "Tự mua Chip" },
		{ "AutoCraftPotions", "Tự chế tạo Potion" },
		{ "AutoCraftRings",   "Tự chế tạo Ring" },
		{ "AutoRandomRings",  "Tự quay Ring ngẫu nhiên" },
		{ "AutoUsePotions",   "Tự dùng Potion" },
		{ "AutoSelectBuff",   "Tự chọn Buff" },
	})

	-------- Tab 3: Dungeon
	local X3 = Window:AddTab("Dungeon", "p6")
	local c1 = X3:AddSection("Left", "Dungeon Chính")
	list(c1, {
		{ "AutoFarmDungeon",        "Tự Farm Dungeon" },
		{ "AutoJoinDungeon",        "Tự vào Dungeon" },
		{ "AutoReconnectDungeon",   "Tự kết nối lại Dungeon" },
		{ "AutoTPDungeonHub",       "Tự về Hub Dungeon" },
		{ "EscapeDungeonSkills",    "Né kỹ năng Dungeon" },
		{ "EscapeTyrantSkills",     "Né kỹ năng Tyrant" },
		{ "InstantTeleportToHubAfterResult", "Về Hub ngay sau kết quả" },
	})
	local c2 = X3:AddSection("Right", "Party Dungeon")
	T(c2, "PartyDungeonEnabled", "Bật Party Dungeon")
	input(c2, "PartyDungeonHost", "Host Party", "Tên người chơi")
	input(c2, "PartyDungeonMembers", "Thành viên Party", "Tên, cách nhau dấu phẩy")
	S(c2, "MaxPlayersDungeon", "Số người tối đa", 1, 8, 2)

	-------- Tab 4: Võ & Biển+
	local X4 = Window:AddTab("Võ & Biển+", "p6")
	local d1 = X4:AddSection("Left", "Võ & Kỹ Năng")
	list(d1, {
		{ "AutoDarkBladeV2",  "Tự học Dark Blade V2" },
		{ "AutoDeathStep",    "Tự học Death Step" },
		{ "AutoElectricClaw", "Tự học Electric Claw" },
		{ "AutoDragonTalon",  "Tự học Dragon Talon" },
		{ "AutoSuperhuman",   "Tự học Superhuman" },
		{ "AutoGodhuman",     "Tự học Godhuman" },
		{ "AutoSharkmanKarate","Tự học Sharkman Karate" },
		{ "AutoSGT",          "Tự làm Saber Expert (SGT)" },
		{ "AutoMidnightBlade","Tự lấy Midnight Blade" },
		{ "AutoRengoku",      "Tự làm Rengoku" },
	})
	local d2 = X4:AddSection("Left", "Chủng Tộc & Di Chuyển")
	list(d2, {
		{ "AutoRaceV3",        "Tự làm Race V3" },
		{ "AutoGhoulRaceHOP",  "Tự làm Ghoul Race (Hop)" },
		{ "AutoTurnOnPvP",     "Tự bật PvP" },
		{ "DodgeNoCD",         "Không hồi chiêu né" },
		{ "InfGeppo",          "Geppo vô hạn" },
		{ "InfSoru",           "Soru vô hạn" },
	})
	local d3 = X4:AddSection("Right", "Biển & Leviathan")
	list(d3, {
		{ "AutoKitsuneStatue",         "Tự làm Kitsune Statue" },
		{ "AutoIgniteHydraTorches",    "Tự đốt đuốc Hydra" },
		{ "AutoDeliverLeviathanHeart", "Tự giao tim Leviathan" },
		{ "DojoContinuousSailing",     "Dojo đi biển liên tục" },
		{ "BoatRepairNoSeaEvent",      "Sửa thuyền khi không có sự kiện biển" },
	})
	D(d3, "LeviathanHeartDestination", "Điểm giao tim Leviathan", { "Tiki", "Hydra", "Castle" }, "Tiki")
	D(d3, "LeviFindDirection", "Hướng tìm Leviathan", { "Left", "Right" }, "Left")
	local d4 = X4:AddSection("Right", "Draco")
	D(d4, "DracoTrainMode", "Chế độ luyện Draco", { "", "V2", "V3" }, "")
	input(d4, "DracoV3TerrorSkill", "Kỹ năng Draco V3 Terror", "C,X,Z")
	D(d4, "DracoV3TerrorWeapon", "Vũ khí Draco V3 Terror", { "Melee", "Sword", "Gun", "Fruit" }, "Melee")
end

---------------------------------------------------------------- Chức năng chuyển từ Halowin (tab trang 7-9)
-- Danh sách mục (công tắc / thanh trượt / dropdown / ô nhập) lấy từ cấu hình Halowin mà Maru chưa có.
-- Gắn chức năng:  Handlers.TênFlag = function(v) ... end   (giống các mục khác).
do
	local function input(sec, flag, text, default, placeholder)
		sec:AddInput(flag, text, placeholder or "")
		if Library._setters[flag] then Library._setters[flag](default) end
	end
	local function fill(sec, fn) fn(sec) end
	do local X = Window:AddTab("Setting+", "p7")
		do local sec = X:AddSection("Left", "Setting")
			T(sec, "AutoTranslate", "Auto Translate", true)
			T(sec, "AutoLoadScript", "Auto Load Script", false)
			input(sec, "ScriptURL", "Script URL", "", "")
			input(sec, "ScriptFile", "Script File", "Halowinscript.lua", "Halowinscript.lua")
			T(sec, "AutoRejoinDisconnect", "Auto rejoin Disconnect", false)
			T(sec, "FixLag", "Fix Lag", false)
			T(sec, "WhiteScreen", "White Screen", false)
			T(sec, "ClearMap", "Clear Map", false)
			T(sec, "RemoveNotifications", "Remove Notifications", false)
			T(sec, "ItemNotifications", "Item Notifications", true)
			T(sec, "EventNotifications", "Event Notifications", true)
			T(sec, "EventFlyToIsland", "Event Fly To Island", false)
			T(sec, "NotiProfile", "Noti Profile", false)
			T(sec, "NoFog", "No Fog", false)
		end
		do local sec = X:AddSection("Right", "Customize (Menu & Logo)")
			D(sec, "MenuPosition", "Menu Position", { "Center", "Top Left", "Top", "Top Right", "Bottom Left", "Bottom", "Bottom Right" }, "Center")
			S(sec, "MenuOffsetX", "Menu Offset X", -600, 600, 0)
			S(sec, "MenuOffsetY", "Menu Offset Y", -400, 400, 0)
			S(sec, "MenuScale", "Menu Scale", 50, 130, 100)
			D(sec, "LogoPosition", "Logo Position", { "Left", "Right", "Top", "Bottom" }, "Left")
			S(sec, "LogoSize", "Logo Size", 24, 96, 44)
			T(sec, "LogoDraggable", "Logo Draggable", true)
		end
	end
	do local X = Window:AddTab("Farm++", "p7")
		do local sec = X:AddSection("Left", "Farm")
			T(sec, "AutoQuest", "Auto Quest", true)
			T(sec, "AcceptQuestOnce", "Accept Quest Once", true)
			B(sec, "Summon Boss Now", "SummonBossNow")
			T(sec, "ReacceptQuestAfterDone", "Reaccept Quest After Done", true)
			input(sec, "SelectMonster", "Select Monster", "Auto (by level)", "Auto (by level)")
			D(sec, "SelectMethodFarm", "Select Method Farm", { "Level Farm", "Farm Bones", "Farm Katakuri", "Farm Tyrant of the Skies", "Farm Dough King", "Farm Boss", "Aura Farm" }, "Level Farm")
			T(sec, "StartFarm", "Start Farm", false)
			T(sec, "AutoAcceptQuestLevel", "Auto Accept Quest Level", true)
			T(sec, "IgnoreSummonAndAttackKatakuri", "Ignore Summon and Attack Katakuri", false)
			T(sec, "IgnoreSummonAndAttackTyrantOfTheSky", "Ignore Summon and Attack Tyrant of the sky", false)
			T(sec, "TyrantForceBreakVases", "Tyrant Force Break Vases", false)
			S(sec, "BringMobCount", "Bring Mob Count", 0, 100, 6)
			T(sec, "KillGatheredBeforeQuest", "Kill Gathered Before Quest", true)
		end
		do local sec = X:AddSection("Right", "Farm (2)")
			T(sec, "PullOnlyFreeMobs", "Pull Only Free Mobs", false)
			T(sec, "KillAllGatheredFirst", "Kill All Gathered First", false)
			T(sec, "NoReturnNPC", "No Return NPC", false)
			T(sec, "FarmMultiSpots", "Farm Multi Spots", true)
			T(sec, "FarmAtOneSpot", "Farm At One Spot", true)
			T(sec, "HopServerWhenNoMob", "Hop Server When No Mob", false)
			T(sec, "StartFarmMaterial", "Start Farm Material", false)
			D(sec, "SelectMasteryWeapon", "Select Mastery Weapon", { "Blox Fruit", "Gun" }, "Blox Fruit")
			S(sec, "MasteryHealth", "Mastery Health %", 0, 100, 40)
			T(sec, "StartFarmMastery", "Start Farm Mastery", false)
			D(sec, "MasteryFarmSpot", "Mastery Farm Spot", { "Level", "Katakuri", "Bones", "Tyrant of the Skies" }, "Level")
			T(sec, "AutoFarm600MasterySword", "Auto Farm 600 Mastery Sword", false)
		end
	end
	do local X = Window:AddTab("Vũ Khí+", "p7")
		do local sec = X:AddSection("Left", "Weapon / Attack")
			T(sec, "AutoEquipSelectedWeapon", "Auto Equip Selected Weapon", true)
			T(sec, "KeepWeaponEquipped", "Keep Weapon Equipped", true)
			T(sec, "M1NoClick", "M1 No Click", true)
			T(sec, "M1Click", "M1 Click", false)
			T(sec, "AutoClick", "Auto Click", true)
			T(sec, "M1Continuous", "M1 Continuous", true)
			T(sec, "RotateWeapons", "Rotate Weapons", false)
			input(sec, "RotateInterval", "Rotate Interval", "1.5", "1.5")
			T(sec, "AttackEnemies", "Attack Enemies", false)
			T(sec, "AttackWithoutAnimation", "Attack without animation", true)
			T(sec, "UseSkillsM1", "Use Skills + M1", true)
			T(sec, "UseSkillFastDontHold", "Use skill fast dont hold", false)
			T(sec, "AutoDodgeSkillMobs", "Auto Dodge Skill Mobs", true)
		end
		do local sec = X:AddSection("Right", "Weapon / Attack (2)")
			input(sec, "DodgeCooldown", "Dodge Cooldown", "1.2", "1.2")
			S(sec, "DodgeRange", "Dodge Range", 0, 1000, 60)
			S(sec, "DodgeDistance", "Dodge Distance", 0, 100, 25)
			input(sec, "FastAttackDelay", "Fast Attack Delay", "0.03", "0.03")
			D(sec, "AttackSpeed", "Attack Speed", { "Custom", "Slow 0.15s", "Normal 0.08s", "Fast 0.03s", "Max", "Turbo" }, "Max")
			S(sec, "SkillDelay", "Skill Delay", 0, 100, 0)
			T(sec, "KillAuraWithDragonStorm", "Kill Aura With DragonStorm", false)
			T(sec, "FastKillAuraDragonStormRISK", "Fast Kill Aura Dragon Storm (RISK)", false)
			T(sec, "KillAuraOnlyRaidAndVolcano", "Kill Aura Only Raid And Volcano", false)
			S(sec, "DistanceFarmAura", "Distance Farm Aura", 0, 1000, 300)
			S(sec, "TimeDelayKill", "Time Delay Kill", 0, 100, 5)
			S(sec, "Health", "Health %", 0, 100, 40)
			T(sec, "AutoFarmPortalSea3", "Auto Farm Portal Sea 3", true)
		end
	end
	do local X = Window:AddTab("PvP & Người", "p7")
		do local sec = X:AddSection("Left", "PvP")
			T(sec, "AutoAimbot", "Auto Aimbot", false)
			T(sec, "AutoAimbotGun", "Auto Aimbot Gun", false)
			T(sec, "AimSoruBody", "Aim Soru Body", false)
			T(sec, "UseSkillWhenKillPlayer", "Use Skill when Kill Player", false)
			T(sec, "JustUseSkillWhenPlayerActiveKen", "Just Use Skill when Player Active Ken", false)
			T(sec, "KillPlayersWhenCompleteTrial", "Kill players When complete Trial", false)
			S(sec, "HealthPlayer", "% Health Player", 0, 100, 40)
		end
		do local sec = X:AddSection("Right", "Player")
			T(sec, "ChangeWalkSpeed", "Change WalkSpeed", false)
			S(sec, "InputWalkSpeed", "Input WalkSpeed", 0, 1000, 200)
			T(sec, "ChangeJumpPower", "Change JumpPower", false)
			S(sec, "InputJumpPower", "Input JumpPower", 0, 1000, 200)
			T(sec, "WalkOnWater", "Walk On Water ", true)
			T(sec, "Noclip", "Noclip", false)
		end
		do local sec = X:AddSection("Left", "Movement")
			T(sec, "UsePortal", "Use Portal", true)
			T(sec, "UseHomePoint", "Use Home Point", true)
			T(sec, "ResetCharacter", "Reset Character", true)
			T(sec, "UseMethodTeleport", "Use Method Teleport", false)
			T(sec, "TeleportY", "Teleport Y", false)
			S(sec, "DistanceTeleportY", "Distance Teleport Y", 0, 10000, 800)
			T(sec, "TweenSafeIfHaveItems", "Tween Safe if have Items", true)
			T(sec, "FastTweenRisk", "FastTween (risk)", false)
			S(sec, "FastTweenSpeed", "FastTween Speed", 0, 1000, 200)
			S(sec, "ProtectHeight", "Protect Height", 0, 1000, 200)
			T(sec, "ProtectBoat", "Protect Boat", false)
			T(sec, "HomeTeleportAutoSetSpawn", "Home Teleport Auto Set Spawn", true)
		end
	end
	do local X = Window:AddTab("Boss & Quest+", "p8")
		do local sec = X:AddSection("Left", "Quest")
			T(sec, "AutoSecretQuestBoss", "Auto Secret Quest Boss", false)
			T(sec, "AutoSecretQuestSide", "Auto Secret Quest Side", false)
			T(sec, "AutoAttackSecretBoss", "Auto Attack Secret Boss", false)
			T(sec, "AutoEatFruitToDoQuest", "Auto Eat Fruit To Do Quest", false)
			input(sec, "EatFruitName", "Eat Fruit Name", "", "")
		end
		do local sec = X:AddSection("Right", "Boss")
			T(sec, "KillBoss", "Kill Boss", false)
			T(sec, "KillAllBoss", "Kill All Boss", false)
			T(sec, "AttackDoughKing", "Attack Dough King", false)
			T(sec, "AttackDarkbeard", "Attack Darkbeard", false)
			T(sec, "AttackSoulReaper", "Attack Soul Reaper", false)
			T(sec, "AttackRipIndra", "Attack Rip Indra", false)
			S(sec, "MaxMissingTyrantEyes", "Max Missing Tyrant Eyes", 0, 100, 0)
			T(sec, "KillSelectedBoss", "Kill Selected Boss", false)
			T(sec, "SummonSelectedBoss", "Summon Selected Boss", false)
			T(sec, "SummonLaw", "Summon Law", false)
			T(sec, "AttackLaw", "Attack Law", false)
		end
		do local sec = X:AddSection("Left", "Sword")
			T(sec, "AutoDarkBladeV3", "Auto Dark Blade V3", false)
			T(sec, "AutoYoruMiniHopServer", "Auto Yoru Mini (Hop Server)", false)
		end
		do local sec = X:AddSection("Right", "Haki")
			T(sec, "AutoTouchPadHaki", "Auto Touch Pad Haki", false)
			T(sec, "StartCraftHakiSkin", "Start Craft Haki Skin", false)
			T(sec, "CraftAllHakiSkins", "Craft All Haki Skins", false)
		end
		do local sec = X:AddSection("Left", "Observation")
			T(sec, "AutoUPObservationV2", "Auto UP Observation V2", false)
			T(sec, "FarmObservationHopServer", "Farm Observation [ Hop Server ]", false)
			S(sec, "FarmObservationHopDelay", "Farm Observation Hop Delay", 0, 100, 3)
		end
	end
	do local X = Window:AddTab("Trái & Item+", "p8")
		do local sec = X:AddSection("Left", "Fruit")
			T(sec, "TeleportToFruit", "Teleport To Fruit", false)
			T(sec, "TeleportToFruitNaturalOnly", "Teleport To Fruit Natural Only", false)
			T(sec, "TeleportToFruitHopServer", "Teleport To Fruit [ Hop Server ]", false)
			T(sec, "InstantCollectFruitRISK", "Instant Collect Fruit (RISK)", false)
			T(sec, "DropFruitWhenInvFull", "Drop Fruit When Inv Full", false)
			T(sec, "RandomDevilFruit", "Random Devil Fruit", false)
			T(sec, "BuyBloxFruitSniperShop", "Buy Blox Fruit Sniper Shop", false)
			T(sec, "GetFruitInInventoryLowBeli", "Get Fruit In Inventory Low Beli", false)
			T(sec, "FruitShop", "Fruit Shop", false)
			T(sec, "FruitDealer", "Fruit Dealer", false)
			input(sec, "SelectFruitBuy", "Select Fruit Buy", "Any", "Any")
			S(sec, "FruitMaxDistance", "Fruit Max Distance", 0, 100, 0)
		end
		do local sec = X:AddSection("Right", "Items")
			S(sec, "ValuesAzureEmber", "Values Azure Ember", 0, 100, 10)
			T(sec, "AutoCollectSoulEmber", "Auto Collect Soul Ember", false)
			T(sec, "AutoCraftItemSharkAnchor", "Auto Craft Item Shark Anchor", false)
		end
		do local sec = X:AddSection("Left", "Chest")
			S(sec, "ChestFlySpeed", "Chest Fly Speed", 0, 1000, 200)
			T(sec, "AutoChestHop", "Auto Chest Hop", false)
			S(sec, "ValueCollectChestToHop", "Value Collect Chest to Hop", 0, 100, 20)
			T(sec, "CollectChestWhenServerSpawnGodSChaliceOrFistOfDarkness", "Collect Chest When Server Spawn God's Chalice or Fist of Darkness", false)
		end
		do local sec = X:AddSection("Right", "Misc")
			T(sec, "AutoSlapBattle", "Auto Slap Battle", false)
			T(sec, "AutoBuySpy", "Auto Buy Spy", false)
			T(sec, "UseCannonToBreakVases", "Use Cannon to Break Vases", true)
		end
	end
	do local X = Window:AddTab("Race & Raid+", "p8")
		do local sec = X:AddSection("Left", "Race")
			T(sec, "AutoTurnOnV3NearDoor", "Auto Turn On V3 Near Door", false)
			T(sec, "AutoChooseGears", "Auto Choose Gears", false)
			T(sec, "AutoUpgradeRaceV2V3", "Auto Upgrade Race V2-V3", false)
			T(sec, "AutoTrial", "Auto Trial", false)
			T(sec, "StackTrainWithTrialRace", "Stack Train With Trial Race", false)
			T(sec, "AutoFinishTrainQuest", "Auto Finish Train Quest", false)
			T(sec, "AutoGetFullyCyborg", "Auto Get Fully Cyborg", false)
			T(sec, "AutoGetCyborgHopCollectChest", "Auto Get Cyborg Hop Collect Chest", false)
		end
		do local sec = X:AddSection("Right", "Draco")
			T(sec, "AutoTrialDraco", "Auto Trial Draco", false)
			T(sec, "FullyTrialDraco", "Fully Trial Draco", false)
			T(sec, "AutoUpgradeRaceV2V3Draco", "Auto Upgrade Race V2-V3 Draco", false)
			T(sec, "AutoBuyGearDraco", "Auto Buy Gear Draco", false)
			T(sec, "AutoFinishTrainDracoQuest", "Auto Finish Train Draco Quest", false)
		end
		do local sec = X:AddSection("Left", "Raid")
			D(sec, "RaidChip", "Raid Chip", { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }, "Flame")
			T(sec, "AutoMultiRaid", "Auto Multi Raid", false)
			T(sec, "AccountBuyChip", "Account Buy Chip", false)
			T(sec, "AccountPickSlotRaid", "Account Pick Slot Raid", false)
			T(sec, "AutoBuyChipAndAttackLaw", "Auto Buy Chip and Attack Law", false)
			T(sec, "InstantKillIsland45Raid", "InstantKill Island 4-5 Raid", false)
			T(sec, "IgnoreShipRaidSea2", "Ignore Ship Raid Sea 2", true)
			T(sec, "HopFindPirateRaid", "Hop Find Pirate Raid", false)
		end
		do local sec = X:AddSection("Right", "Dungeon")
			T(sec, "AutoAttackDungeon", "Auto Attack Dungeon", false)
			T(sec, "AutoPickCardDungeon", "Auto Pick Card Dungeon", false)
			T(sec, "AccountStartDungeon", "Account Start Dungeon", false)
			S(sec, "MinPlayerJoinDungeon", "Min Player Join Dungeon", 0, 8, 2)
			T(sec, "SpamJoin", "Spam Join", false)
			T(sec, "InstantKillBossDungeonRISK", "Instant Kill Boss Dungeon (RISK)", false)
		end
	end
	do local X = Window:AddTab("Biển+", "p8")
		do local sec = X:AddSection("Left", "Boat")
			T(sec, "AutoBuyBoatBeastHunter", "Auto Buy Boat Beast Hunter", false)
			T(sec, "UseYourBoatBeastHunter", "Use Your Boat Beast Hunter", false)
			T(sec, "ResetCharacterBuyBoat", "Reset Character Buy Boat", false)
			T(sec, "ChangeSpeedBoat", "Change Speed Boat", false)
			S(sec, "ValueSpeedBoat", "Value Speed Boat", 0, 1000, 200)
			S(sec, "SpeedBoatAutoDrive", "Speed Boat Auto Drive", 0, 1000, 300)
			S(sec, "ValueSpeedFlyBoat", "Value Speed Fly Boat", 0, 1000, 250)
			S(sec, "FlyHeight", "Fly Height", 0, 1000, 100)
			T(sec, "FastTweenBoatRisk", "FastTweenBoat (risk)", false)
			T(sec, "DriveBoatToHydra", "Drive Boat To Hydra", false)
			T(sec, "DriveBoatToTiki", "Drive Boat To Tiki", false)
			T(sec, "TweenBoatToFrozenDimension", "Tween Boat To Frozen Dimension", false)
			T(sec, "TeleportBoatOtherCFrameIfRoughSea", "Teleport Boat Other CFrame if Rough Sea", false)
			T(sec, "WillBackWhenOver10km", "Will Back When over 10km", false)
		end
		do local sec = X:AddSection("Right", "Sea Event")
			T(sec, "AutoSeaEvent", "Auto Sea Event", false)
			D(sec, "SelectSeaLevel", "Select Sea Level", { "1", "2", "3", "4", "5", "6" }, "1")
			T(sec, "AutoBuySelectedBoat", "Auto Buy Selected Boat", false)
			T(sec, "AutoEnterSeaEvent", "Auto Enter Sea Event", false)
			S(sec, "SeaLevelDistance", "Sea Level Distance", 0, 10000, 2000)
			T(sec, "AutoSeaEventWithFriend", "Auto Sea Event With Friend", false)
			T(sec, "TweenUntilHaveSeaEvent", "Tween Until Have Sea Event", false)
			T(sec, "UseDragonstormForSeaEvent", "Use Dragonstorm For Sea Event", false)
			T(sec, "UseClickM1FruitForSeaEvent", "Use Click M1 Fruit For Sea Event", false)
			T(sec, "UseClickM1SkullGuitarForSeaEvent", "Use Click M1 Skull Guitar For Sea Event", false)
			T(sec, "AutoChangeDragonstormWhenKillBoat", "Auto Change Dragonstorm When Kill Boat", false)
			T(sec, "AutoChangeDragonstormWithSkullGuitar", "Auto Change Dragonstorm With Skull Guitar", false)
			T(sec, "OnlyFarmShipBrigade", "Only Farm Ship Brigade", true)
			S(sec, "SeaEventFlyHeight", "Sea Event Fly Height", 0, 1000, 60)
		end
		do local sec = X:AddSection("Left", "Leviathan")
			T(sec, "AutoFindLeviathan", "Auto Find Leviathan", false)
			T(sec, "AutoStartLeviathan", "Auto Start Leviathan", false)
			T(sec, "AutoAttackLeviathan", "Auto Attack Leviathan", false)
			T(sec, "AttackMultiSegmentsLeviathan", "Attack Multi Segments Leviathan", false)
			S(sec, "ValueDamageMultiSegments", "Value Damage Multi Segments", 0, 10000, 30000)
			T(sec, "AutoFireShootHeartLeviathan", "Auto Fire Shoot Heart Leviathan", false)
			T(sec, "UseDragonStormLeviathan", "Use DragonStorm Leviathan", false)
			T(sec, "UseClickM1FruitLeviathan", "Use Click M1 Fruit Leviathan", false)
			T(sec, "UseClickM1SkullGuitarLeviathan", "Use Click M1 Skull Guitar Leviathan", false)
			S(sec, "LeviathanFlyHeight", "Leviathan Fly Height", 0, 1000, 60)
		end
		do local sec = X:AddSection("Right", "Mirage")
			T(sec, "TeleportToMirage", "Teleport To Mirage", false)
			T(sec, "TeleportToBlueGear", "Teleport To Blue Gear", false)
			T(sec, "LookAtMoon", "Look At Moon", false)
			T(sec, "TurnOnRace", "Turn On Race", false)
			T(sec, "TeleportAcientClock", "Teleport Acient Clock", false)
			S(sec, "MirageFlyHeight", "Mirage Fly Height", 0, 1000, 80)
		end
		do local sec = X:AddSection("Left", "Kitsune")
			T(sec, "AutoSpawnKitsuneIsland", "Auto Spawn Kitsune Island", false)
			T(sec, "TeleportToKitsuneIsland", "Teleport To Kitsune Island", false)
			T(sec, "HopServerKitsuneIsland", "Hop Server Kitsune Island", false)
		end
		do local sec = X:AddSection("Right", "Prehistoric")
			T(sec, "AutoFindPrehistoricIsland", "Auto Find Prehistoric Island", false)
			T(sec, "AutoEventPrehistoricIsland", "Auto Event Prehistoric Island", false)
			T(sec, "FullyEventPrehistoricIsland", "Fully Event Prehistoric Island", false)
			T(sec, "DestroyRocks", "Destroy Rocks", false)
			T(sec, "AutoCraftingVolcanicMagnet", "Auto Crafting Volcanic Magnet", false)
			T(sec, "IgnoreCraftVolcanicMagnet", "Ignore Craft Volcanic Magnet", false)
			T(sec, "IgnoreCraftVolcanicMagnetDraco", "Ignore Craft Volcanic Magnet Draco", false)
		end
	end
	do local X = Window:AddTab("Câu Cá+", "p9")
		do local sec = X:AddSection("Left", "Fishing")
			T(sec, "AutoAcceptQuestFishing", "Auto Accept Quest Fishing", false)
			T(sec, "AutoSellFishing", "Auto Sell Fishing", false)
			T(sec, "AutoTweenToEventFishingSpot", "Auto Tween To Event Fishing Spot", false)
			T(sec, "AutoCraftRod", "Auto Craft Rod", false)
		end
		do local sec = X:AddSection("Right", "Fishing (2)")
			input(sec, "SelectFishingRodToCraft", "Select Fishing Rod to Craft", "Gold Rod", "Gold Rod")
			T(sec, "NoFishingAnimations", "No Fishing Animations", false)
			T(sec, "ChangeSizeReel", "Change Size Reel", false)
		end
	end
	do local X = Window:AddTab("Hop & ESP", "p9")
		do local sec = X:AddSection("Left", "Hop")
			S(sec, "TimeHopServer", "Time Hop Server", 0, 100, 10)
			T(sec, "HopFindServerNear4Hours", "Hop Find Server Near 4 Hours", false)
			S(sec, "ServerAgeMinMinutes", "Server Age Min Minutes", 0, 1000, 210)
			T(sec, "NotifyFistAndChalice", "Notify Fist And Chalice", true)
			D(sec, "HopServerRegion", "Hop Server Region", { "Any", "Singapore", "United States", "Germany", "India", "Australia", "Netherlands", "United Kingdom" }, "Any")
			T(sec, "RandomHopNoWeb", "Random Hop No Web", false)
			T(sec, "HopSeverRaid", "Hop Sever Raid", false)
			T(sec, "HopServerEliteHunter", "Hop Server Elite Hunter", false)
			T(sec, "HopServerFindBoss", "Hop Server Find Boss", false)
			T(sec, "HopServerGetGhoul", "Hop Server Get Ghoul", false)
			T(sec, "HopServerTrialOrPullLever", "Hop Server [Trial Or Pull Lever]", false)
			T(sec, "HopServerHakiColorOrLegendarySword", "Hop Server [ Haki color or Legendary Sword]", false)
			T(sec, "HopFindDarkbeard", "Hop Find Darkbeard", false)
			T(sec, "HopFindBerry", "Hop Find Berry", false)
			T(sec, "HopFindLessEyesForTyrant", "Hop Find Less Eyes for Tyrant", false)
		end
		do local sec = X:AddSection("Right", "ESP")
			T(sec, "ESPFruit", "ESP Fruit", true)
			T(sec, "ESPBoss", "ESP Boss", false)
			T(sec, "ESPBoat", "ESP Boat", false)
			T(sec, "ESPNPC", "ESP NPC", false)
			T(sec, "ESPPlayer", "ESP Player", false)
			T(sec, "ESPMonster", "ESP Monster", false)
			T(sec, "ESPSea", "ESP Sea", false)
			T(sec, "ESPChest", "ESP Chest", false)
		end
	end
	do local X = Window:AddTab("Webhook+", "p9")
		do local sec = X:AddSection("Left", "Webhook")
			T(sec, "PingDiscord", "Ping Discord", true)
			T(sec, "WebhookFindLeviathan", "Webhook Find Leviathan", false)
			T(sec, "WebhookFindMirage", "Webhook Find Mirage", false)
			T(sec, "WebhookFindPrehistoricIsland", "Webhook Find Prehistoric Island", false)
			T(sec, "WebhookFishingCatch", "Webhook Fishing Catch", false)
		end
		do local sec = X:AddSection("Right", "Webhook (2)")
			T(sec, "WebhookStoreFruit", "Webhook Store Fruit", false)
			T(sec, "WebhookDestroyIDK", "Webhook Destroy IDK", false)
			T(sec, "WebhookFindFruit", "Webhook Find Fruit", false)
			T(sec, "WebhookRandomFruit", "Webhook Random Fruit", false)
		end
	end
end

---------------------------------------------------------------- Hoạt động giao diện lấy từ Halowin (logo, menu, đồ họa)
-- Chỉ là hiệu ứng / thiết lập phía client: logo (kích thước, vị trí, kéo thả),
-- menu (vị trí, lệch, tỉ lệ, phím mở/đóng), đồ họa (Full Bright, No Fog, Boost FPS, Fix Lag, màn hình trắng/đen).
do
	local Lighting = game:GetService("Lighting")
	local float, main = Library._float, Library._main
	local scale = main and main:FindFirstChildOfClass("UIScale")

	-------- Logo
	Handlers.LogoSize = function(v)
		if float then float.Size = UDim2.fromOffset(v, v) end
		if Handlers.LogoPosition then Handlers.LogoPosition(Library.Flags.LogoPosition) end
	end
	Handlers.LogoPosition = function(v)
		if not float then return end
		local s = float.Size.X.Offset
		local P = {
			Left   = UDim2.new(0, 14, 0.3, 0),
			Right  = UDim2.new(1, -14 - s, 0.3, 0),
			Top    = UDim2.new(0.5, -s // 2, 0, 14),
			Bottom = UDim2.new(0.5, -s // 2, 1, -14 - s),
		}
		float.Position = P[v] or P.Left
	end
	-------- Menu
	Handlers.MenuScale = function(v) if scale then scale.Scale = v / 100 end end
	local function placeMenu()
		if not main then return end
		local A = {
			["Center"] = { 0.5, 0.5 }, ["Top Left"] = { 0, 0 }, ["Top"] = { 0.5, 0 }, ["Top Right"] = { 1, 0 },
			["Bottom Left"] = { 0, 1 }, ["Bottom"] = { 0.5, 1 }, ["Bottom Right"] = { 1, 1 },
		}
		local a = A[Library.Flags.MenuPosition or "Center"] or A["Center"]
		local ox, oy = Library.Flags.MenuOffsetX or 0, Library.Flags.MenuOffsetY or 0
		local mx = (a[1] == 0 and 10) or (a[1] == 1 and -10) or 0
		local my = (a[2] == 0 and 10) or (a[2] == 1 and -10) or 0
		main.AnchorPoint = Vector2.new(a[1], a[2])
		main.Position = UDim2.new(a[1], mx + ox, a[2], my + oy)
	end
	Handlers.MenuPosition = placeMenu; Handlers.MenuOffsetX = placeMenu; Handlers.MenuOffsetY = placeMenu
	UserInputService.InputBegan:Connect(function(i, processed)
		if processed then return end
		local k = Library.Flags.MenuKeybind
		if type(k) == "string" and k ~= "" and i.KeyCode.Name == k and Library._toggle then Library._toggle() end
	end)

	-------- Đồ họa
	local fb
	Handlers.FullBright = function(v)
		if v then
			fb = fb or { Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows, Lighting.Ambient, Lighting.OutdoorAmbient }
			Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false
			Lighting.Ambient = Color3.fromRGB(178, 178, 178); Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
		elseif fb then
			Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows, Lighting.Ambient, Lighting.OutdoorAmbient = fb[1], fb[2], fb[3], fb[4], fb[5]
			fb = nil
		end
	end
	local fog
	Handlers.NoFog = function(v)
		if v then
			fog = fog or { Lighting.FogEnd, {} }
			Lighting.FogEnd = 1e6
			for _, a in ipairs(Lighting:GetChildren()) do
				if a:IsA("Atmosphere") and fog[2][a] == nil then fog[2][a] = a.Density; a.Density = 0 end
			end
		elseif fog then
			Lighting.FogEnd = fog[1]
			for a, d in pairs(fog[2]) do if a.Parent then a.Density = d end end
			fog = nil
		end
	end
	local cover
	local function setCover(color)
		if not color then
			if cover then cover:Destroy(); cover = nil end
			return
		end
		if not cover then
			cover = new("ScreenGui", { Name = "MaruCover", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -10 })
			cover.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
			new("Frame", { Name = "F", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, cover)
		end
		cover.F.BackgroundColor3 = color
	end
	Handlers.BlackScreen = function(v)
		if v then setCover(Color3.new(0, 0, 0)) elseif not Library.Flags.WhiteScreen then setCover(nil) end
	end
	Handlers.WhiteScreen = function(v)
		if v then setCover(Color3.new(1, 1, 1)) elseif not Library.Flags.BlackScreen then setCover(nil) end
	end

	local function eachDesc(fn)
		local n = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			fn(d)
			n = n + 1
			if n % 400 == 0 then task.wait() end
		end
	end
	local boosted = {}
	Handlers.FPSBoost = function(v)
		task.spawn(function()
			if v then
				eachDesc(function(d)
					if boosted[d] then return end
					if d:IsA("BasePart") then
						boosted[d] = { d.Material, d.Reflectance }
						d.Material = Enum.Material.SmoothPlastic; d.Reflectance = 0
					elseif d:IsA("Decal") or d:IsA("Texture") then
						boosted[d] = { d.Transparency }
						d.Transparency = 1
					end
				end)
			else
				for d, o in pairs(boosted) do
					if d.Parent then
						if d:IsA("BasePart") then d.Material, d.Reflectance = o[1], o[2] else d.Transparency = o[1] end
					end
					boosted[d] = nil
				end
			end
		end)
	end
	local lag = { fx = {} }
	Handlers.FixLag = function(v)
		task.spawn(function()
			if v then
				pcall(function() lag.shadows = Lighting.GlobalShadows; Lighting.GlobalShadows = false end)
				pcall(function() lag.q = settings().Rendering.QualityLevel; settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
				eachDesc(function(d)
					if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")) and d.Enabled and not lag.fx[d] then
						lag.fx[d] = true; d.Enabled = false
					end
				end)
			else
				for d in pairs(lag.fx) do if d.Parent then d.Enabled = true end end
				lag.fx = {}
				if lag.shadows ~= nil then pcall(function() Lighting.GlobalShadows = lag.shadows end) end
				if lag.q then pcall(function() settings().Rendering.QualityLevel = lag.q end) end
			end
		end)
	end

	-- áp dụng ngay các giá trị mặc định của Customize
	for _, f in ipairs({ "LogoSize", "LogoPosition", "MenuScale", "MenuPosition" }) do
		local set = Library._setters[f]
		if set then set(Library.Flags[f]) end
	end
end

---------------------------------------------------------------- Người phát sáng xanh khi bật chức năng
-- Chỉ là hiển thị (như video mẫu): bật bất kỳ công tắc nào (ngoài mặc định lúc mở menu) thì
--  • nhân vật phủ màu xanh ngọc trong suốt + viền trắng sáng (Highlight)
--  • cánh / phụ kiện "wing" chuyển sang cyan Neon phát sáng; tắt công tắc thì trả lại như cũ.
do
	local GLOW_FILL    = Color3.fromRGB(150, 225, 235)
	local GLOW_OUTLINE = Color3.fromRGB(255, 255, 255)
	local WING_COLOR   = Color3.fromRGB(135, 215, 250)

	local baseline = {}
	for k, v in pairs(Library.Flags) do if v == true then baseline[k] = true end end
	local glow
	local savedWings = {}   -- [part] = { Color, Material }

	local function anyOn()
		for k, v in pairs(Library.Flags) do
			if v == true and not baseline[k] then return true end
		end
		return false
	end

	local function isWing(part)
		if not part:IsA("BasePart") then return false end
		local p = part
		while p and p ~= workspace do
			if p.Name:lower():find("wing") then return true end
			p = p.Parent
		end
		return false
	end

	local function setWings(char, on)
		if on then
			for _, d in ipairs(char:GetDescendants()) do
				if not savedWings[d] and isWing(d) then
					savedWings[d] = { d.Color, d.Material }
					d.Color = WING_COLOR
					d.Material = Enum.Material.Neon
				end
			end
		else
			for part, old in pairs(savedWings) do
				if part and part.Parent then
					part.Color, part.Material = old[1], old[2]
				end
				savedWings[part] = nil
			end
		end
	end

	task.spawn(function()
		while true do
			pcall(function()
				local char = Players.LocalPlayer and Players.LocalPlayer.Character
				if char and anyOn() then
					if not glow or glow.Parent ~= char then
						if glow then glow:Destroy() end
						glow = new("Highlight", {
							Name = "MaruBlue", FillColor = GLOW_FILL, OutlineColor = GLOW_OUTLINE,
							FillTransparency = 1, OutlineTransparency = 1, Adornee = char,
							DepthMode = Enum.HighlightDepthMode.Occluded,
						}, char)
						tween(glow, 0.3, { FillTransparency = 0.75, OutlineTransparency = 0.4 })
					end
					setWings(char, true)
				else
					if glow then glow:Destroy(); glow = nil end
					if next(savedWings) then setWings(char or workspace, false) end
				end
			end)
			task.wait(0.25)
		end
	end)
end

return Library

]==]

local HALOWIN_SOURCE = [==[
-- HALLOWIN v22.8 (thêm Leviathan đầy đủ: Spy, thuyền tới Frozen Dimension, đánh đốt thân, bắn tim, giao tim) -- trước đó v22.7 (menu mới: thanh tab ngang, trang chủ thống kê, bảng chức năng đang bật có công tắc) -- nền v22.6 (sửa an toàn từ v21): Anti AFK, Ẩn mưa, Đổi màu/chạm bục Haki, bỏ Elite Hunter (giữ Rip Indra), khóa NPC khi chưa xong nhiệm vụ, đánh hết quái
-- (nền: HALLOWIN FIX STEP 12)
local ENV = (type(getgenv) == "function" and getgenv()) or _G
ENV.Halloween = {

	-- ========== SETTING ==========
	Setting = {
		["Language"] = "Tiếng Việt", -- Options: "Tiếng Việt" | "English"
		["Auto Translate"] = true,
		["Auto Load Script"] = false, -- tự chạy lại script sau khi đổi server / teleport
		["Auto Travel Sea by Level"] = false, -- tự chuyển Sea khi đạt cấp yêu cầu (mặc định tắt để tránh chuyển ngoài ý muốn)
		["Script URL"] = "", -- link raw của script (loadstring); để trống nếu dùng file
		["Script File"] = "Halowinscript_beta.lua", -- tên file trong thư mục workspace của executor
		["Auto rejoin Disconnect"] = false,
		["Auto Reset Character"] = false,
		["Hide Rain"] = true, -- v21: ẩn mưa / hiệu ứng thời tiết (chỉ phía client)
		["Anti AFK"] = true, -- chống bị kick AFK (20 phút không thao tác)
		["Boost Fps"] = false, -- đồ họa nhẹ hơn: vật liệu đơn giản, bỏ decal/texture
		["Fix Lag"] = false, -- bỏ hiệu ứng (particle, trail, beam), tắt bóng đổ, giảm chất lượng đồ họa
		["White Screen"] = false,
		["Black Screen"] = false,
		["Clear Map"] = false, -- ẩn đá / tảng đá trên map (chỉ ẩn hình, va chạm giữ nguyên)
		["Remove Notifications"] = false,
		["Item Notifications"] = true, -- thông báo khi nhận vật phẩm mới
		["Event Notifications"] = true, -- thông báo khi có đảo / boss / sự kiện xuất hiện
		["Event Fly To Island"] = false, -- bật + đang hop server tìm đảo (Auto Find ...) = mới có thông báo đảo / Leviathan và tự bay ra chỗ đó
		["Noti Profile"] = false,
		["Full Bright"] = false,
		["No Fog"] = false, -- xoá sương mù (Fog + Atmosphere) để nhìn xa
		["Interface Theme"] = "Halloween",
		["Menu Keybind"] = "LeftControl",
	},

	-- ========== CUSTOMIZE (vị trí menu / logo) ==========
	Customize = {
		["Menu Position"] = "Center", -- Center | Top Left | Top | Top Right | Bottom Left | Bottom | Bottom Right
		["Menu Offset X"] = 0,
		["Menu Offset Y"] = 0,
		["Menu Size"] = "Medium", -- Small (nhỏ) | Medium (vừa) | Large (to): đặt nhanh "Menu Scale" = 70 / 100 / 125
		["Menu Scale"] = 100, -- % (50 - 130)
		["Logo Position"] = "Left", -- Left | Right | Top | Bottom
		["Logo Size"] = 44,
		["Logo Draggable"] = true,
		["Logo Spin"] = true,
		["Logo Glow"] = false,
	},

	-- ========== FARM ==========
	Farm = {
		["Auto Farm Level"] = false, -- cày cấp độ: tự nhận nhiệm vụ theo cấp (hoặc theo quái đã chọn ở "Select Monster")
		["Auto Quest"] = true, -- tự nhận nhiệm vụ (công tắc nhận nhiệm vụ duy nhất của Farm)
		["Accept Quest Once"] = true, -- nhận nhiệm vụ 1 lần, vừa farm quái vừa giữ nhiệm vụ đó; hoàn thành xong mới nhận nhiệm vụ khác
		["Reaccept Quest After Done"] = false, -- tắt (mặc định) = nhận nhiệm vụ 1 lần rồi cứ ở lại đánh quái, KHÔNG bay về NPC mỗi khi xong 8 con; bật = xong nhiệm vụ thì bay về NPC nhận lại
		["Select Monster"] = "Auto (by level)", -- Auto = theo cấp; hoặc chọn 1 loại quái của sea đang đứng
		["Select Method Farm"] = "Level Farm", -- chọn 1 kiểu: Level Farm | Farm Bones | Farm Katakuri | Farm Tyrant of the Skies | Farm Dough King | Farm Boss (boss đã chọn) | Aura Farm
		["Start Farm"] = false, -- bật để chạy đúng kiểu đã chọn (mỗi lúc chỉ chạy 1 kiểu)
		["Quick Enable"] = false, -- bật nhanh: nhận nhiệm vụ Level / Bones / Katakuri / Tyrant, gom quái thật, tự triệu hồi + đánh boss
		["Run Diagnostics"] = false, -- bật 1 lần: ghi Halloween_Diag.txt (danh sách remote + vị trí NPC)
		["Auto Accept Quest Level"] = true, -- tự nhận nhiệm vụ theo cấp (Level / Mastery; công tắc chính, các công tắc nhiệm vụ khác cần nó bật)
		["Ignore Summon and Attack Katakuri"] = false, -- bật = không cày quái Cake để gọi Katakuri, chỉ đánh khi Cake Prince đã xuất hiện
		["Ignore Summon and Attack Tyrant of the sky"] = false,
		["Break the Bottle and Summon Boss"] = false, -- v22.8: bật = đập bình triệu hồi boss ngay cả khi chưa đọc được trạng thái 4 mắt tượng (thay công tắc cũ "Tyrant Force Break Vases")
		["Use Skull Guitar for Bottles"] = false, -- v22.8: bật = dùng Skull Guitar (click M1) để đập bình thay vì Võ/Kiếm
		["Bring Mob"] = true,
		["Bring Mob Count"] = 12, -- BẢN 34: gom nhiều quái hơn (trước là 6)
		["Bring Mob Distance"] = 300, -- v22.8: 300 stud (khuyến nghị 250-350; script giới hạn tối đa 300, xa hơn server sẽ kéo quái ngược về chỗ cũ)
		["Pull To Open Spot"] = true, -- BẢN 34: kéo quái ra điểm đứng trống (ít vật cản, xa quái loại khác) thay vì đứng ngay chỗ con quái đầu tiên
		["Rotate Quest NPCs"] = true, -- BẢN 33: Bones / Katakuri / Tyrant: xong nhiệm vụ thì sang NPC nhiệm vụ kế tiếp thay vì nhận lại 1 NPC
		["Natural Movement"] = false, -- đã bỏ lượn quanh quái (gây quay tròn); luôn đứng yên một điểm
		["Kill All Mobs"] = true, -- v21: đánh hết quái trong bãi (cả quái không thuộc nhiệm vụ); tắt = chỉ đánh quái của nhiệm vụ
		["Kill Gathered Before Quest"] = true, -- BẢN 31: đánh hết quái đã gom rồi mới đổi sang nhận nhiệm vụ / đánh boss
		["Pull Only Free Mobs"] = true, -- BẢN 31: chỉ kéo quái chưa bị server kéo ngược về nơi spawn (bỏ qua quái đang bị kéo về)
		["Farm Multi Spots"] = true, -- Farm Bones / Katakuri / Tyrant: đã nhận nhiệm vụ là farm luôn, hết quái ở bãi này thì sang bãi khác; tắt = hết quái thì đứng yên 1 chỗ
		["Farm At One Spot"] = true, -- đứng yên 1 điểm, gom quái về điểm đó rồi đánh (cần bật Bring Mob); tắt = đuổi theo từng con
		["Auto Collect Berry"] = false,
		["Auto Farm Ken"] = false,
		["Hop Server When No Mob"] = false,
		["Farm Level Quest Fly"] = true,
		-- Tab riêng trong tab Farm: Nguyên liệu + Thông thạo (mỗi cái có công tắc bật riêng; "Start Farm" ở tab chính được ưu tiên trước)
		["Select Material"] = "Magma Ore", -- danh sách nguyên liệu theo sea đang đứng
		["Start Farm Material"] = false,
		["Select Mastery Weapon"] = "Blox Fruit", -- Blox Fruit (trái) | Gun (súng)
		["Mastery Health %"] = 40, -- máu người chơi thấp hơn mức này thì bay lên cao hồi máu
		["Start Farm Mastery"] = false,
		["Mastery Farm Spot"] = "Level", -- nơi farm thông thạo: Level (theo cấp) | Katakuri | Bones | Tyrant of the Skies
		["Auto Farm 600 Mastery Melee"] = false, -- farm quái bằng Võ đang có cho tới khi thông thạo đạt 600
		["Auto Farm 600 Mastery Sword"] = false, -- farm quái bằng Kiếm trong kho cho tới khi thông thạo đạt 600
	},

	-- Các loại vũ khí được chọn để đánh (chọn nhiều loại thì xoay vòng) — hiện ở đầu tab Setting Farm
	WeaponSet = { ["Melee"] = true, ["Sword"] = false, ["Gun"] = false, ["Blox Fruit"] = false },

	-- ========== STACK FARMING (nằm dưới tab Farm) ==========
	["Stack Farming"] = {
		["Auto New World"] = false, -- đủ cấp 700 ở Sea 1 thì thử qua Thế giới mới (Sea 2)
		["Auto Third World"] = false, -- đủ cấp 1500 ở Sea 2 thì thử qua Thế giới thứ ba (Sea 3)
		["Auto Factory"] = false, -- Sea 2: bay tới Nhà máy đánh boss Core khi xuất hiện
		["Auto Buy Raid Fruit"] = false, -- chưa có trái raid đang chọn thì mua ở shop
		["Auto Start Raid And Attack"] = false, -- mua chip, bấm khởi động Raid rồi đánh qua 5 đảo
		["Kill Aura Raid And Prehistoric"] = false, -- quái ra là bị đánh ngay (tầm 1000, không nghỉ): chỉ trong Raid (khi bật Tự bắt đầu Raid và đánh) và ở đảo Tiền Sử
	},

	-- ========== SETTING FARM ==========
	["Setting Farm"] = {
		["Select Weapon"] = "Melee", -- Melee | Blox Fruit | Sword | Gun (bấm để đổi)
		["Auto Equip Selected Weapon"] = true, -- tự cầm loại vũ khí đã chọn
		["Keep Weapon Equipped"] = true, -- BẢN 29: đánh hết quái vẫn cầm vũ khí (không cất) khi farm còn chạy
		["M1 No Click"] = true, -- đánh thường (M1) bằng remote + tool:Activate(), KHÔNG click chuột ảo lên màn hình
		["M1 Click"] = false, -- bật = M1 bằng click chuột ảo thật (VirtualInputManager) ở giữa màn hình; tắt = dùng M1 No Click
		["Auto Click"] = true, -- tự động click đánh liên tục khi đang cầm vũ khí (Võ / Kiếm / Súng / Trái), chỉ dùng tool:Activate()
		["M1 Continuous"] = true, -- M1 đánh liên tục: cứ có quái trong tầm 80 stud (hoặc đang bám quái) là đánh MỖI KHUNG HÌNH, không bị nghỉ theo nhịp
		["Rotate Weapons"] = false, -- xoay vòng các loại vũ khí trong "Rotate List" (không phụ thuộc ô chọn 1 loại trong menu)
		["Rotate List"] = { "Blox Fruit", "Melee", "Sword", "Gun" },
		["Rotate Interval"] = 1.5, -- giây giữ mỗi loại trước khi đổi
		["Attack Enemies"] = false, -- bật = tự đánh mọi quái trong tầm "Distance Farm Aura" quanh chỗ đang đứng (kiểu aura), không cần chạy farm
		["Attack without animation"] = true, -- tắt hoạt ảnh khi đánh (nhân vật đứng yên, không múa)
		["Use Skills + M1"] = true, -- trái đánh bằng kỹ năng (phím), không cần chạm màn hình
		["Use skill fast dont hold"] = false,
		["Auto Dodge Skill Mobs"] = true, -- né đòn quái và boss: thấy ra đòn / mất máu đột ngột thì lách sang bên rồi quay lại điểm đánh
		["Dodge No CD"] = false, -- bật = né gần như liên tục (rủi ro)
		["Dodge Cooldown"] = 1.2, -- giây nghỉ giữa 2 lần né
		["Dodge Range"] = 60, -- quái / boss trong tầm này mới được theo dõi
		["Dodge Distance"] = 25, -- khoảng lách ra (stud)
		["Fast Attack"] = true, -- đánh nhanh
		["Fast Attack Delay"] = 0.03, -- giây giữa 2 nhịp đánh (nhỏ = nhanh, tối thiểu 0.01); chỉ dùng khi "Attack Speed" = Custom
		["Attack Speed"] = "Max", -- bấm để đổi: Custom (theo ô Fast Attack Delay) | Slow 0.15s | Normal 0.08s | Fast 0.03s | Max (mỗi khung hình, 3 lần/nhịp) | Turbo (mỗi khung hình, 5 lần/nhịp)
		["Skill Delay"] = 0, -- giây nghỉ giữa 2 kỹ năng khi bật "Use Skills + M1" (0 = tự động theo Fast Attack)
		["Kill Aura With DragonStorm"] = false,
		["Fast Kill Aura Dragon Storm (RISK)"] = false,
		["Kill Aura Only Raid And Volcano"] = false,
		["Distance Farm Aura"] = 300,
		["Time Delay Kill"] = 5,
		["Health %"] = 40,
		["Attack By DragonStorm"] = false,
		["Attack By Soul Guitar"] = false,
		["Attack M1 Fruits"] = true,
		["Double Attack"] = true,
		["Distance X"] = 0, -- lệch ngang so với quái khi đánh (stud); 0 = ngay trên đầu quái
		["Distance Y"] = 15,
		["Distance Z"] = 0,
		["Kill At"] = 25,
		["Auto Farm Portal Sea 3"] = true, -- Sử dụng cổng: Sea 3 quãng đường xa thì dùng cổng dịch chuyển / Home Teleport thay vì bay
	},

	-- ========== PVP ==========
	PvP = {
		["Auto Aimbot"] = false,
		["Auto Aimbot Gun"] = false,
		["Aim Soru Body"] = false,
		["Use Skill when Kill Player"] = false,
		["Just Use Skill when Player Active Ken"] = false,
		["Kill players When complete Trial"] = false,
		["% Health Player"] = 40,
		["Aimbot Skill"] = false,
		["Allow Attack Players"] = true,
		["Auto Kill Player V4"] = false,
		["Auto Turn On PvP"] = false,
	},

	-- ========== MELEE STYLE ==========
	Melee = {
		["Auto Death Step"] = false,
		["Auto Dragon Talon"] = false,
		["Auto Electric Claw"] = false,
		["Auto Godhuman"] = false,
		["Auto Superhuman"] = false,
		["Auto Sharkman Karate"] = false,
	},

	-- ========== ESCAPE ==========
	Escape = {
		["Escape Dungeon Skills"] = true,
		["Escape Rough Sea"] = true,
		["Escape Sea Beast"] = true,
		["Escape Terror Shark"] = false,
		["Escape Tyrant Skills"] = true,
	},

	-- ========== SKILLS ==========
	Skills = {
		["Select Skills Blox Fruit"] = {
			["X"] = true,
			["C"] = true,
			["Z"] = true,
			["V"] = false,
			["F"] = true
		},
		["Select Skills Melee"] = {
			["X"] = true,
			["C"] = true,
			["Z"] = true
		},
		["Select Skills Sword"] = {
			["Z"] = true,
			["X"] = true
		},
		["Select Skills Gun"] = {
			["Z"] = true,
			["X"] = true
		},
		["Hold Z"] = 0,
		["Hold X"] = 0,
		["Hold C"] = 0,
		["Hold V"] = 0,
		["Holding Skill"] = false,
	},

	-- ========== STATS ==========
	Stats = {
		["Auto Stats"] = true,
		["Stat Melee"] = false, ["Stat Defense"] = true, ["Stat Sword"] = false, ["Stat Gun"] = false, ["Stat Fruit"] = false,
		["Select Stats"] = {
			["Defense"] = true
		},
	},

	-- ========== PLAYER ==========
	Player = {
		["Change WalkSpeed"] = false,
		["Input WalkSpeed"] = 200,
		["Change JumpPower"] = false,
		["Input JumpPower"] = 200,
		["Walk On Water "] = true,
		["Noclip"] = false,
		["Fly"] = false,
		["Inf Geppo"] = false,
		["Inf Soru"] = false,
	},

	-- ========== TELEPORT / MOVEMENT ==========
	Movement = {
		["Use Portal"] = true,
		["Use Home Point"] = true, -- dùng nút về nhà (Home Point) mặc định của game để rút ngắn quãng bay
		["Reset Character"] = true, -- reset nhân vật để hồi sinh ở khu vực gần mục tiêu nhất (điểm nhà đã đặt)
		["Use Method Teleport"] = false,
		["Teleport Player"] = false,
		["Teleport Y"] = false,
		["Distance Teleport Y"] = 800,
		["Tween Safe if have Items"] = true,
		["FastTween (risk)"] = false,
		["FastTween Speed"] = 200,
		["Protect Height"] = 200,
		["Protect Boat"] = false,
		["Allow Fast Teleport"] = true,
		["Auto Tween Speed"] = true,
		["Home Teleport Auto Set Spawn"] = true, -- tự đặt điểm hồi sinh (SetSpawnPoint) tại chỗ đang farm để Home Teleport có đích
	},

	-- ========== QUEST ==========
	Quest = {
		["Auto Accept Boss Quest"] = false, -- đang đánh boss thì tự nhận nhiệm vụ theo cấp (không cần "Auto Accept Quest Level")
		["Auto Quest Dragon Hunter"] = false,
		["Auto Quest Dojo Trainer"] = false,
		["Auto Secret Quest"] = false,
		["Auto Secret Quest Boss"] = false,
		["Auto Secret Quest Side"] = false,
		["Auto Attack Secret Boss"] = false,
		["Auto Sharkman Master"] = false,
		["Auto Eat Fruit To Do Quest"] = false,
		["Auto Bartilo Quest"] = false,
		["Auto Citizen Quest"] = false,
		["Auto Dressrosa Quest"] = false,
		["Auto Zou Quest"] = false,
		["Eat Fruit Name"] = "", -- dùng với "Auto Eat Fruit To Do Quest": chỉ ăn trái có tên chứa chữ này (để trống = không ăn)
	},

	-- ========== BOSS ==========
	Boss = {
		["Kill Boss"] = false,
		["Kill All Boss"] = false,
		["Summon Dough King"] = false,
		["Attack Dough King"] = false,
		["Summon Darkbeard"] = false,
		["Attack Darkbeard"] = false,
		["Summon Soul Reaper"] = false,
		["Attack Soul Reaper"] = false,
		["Auto Summon Rip Indra"] = false,
		["Attack Rip Indra"] = false,
		["Auto Elite Hunter"] = false, -- Elite Hunter (Sea 3): nhận nhiệm vụ, bay tới và đánh Diablo / Urban / Deandre
		["Auto Summon Soul Ember"] = false,
		["Max Missing Tyrant Eyes"] = 0,
		["Auto Awakened Bosses"] = false,
		["Awakened Boss Hop"] = false,
		["Awakened Boss Mode"] = "Farm Repeatedly",
		["Auto Farm Law Boss"] = false, -- Sea 2: mua Microchip + khởi động rồi đánh Order (Law)
		["Farm Elite Indra"] = false, -- đánh Rip Indra khi đã xuất hiện (cần "Auto Summon Rip Indra" nếu muốn tự gọi)
		["Select Boss"] = "Off", -- 1 ô duy nhất: chọn boss = tự đánh + tự triệu hồi boss đó; "Off" = không đánh boss
		["Kill Selected Boss"] = false, -- đánh boss đã chọn khi nó xuất hiện
		["Summon Selected Boss"] = false, -- tự triệu hồi boss đã chọn (chỉ gọi được: Dough King, Darkbeard, Soul Reaper, Rip Indra, Order)
		["Summon Law"] = false, -- Sea 2: gọi Order (Law) bằng Microchip
		["Attack Law"] = false,
	},

	-- ========== FRUIT ==========
	Fruit = {
		["Teleport To Fruit"] = false,
		["Teleport To Fruit Natural Only"] = false,
		["Teleport To Fruit [ Hop Server ]"] = false,
		["Instant Collect Fruit (RISK)"] = false,
		["Auto Store Fruit"] = false,
		["Drop Fruit When Inv Full"] = false,
		["Auto Awake Fruit"] = false,
		["Random Devil Fruit"] = false,
		["Buy Blox Fruit Sniper Shop"] = false,
		["Get Fruit In Inventory Low Beli"] = false,
		["Auto Find Fruit"] = false,
		["Auto Unstore Fruit"] = false,
		["Fruit Shop"] = false, -- tự mua ở Fruit Shop (người bán thường) trái đã chọn ở "Select Fruit Buy"
		["Fruit Dealer"] = false, -- tự mua ở Fruit Dealer (Mirage) trái đã chọn
		["Select Fruit Buy"] = "Any",
		["Fruit Price"] = "",
		["Fruit Max Distance"] = 0, -- 0 = nhặt trái ở mọi khoảng cách; đặt số (stud) để bỏ qua trái quá xa
	},

	-- ========== SWORD ==========
	Sword = {
		["Auto Saber"] = false,
		["Auto Yama"] = false,
		["Auto Tushita"] = false,
		["Auto CDK"] = false,
		["Auto TTK"] = false,
		["Auto Soul Guitar"] = false,
		["Auto Dark Blade V3"] = false,
		["Auto Yoru Mini"] = false,
		["Auto Yoru Mini (Hop Server)"] = false,
		["Auto Buy Legendary Sword"] = false,
		["Auto Dark Blade V2"] = false,
		["Auto Midnight Blade"] = false,
		["Auto Rengoku"] = false,
		["Auto SGT"] = false,
	},

	-- ========== INVENTORY ==========
	Inventory = {
		["Auto Upgrade Sword Inventory"] = false,
		["Auto Upgrade Gun Inventory"] = false,
	},

	-- ========== HAKI ==========
	Haki = {
		["Auto Turn On Buso"] = true, -- tự bật Haki Vũ trang (Buso) khi vào game / hồi sinh
		["Auto Use Buso"] = false, -- BẢN 35: công tắc riêng, cùng logic Buso (bật sau hồi sinh, kiểm tra HasBuso, có thời gian chờ)
		["Auto Get Rainbow Haki"] = false,
		["Auto Touch Pad Haki"] = false,
		["Auto Buy Haki Color"] = false,
		["Auto Change Haki Color"] = false, -- v21: tự đổi sang màu Haki đã có theo vòng, mỗi N giây
		["Haki Color Interval"] = 120, -- giây giữa 2 lần đổi màu (30 - 3600)
		["Start Craft Haki Skin"] = false,
		["Craft All Haki Skins"] = false,
	},

	-- ========== OBSERVATION ==========
	Observation = {
		["Auto Turn On Observation"] = true, -- tự bật Haki Quan sát (Ken) khi vào game / hồi sinh
		["Auto Use Ken"] = false, -- BẢN 35: công tắc riêng, cùng logic Observation (bật sau hồi sinh, kiểm tra trạng thái, có thời gian chờ)
		["Auto UP Observation V2"] = false,
		["Farm Observation [ Hop Server ]"] = false,
		["Farm Observation Hop Delay"] = 3,
	},

	-- ========== RACE ==========
	Race = {
		["Auto Turn On V3"] = true,
		["Auto Turn On V3 Near Door"] = false,
		["Auto Turn On V4"] = true,
		["Select Gear V4"] = "Omega",
		["Auto Choose Gears"] = false,
		["Auto Buy Gear"] = false,
		["Auto Upgrade Race V2-V3"] = false,
		["Auto Pull Lever"] = false,
		["Auto Trial"] = false,
		["Multi Trial"] = false,
		["Stack Train With Trial Race"] = false,
		["Auto Finish Train Quest"] = false,
		["Auto Get Ghoul"] = false,
		["Auto Get Cyborg"] = false,
		["Auto Get Fully Cyborg"] = false,
		["Auto Get Cyborg Hop Collect Chest"] = false,
		["Auto Active Race With Host"] = false,
		["Auto Teleport To Door"] = false,
	},

	-- ========== DRACO ==========
	Draco = {
		["Auto Trial Draco"] = false,
		["Fully Trial Draco"] = false,
		["Auto Upgrade Race V2-V3 Draco"] = false,
		["Auto Buy Gear Draco"] = false,
		["Auto Finish Train Draco Quest"] = false,
		["Auto Choose Gear Draco"] = false,
		["Draco Train Mode"] = "",
		["Draco V3 Terror Skill"] = "C,X,Z",
		["Draco V3 Terror Weapon"] = "Melee",
	},

	-- ========== RAID ==========
	Raid = {
		["Auto Raid"] = false,
		["Raid Chip"] = "Flame", -- gõ tên chip: Flame, Ice, Quake, Light, Dark, String, Rumble, Magma, Human: Buddha, Sand, Bird: Phoenix, Dough
		["Auto Multi Raid"] = false,
		["Auto Pirate Raid"] = false,
		["Account Buy Chip"] = false,
		["Account Pick Slot Raid"] = false,
		["Auto Buy Chip and Attack Law"] = false,
		["InstantKill Island 4-5 Raid"] = false,
		["Ignore Ship Raid Sea 2"] = true,
		["Auto Castle Raid"] = false,
		["Auto Start Raid"] = false,
		["Hop Find Pirate Raid"] = false, -- đổi server tới khi gặp Pirate Raid (Auto Pirate Raid phải bật)
	},

	-- ========== DUNGEON ==========
	Dungeon = {
		["Auto Join Dungeon"] = false,
		["Auto Attack Dungeon"] = false,
		["Auto Pick Card Dungeon"] = false,
		["Account Start Dungeon"] = false,
		["Min Player Join Dungeon"] = 2,
		["Spam Join"] = false,
		["Instant Kill Boss Dungeon (RISK)"] = false,
		["Auto Reconnect Dungeon"] = false,
		["Instant Teleport To Hub After Result"] = false,
		["Party Dungeon Enabled"] = false,
		["Party Dungeon Host"] = "",
		["Party Dungeon Members"] = "",
	},

	-- ========== BOAT ==========
	Boat = {
		["Auto Buy Boat Beast Hunter"] = false,
		["Use Your Boat Beast Hunter"] = false,
		["Reset Character Buy Boat"] = false,
		["Auto Repair Ur Ship"] = false,
		["Change Speed Boat"] = false,
		["Value Speed Boat"] = 200,
		["Speed Boat Auto Drive"] = 300,
		["Fly Boat"] = false,
		["Value Speed Fly Boat"] = 250,
		["Fly Height"] = 100,
		["FastTweenBoat (risk)"] = false,
		["FastTweenBoat Speed"] = 330,
		["Drive Boat To Hydra"] = false,
		["Tween Boat To Frozen Dimension"] = false,
		["Teleport Boat Other CFrame if Rough Sea"] = false,
		["Will Back When over 10km"] = false,
		["Boat Repair Health"] = 50,
		["Boat Repair No Sea Event"] = true,
		["Dojo Continuous Sailing"] = true,
	},

	-- ========== SEA EVENT ==========
	SeaEvent = {
		["Auto Sea Event"] = false,
		["Select Zone"] = "1", -- 1 đến 6 (bấm để đổi)
		["Select Boat"] = "Beast Hunter", -- bấm để đổi thuyền
		["Auto Buy Selected Boat"] = false, -- chưa có thuyền thì mua thuyền đã chọn
		["Auto Enter Sea Event"] = false, -- lái thuyền ra tới biển cấp đã chọn
		["Sea Level Distance"] = 2000, -- khoảng cách (stud) cho mỗi cấp biển; tự chỉnh nếu game khác
		["Auto Sea Event With Friend"] = false,
		["Select Sea Events"] = "Ship Brigade", -- Ship Brigade = chỉ tàu hải tặc / hải quân; Ship Brigade + Sea Beast = đánh cả Sea Beast
		["Select Weapons Use Skill"] = "Farm Weapon", -- vũ khí dùng khi đánh sự kiện biển (Farm Weapon = theo "Chọn vũ khí" ở Cài đặt cày)
		["Tween Until Have Sea Event"] = false,
		["Use Dragonstorm For Sea Event"] = false,
		["Use Click M1 Fruit For Sea Event"] = false,
		["Use Click M1 Skull Guitar For Sea Event"] = false,
		["Auto Change Dragonstorm When Kill Boat"] = false,
		["Auto Change Dragonstorm With Skull Guitar"] = false,
		["Only Farm Ship Brigade"] = true, -- bật = chỉ đánh tàu hải tặc / hải quân; tắt = đánh cả Sea Beast
		["Sea Event Fly Height"] = 60, -- độ cao (stud) so với mục tiêu khi đánh
		["Auto Dodge Skill Seabeast"] = false, -- bị mất máu đột ngột khi có Sea Beast gần: bay vọt lên né rồi quay lại
		["Auto Dodge Skill Terrorshark"] = false, -- như trên, với Terror Shark
		["Dodge Only Skill Kameha and Waterbeam"] = false, -- chỉ né khi thấy chiêu Kamehameha / Water Beam (không né theo mất máu thường)
	},

	-- ========== LEVIATHAN ==========
	Leviathan = {
		["Auto Find Leviathan"] = false,
		["Multi Find Leviathan"] = false,
		["Auto Start Leviathan"] = false,
		["Auto Attack Leviathan"] = false,
		["Attack Multi Segments Leviathan"] = false,
		["Value Damage Multi Segments"] = 30000,
		["Auto Fire Shoot Heart Leviathan"] = false,
		["Use DragonStorm Leviathan"] = false,
		["Use Click M1 Fruit Leviathan"] = false,
		["Use Click M1 Skull Guitar Leviathan"] = false,
		["Auto Deliver Leviathan Heart"] = false,
		["Leviathan Heart Destination"] = "Tiki",
		["Auto Find Leviathan Gate"] = false,
		["Auto Open Leviathan Gate"] = false,
		["Levi Find Direction"] = "Left",
		["Leviathan Fly Height"] = 60, -- độ cao (stud) so với Leviathan khi đánh
		["Teleport Frozen Dimension"] = false,
	},

	-- ========== MIRAGE ==========
	Mirage = {
		["Auto Find Mirage"] = false, -- bay tới đảo nếu có; chưa có thì đổi server
		["Teleport To Mirage"] = false, -- chỉ bay tới đảo nếu có, không đổi server
		["Teleport To Blue Gear"] = false, -- bay tới Blue Gear (Gear) nếu có trong server
		["Look At Moon"] = false, -- nhìn thẳng về phía mặt trăng (camera luôn xoay theo hướng trăng)
		["Turn On Race"] = false, -- tự bật năng lực tộc (V3 = T, V4 = Y) khi đủ năng lượng
		["Teleport Acient Clock"] = false, -- bay tới Ancient Clock (đồng hồ cổ đại) nếu có trong server
		["Mirage Fly Height"] = 80, -- độ cao (stud) khi bay tới đảo Mirage
	},

	-- ========== KITSUNE ISLAND ==========
	Kitsune = {
		["Auto Spawn Kitsune Island"] = false,
		["Teleport To Kitsune Island"] = false,
		["Hop Server Kitsune Island"] = false,
		["Auto Find Kitsune Island"] = false,
		["Auto Kitsune Statue"] = false,
	},

	-- ========== PREHISTORIC ISLAND ==========
	Prehistoric = {
		["Auto Find Prehistoric Island"] = false,
		["Auto Event Prehistoric Island"] = false,
		["Fully Event Prehistoric Island"] = false,
		["Destroy Rocks"] = false,
		["Auto Crafting Volcanic Magnet"] = false,
		["Ignore Craft Volcanic Magnet"] = false,
		["Ignore Craft Volcanic Magnet Draco"] = false,
	},

	-- ========== FISHING ==========
	Fishing = {
		["Auto Fishing"] = false,
		["Auto Accept Quest Fishing"] = false, -- tự bay tới NPC Angler nhận nhiệm vụ câu cá khi chưa có nhiệm vụ
		["Auto Sell Fishing"] = false,
		["Auto Tween To Event Fishing Spot"] = false,
		["Auto Craft Rod"] = false,
		["Select Fishing Rod to Craft"] = "Gold Rod",
		["No Fishing Animations"] = false,
		["Change Size Reel"] = false,
		["Auto Buy Bait"] = false,
		["Auto Complete Angler Quest"] = false,
		["Auto Fish Slap Minigame"] = false,
		["Auto Use Rod Skill"] = false,
	},

	-- ========== CHEST ==========
	Chest = {
		["Auto Chest"] = false,
		["Chest Fly Speed"] = 200,
		["Auto Chest Hop"] = false,
		["Value Collect Chest to Hop"] = 20,
		["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"] = false,
		["Find Chest Farm Darkbeard"] = false,
	},

	-- ========== ITEMS / TRADE ==========
	Items = {
		["Auto Trade Bone"] = false,
		["Auto Trade Azure Ember"] = false,
		["Values Azure Ember"] = 10,
		["Auto Collect Soul Ember"] = false,
		["Auto Craft Item Shark Anchor"] = false,
		["Auto Collect Azure Ember"] = false,
		["Auto Craft Potions"] = false,
		["Auto Craft Rings"] = false,
		["Auto Random Bone"] = false,
		["Auto Random Rings"] = false,
		["Auto Trade Spy"] = false,
		["Auto Use Potions"] = false,
	},


	-- ========== HOP SERVER ==========
	Hop = {
		["Time Hop Server"] = 10,
		["Hop Server Region"] = "Any",
		["Hop Server Elite Hunter"] = false, -- đổi sang server mới sau 5 giây nếu chưa có Elite
		["Random Hop No Web"] = false,
		["Hop Sever Raid"] = false,
		["Hop Server Find Boss"] = false,
		["Hop Server Get Ghoul"] = false,
		["Hop Server [Trial Or Pull Lever]"] = false,
		["Hop Server [ Haki color or Legendary Sword]"] = false,
		["Hop Find Darkbeard"] = false,
		["Hop Find Dough King"] = false,
		["Hop Find Katakuri"] = false, -- đổi server tới khi có Katakuri (Cake Prince)
		["Hop Find Berry"] = false,
		["Hop Find Less Eyes for Tyrant"] = false,
		["Hop Farm Elite Indra"] = false,
		["Hop Farm Soul Reaper"] = false,
		["Job Id"] = "",
	},

	-- ========== ESP ==========
	ESP = {
		["ESP Fruit"] = true,
		["ESP Boss"] = false, -- boss đang có mặt: tên, khoảng cách, thanh máu, viền sáng
		["ESP Island"] = false,
		["ESP Boat"] = false, -- thuyền
		["ESP NPC"] = false,
		["ESP Berry"] = false,
		["ESP Gear"] = false,
		["ESP Player"] = false, -- người chơi khác: tên, khoảng cách, thanh máu
		["ESP Monster"] = false, -- quái trong bán kính 500, tối đa 30 con gần nhất: tên, khoảng cách, thanh máu
		["ESP Sea"] = false, -- biển: Sea Beast, Leviathan, Terror Shark, thuyền (tên, khoảng cách, máu)
		["ESP Chest"] = false, -- rương
	},

	-- ========== WEBHOOK ==========
	Webhook = {
		["Ping Discord"] = true,
		["Webhook Find Leviathan"] = false,
		["Webhook Find Mirage"] = false,
		["Webhook Find Prehistoric Island"] = false,
		["Webhook Fishing Catch"] = false,
		["Webhook Store Fruit"] = false,
		["Webhook Destroy IDK"] = false,
		["Webhook Find Fruit"] = false,
		["Webhook Random Fruit"] = false,
		["Fruit Webhook URL"] = "",
	},

	-- ========== MISC ==========
	Misc = {
		["Auto Slap Battle"] = false,
		["Auto Destroy IDK"] = false,
		["Auto Buy Spy"] = false,
		["Use Cannon to Break Vases"] = true,
		["No Frog"] = true,
		["Auto Ignite Hydra Torches"] = false,
		["Auto Relic Event"] = false,
		["Auto Select Buff"] = false,
		["Instant Kill Relic Golem"] = false,
	},
}

-- ========== SNAPSHOT MẶC ĐỊNH ==========
-- Giữ 1 bản sao nguyên gốc của mọi cài đặt TRƯỚC khi nạp file config đã lưu.
-- Dùng cho nút "Đặt lại" (tab Setting) và cho ô nhập số: để trống / nhập sai thì về số mặc định.
do
	local function copy(v)
		if type(v) ~= "table" then return v end
		local t = {}
		for k, x in pairs(v) do t[k] = copy(x) end
		return t
	end
	ENV.HalloweenDefaults = copy(ENV.Halloween)
end

-- ========== LOAD SAVED CONFIG ==========
if type(readfile) == "function" and type(isfile) == "function" then
    pcall(function()
        if not isfile("Halowinscript_Config.json") then
            return
        end
        local saved = readfile("Halowinscript_Config.json")

        if not saved or saved == "" then
            return
        end

        local decoded = game:GetService("HttpService"):JSONDecode(saved)

        if type(decoded) ~= "table" then
            return
        end

        if decoded.General and not decoded.Setting then
            decoded.Setting = decoded.General -- tương thích file config cũ
        end

        for sectionName, sectionData in pairs(decoded) do
            if type(sectionData) == "table"
                and type(ENV.Halloween[sectionName]) == "table"
            then
                for key, value in pairs(sectionData) do
                    local def = ENV.Halloween[sectionName][key]
                    -- chỉ nhận giá trị đã lưu nếu cùng kiểu với mặc định (số / chữ / công tắc); sai kiểu thì giữ số mặc định
                    if def ~= nil and type(value) == type(def) then
                        ENV.Halloween[sectionName][key] = value
                    end
                end
            end
        end
    end)
end

-- Gộp 3 ô (Chọn boss / Đánh boss / Triệu hồi boss) thành 1: cấu hình cũ không bật đánh / triệu hồi thì về "Off"
do
	local b = ENV.Halloween.Boss
	if b then
		b["Select Boss"] = "Off" -- BẢN 17: bỏ ô chọn boss, luôn Off (ô này làm nhân vật bay lòng vòng tới boss thay vì farm)
		b["Kill Selected Boss"], b["Summon Selected Boss"] = false, false
	end
end


-- ========== LOADING SCREEN ==========
local loadingDone = false
local loaderGui -- giữ tham chiếu để luôn dọn được màn loading, kể cả khi lỗi
task.spawn(function()
	local okLoad, errLoad = pcall(function()
	local TweenService = game:GetService("TweenService")
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "HalloweenLoader"
	gui.DisplayOrder = 10
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = player:WaitForChild("PlayerGui")
	loaderGui = gui

	local ORANGE = Color3.fromRGB(255, 140, 20)
	local function round(obj, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = obj end
	local function stroke(obj, col, t) local s = Instance.new("UIStroke") s.Color = col s.Thickness = t s.Parent = obj end
	local function label(parent, text, size, pos, sz, col, bold)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Text = text
		l.TextSize = size
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextColor3 = col or Color3.new(1, 1, 1)
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Position = pos
		l.Size = sz
		l.Parent = parent
		return l
	end

	local main = Instance.new("Frame")
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromOffset(520, 340)
	main.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
	main.Parent = gui
	round(main, 24)
	stroke(main, Color3.fromRGB(255, 110, 20), 2.5)

	local icon = Instance.new("ImageLabel")
	icon.Name = "HubLogo"
	icon.Position = UDim2.fromOffset(24, 22)
	icon.Size = UDim2.fromOffset(52, 52)
	icon.BackgroundColor3 = ORANGE
	icon.Image = "rbxassetid://105974078675706"
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = main
	round(icon, 12)
	stroke(icon, Color3.fromRGB(255, 190, 50), 1.5)

	label(main, "Halowinscript beta", 24, UDim2.fromOffset(90, 22), UDim2.fromOffset(240, 30), nil, true)
	label(main, "LOADING  /  V1.0", 13, UDim2.fromOffset(90, 54), UDim2.fromOffset(240, 20), Color3.fromRGB(160, 165, 180), true)

	local close = Instance.new("TextButton")
	close.Position = UDim2.new(1, -64, 0, 28)
	close.Size = UDim2.fromOffset(40, 40)
	close.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	close.Text = "X"
	close.TextColor3 = Color3.new(1, 1, 1)
	close.Font = Enum.Font.GothamBold
	close.TextSize = 16
	close.Parent = main
	round(close, 20)
	close.MouseButton1Click:Connect(function() gui:Destroy() end)

	local badge = Instance.new("Frame")
	badge.Position = UDim2.new(1, -196, 0, 30)
	badge.Size = UDim2.fromOffset(120, 36)
	badge.BackgroundColor3 = Color3.fromRGB(10, 38, 34)
	badge.Parent = main
	round(badge, 18)
	stroke(badge, Color3.fromRGB(30, 110, 90), 1.5)
	local badgeText = label(badge, "READY", 13, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Color3.fromRGB(60, 220, 150), true)
	badgeText.TextXAlignment = Enum.TextXAlignment.Center

	local status = label(main, "Starting...", 17, UDim2.fromOffset(24, 100), UDim2.fromOffset(300, 24), nil, true)
	local percent = label(main, "0%", 17, UDim2.new(1, -84, 0, 100), UDim2.fromOffset(60, 24), Color3.fromRGB(255, 190, 60), true)
	percent.TextXAlignment = Enum.TextXAlignment.Right

	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.fromOffset(24, 134)
	barBg.Size = UDim2.new(1, -48, 0, 14)
	barBg.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
	barBg.Parent = main
	round(barBg, 4)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = ORANGE
	fill.Parent = barBg
	round(fill, 4)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20), Color3.fromRGB(255, 200, 50))
	grad.Parent = fill

	local logBox = Instance.new("Frame")
	logBox.Position = UDim2.fromOffset(24, 160)
	logBox.Size = UDim2.new(1, -48, 0, 130)
	logBox.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
	logBox.Parent = main
	round(logBox, 14)
	stroke(logBox, Color3.fromRGB(40, 40, 50), 1)
	label(logBox, "LIVE ACTIVITY", 11, UDim2.fromOffset(16, 10), UDim2.fromOffset(200, 16), Color3.fromRGB(160, 165, 180), true)

	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Position = UDim2.fromOffset(16, 34)
	list.Size = UDim2.new(1, -110, 1, -44)
	list.Parent = logBox

	local cornerIcon = Instance.new("Frame")
	cornerIcon.Position = UDim2.new(1, -76, 1, -76)
	cornerIcon.Size = UDim2.fromOffset(60, 60)
	cornerIcon.BackgroundColor3 = Color3.fromRGB(14, 18, 36)
	cornerIcon.Parent = logBox
	round(cornerIcon, 14)
	stroke(cornerIcon, ORANGE, 2)
	local cornerText = label(cornerIcon, "🎃", 30, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Color3.new(1, 1, 1), true)
	cornerText.TextXAlignment = Enum.TextXAlignment.Center
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Parent = list

	local function addLog(text)
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 18)
		row.Parent = list
		local dot = Instance.new("Frame")
		dot.Position = UDim2.fromOffset(0, 5)
		dot.Size = UDim2.fromOffset(8, 8)
		dot.BackgroundColor3 = Color3.fromRGB(255, 190, 60)
		dot.Parent = row
		round(dot, 4)
		label(row, text, 13, UDim2.fromOffset(18, 0), UDim2.new(1, -18, 1, 0), Color3.fromRGB(220, 225, 235))
	end

	label(main, "Ready to run", 13, UDim2.fromOffset(48, 302), UDim2.fromOffset(300, 22), Color3.fromRGB(160, 165, 180))
	local footDot = Instance.new("Frame")
	footDot.Position = UDim2.fromOffset(26, 309)
	footDot.Size = UDim2.fromOffset(10, 10)
	footDot.BackgroundColor3 = Color3.fromRGB(60, 220, 150)
	footDot.Parent = main
	round(footDot, 5)

	local steps = {
		{ 15, "Halloween starting..." },
		{ 45, "Loading config..." },
		{ 75, "Loading features..." },
		{ 100, "Done" },
	}
	for _, step in ipairs(steps) do
		status.Text = step[2]
		addLog(step[2])
		TweenService:Create(fill, TweenInfo.new(0.6), { Size = UDim2.fromScale(step[1] / 100, 1) }):Play()
		percent.Text = step[1] .. "%"
		task.wait(0.8)
	end
	task.wait(0.4)
	gui:Destroy()
	end)
	if not okLoad then warn("[Halloween] Loading error: " .. tostring(errLoad)) end
	if loaderGui then pcall(function() loaderGui:Destroy() end) end -- không để loading che menu
	loadingDone = true -- báo hiệu loading xong
end)

-- Chờ loading chạy xong rồi mới dựng và hiện menu
do
	local waited = 0
	repeat task.wait(0.05); waited = waited + 0.05 until loadingDone or waited > 15 -- chống kẹt
end
if loaderGui then pcall(function() loaderGui:Destroy() end) end

-- ========== HALLOWEEN MENU ==========
-- Halloween_Menu.lua
-- Giao diện menu Halloween (chỉ là UI). Các công tắc ghi giá trị vào getgenv().Halloween.
-- Chạy sau file Halloween.lua.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local cfg = ENV.Halloween or {}
cfg.Setting = cfg.Setting or {}
cfg.Customize = cfg.Customize or {
	["Menu Position"] = "Center", ["Menu Offset X"] = 0, ["Menu Offset Y"] = 0, ["Menu Scale"] = 100, ["Menu Size"] = "Medium",
	["Logo Position"] = "Left", ["Logo Size"] = 44, ["Logo Draggable"] = true, ["Logo Spin"] = true, ["Logo Glow"] = false,
}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== Nhận diện Sea + định dạng số =====
-- LỖI ĐÃ SỬA: trước đây chỉ so game.PlaceId với 3 số cố định. Khi PlaceId không khớp (game đổi / bản sao), questTable() trả nil =>
-- Level Farm / Farm Bones / Elite Hunter không có nhiệm vụ lẫn danh sách quái => "Không thấy chỗ hồi sinh của ... ở sea này", đứng yên không đánh.
-- Thứ tự nhận diện: PlaceId -> tên quái trong EnemySpawns/Enemies -> chuỗi "...-Sea3" trên màn hình -> theo cấp.
-- Dùng: ENV.HalloweenSea() = 1 | 2 | 3 ; ENV.HalloweenPid() = PlaceId chuẩn của sea đó (để tra các bảng theo PlaceId).
do
	local PID = { 2753915549, 4442272183, 7449423635 }
	local SEA_BY_PID = { [PID[1]] = 1, [PID[2]] = 2, [PID[3]] = 3 }
	local MOBS = {
		{ "Bandit", "Monkey", "Gorilla", "Pirate", "Brute", "Desert Bandit", "Desert Officer", "Snow Bandit", "Snowman", "Chief Petty Officer",
			"Sky Bandit", "Dark Master", "Prisoner", "Dangerous Prisoner", "Toga Warrior", "Gladiator", "Military Soldier", "Military Spy",
			"Fishman Warrior", "Fishman Commando", "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Galley Pirate", "Galley Captain" },
		{ "Raider", "Mercenary", "Swan Pirate", "Factory Staff", "Marine Lieutenant", "Marine Captain", "Zombie", "Vampire", "Snow Trooper",
			"Winter Warrior", "Lab Subordinate", "Horned Warrior", "Magma Ninja", "Lava Pirate", "Ship Deckhand", "Ship Engineer", "Ship Steward",
			"Ship Officer", "Arctic Warrior", "Snow Lurker", "Sea Soldier", "Water Fighter" },
		{ "Pirate Millionaire", "Pistol Billionaire", "Dragon Crew Warrior", "Dragon Crew Archer", "Female Islander", "Giant Islander",
			"Marine Commodore", "Marine Rear Admiral", "Fishman Raider", "Fishman Captain", "Forest Pirate", "Mythological Pirate",
			"Jungle Pirate", "Musketeer Pirate", "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy", "Peanut Scout",
			"Peanut President", "Ice Cream Chef", "Ice Cream Commander", "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker",
			"Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel", "Candy Pirate", "Snow Demon", "Isle Outlaw",
			"Island Boy", "Sun-kissed Warrior", "Isle Champion", "Serpent Hunter", "Skull Slayer" },
	}
	local seaOf = {}
	for sea, list in ipairs(MOBS) do
		for _, n in ipairs(list) do seaOf[n:lower()] = sea end
	end
	local function baseName(n)
		n = tostring(n):gsub("%s*[%[%(].*$", ""):gsub("%s*%d+$", "")
		return n:lower()
	end
	local function vote()
		local score = { 0, 0, 0 }
		local function scan(folder)
			if not folder then return end
			for _, o in ipairs(folder:GetChildren()) do
				local sea = seaOf[baseName(o.Name)]
				if sea then score[sea] = score[sea] + 1 end
			end
		end
		local wo = workspace:FindFirstChild("_WorldOrigin")
		scan(wo and wo:FindFirstChild("EnemySpawns"))
		scan(workspace:FindFirstChild("Enemies"))
		local best, top, tie = nil, 0, false
		for sea = 1, 3 do
			if score[sea] > top then best, top, tie = sea, score[sea], false
			elseif score[sea] == top and top > 0 then tie = true end
		end
		if tie then return nil, top end
		return best, top
	end
	local function fromLabel()
		local found
		pcall(function()
			local roots = { player:FindFirstChild("PlayerGui") }
			local okc, cg = pcall(function() return game:GetService("CoreGui") end)
			if okc and cg then roots[#roots + 1] = cg end
			for _, root in ipairs(roots) do
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("TextLabel") then
						local n = d.Text:match("%-Sea(%d)")
						n = n and tonumber(n)
						if n and n >= 1 and n <= 3 then found = n; return end
					end
				end
			end
		end)
		return found
	end
	local function fromLevel()
		local d = player:FindFirstChild("Data")
		local l = d and d:FindFirstChild("Level")
		local lv = l and tonumber(l.Value) or 1
		return lv >= 1500 and 3 or (lv >= 700 and 2 or 1)
	end
	local cached
	local function sea()
		if cached then return cached end
		local byPid = SEA_BY_PID[game.PlaceId]
		if byPid then cached = byPid; return byPid end
		local v, n = vote()
		if v and n >= 3 then cached = v; return v end
		local l = fromLabel()
		if l then cached = l; return l end
		return v or fromLevel() -- chưa chắc chắn: không nhớ lại, lần sau thử tiếp
	end
	ENV.HalloweenSea = sea
	ENV.HalloweenPid = function() return PID[sea()] end
	-- 1234567 -> "1.234.567"
	ENV.HalloweenFmt = function(n)
		n = tonumber(n) or 0
		local str = tostring(math.floor(math.abs(n)))
		str = str:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
		return (n < 0 and "-" or "") .. str
	end
end

local C = {
	bg = Color3.fromRGB(14, 9, 8),
	panel = Color3.fromRGB(26, 15, 10),
	card = Color3.fromRGB(34, 20, 12),
	orange = Color3.fromRGB(255, 140, 20),
	border = Color3.fromRGB(255, 94, 10), -- màu viền chung (cam đỏ như ảnh)
	border2 = Color3.fromRGB(255, 130, 30),
	yellow = Color3.fromRGB(255, 200, 50),
	text = Color3.fromRGB(245, 235, 225),
	sub = Color3.fromRGB(170, 150, 135),
	off = Color3.fromRGB(80, 68, 64),
}

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, col, t) return new("UIStroke", { Color = col, Thickness = t }, o) end
local function fireStroke(o, t)
	return stroke(o, C.border, t)
end
local function label(parent, text, size, pos, sz, col, bold)
	return new("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextColor3 = col or C.text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Position = pos, Size = sz,
	}, parent)
end

-- Dọn menu cũ (nếu chạy lại script) để không bị trùng GUI / phím tắt
if type(ENV.HalloweenMenuCleanup) == "function" then pcall(ENV.HalloweenMenuCleanup) end
local old = playerGui:FindFirstChild("HalloweenMenu")
if old then old:Destroy() end

local connections = {}
local function track(conn) connections[#connections + 1] = conn; return conn end

local gui = new("ScreenGui", { Name = "HalloweenMenu", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = false }, playerGui)

-- ===== Khung chính =====
local MENU = { W = 760, H = 470 } -- v22.7: kích thước menu (một bảng để không thêm biến local)
local main = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(MENU.W, MENU.H), BackgroundColor3 = C.bg,
}, gui)
main.Visible = true
main.Active = true
main.ZIndex = 100
corner(main, 16)
local menuScale = new("UIScale", { Scale = 1 }, main)
local userScale = 1
local function fitMenuToScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    menuScale.Scale = math.clamp(math.min((viewport.X - 16) / MENU.W, (viewport.Y - 16) / MENU.H), 0.45, 1.35) * userScale
end
fitMenuToScreen()
if workspace.CurrentCamera then
    track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMenuToScreen))
end
fireStroke(main, 2)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(34, 12, 6), Color3.fromRGB(10, 6, 6)), Rotation = 90,
}, main)
-- ===== Thanh tab DỌC bên trái (như bản cũ) + chân menu =====
local side, content, pageHolder -- dùng chung với phần thu gọn bên dưới
side = new("Frame", {
	Position = UDim2.fromOffset(10, 62), Size = UDim2.fromOffset(150, MENU.H - 102), BackgroundColor3 = C.panel,
}, main)
corner(side, 10)
stroke(side, C.border, 1)
local sideSearch = new("TextBox", {
	Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 30), BackgroundColor3 = C.bg,
	PlaceholderText = "Search section or Function", PlaceholderColor3 = C.sub, Text = "", TextColor3 = C.text,
	Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, side)
corner(sideSearch, 8)
stroke(sideSearch, C.border, 1)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }, sideSearch)
local tabList = new("ScrollingFrame", {
	BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 42), Size = UDim2.new(1, -8, 1, -46),
	ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, BorderSizePixel = 0,
}, side)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, tabList)

do -- chân menu: người dùng + phím tắt
	local footer = new("Frame", {
		Position = UDim2.fromOffset(10, MENU.H - 34), Size = UDim2.fromOffset(MENU.W - 20, 28), BackgroundTransparency = 1,
	}, main)
	MENU.footer = footer
	local av = new("ImageLabel", { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.card }, footer)
	corner(av, 12)
	task.spawn(function()
		local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		if ok then av.Image = img end
	end)
	label(footer, player.Name, 12, UDim2.fromOffset(34, 0), UDim2.new(0.6, 0, 1, 0), C.sub)
	local hint = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(86, 22),
		BackgroundColor3 = C.panel, Text = "Right Ctrl", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11,
	}, footer)
	corner(hint, 8)
	stroke(hint, C.border, 1)
	track(UIS.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == Enum.KeyCode.RightControl then main.Visible = not main.Visible end
	end))
end

-- ===== Nội dung =====
content = new("Frame", {
	Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(MENU.W - 20, MENU.H - 20), BackgroundTransparency = 1,
}, main)

local header = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.panel }, content)
corner(header, 12)
fireStroke(header, 1)
local title = label(header, "Halowin", 17, UDim2.fromOffset(14, 0), UDim2.new(0, 150, 1, 0), C.text, true)
local headerLogo = new("ImageLabel", {
	Name = "HubLogo", BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(22, 22),
	Image = "rbxassetid://105974078675706", ScaleType = Enum.ScaleType.Fit,
}, header)
headerLogo.Visible = false
title.Position = UDim2.fromOffset(0, 0)
title.Size = UDim2.new(1, 0, 1, 0)
title.TextXAlignment = Enum.TextXAlignment.Center
title.RichText = true
title.Text = '<font color="#FFC83C">Halowin</font> : Blox Fruits'
title.TextSize = 17

local search = new("TextBox", {
	Position = UDim2.new(1, -300, 0.5, -15), Size = UDim2.fromOffset(150, 30), BackgroundColor3 = C.bg,
	PlaceholderText = "Search", PlaceholderColor3 = C.sub, Text = "", TextColor3 = C.text,
	Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false,
}, header)
corner(search, 8)
stroke(search, C.border, 1)
search.Visible = false -- v22.8: tìm kiếm dùng ô bên thanh trái; ô này vẫn tồn tại để lọc chức năng

local function headerButton(text, x)
	local b = new("TextButton", {
		Position = UDim2.new(1, x, 0.5, -15), Size = UDim2.fromOffset(34, 30), BackgroundColor3 = C.bg,
		Text = text, TextColor3 = C.orange, Font = Enum.Font.GothamBold, TextSize = 16,
	}, header)
	corner(b, 8)
	stroke(b, C.border, 1)
	return b
end
local settingsBtn = headerButton("⚙", -124)
settingsBtn.MouseButton1Click:Connect(function() if MENU.gotoTab then MENU.gotoTab("Setting") end end)
local minBtn = headerButton("-", -84)
local closeBtn = headerButton("X", -44)
local toggleButton
local collapsed = false

-- Nút "-": thu gọn menu (chỉ còn thanh tiêu đề), khi thu gọn nút đổi thành "+" để mở lại.
local expandedPos, expandedAnchor -- vị trí menu trước khi thu nhỏ
local function setCollapsed(v)
	if v and not collapsed then expandedPos, expandedAnchor = main.Position, main.AnchorPoint end
	collapsed = v
	minBtn.Text = v and "+" or "-"
	side.Visible = not v
	if MENU.footer then MENU.footer.Visible = not v end
	pageHolder.Visible = not v
	if MENU.pageTitleRow then MENU.pageTitleRow.Visible = not v end
	for _, c in ipairs(main:GetChildren()) do
		if c:IsA("TextLabel") then c.Visible = not v end -- bí ngô/dơi trang trí
	end
	main.Size = v and UDim2.fromOffset(MENU.W, 64) or UDim2.fromOffset(MENU.W, MENU.H)
	content.Position = UDim2.fromOffset(10, 10)
	if v then
		-- thanh thu nhỏ: giữa, sát phía trên màn hình (như ảnh), không nằm giữa màn hình
		main.AnchorPoint = Vector2.new(0.5, 0)
		main.Position = UDim2.new(0.5, 0, 0, 26)
	elseif expandedPos then
		main.AnchorPoint, main.Position = expandedAnchor, expandedPos
	end
end
minBtn.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)

-- Nút "X": xóa hoàn toàn menu (hủy GUI và ngắt mọi kết nối).
local restoreNotifications
local function destroyMenu()
	if restoreNotifications then pcall(restoreNotifications) end
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	ENV.HalloweenMenuCleanup = nil
	gui:Destroy()
end
ENV.HalloweenMenuCleanup = destroyMenu
local showDeleteConfirm -- gán sau khi có hàm ngôn ngữ
closeBtn.MouseButton1Click:Connect(function()
	if showDeleteConfirm then showDeleteConfirm() end -- không tự đóng, phải xác nhận
end)

-- Nút logo nổi: luôn hiện, bấm để đóng/mở menu (không cần bấm X). Dùng được cả chuột và cảm ứng.
local LOGO_ORANGE = Color3.fromRGB(255, 120, 10)
local logoGlow = new("Frame", {
	Name = "HalloweenLogoGlow", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = LOGO_ORANGE,
	BackgroundTransparency = 0.65, ZIndex = 199, Active = false,
}, gui)
logoGlow.Visible = false
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, logoGlow)
toggleButton = new("ImageButton", {
	Name = "HalloweenToggleButton", AnchorPoint = Vector2.new(0, 0.5),
	Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 12, 0.5, 0),
	BackgroundColor3 = C.panel, Image = "", AutoButtonColor = true, ZIndex = 200,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, toggleButton)
stroke(toggleButton, Color3.fromRGB(255, 190, 60), 2) -- viền vàng mỏng như menu mẫu
local logoIcon = new("ImageLabel", {
	Name = "Icon", BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6),
	Image = "rbxassetid://105974078675706", ScaleType = Enum.ScaleType.Crop, ZIndex = 201,
}, toggleButton)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, logoIcon) -- cắt ảnh thành hình tròn
local logoText = new("TextLabel", {
	Name = "Name", BackgroundTransparency = 1, Visible = false, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -50, 1, 0),
	Text = "Halowin", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201,
}, toggleButton)
local logoDot = new("Frame", {
	Name = "Dot", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(8, 8),
	BackgroundColor3 = Color3.fromRGB(80, 220, 120), ZIndex = 201, Visible = false,
}, toggleButton)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, logoDot)
MENU.logoIcon, MENU.logoText = logoIcon, logoText

-- Bấm logo = ẩn/hiện menu; kéo logo = di chuyển (nếu bật Logo Draggable)
-- Nhấn giữ logo (~0.5s) = hiện danh sách các chức năng đang bật (code panel nằm ở cuối file)
local wasDragged = false
local holdTriggered = false
local HOLD_TIME = 0.5
local activePanel, showActivePanel, hideActivePanel -- gán ở phần "Danh sách chức năng đang bật"
-- v22.8: không dùng MouseButton1Click nữa (sự kiện này đến trễ, nhất là trên điện thoại). Xử lý ngay lúc nhả tay ở khối bên dưới.
local function logoTap()
	if activePanel and activePanel.Visible then hideActivePanel() return end -- bấm logo khi đang hiện danh sách = đóng danh sách
	main.Visible = not main.Visible
end
do
	local dragging, moved, startMouse, startPos = false, false, nil, nil
	local holding, pressId = false, 0
	toggleButton.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			wasDragged = false
			holdTriggered = false
			moved = false
			holding = true
			pressId = pressId + 1
			local myId = pressId
			if cfg.Customize["Logo Draggable"] then
				dragging, moved, startMouse, startPos = true, false, i.Position, toggleButton.Position
			end
			task.delay(HOLD_TIME, function()
				if holding and pressId == myId and not moved and showActivePanel then
					holdTriggered = true
					showActivePanel()
				end
			end)
		end
	end)
	toggleButton.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if holdTriggered then holdTriggered = false return end -- vừa giữ lâu để xem danh sách, không đóng/mở menu
			if moved then return end -- đang kéo logo, không tính là bấm
			logoTap()
		end
	end)
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startMouse
			if d.Magnitude > 6 then moved = true end
			if moved then
				toggleButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if dragging then wasDragged = moved end
			dragging = false
			holding = false
		end
	end))
end

-- Logo quay + phát sáng (nhịp thở)
track(RunService.Heartbeat:Connect(function(dt)
	if cfg.Customize["Logo Spin"] then
		logoIcon.Rotation = (logoIcon.Rotation + dt * 90) % 360
	elseif logoIcon.Rotation ~= 0 then
		logoIcon.Rotation = 0
	end
	local glow = false -- v22.8: bỏ hiệu ứng phát sáng cam (bị lệch chỗ, chèn lên logo)
	logoGlow.Visible = glow and toggleButton.Visible
	if glow then
		local pulse = (math.sin(os.clock() * 3) + 1) / 2
		local ap, as = toggleButton.AbsolutePosition, toggleButton.AbsoluteSize
		logoGlow.Size = UDim2.fromOffset(as.X + 10 + pulse * 10, as.Y + 10 + pulse * 10)
		logoGlow.Position = UDim2.fromOffset(ap.X + as.X / 2, ap.Y + as.Y / 2)
		logoGlow.BackgroundTransparency = 0.8 - pulse * 0.25
	end
end))

local pageTitleRow = new("Frame", {
	Position = UDim2.fromOffset(160, 52), Size = UDim2.new(1, -160, 0, 36), BackgroundColor3 = C.panel,
}, content)
corner(pageTitleRow, 8)
MENU.pageTitleRow = pageTitleRow
MENU.pageTitle = label(pageTitleRow, "", 16, UDim2.fromOffset(12, 0), UDim2.new(1, -50, 1, 0), C.text, true)
local magnifier = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(28, 28),
	BackgroundTransparency = 1, Text = "🔍", TextSize = 16, TextColor3 = C.text, Font = Enum.Font.GothamBold,
}, pageTitleRow)
magnifier.MouseButton1Click:Connect(function() sideSearch:CaptureFocus() end)
pageHolder = new("Frame", {
	Position = UDim2.fromOffset(160, 94), Size = UDim2.new(1, -160, 1, -124), BackgroundTransparency = 1,
}, content)

-- ===== Kéo menu bằng header =====
do
	local dragging, startPos, startMouse
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startPos, startMouse = true, main.Position, i.Position
		end
	end)
	track(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startMouse
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- ===== Ngôn ngữ =====
local LANGS = { "Tiếng Việt", "English" }
local LANG_SHORT = { ["Tiếng Việt"] = "VI", ["English"] = "EN" }
local TAB_VI = {
	Farm = "Cày", Mastery = "Thông thạo", Material = "Nguyên liệu", ["Setting Farm"] = "Cài đặt cày", PvP = "PvP", Melee = "Võ",
	Escape = "Né tránh", Skills = "Kỹ năng", Stats = "Chỉ số", Player = "Người chơi", Movement = "Di chuyển",
	Quest = "Nhiệm vụ", Boss = "Boss", Fruit = "Trái ác quỷ", Sword = "Kiếm",
	Inventory = "Kho đồ", Haki = "Haki", Observation = "Quan sát", Race = "Chủng tộc", Draco = "Draco",
	Raid = "Raid", Dungeon = "Hầm ngục", Boat = "Thuyền", SeaEvent = "Sự kiện biển", Leviathan = "Leviathan",
	Mirage = "Đảo ảo ảnh", Kitsune = "Kitsune", Prehistoric = "Tiền sử", Fishing = "Câu cá", Chest = "Rương",
	Items = "Lấy vật phẩm", Hop = "Đổi server", ESP = "ESP", Webhook = "Webhook", Setting = "Cài đặt", Customize = "Tùy chỉnh", Misc = "Khác",
}
local function isVI() return cfg.Setting and cfg.Setting["Language"] ~= "English" end
-- v22.5: Auto Translate = bật thì chữ trong menu tự theo ngôn ngữ của Roblox (vi -> Tiếng Việt, còn lại -> English), áp dụng lúc chạy script
do
	local okL, loc = pcall(function() return game:GetService("LocalizationService").RobloxLocaleId end)
	if okL and type(loc) == "string" and cfg.Setting and cfg.Setting["Auto Translate"] == true then
		cfg.Setting["Language"] = (loc:lower():sub(1, 2) == "vi") and "Tiếng Việt" or "English"
	end
end
TAB_VI.Islands = "Đảo"
TAB_VI["Stack Farming"] = "Farm xếp chồng"
TAB_VI["@EN"] = { Islands = "Islands", Status = "Status And Server", Character = "LocalPlayer", Skills = "Hold and Select Skill", Fruit = "Fruit and Raid, Dungeon", FruitCard = "Fruit",
	Shop = "Shop", ["Setting Farm"] = "Setting Farm", Farm = "Farming", ["Stack Farming"] = "Stack Farming", Boss = "Farming Other", SeaEvent = "Sea Event",
	Race = "Upgrade Race", Items = "Get and Upgrade Items", Prehistoric = "Volcano Event", ESP = "ESP", PvP = "PVP", Webhook = "Tab Webhook", Setting = "Setting", Hop = "Hop Server", Misc = "Misc" }
-- v22.8: tên tiếng Việt tương ứng (như video mẫu)
TAB_VI.Shop = "Cửa hàng"; TAB_VI.Status = "Trạng thái và máy chủ"; TAB_VI.Character = "Nhân vật"; TAB_VI["Setting Farm"] = "Cài đặt farm"
TAB_VI.Skills = "Chọn và giữ kỹ năng"; TAB_VI.Farm = "Farm"; TAB_VI["Stack Farming"] = "Farm kết hợp"; TAB_VI.Boss = "Farm khác"
TAB_VI.Fruit = "Trái, Raid và Dungeon"; TAB_VI.SeaEvent = "Sự kiện biển"; TAB_VI.Race = "Nâng cấp tộc"; TAB_VI.Items = "Lấy và nâng cấp vật phẩm"
TAB_VI.Prehistoric = "Sự kiện núi lửa"; TAB_VI.PvP = "PVP"; TAB_VI.Webhook = "Tab Webhook"; TAB_VI.Setting = "Cài đặt"
local function tabName(section)
	if isVI() then return TAB_VI[section] or section end
	return TAB_VI["@EN"][section] or section
end
local applyLanguage -- gán sau khi tạo xong các tab
local langRefreshers = {} -- hàm cập nhật chữ cho các control tự dựng khi đổi ngôn ngữ

-- ===== Dòng điều khiển =====
local Hooks = {} -- hàm áp dụng ngay khi đổi cài đặt (gán ở cuối file)
local DISPLAY = { -- tên hiển thị khác với tên khoá cấu hình
	["Auto Farm Portal Sea 3"] = "Sử dụng cổng dịch chuyển",
	["Home Teleport Auto Set Spawn"] = "Home Teleport: tự đặt điểm nhà",
	["Auto Accept Quest Level"] = "Nhận nhiệm vụ Farm Level",
	["Start Farm"] = "Bắt đầu farm (Start Farm)", ["Quick Enable"] = "Bật nhanh các chức năng", ["Run Diagnostics"] = "Kiểm tra remote và vị trí NPC (ghi file)",
	["Mastery Health %"] = "% Máu hồi (Mastery Health %)",
	["Attack Speed"] = "Tốc độ đánh (Attack Speed)",
	["Fast Attack Delay"] = "Nghỉ giữa 2 nhịp đánh - Custom (giây)",
	["Skill Delay"] = "Nghỉ giữa 2 kỹ năng (giây, 0 = tự động)",
	["Start Farm Material"] = "Bắt đầu farm nguyên liệu",
	["Start Farm Mastery"] = "Bắt đầu farm thông thạo",
}
for k, v in pairs({
	-- Setting Farm
	["Use Skills + M1"] = "Dùng kỹ năng + M1 (Trái Ác Quỷ)", ["Attack M1 Fruits"] = "Đánh thêm bằng Trái Ác Quỷ",
	["Attack without animation"] = "Đánh không hoạt ảnh", ["Kill Aura Only Raid And Volcano"] = "Kill Aura chỉ ở núi lửa",
	["Time Delay Kill"] = "Thời gian chờ đánh (chỉnh số)", ["Auto Click"] = "Tự đánh M1",
	["Kill Aura With DragonStorm"] = "Kill Aura bằng Dragonstorm", ["Fast Kill Aura Dragon Storm (RISK)"] = "Kill Aura Dragonstorm nhanh (RỦI RO)",
	["Auto Turn On Buso"] = "Tự bật Buso", ["Auto Turn On Observation"] = "Tự bật Ken Haki", ["Auto Use Buso"] = "Tự dùng Buso", ["Auto Use Ken"] = "Tự dùng Ken",
	["Auto Turn On V3"] = "Tự bật V3", ["Auto Turn On V4"] = "Tự bật V4",
	["Auto Dodge Skill Mobs"] = "Tự né kỹ năng của quái", ["Tween Safe if have Items"] = "Bay đến chỗ an toàn khi có vật phẩm",
	["Use Portal"] = "Use Portal: dùng cổng dịch chuyển của game để rút ngắn quãng bay", ["Use Home Point"] = "Use Home Point: dùng nút về nhà mặc định của game để rút ngắn quãng bay", ["Reset Character"] = "Reset Character: reset nhân vật sang khu vực gần mục tiêu nhất", ["Cancel Fly Button"] = "Nút Hủy bay (chỉ hiện khi bay qua đảo)",
	["Allow Fast Teleport"] = "Dùng nút về nhà để di chuyển nhanh hơn",
	["Bring Mob Count"] = "Số quái cần gom (chỉnh số)", ["Bring Mob Distance"] = "Khoảng cách gom quái (stud)", ["Pull To Open Spot"] = "Kéo quái ra chỗ trống", ["Bring Mob"] = "Gom quái",
	["Natural Movement"] = "Di chuyển tự nhiên khi farm", ["Kill All Mobs"] = "Đánh hết quái (cả quái ngoài nhiệm vụ)", ["Kill Gathered Before Quest"] = "Đánh hết quái đã gom rồi mới nhận nhiệm vụ / đánh boss", ["Pull Only Free Mobs"] = "Chỉ kéo quái không bị kéo về nơi spawn", ["Rotate Quest NPCs"] = "Xoay vòng nhận nhiệm vụ ở các NPC (Bones / Katakuri / chim)",
	["Auto Farm 600 Mastery Melee"] = "Tự farm 600 thông thạo võ đã mua", ["Auto Farm 600 Mastery Sword"] = "Tự farm 600 thông thạo kiếm trong kho",
	-- Farm
	["Distance Farm Aura"] = "Khoảng cách farm Aura", ["Ignore Summon and Attack Katakuri"] = "Bỏ triệu hồi và đánh Katakuri",
	["Ignore Summon and Attack Tyrant of the sky"] = "Bỏ triệu hồi và đánh Tyrant of the Skies",
	["Break the Bottle and Summon Boss"] = "Phá Bình Triệu Hồi Boss",
	["Use Skull Guitar for Bottles"] = "Dùng Skull Guitar thay vì spam chiêu khi phá bình",
	["Accept Quest Once"] = "Làm xong nhiệm vụ mới nhận nhiệm vụ khác", ["Auto Quest"] = "Tự nhận nhiệm vụ [Katakuri/Bone/Tyrant]", ["Start Farm"] = "Bắt đầu farm",
	["Auto Secret Quest"] = "Tự làm nhiệm vụ bí mật", ["Auto Secret Quest Side"] = "Tự làm nhiệm vụ bí mật (lẻ)",
	["Auto Secret Quest Boss"] = "Tự làm nhiệm vụ bí mật (boss)", ["Auto Attack Secret Boss"] = "Tự động đánh boss bí mật",
	["Auto Eat Fruit To Do Quest"] = "Tự ăn Trái",
	-- Vật phẩm
	["Auto Trade Bone"] = "Tự đổi xương", ["Auto Buy Legendary Sword"] = "Tự mua kiếm huyền thoại", ["Auto Buy Haki Color"] = "Tự mua màu Haki",
	["Auto Get Rainbow Haki"] = "Tự lấy Rainbow Haki", ["Auto Soul Guitar"] = "Tự lấy Soul Guitar", ["Auto Yama"] = "Tự lấy Yama",
	["Auto Tushita"] = "Tự lấy Tushita", ["Auto CDK"] = "Tự lấy CDK", ["Auto TTK"] = "Tự lấy TTK", ["Auto Saber"] = "Tự lấy Saber",
	["Auto Craft Item Shark Anchor"] = "Tự chế tạo Shark Anchor",
	-- LocalPlayer
	["Language"] = "Language (rejoin to apply)", ["Event Fly To Island"] = "Tự bay ra đảo khi có thông báo",
}) do DISPLAY[k] = v end
-- Nguyên liệu theo từng sea (ghi theo trí nhớ về game, sai thì sửa ở đây). Không nhận ra sea thì hiện đủ hết.
local MATERIALS_BY_SEA = {
	[2753915549] = { "Magma Ore", "Fish Tail", "Scrap Metal", "Leather", "Angel Wings" }, -- Sea 1
	[4442272183] = { "Scrap Metal", "Leather", "Magma Ore", "Radioactive Material", "Mystic Droplet", "Vampire Fangs" }, -- Sea 2
	[7449423635] = { "Scrap Metal", "Leather", "Fish Tail", "Conjured Cocoa", "Dragon Scale", "Gunpowder", "Mini Tusk", "Demonic Wisp" }, -- Sea 3
}
local MATERIALS_ALL = { "Magma Ore", "Fish Tail", "Scrap Metal", "Leather", "Angel Wings", "Mystic Droplet", "Radioactive Material",
	"Vampire Fangs", "Demonic Wisp", "Conjured Cocoa", "Dragon Scale", "Gunpowder", "Mini Tusk" }
local OPTION_VI = { Off = "Tắt (không đánh boss)", ["Blox Fruit"] = "Trái (Blox Fruit)", Gun = "Súng (Gun)", Level = "Theo cấp (Level)", Katakuri = "Katakuri (Cake Land)", Bones = "Bones (Haunted Castle)", ["Tyrant of the Skies"] = "Tyrant of the Skies (Tiki)",
	["Level Farm"] = "Farm cấp độ", ["Farm Bones"] = "Farm xương", ["Farm Katakuri"] = "Farm Katakuri",
	["Farm Tyrant of the Skies"] = "Farm Tyrant of the Skies", ["Farm Dough King"] = "Farm Dough King", ["Farm Boss"] = "Farm boss đã chọn", ["Aura Farm"] = "Farm Aura" } -- chữ hiển thị tiếng Việt cho ô chọn vũ khí Mastery
local VN_TEXT = { -- bảng dịch tên tuỳ chọn (key cấu hình -> tiếng Việt)
	["Auto New World"] = "Tự qua Thế giới mới (Sea 2)",
	["Auto Third World"] = "Tự qua Thế giới thứ ba (Sea 3)",
	["Auto Factory"] = "Tự đánh Nhà máy (boss Core)",
	["Auto Buy Raid Fruit"] = "Tự mua trái Raid",
	["Auto Start Raid And Attack"] = "Tự bắt đầu Raid",
	["Kill Aura Raid And Prehistoric"] = "Kill Aura Raid / đảo Tiền Sử (quái ra là chết)",
	["ESP Boss"] = "ESP boss",
	["% Health Player"] = "% máu người chơi",
	["Account Buy Chip"] = "Tài khoản mua chip",
	["Account Pick Slot Raid"] = "Tài khoản chọn vị trí Raid",
	["Account Start Dungeon"] = "Tài khoản bắt đầu hầm ngục",
	["Aim Soru Body"] = "Ngắm vào người khi dùng Soru",
	["Aimbot Skill"] = "Ngắm kỹ năng",
	["Allow Attack Players"] = "Cho phép đánh người chơi",
	["Allow Fast Teleport"] = "Cho phép dịch chuyển nhanh",
	["Any"] = "Tất cả khu vực",
	["Attack By DragonStorm"] = "Đánh bằng Dragonstorm",
	["Attack By Soul Guitar"] = "Đánh bằng Soul Guitar",
	["Attack Darkbeard"] = "Đánh Darkbeard",
	["Attack Dough King"] = "Đánh Dough King",
	["Attack Law"] = "Đánh Law",
	["Attack M1 Fruits"] = "Đánh thường dùng trái",
	["Attack Multi Segments Leviathan"] = "Tấn công nhiều đoạn Leviathan",
	["Attack Enemies"] = "Tự đánh quái trong tầm (Attack Enemies)",
	["Attack without animation"] = "Đánh không animation",
	["Attack Rip Indra"] = "Đánh Rip Indra",
	["Attack Soul Reaper"] = "Đánh Soul Reaper",
	["Auto Accept Boss Quest"] = "Tự nhận nhiệm vụ boss",
	["Auto Accept Quest Fishing"] = "Tự nhận nhiệm vụ câu cá",
	["Auto Accept Quest Level"] = "Tự nhận nhiệm vụ cấp độ",
	["Auto Active Race With Host"] = "Tự kích hoạt chủng tộc cùng chủ phòng",
	["Auto Aimbot"] = "Tự ngắm",
	["Auto Aimbot Gun"] = "Tự ngắm bằng súng",
	["Auto Attack All Mob and Boss"] = "Tự đánh toàn bộ quái và boss",
	["Auto Attack Dungeon"] = "Tự đánh boss hầm ngục",
	["Auto Attack Leviathan"] = "Tự đánh Leviathan",
	["Auto Awake Fruit"] = "Tự thức tỉnh trái",
	["Auto Awakened Bosses"] = "Tự đánh boss thức tỉnh",
	["Auto Bartilo Quest"] = "Tự làm nhiệm vụ Bartilo",
	["Auto Buy Bait"] = "Tự mua mồi",
	["Auto Buy Chip and Attack Law"] = "Tự mua chip và đánh Law",
	["Auto Buy Gear"] = "Tự mua Gear",
	["Auto Buy Gear Draco"] = "Tự mua Gear Draco",
	["Auto Buy Haki Color"] = "Tự mua màu Haki",
	["Auto Change Haki Color"] = "Tự đổi màu Haki", ["Haki Color Interval"] = "Giây giữa 2 lần đổi màu Haki",
	["Auto Buy Legendary Sword"] = "Tự mua kiếm huyền thoại",
	["Auto Buy Boat Beast Hunter"] = "Tự mua thuyền Beast Hunter",
	["Auto Buy Selected Boat"] = "Tự mua thuyền đã chọn",
	["Auto Buy Spy"] = "Tự mua Spy",
	["Auto CDK"] = "Tự lấy CDK",
	["Auto Castle Raid"] = "Tự đánh Castle Raid",
	["Auto Change Dragonstorm When Kill Boat"] = "Tự đổi Dragonstorm khi hạ thuyền",
	["Auto Change Dragonstorm With Skull Guitar"] = "Tự đổi Dragonstorm sang Skull Guitar",
	["Auto Chest"] = "Tự nhặt rương",
	["Auto Chest Hop"] = "Nhặt rương và đổi server",
	["Auto Choose Gear Draco"] = "Tự chọn Gear Draco",
	["Auto Choose Gears"] = "Tự chọn Gear",
	["Auto Citizen Quest"] = "Tự làm nhiệm vụ Citizen",
	["Auto Collect Azure Ember"] = "Tự nhặt Azure Ember",
	["Auto Collect Berry"] = "Tự nhặt Berry",
	["Auto Collect Soul Ember"] = "Tự nhặt Soul Ember",
	["Auto Complete Angler Quest"] = "Tự hoàn thành nhiệm vụ Angler",
	["Auto Craft Item Shark Anchor"] = "Tự chế Shark Anchor",
	["Auto Craft Potions"] = "Tự chế thuốc",
	["Auto Craft Rings"] = "Tự chế nhẫn",
	["Auto Craft Rod"] = "Tự chế cần câu",
	["Auto Crafting Volcanic Magnet"] = "Tự chế Volcanic Magnet",
	["Auto Dark Blade V2"] = "Tự lấy Dark Blade V2",
	["Auto Dark Blade V3"] = "Tự lấy Dark Blade V3",
	["Auto Death Step"] = "Tự lấy Death Step",
	["Auto Deliver Leviathan Heart"] = "Tự giao tim Leviathan",
	["Auto Destroy IDK"] = "Tự phá IDK",
	["Auto Dodge Skill Mobs"] = "Tự né kỹ năng quái",
	["Auto Dodge Skill Seabeast"] = "Tự né kỹ năng Sea Beast",
	["Auto Dodge Skill Terrorshark"] = "Tự né kỹ năng Terror Shark",
	["Dodge Only Skill Kameha and Waterbeam"] = "Chỉ né chiêu Kameha và Water Beam",
	["Auto Dragon Talon"] = "Tự lấy Dragon Talon",
	["Auto Dressrosa Quest"] = "Tự làm nhiệm vụ Dressrosa",
	["Auto Eat Fruit To Do Quest"] = "Tự ăn trái để làm nhiệm vụ",
	["Auto Electric Claw"] = "Tự lấy Electric Claw",
	["Auto Enter Sea Event"] = "Tự vào sự kiện biển",
	["M1 Click"] = "(Đã bỏ) click màn hình - M1 không còn chạm màn hình",
	["Auto Click"] = "Tự động click khi cầm vũ khí",
	["M1 Continuous"] = "M1 đánh liên tục (mỗi khung hình khi có quái)",
	["M1 No Click"] = "M1: tự đánh khi cầm vũ khí (không chạm màn hình)",
	["Auto Equip Selected Weapon"] = "Tự cầm vũ khí đã chọn",
	["Keep Weapon Equipped"] = "Hết quái vẫn cầm vũ khí",
	["Auto Event Prehistoric Island"] = "Tự làm sự kiện đảo tiền sử",
	["Auto Farm Ken"] = "Tự farm Ken",
	["Auto Farm Law Boss"] = "Tự farm boss Law",
	["Auto Find Fruit"] = "Tự tìm trái",
	["Auto Find Kitsune Island"] = "Tự tìm đảo Kitsune",
	["Auto Find Leviathan"] = "Tự tìm Leviathan",
	["Auto Find Leviathan Gate"] = "Tự tìm cổng Leviathan",
	["Auto Find Mirage"] = "Tự tìm đảo ảo ảnh",
	["Auto Find Prehistoric Island"] = "Tự tìm đảo tiền sử",
	["Auto Finish Train Draco Quest"] = "Tự hoàn thành nhiệm vụ huấn luyện Draco",
	["Auto Finish Train Quest"] = "Tự hoàn thành nhiệm vụ huấn luyện",
	["Auto Fire Shoot Heart Leviathan"] = "Tự bắn trái tim Leviathan",
	["Auto Fish Slap Minigame"] = "Tự chơi minigame Slap khi câu",
	["Auto Fishing"] = "Tự câu cá",
	["Auto Get Cyborg"] = "Tự lấy chủng tộc Cyborg",
	["Auto Get Cyborg Hop Collect Chest"] = "Lấy Cyborg: đổi server nhặt rương",
	["Auto Get Fully Cyborg"] = "Tự lấy Cyborg đầy đủ",
	["Auto Get Ghoul"] = "Tự lấy chủng tộc Ghoul",
	["Auto Get Rainbow Haki"] = "Tự lấy Rainbow Haki",
	["Auto Godhuman"] = "Tự lấy Godhuman",
	["Auto Ignite Hydra Torches"] = "Tự đốt đuốc Hydra",
	["Auto Join Dungeon"] = "Tự vào hầm ngục",
	["Auto Ken V2 Quest"] = "Tự làm nhiệm vụ Ken V2",
	["Auto Kill Player V4"] = "Tự hạ người chơi V4",
	["Auto Kitsune Statue"] = "Tự làm tượng Kitsune",
	["Auto Load Script"] = "Tự chạy lại script khi đổi server",
	["Auto Travel Sea by Level"] = "Tự qua Sea theo cấp độ",
	["Auto Midnight Blade"] = "Tự lấy Midnight Blade",
	["Auto Multi Raid"] = "Tự Raid nhiều lần",
	["Auto Open Leviathan Gate"] = "Tự mở cổng Leviathan",
	["Auto Pick Card Dungeon"] = "Tự chọn thẻ hầm ngục",
	["Auto Pirate Raid"] = "Tự đánh Pirate Raid",
	["Auto Pull Lever"] = "Tự kéo cần gạt",
	["Auto Quest (Katakuri/Bone/Tyrant)"] = "Tự làm nhiệm vụ (Katakuri/Bone/Tyrant)",
	["Auto Quest Dojo Trainer"] = "Tự làm nhiệm vụ huấn luyện Dojo",
	["Auto Quest Dragon Hunter"] = "Tự làm nhiệm vụ Dragon Hunter",
	["Auto Quest [Katakuri/Bone/Tyrant]"] = "Tự làm nhiệm vụ Katakuri xương Tyrant",
	["Auto Raid"] = "Tự làm Raid",
	["Auto Random Bone"] = "Tự quay xương",
	["Auto Random Rings"] = "Tự quay nhẫn",
	["Auto Reconnect Dungeon"] = "Tự kết nối lại hầm ngục",
	["Auto Relic Event"] = "Tự làm sự kiện Relic",
	["Auto Rengoku"] = "Tự lấy Rengoku",
	["Auto Repair Ur Ship"] = "Tự sửa thuyền",
	["Auto Reset Character"] = "Tự reset nhân vật",
	["Auto SGT"] = "Tự lấy SGT",
	["Auto Saber"] = "Tự lấy Saber",
	["Auto Sea Event"] = "Tự làm sự kiện biển",
	["Auto Sea Event With Friend"] = "Tự làm sự kiện biển cùng bạn",
	["Auto Secret Quest"] = "Tự làm nhiệm vụ bí ẩn",
	["Auto Secret Quest Boss"] = "Tự làm nhiệm vụ bí ẩn boss",
	["Auto Secret Quest Side"] = "Tự làm nhiệm vụ bí ẩn phụ",
	["Auto Select Buff"] = "Tự chọn buff",
	["Auto Sell Fishing"] = "Tự bán cá",
	["Auto Sharkman Karate"] = "Tự lấy Sharkman Karate",
	["Auto Sharkman Master"] = "Tự làm nhiệm vụ Sharkman Master",
	["Auto Slap Battle"] = "Tự chơi Slap Battle",
	["Auto Soul Guitar"] = "Tự lấy Soul Guitar",
	["Auto Spawn Kitsune Island"] = "Tự gọi đảo Kitsune",
	["Auto Start Leviathan"] = "Tự bắt đầu Leviathan",
	["Auto Start Raid"] = "Tự bắt đầu Raid",
	["Auto Stats"] = "Tự cộng chỉ số",
	["Auto Store Fruit"] = "Tự cất trái",
	["Auto Summon Rip Indra"] = "Tự triệu hồi Rip Indra",
	["Auto Summon Soul Ember"] = "Tự triệu hồi Soul Ember",
	["Auto Superhuman"] = "Tự lấy Superhuman",
	["Auto TP Dungeon Hub"] = "Tự teleport về sảnh hầm ngục",
	["Auto TTK"] = "Tự lấy TTK",
	["Auto Teleport To Door"] = "Tự dịch chuyển tới cửa",
	["Auto Touch Pad Haki"] = "Tự chạm bục Haki",
	["Auto Trade Azure Ember"] = "Tự đổi Azure Ember",
	["Auto Trade Bone"] = "Tự đổi xương",
	["Auto Trade Spy"] = "Tự đổi với Spy",
	["Auto Translate"] = "Tự động dịch",
	["Auto Trial"] = "Tự làm Trial",
	["Auto Trial Draco"] = "Tự làm Trial Draco",
	["Auto Turn On Buso"] = "Tự bật Buso",
	["Auto Turn On Observation"] = "Tự bật Observation (Ken)",
	["Auto Use Buso"] = "Tự dùng Buso", ["Auto Use Ken"] = "Tự dùng Ken",
	["Auto Turn On PvP"] = "Tự bật PvP",
	["Auto Turn On V3"] = "Tự bật V3",
	["Auto Turn On V3 Near Door"] = "Tự bật V3 gần cửa",
	["Auto Turn On V4"] = "Tự bật V4",
	["Auto Tushita"] = "Tự lấy Tushita",
	["Auto Tween Speed"] = "Tự chỉnh tốc độ bay",
	["Auto Tween To Event Fishing Spot"] = "Tự bay tới điểm câu cá sự kiện",
	["Auto UP Observation V2"] = "Tự nâng Observation V2",
	["Auto Unstore Fruit"] = "Tự lấy trái ra khỏi kho",
	["Auto Upgrade Gun Inventory"] = "Tự nâng cấp súng trong kho",
	["Auto Upgrade Race V2-V3"] = "Tự nâng chủng tộc V2-V3",
	["Auto Upgrade Race V2-V3 Draco"] = "Tự nâng Draco V2-V3",
	["Auto Upgrade Sword Inventory"] = "Tự nâng cấp kiếm trong kho",
	["Auto Use Potions"] = "Tự dùng thuốc",
	["Auto Use Rod Skill"] = "Tự dùng kỹ năng cần câu",
	["Auto Yama"] = "Tự lấy Yama",
	["Auto Yoru Mini"] = "Tự lấy Yoru mini",
	["Auto Yoru Mini (Hop Server)"] = "Tự lấy Yoru mini (đổi server)",
	["Auto Zou Quest"] = "Tự làm nhiệm vụ Zou",
	["Auto rejoin Disconnect"] = "Tự vào lại khi bị ngắt kết nối",
	["Awakened Boss Hop"] = "Đổi server tìm boss thức tỉnh",
	["Awakened Boss Mode"] = "Chế độ boss thức tỉnh",
	["Black Screen"] = "Màn hình đen",
	["Blox Fruit"] = "Trái ác quỷ",
	["Boat Repair Health"] = "Máu thuyền để sửa",
	["Boat Repair No Sea Event"] = "Sửa thuyền khi không có sự kiện biển",
	["Hide Rain"] = "Ẩn mưa",
	["Anti AFK"] = "Chống AFK",
	["Boost Fps"] = "Tăng FPS",
	["Bring Mob"] = "Gom quái",
	["Bring Mob Count"] = "Số quái gom", ["Bring Mob Distance"] = "Khoảng cách gom quái", ["Pull To Open Spot"] = "Kéo quái ra chỗ trống",
	["Buy Blox Fruit Sniper Shop"] = "Mua trái ở shop Sniper",
	["Change JumpPower"] = "Đổi sức nhảy",
	["Change Size Reel"] = "Đổi kích thước thanh cuộn",
	["Change Speed Boat"] = "Đổi tốc độ thuyền",
	["Change WalkSpeed"] = "Đổi tốc độ chạy",
	["Chest Fly Speed"] = "Tốc độ bay tới rương (mặc định 200)",
	["Clear Map"] = "Ẩn đá trên map",
	["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"] = "Nhặt rương khi server có God's Chalice hoặc Fist of Darkness",
	["Craft All Haki Skins"] = "Chế tất cả skin Haki",
	["Damage Aura"] = "Sát thương xung quanh",
	["Defense"] = "Phòng thủ",
	["Destroy Rocks"] = "Phá đá",
	["Distance Farm Aura"] = "Khoảng cách farm aura",
	["Distance Teleport Y"] = "Khoảng cách dịch chuyển Y",
	["Distance X"] = "Khoảng cách X",
	["Distance Y"] = "Khoảng cách Y",
	["Distance Z"] = "Khoảng cách Z",
	["Dodge Cooldown"] = "Hồi chiêu né",
	["Dodge Distance"] = "Khoảng cách né",
	["Dodge No CD"] = "Né không hồi chiêu",
	["Dodge Range"] = "Tầm né",
	["Dojo Continuous Sailing"] = "Dojo: đi thuyền liên tục",
	["Double Attack"] = "Đánh đôi",
	["Double Damage (Blox Fruit)"] = "Gây đôi sát thương với trái",
	["Draco Train Mode"] = "Chế độ luyện Draco",
	["Draco V3 Terror Skill"] = "Kỹ năng Terror Draco V3",
	["Draco V3 Terror Weapon"] = "Vũ khí Terror Draco V3",
	["Dragon"] = "Rồng",
	["Drive Boat To Hydra"] = "Lái thuyền tới Hydra",
	["Drop Fruit When Inv Full"] = "Thả trái khi kho đầy",
	["ESP Berry"] = "ESP quả Berry",
	["ESP Chest"] = "ESP rương",
	["ESP Fruit"] = "ESP trái ác quỷ",
	["ESP Gear"] = "ESP bánh răng (Gear)",
	["ESP Island"] = "ESP đảo",
	["ESP Monster"] = "ESP quái",
	["ESP Player"] = "ESP người chơi",
	["ESP Sea"] = "ESP biển",
	["Eat Fruit Name"] = "Tên trái cần ăn",
	["Escape Dungeon Skills"] = "Thoát kỹ năng hầm ngục",
	["Escape Rough Sea"] = "Thoát biển gió",
	["Escape Sea Beast"] = "Thoát Sea Beast",
	["Escape Terror Shark"] = "Thoát Terror Shark",
	["Escape Tyrant Skills"] = "Thoát kỹ năng Tyrant",
	["Event Notifications"] = "Thông báo sự kiện",
	["Farm At One Spot"] = "Farm đứng một chỗ",
	["Farm Multi Spots"] = "Farm nhiều bãi quái (Bones / Katakuri / Chim)",
	["Farm Elite Indra"] = "Đánh Elite Indra",
	["Farm Level Quest Fly"] = "Bay khi farm theo cấp độ và nhiệm vụ",
	["Farm Observation Hop Delay"] = "Thời gian chờ đổi server khi farm Observation",
	["Farm Observation [ Hop Server ]"] = "Farm Observation [Đổi server]",
	["Farm Repeatedly"] = "Farm liên tục",
	["Fast Attack"] = "Fast Attack",
	["Fast Kill Aura Dragon Storm (RISK)"] = "Hạ quái cực nhanh bằng Dragonstorm RISK",
	["FastTween (risk)"] = "Bay nhanh (RISK)",
	["FastTween Speed"] = "Tốc độ bay (mặc định 200)",
	["FastTweenBoat (risk)"] = "Thuyền bay nhanh (RISK)",
	["FastTweenBoat Speed"] = "Tốc độ thuyền bay nhanh",
	["Find Chest Farm Darkbeard"] = "Tìm rương để farm Darkbeard",
	["Fix Lag"] = "Giảm lag",
	["Fly"] = "Bay",
	["Fly Boat"] = "Thuyền bay",
	["Fly Height"] = "Độ cao bay",
	["Fruit"] = "Trái ác quỷ",
	["Fruit Max Distance"] = "Khoảng cách tối đa tới trái",
	["Fruit Price"] = "Giá trái",
	["Fruit Webhook URL"] = "Link Webhook trái",
	["Full Bright"] = "Sáng toàn bản đồ",
	["No Fog"] = "Không có sương mù (No Fog)",
	["Fully Event Prehistoric Island"] = "Làm đủ sự kiện đảo tiền sử",
	["Fully Trial Draco"] = "Làm đủ Trial Draco",
	["Get Fruit In Inventory Low Beli"] = "Lấy trái trong kho khi ít Beli",
	["Gun"] = "Súng",
	["Health %"] = "Ngưỡng phần trăm máu",
	["Hold C"] = "Giữ phím C",
	["Hold V"] = "Giữ phím V",
	["Hold X"] = "Giữ phím X",
	["Hold Z"] = "Giữ phím Z",
	["Holding Skill"] = "Đang giữ kỹ năng",
	["Hop Farm Elite Indra"] = "Đổi server farm Elite Indra",
	["Hop Farm Soul Reaper"] = "Đổi server farm Soul Reaper",
	["Hop Find Berry"] = "Đổi server tìm Berry",
	["Hop Find Darkbeard"] = "Đổi server tìm Darkbeard",
	["Hop Find Dough King"] = "Đổi server tìm Dough King",
	["Hop Find Katakuri"] = "Đổi server tìm Katakuri",
	["Hop Find Less Eyes for Tyrant"] = "Tìm server Tyrant có ít mắt hơn",
	["Hop Find Pirate Raid"] = "Đổi server tìm Pirate Raid",
	["Hop Server Find Boss"] = "Đổi server tìm boss",
	["Hop Server Get Ghoul"] = "Đổi server lấy Ghoul",
	["Hop Server Kitsune Island"] = "Đổi server tìm đảo Kitsune",
	["Hop Server Region"] = "Vùng server",
	["Hop Server When No Mob"] = "Đổi server khi hết quái",
	["Hop Server [ Haki color or Legendary Sword]"] = "Đổi server [màu Haki hoặc kiếm huyền thoại]",
	["Hop Server [Trial Or Pull Lever]"] = "Đổi server [Trial hoặc kéo cần gạt]",
	["Hop Sever Raid"] = "Đổi server để Raid",
	["Ignore Craft Volcanic Magnet"] = "Bỏ qua chế Volcanic Magnet",
	["Ignore Craft Volcanic Magnet Draco"] = "Bỏ qua chế Volcanic Magnet (Draco)",
	["Ignore Ship Raid Sea 2"] = "Bỏ qua Ship Raid Sea 2",
	["Ignore Summon and Attack Katakuri"] = "Bỏ qua triệu hồi và đánh Katakuri",
	["Ignore Summon and Attack Tyrant of the sky"] = "Bỏ qua triệu hồi và đánh Tyrant of the Skies",
	["Inf Geppo"] = "Geppo vô hạn",
	["Inf Soru"] = "Soru vô hạn",
	["Input JumpPower"] = "Sức nhảy",
	["Input WalkSpeed"] = "Tốc độ chạy",
	["Instant Collect Fruit (RISK)"] = "Nhặt trái tức thì (RISK)",
	["Instant Kill Boss Dungeon (RISK)"] = "Hạ boss hầm ngục tức thì RISK",
	["Instant Kill Relic Golem"] = "Hạ Relic Golem tức thì",
	["Instant Teleport To Hub After Result"] = "Teleport tức thì về sảnh sau khi xong",
	["InstantKill Island 4-5 Raid"] = "Hạ tức thì đảo 4-5 Raid",
	["Interface Theme"] = "Giao diện",
	["Item Notifications"] = "Thông báo vật phẩm",
	["Job Id"] = "Job ID server",
	["Just Use Skill when Player Active Ken"] = "Chỉ dùng kỹ năng khi đối thủ bật Ken",
	["Kill All Boss"] = "Hạ tất cả boss",
	["Kill At"] = "Hạ ở khoảng cách",
	["Kill Aura Only Raid And Volcano"] = "Chỉ dùng kill aura ở raid và núi lửa",
	["Kill Aura With DragonStorm"] = "Hạ quái bằng Dragonstorm",
	["Kill Boss"] = "Hạ boss",
	["Kill Selected Boss"] = "Hạ boss đã chọn",
	["Kill players When complete Trial"] = "Hạ người chơi khi xong Trial",
	["Language"] = "Ngôn ngữ",
	["Left"] = "Bên trái",
	["Levi Find Direction"] = "Hướng tìm Leviathan",
	["Leviathan Fly Height"] = "Độ cao bay ở Leviathan",
	["Leviathan Heart Destination"] = "Đích giao tim Leviathan",
	["Logo Draggable"] = "Cho phép kéo logo",
	["Logo Glow"] = "Logo phát sáng",
	["Logo Position"] = "Vị trí logo",
	["Logo Size"] = "Kích thước logo",
	["Logo Spin"] = "Logo xoay",
	["Max Missing Tyrant Eyes"] = "Số mắt Tyrant còn thiếu tối đa",
	["Melee"] = "Cận chiến",
	["Menu Keybind"] = "Phím mở menu",
	["Menu Offset X"] = "Lệch menu theo X",
	["Menu Offset Y"] = "Lệch menu theo Y",
	["Menu Position"] = "Vị trí menu",
	["Menu Scale"] = "Tỉ lệ menu (%)",
	["Menu Size"] = "Kích cỡ menu",
	["Min Player Join Dungeon"] = "Số người chơi tối thiểu để vào hầm ngục",
	["Mirage Fly Height"] = "Độ cao bay ở đảo ảo ảnh",
	["Mob Aura"] = "Đánh quái xung quanh",
	["Multi Find Leviathan"] = "Tìm Leviathan nhiều lần",
	["Multi Trial"] = "Trial nhiều lần",
	["No Fishing Animations"] = "Tắt animation câu cá",
	["No Frog"] = "Không ếch",
	["Noclip"] = "Xuyên tường",
	["Noti Profile"] = "Thông báo hồ sơ",
	["Omega"] = "Omega",
	["Only Farm Ship Brigade"] = "Chỉ farm Ship Brigade",
	["Party Dungeon Enabled"] = "Bật party dungeon",
	["Party Dungeon Host"] = "Chủ party dungeon",
	["Party Dungeon Members"] = "Thành viên party dungeon",
	["Ping Discord"] = "Tag Discord",
	["Protect Boat"] = "Bảo vệ thuyền",
	["Protect Height"] = "Độ cao bảo vệ",
	["Raid Chip"] = "Chip Raid",
	["Random Devil Fruit"] = "Quay trái ngẫu nhiên",
	["Random Hop No Web"] = "Đổi server ngẫu nhiên không qua web",
	["Remove Notifications"] = "Tắt thông báo của game",
	["Reset Character Buy Boat"] = "Reset nhân vật để mua thuyền",
	["Right"] = "Bên phải",
	["Script File"] = "Tên file script",
	["Script URL"] = "Link script (URL)",
	["Sea Event Fly Height"] = "Độ cao bay ở sự kiện biển",
	["Sea Level Distance"] = "Khoảng cách theo cấp biển",
	["Select Boat"] = "Chọn thuyền",
	["Select Boss"] = "Boss (đánh + triệu hồi)",
	["Summon Boss Now"] = "Triệu hồi boss (bấm 1 lần)",
	["Reaccept Quest After Done"] = "Xong nhiệm vụ bay về NPC nhận lại",
	["Select Fishing Rod to Craft"] = "Chọn cần câu để chế",
	["Select Gear V4"] = "Chọn Gear V4",
	["Select Mastery Weapon"] = "Chọn vũ khí thông thạo",
	["Mastery Farm Spot"] = "Nơi farm thông thạo",
	["Select Material"] = "Chọn nguyên liệu",
	["Select Method Farm"] = "Chọn kiểu Farm",
	["Select Sea Events"] = "Chọn sự kiện biển",
	["Select Weapons Use Skill"] = "Chọn vũ khí dùng kỹ năng",
	["Select Zone"] = "Chọn vùng biển",
	["Select Skills Blox Fruit"] = "Chọn kỹ năng trái ác quỷ",
	["Select Skills Gun"] = "Chọn kỹ năng súng",
	["Select Skills Melee"] = "Chọn kỹ năng cận chiến",
	["Select Skills Sword"] = "Chọn kỹ năng kiếm",
	["Select Stats"] = "Chọn chỉ số",
	["Select Weapon"] = "Chọn vũ khí",
	["Spam Join"] = "Spam tham gia hầm ngục",
	["Speed Boat Auto Drive"] = "Tốc độ thuyền tự lái",
	["Stack Train With Trial Race"] = "Vừa luyện vừa làm Trial chủng tộc",
	["Start Craft Haki Skin"] = "Bắt đầu chế skin Haki",
	["Stat Melee"] = "Cộng chỉ số cận chiến",
	["Summon Darkbeard"] = "Triệu hồi Darkbeard",
	["Summon Dough King"] = "Triệu hồi Dough King",
	["Summon Law"] = "Triệu hồi Law",
	["Summon Selected Boss"] = "Triệu hồi boss đã chọn",
	["Summon Soul Reaper"] = "Triệu hồi Soul Reaper",
	["Sword"] = "Kiếm",
	["Teleport Boat Other CFrame if Rough Sea"] = "Dịch chuyển thuyền sang chỗ khác khi biển động",
	["Teleport Acient Clock"] = "Dịch chuyển tới Ancient Clock (đồng hồ cổ đại)",
	["Teleport Frozen Dimension"] = "Dịch chuyển tới Frozen Dimension",
	["Teleport Player"] = "Dịch chuyển tới người chơi",
	["Teleport To Blue Gear"] = "Bay tới Gear (Blue Gear)", ["Look At Moon"] = "Nhìn trăng", ["Turn On Race"] = "Bật tộc",
	["Teleport To Fruit"] = "Bay tới trái",
	["Teleport To Fruit Natural Only"] = "Chỉ bay tới trái tự nhiên",
	["Teleport To Fruit [ Hop Server ]"] = "Bay tới trái [Đổi server]",
	["Teleport To Kitsune Island"] = "Dịch chuyển tới đảo Kitsune",
	["Teleport To Mirage"] = "Dịch chuyển tới đảo ảo ảnh",
	["Teleport Y"] = "Dịch chuyển theo trục Y",
	["Tiki"] = "Tiki",
	["Time Delay Kill"] = "Thời gian chờ hạ quái",
	["Time Hop Server"] = "Thời gian đổi server",
	["Auto Elite Hunter"] = "Elite Hunter",
	["Hop Server Elite Hunter"] = "Đổi server săn Elite (5 giây)",
	["Tween Boat To Frozen Dimension"] = "Bay thuyền tới Frozen Dimension",
	["Tween Safe if have Items"] = "Bay an toàn khi đang có vật phẩm",
	["Tween Until Have Sea Event"] = "Tween cho tới khi có sự kiện biển",
	["Use Cannon to Break Vases"] = "Dùng pháo phá bình",
	["Use Click M1 Fruit For Sea Event"] = "Dùng click M1 với trái cho sự kiện biển",
	["Use Click M1 Fruit Leviathan"] = "Dùng click M1 với trái cho Leviathan",
	["Use Click M1 Skull Guitar For Sea Event"] = "Dùng click M1 với Skull Guitar cho sự kiện biển",
	["Use Click M1 Skull Guitar Leviathan"] = "Dùng click M1 Skull Guitar với Leviathan",
	["Use DragonStorm Leviathan"] = "Dùng Dragonstorm với Leviathan",
	["Use Dragonstorm For Sea Event"] = "Dùng Dragonstorm cho sự kiện biển",
	["Use Home Point"] = "Use Home Point: dùng nút về nhà mặc định của game để rút ngắn quãng bay", ["Reset Character"] = "Reset Character: reset nhân vật sang khu vực gần mục tiêu nhất", ["Cancel Fly Button"] = "Nút Hủy bay (chỉ hiện khi bay qua đảo)",
	["Use Method Teleport"] = "Dùng cách dịch chuyển đã chọn",
	["Use Portal"] = "Use Portal: dùng cổng dịch chuyển của game để rút ngắn quãng bay",
	["Use Skill when Kill Player"] = "Dùng kỹ năng khi hạ người chơi",
	["Use Skills + M1"] = "Dùng kỹ năng và đánh thường",
	["Use skill fast dont hold"] = "Dùng kỹ năng nhanh không giữ",
	["Value Collect Chest to Hop"] = "Số rương cần nhặt để đổi server",
	["Value Damage Multi Segments"] = "Sát thương mỗi đoạn",
	["Use Your Boat Beast Hunter"] = "Dùng thuyền Beast Hunter của bạn",
	["Value Speed Boat"] = "Tốc độ thuyền",
	["Value Speed Fly Boat"] = "Tốc độ thuyền bay",
	["Values Azure Ember"] = "Số lượng Azure Ember",
	["Viking"] = "Viking",
	["Walk On Water"] = "Đi trên nước",
	["Webhook Destroy IDK"] = "Webhook khi phá IDK",
	["Webhook Find Fruit"] = "Webhook khi tìm thấy trái",
	["Webhook Find Leviathan"] = "Webhook khi tìm thấy Leviathan",
	["Webhook Find Mirage"] = "Webhook khi tìm thấy đảo ảo ảnh",
	["Webhook Find Prehistoric Island"] = "Webhook khi tìm thấy đảo tiền sử",
	["Webhook Fishing Catch"] = "Webhook khi câu được cá",
	["Webhook Random Fruit"] = "Webhook khi quay trái",
	["Webhook Store Fruit"] = "Webhook khi cất trái",
	["White Screen"] = "Màn hình trắng",
	["Will Back When over 10km"] = "Quay lại khi đi quá 10km",
}
local function trimKey(s) return (tostring(s):gsub("^%s+", ""):gsub("%s+$", "")) end
-- Tên hiển thị của 1 tuỳ chọn theo ngôn ngữ đang chọn (VI: DISPLAY > VN_TEXT > tên gốc; EN: tên gốc)
local function rowName(key)
	if isVI() then return DISPLAY[key] or VN_TEXT[key] or VN_TEXT[trimKey(key)] or key end
	return trimKey(key)
end
-- Khớp tên quái / boss: đúng tên, hoặc tên + hậu tố "[Lv. x]" / số (tránh "Swan" khớp nhầm "Swan Pirate", "Gorilla" khớp "Gorilla King")
local function bossNameIs(name, n)
	if name == n then return true end
	name, n = name:lower(), n:lower()
	if name:sub(1, #n) ~= n then return false end
	local rest = name:sub(#n + 1)
	return rest:match("^%s*$") ~= nil or rest:match("^%s*[%d%[%(]") ~= nil
end
local function TranslateText(text)
	return VN_TEXT[text] or VN_TEXT[trimKey(text)] or text
end
local OPTIONS = {
	["Select Method Farm"] = { "Farm Katakuri", "Level Farm", "Farm Bones", "Farm Tyrant of the Skies", "Aura Farm" },
	["Select Material"] = MATERIALS_BY_SEA[ENV.HalloweenPid()] or MATERIALS_ALL, -- chỉ liệt kê nguyên liệu có ở sea đang đứng
	["Select Mastery Weapon"] = { "Blox Fruit", "Gun" },
	["Mastery Farm Spot"] = { "Level", "Katakuri", "Bones", "Tyrant of the Skies" },
	["Raid Chip"] = { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" },
	-- BẢN 20: danh sách chip Raid chỉ gồm trái đang có (kho / túi đồ). Chưa đọc được kho thì hiện đủ để khỏi mất lựa chọn.
	["Select Monster"] = ({ [2753915549] = { "Auto (by level)", "Bandit", "Monkey", "Gorilla", "Pirate", "Brute", "Desert Bandit", "Desert Officer", "Snow Bandit", "Snowman", "Chief Petty Officer", "Sky Bandit", "Dark Master", "Prisoner", "Dangerous Prisoner", "Toga Warrior", "Gladiator", "Military Soldier", "Military Spy", "Fishman Warrior", "Fishman Commando", "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Galley Pirate", "Galley Captain" }, [4442272183] = { "Auto (by level)", "Raider", "Mercenary", "Swan Pirate", "Factory Staff", "Marine Lieutenant", "Marine Captain", "Zombie", "Vampire", "Snow Trooper", "Winter Warrior", "Lab Subordinate", "Horned Warrior", "Magma Ninja", "Lava Pirate", "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Arctic Warrior", "Snow Lurker", "Sea Soldier", "Water Fighter" }, [7449423635] = { "Auto (by level)", "Pirate Millionaire", "Pistol Billionaire", "Dragon Crew Warrior", "Dragon Crew Archer", "Female Islander", "Giant Islander", "Marine Commodore", "Marine Rear Admiral", "Fishman Raider", "Fishman Captain", "Forest Pirate", "Mythological Pirate", "Jungle Pirate", "Musketeer Pirate", "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy", "Peanut Scout", "Peanut President", "Ice Cream Chef", "Ice Cream Commander", "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker", "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel", "Candy Pirate", "Snow Demon", "Isle Outlaw", "Island Boy", "Sun-kissed Warrior", "Isle Champion", "Serpent Hunter", "Skull Slayer" } })[game.PlaceId] or { "Auto (by level)" },
	["Select Fruit Buy"] = { "Any", "Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Ice", "Sand", "Dark", "Eagle", "Diamond", "Light", "Rubber", "Ghost", "Magma", "Quake", "Buddha", "Love", "Creation", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blizzard", "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Kitsune", "Yeti" },
	["Attack Speed"] = { "Custom", "Slow", "Normal", "Fast", "Max", "Turbo" },
	["Menu Position"] = { "Center", "Top Left", "Top", "Top Right", "Bottom Left", "Bottom", "Bottom Right" },
	["Logo Position"] = { "Left", "Right", "Top", "Bottom" },
	["Select Weapon"] = { "Melee", "Blox Fruit", "Sword", "Gun" },
	["Select Zone"] = { "1", "2", "3", "4", "5", "6" },
	["Select Sea Events"] = { "Ship Brigade", "Ship Brigade + Sea Beast" },
	["Select Weapons Use Skill"] = { "Farm Weapon", "Melee", "Blox Fruit", "Sword", "Gun" },
	["Select Boss"] = { "Off", "Cake Prince", "Dough King", "Tyrant of the Skies" }, -- chỉ boss triệu hồi / xuất hiện theo farm (CakePrinceSpawner, Tyrant...)
	["Boss ESP List"] = { "Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral",
		"Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert", "Greybeard", "Diamond", "Jeremy", "Fajita", "Don Swan",
		"Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper", "Stone", "Island Empress",
		"Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Cake Prince", "Dough King", "Rip Indra", "Soul Reaper",
		"Deandre", "Diablo", "Urban", "Tyrant of the Skies" },
	["Awakened Boss Mode"] = { "Farm Repeatedly", "Farm Once" },
	["Select Boat"] = { "Dinghy", "Sloop", "Beast Hunter", "Guardian" }, -- chỉ thuyền mua được; tàu Brigade là tàu địch nên bỏ
}
local UNIMPL = { -- tính năng chưa có code chạy: menu ghi chú "[chưa có]" để không bấm nhầm
	["Account Buy Chip"] = true,
	["Account Pick Slot Raid"] = true,
	["Account Start Dungeon"] = true,
	["Attack By DragonStorm"] = true,
	["Attack By Soul Guitar"] = true,
	["Attack Multi Segments Leviathan"] = true,
	["Auto Active Race With Host"] = true,
	["Auto Buy Bait"] = true,
	["Auto Buy Gear"] = true,
	["Auto Buy Gear Draco"] = true,
	["Auto Buy Spy"] = true,
	["Auto Choose Gear Draco"] = true,
	["Auto Choose Gears"] = true,
	["Auto Collect Azure Ember"] = true,
	["Auto Collect Soul Ember"] = true,
	["Auto Complete Angler Quest"] = true,
	["Auto Craft Item Shark Anchor"] = true,
	["Auto Craft Potions"] = true,
	["Auto Craft Rings"] = true,
	["Auto Craft Rod"] = true,
	["Auto Crafting Volcanic Magnet"] = true,
	["Auto Dark Blade V2"] = true,
	["Auto Dark Blade V3"] = true,
	["Auto Deliver Leviathan Heart"] = true,
	["Auto Destroy IDK"] = true,
	["Auto Dressrosa Quest"] = true,
	["Auto Event Prehistoric Island"] = true,
	["Auto Finish Train Draco Quest"] = true,
	["Auto Finish Train Quest"] = true,
	["Auto Fire Shoot Heart Leviathan"] = true,
	["Auto Fish Slap Minigame"] = true,
	["Auto Fishing"] = true,
	["Auto Get Cyborg Hop Collect Chest"] = true,
	["Auto Get Fully Cyborg"] = true,
	["Auto Get Rainbow Haki"] = true,
	["Auto Ignite Hydra Torches"] = true,
	["Auto Kitsune Statue"] = true,
	["Auto Midnight Blade"] = true,
	["Auto Pick Card Dungeon"] = true,
	["Auto Pull Lever"] = true,
	["Auto Quest Dojo Trainer"] = true,
	["Auto Quest Dragon Hunter"] = true,
	["Auto Random Rings"] = true,
	["Auto Reconnect Dungeon"] = true,
	["Auto Relic Event"] = true,
	["Auto Rengoku"] = true,
	["Auto Reset Character"] = true,
	["Auto SGT"] = true,
	["Auto Secret Quest"] = true,
	["Auto Secret Quest Boss"] = true,
	["Auto Secret Quest Side"] = true,
	["Auto Attack Secret Boss"] = true,
	["Auto Select Buff"] = true,
	["Auto Sell Fishing"] = true,
	["Auto Sharkman Master"] = true,
	["Auto Slap Battle"] = true,
	["Auto Spawn Kitsune Island"] = true,
	["Auto Start Leviathan"] = true,
	["Auto Summon Soul Ember"] = true,
	["Auto Teleport To Door"] = true,
	["Auto Trade Azure Ember"] = true,
	["Auto Trade Spy"] = true,
	["Auto Trial"] = true,
	["Auto Trial Draco"] = true,
	["Auto Turn On V3 Near Door"] = true,
	["Auto Tween Speed"] = true,
	["Auto Tween To Event Fishing Spot"] = true,
	["Auto UP Observation V2"] = true,
	["Auto Upgrade Gun Inventory"] = true,
	["Auto Upgrade Race V2-V3"] = true,
	["Auto Upgrade Race V2-V3 Draco"] = true,
	["Auto Upgrade Sword Inventory"] = true,
	["Auto Use Potions"] = true,
	["Auto Use Rod Skill"] = true,
	["Auto Yoru Mini"] = true,
	["Auto Yoru Mini (Hop Server)"] = true,
	["Auto Zou Quest"] = true,
	["Change Size Reel"] = true,
	["Collect Chest When Server Spawn God's Chalice or Fist of Darkness"] = true,
	["Craft All Haki Skins"] = true,
	["Destroy Rocks"] = true,
	["Dojo Continuous Sailing"] = true,
	["Draco Train Mode"] = true,
	["Draco V3 Terror Skill"] = true,
	["Draco V3 Terror Weapon"] = true,
	["Drive Boat To Hydra"] = true,
	["Drop Fruit When Inv Full"] = true,
	["Escape Dungeon Skills"] = true,
	["Escape Rough Sea"] = true,
	["Escape Sea Beast"] = true,
	["Escape Terror Shark"] = true,
	["Escape Tyrant Skills"] = true,
	["Farm Observation Hop Delay"] = true,
	["Farm Observation [ Hop Server ]"] = true,
	["FastTweenBoat (risk)"] = true,
	["FastTweenBoat Speed"] = true,
	["Find Chest Farm Darkbeard"] = true,
	["Fully Event Prehistoric Island"] = true,
	["Fully Trial Draco"] = true,
	["Get Fruit In Inventory Low Beli"] = true,
	["Hop Find Berry"] = true,
	["Hop Server Get Ghoul"] = true,
	["Hop Server Region"] = true,
	["Hop Server [ Haki color or Legendary Sword]"] = true,
	["Hop Server [Trial Or Pull Lever]"] = true,
	["Hop Sever Raid"] = true,
	["Ignore Craft Volcanic Magnet"] = true,
	["Ignore Craft Volcanic Magnet Draco"] = true,
	["Ignore Ship Raid Sea 2"] = true,
	["Inf Geppo"] = true,
	["Inf Soru"] = true,
	["Instant Kill Boss Dungeon (RISK)"] = true,
	["Instant Kill Relic Golem"] = true,
	["Instant Teleport To Hub After Result"] = true,
	["InstantKill Island 4-5 Raid"] = true,
	["Interface Theme"] = true,
	["Just Use Skill when Player Active Ken"] = true,
	["Kill At"] = true,
	["Kill players When complete Trial"] = true,
	["Levi Find Direction"] = true,
	["Leviathan Heart Destination"] = true,
	["Min Player Join Dungeon"] = true,
	["Multi Trial"] = true,
	["No Fishing Animations"] = true,
	["No Frog"] = true,
	["Noti Profile"] = true,
	["Party Dungeon Enabled"] = true,
	["Party Dungeon Host"] = true,
	["Party Dungeon Members"] = true,
	["Protect Boat"] = true,
	["Use Your Boat Beast Hunter"] = true,
	["Select Fishing Rod to Craft"] = true,
	["Select Gear V4"] = true,
	["Spam Join"] = true,
	["Stack Train With Trial Race"] = true,
	["Start Craft Haki Skin"] = true,
	["Teleport Player"] = true,
	["Tween Boat To Frozen Dimension"] = true,
	["Use Cannon to Break Vases"] = true,
	["Use Method Teleport"] = true,
	["Value Damage Multi Segments"] = true,
	["Values Azure Ember"] = true,
	["Webhook Destroy IDK"] = true,
	["Webhook Find Prehistoric Island"] = true,
	["Webhook Fishing Catch"] = true,
}
local PARTIAL = { -- có code một phần, chưa tự hoàn thành toàn bộ quy trình
	["Auto Accept Quest Fishing"] = true, -- chỉ thử tìm NPC và nhận quest; chưa tự câu cá/hoàn thành quest
	["Auto CDK"] = true,
	["Auto Saber"] = true,
	["Auto Soul Guitar"] = true,
	["Auto TTK"] = true,
	["Auto Tushita"] = true,
	["Auto Yama"] = true,
}
Hooks["Select Sea Events"] = function() (cfg.SeaEvent or {})["Only Farm Ship Brigade"] = (cfg.SeaEvent or {})["Select Sea Events"] ~= "Ship Brigade + Sea Beast" end
local function fireHook(key)
	local h = Hooks[key]
	if h then pcall(h) end
end
-- Tắt công tắc farm / boss / bay: dừng NGAY mọi chuyển động (huỷ vòng bay, gỡ lực đẩy, bỏ neo, đứng yên)
local function haltFarmMotion()
	local RTs = ENV.HalloweenRT
	if RTs then
		RTs.stopStamp = os.clock() -- mọi vòng bay bắt đầu TRƯỚC lúc này tự thoát
		RTs.flyBusy, RTs.bossSummoning, RTs.seaFighting = false, false, false
		RTs.resetSpot, RTs.travelSince, RTs.atSpawnSince = true, nil, nil
	end
	local ch = player.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp then return end
	if not (cfg.Player or {})["Fly"] then
		for _, o in ipairs(hrp:GetChildren()) do
			if o:IsA("BodyVelocity") or o:IsA("BodyPosition") or o:IsA("BodyGyro") or o:IsA("BodyForce") or o:IsA("LinearVelocity")
				or o:IsA("AlignPosition") or o:IsA("AlignOrientation") or o:IsA("VectorForce") then o:Destroy() end
		end
	end
	if not (cfg.Movement or {})["Teleport Y"] then pcall(function() hrp.Anchored = false end) end
	if hum then hum.PlatformStand = false end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
end
ENV.HalloweenHaltFarm = haltFarmMotion
do -- v22.7: một hàm bật/tắt dùng chung cho công tắc trong menu và bảng "chức năng đang bật"
	ENV.HalloweenSetToggle = function(section, key, v)
		if type(cfg[section]) ~= "table" then return end
		cfg[section][key] = v
		fireHook(key)
		local pk = section .. "|" .. key
		for _, pf in ipairs((ENV.HalloweenPaint or {})[pk] or {}) do pcall(pf, v) end -- đồng bộ công tắc cùng khoá hiện ở nhiều tab
		-- tắt công tắc tự bay / farm / đánh boss: huỷ chuyến bay đang chạy ngay lập tức
		if not v and type(key) == "string" and (key:find("Farm") or key:find("Kill") or key:find("Attack") or key:find("Summon") or key == "Fly"
			or key:find("^Hop") or key:find("Elite") or key:find("Collect") or key:find("Chest") or key:find("Raid") or key:find("Find") or key:find("^Start") or key:find("Bring")) then
			pcall(haltFarmMotion)
			local RTs = ENV.HalloweenRT
			if RTs then
				RTs.stopStamp = os.clock()
				RTs.flyBusy, RTs.bossSummoning, RTs.resetSpot = false, false, true
			end
			if key == "Fly" and ENV.HalloweenStopFly then pcall(ENV.HalloweenStopFly) end
		end
	end
end
local function addRow(card, section, key, value, rows)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(30, 30, 34), BackgroundTransparency = 0.1 }, card)
	corner(row, 8)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10) }, row)
	local rowLbl = label(row, "", 13, UDim2.fromOffset(0, 0), UDim2.new(1, -60, 1, 0), C.text, true)
	local function setRowText()
		local status = UNIMPL[key] and (isVI() and "  [chưa có]" or "  [not available]")
			or PARTIAL[key] and (isVI() and "  [chưa hoàn chỉnh]" or "  [partial]") or ""
		local t = rowName(key) .. status
		rowLbl.Text = t
		rowLbl.TextWrapped = true -- xuống dòng thay vì cắt chữ thành "..."
		rowLbl.TextTruncate = Enum.TextTruncate.None
		rowLbl.TextYAlignment = Enum.TextYAlignment.Center
		rowLbl.TextSize = #t > 26 and 11 or 13
	end
	setRowText()
	langRefreshers[#langRefreshers + 1] = setRowText -- đổi ngôn ngữ thì nhãn đổi theo
	rows[#rows + 1] = { frame = row, name = (key .. " " .. (DISPLAY[key] or VN_TEXT[trimKey(key)] or "")):lower() } -- tìm được cả tên Việt lẫn Anh

	if type(value) == "boolean" then
		-- v22.8: ô vuông viền vàng; bật = ô vàng đặc bên trong (giống menu mẫu)
		local sw = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(28, 28),
			Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(24, 24, 28),
		}, row)
		corner(sw, 6)
		stroke(sw, C.orange, 2)
		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = C.orange, Visible = value == true,
		}, sw)
		corner(knob, 3)
		local function paint(v) knob.Visible = v == true end
		-- đăng ký để nơi khác (nút Dừng bay) tắt công tắc mà giao diện đổi theo
		ENV.HalloweenPaint = ENV.HalloweenPaint or {}
		local pk = section .. "|" .. key
		ENV.HalloweenPaint[pk] = ENV.HalloweenPaint[pk] or {}
		table.insert(ENV.HalloweenPaint[pk], function(v) if sw.Parent then paint(v) end end)
		sw.MouseButton1Click:Connect(function()
			ENV.HalloweenSetToggle(section, key, not cfg[section][key])
		end)
	elseif section == "Farm" and key == "Summon Boss Now" then
		-- Nút bấm (không phải công tắc): bấm 1 lần là triệu hồi boss, không có gì để chỉnh
		local sbtn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(76, 24),
			Text = isVI() and "Triệu hồi" or "Summon", Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = true,
			BackgroundColor3 = C.orange, TextColor3 = Color3.new(1, 1, 1),
		}, row)
		corner(sbtn, 6)
		langRefreshers[#langRefreshers + 1] = function() sbtn.Text = isVI() and "Triệu hồi" or "Summon" end
		sbtn.MouseButton1Click:Connect(function()
			if ENV.HalloweenSummonNow then task.spawn(ENV.HalloweenSummonNow) end
		end)
	elseif section == "Setting" and key == "Language" then
		-- Chọn 1 trong 2 ngôn ngữ: VI / EN
		local btns = {}
		local function refresh()
			for lang, b in pairs(btns) do
				local on = cfg[section][key] == lang
				b.BackgroundColor3 = on and C.orange or C.bg
				b.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
			end
		end
		for i, lang in ipairs(LANGS) do
			local b = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, i == 1 and -42 or 0, 0.5, 0),
				Size = UDim2.fromOffset(38, 22), Text = LANG_SHORT[lang], Font = Enum.Font.GothamBold,
				TextSize = 12, AutoButtonColor = false,
			}, row)
			corner(b, 6)
			stroke(b, C.border, 1)
			btns[lang] = b
			b.MouseButton1Click:Connect(function()
				cfg[section][key] = lang
				refresh()
				if applyLanguage then applyLanguage() end
			end)
		end
		refresh()
	elseif section == "Customize" and key == "Menu Size" then
		-- Bảng chọn cỡ menu: Nhỏ / Vừa / To (đặt luôn ô "Tỉ lệ menu %"); tỉ lệ tự nhập khác các mức này thì không nút nào sáng
		local PRESETS = { { "Small", "Nhỏ", "Small", 70 }, { "Medium", "Vừa", "Medium", 100 }, { "Large", "To", "Large", 125 } }
		local btns = {}
		local function refresh()
			local cur = tonumber(cfg.Customize["Menu Scale"]) or 100
			for _, p in ipairs(PRESETS) do
				local b = btns[p[1]]
				local on = math.abs(cur - p[4]) < 1
				b.BackgroundColor3 = on and C.orange or C.bg
				b.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
				b.Text = isVI() and p[2] or p[3]
			end
		end
		for i, p in ipairs(PRESETS) do
			local b = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(#PRESETS - i) * 46, 0.5, 0),
				Size = UDim2.fromOffset(42, 22), Text = "", Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
			}, row)
			corner(b, 6)
			stroke(b, C.border, 1)
			btns[p[1]] = b
			b.MouseButton1Click:Connect(function()
				cfg.Customize["Menu Size"] = p[1]
				cfg.Customize["Menu Scale"] = p[4]
				refresh()
				for _, pf in ipairs((ENV.HalloweenPaint or {})["Customize|Menu Scale"] or {}) do pcall(pf, p[4]) end -- ô số "Tỉ lệ menu" cập nhật theo
				fireHook("Menu Scale")
			end)
		end
		langRefreshers[#langRefreshers + 1] = refresh
		refresh()
	elseif section == "Setting Farm" and key == "Select Weapon" then
		-- Ô vuông chọn loại vũ khí, xếp thành cột dọc: Võ / Kiếm / Súng / Trái. Chỉ chọn được 1 loại; chọn loại khác thì loại cũ tự tắt.
		row.Size = UDim2.new(1, 0, 0, 30 + 4 * 42)
		local lbl = row:FindFirstChildOfClass("TextLabel")
		if lbl then lbl.Size = UDim2.new(1, 0, 0, 30); lbl.TextSize = 15 end
		cfg.WeaponSet = cfg.WeaponSet or { ["Melee"] = false, ["Sword"] = false, ["Gun"] = false, ["Blox Fruit"] = true }
		local bar = new("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 4 * 42), BackgroundTransparency = 1 }, row)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
		local WEAPONS = {
			{ "Melee", "Võ", "Melee" }, { "Sword", "Kiếm", "Sword" },
			{ "Gun", "Súng", "Gun" }, { "Blox Fruit", "Trái", "Fruit" },
		}
		local cells = {}
		local function syncSelected()
			-- Chỉ giữ đúng 1 loại: ưu tiên loại đang chọn, không có thì loại đầu tiên đang bật, cuối cùng là Blox Fruit
			local pick = cfg.WeaponSet[cfg[section][key]] and cfg[section][key] or nil
			if not pick then
				for _, w in ipairs(WEAPONS) do
					if cfg.WeaponSet[w[1]] then pick = w[1]; break end
				end
			end
			pick = pick or "Blox Fruit"
			for _, w in ipairs(WEAPONS) do cfg.WeaponSet[w[1]] = (w[1] == pick) end
			cfg[section][key] = pick
		end
		local function refresh()
			for _, w in ipairs(WEAPONS) do
				local c = cells[w[1]]
				local on = cfg.WeaponSet[w[1]] == true
				c.dot.BackgroundColor3 = on and C.orange or C.bg
				c.inner.Visible = on
				c.text.Text = isVI() and w[2] or w[3]
				c.text.TextColor3 = on and C.text or C.sub
			end
		end
		for i, w in ipairs(WEAPONS) do
			local cell = new("TextButton", {
				LayoutOrder = i, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
			}, bar)
			local dot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = C.bg }, cell)
			corner(dot, 4)
			stroke(dot, C.border, 2)
			local inner = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1) }, dot)
			corner(inner, 2)
			local text = new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -38, 1, 0),
				Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
			}, cell)
			cells[w[1]] = { dot = dot, inner = inner, text = text }
			cell.MouseButton1Click:Connect(function()
				-- Chọn loại này thì các loại khác tự tắt (và vũ khí đang cầm được đổi sang loại mới)
				cfg[section][key] = w[1]
				for _, x in ipairs(WEAPONS) do cfg.WeaponSet[x[1]] = (x[1] == w[1]) end
				refresh()
				fireHook(key)
			end)
		end
		syncSelected()
		refresh()
		langRefreshers[#langRefreshers + 1] = refresh
	elseif (section == "Farm" and (key == "Select Method Farm" or key == "Select Material" or key == "Select Mastery Weapon" or key == "Mastery Farm Spot" or key == "Select Monster")) or (section == "Boss" and key == "Select Boss") or (section == "Fruit" and key == "Select Fruit Buy") or (section == "Raid" and key == "Raid Chip") or (section == "SeaEvent" and (key == "Select Zone" or key == "Select Sea Events" or key == "Select Boat" or key == "Select Weapons Use Skill")) then
		-- Ô thả xuống chọn 1 mục: chạm tiêu đề để mở / đóng, chạm 1 dòng để chọn (chỉ chọn được 1)
		-- "Select Material" / "Select Mastery Weapon" nằm trong tab riêng (Nguyên liệu / Thông thạo) của tab Farm
		local isMat = key ~= "Select Method Farm"
		local big = key == "Select Method Farm" or section == "SeaEvent" -- thanh chọn to như ảnh mẫu
		local HEAD_H = big and 44 or 34
		local METHODS, ITEM_H, isOpen = (key == "Raid Chip" and ENV.HalloweenRaidList and ENV.HalloweenRaidList() or OPTIONS[key]), 32, key ~= "Select Material" and key ~= "Mastery Farm Spot" and key ~= "Select Boss" and key ~= "Select Monster" and key ~= "Select Fruit Buy" and key ~= "Raid Chip"
		if big then ITEM_H = 40; isOpen = key == "Select Method Farm" end -- kiểu farm mở sẵn danh sách; ô Sea Event bấm thanh mới mở
		local found = false
		for _, n in ipairs(METHODS) do if n == cfg[section][key] then found = true end end
		if not found then cfg[section][key] = METHODS[1] end -- giá trị đã lưu không có ở sea này: về mục đầu
		local lbl = row:FindFirstChildOfClass("TextLabel")
		local function title()
			local t = isMat and (rowName(key) .. ": " .. tostring(cfg[section][key])) or (key == "Select Method Farm" and (rowName(key) .. ": " .. tostring((isVI() and OPTION_VI[cfg[section][key]]) or cfg[section][key])) or (rowName(key) .. ":"))
			if lbl then lbl.Text = t end
			local bh = row:FindFirstChild("BigHead")
			if bh then bh.Text = t end
		end
		if lbl then lbl.Size = UDim2.new(1, -40, 0, 34); lbl.TextSize = 14; if big then lbl.Visible = false end end
		local head = new("TextButton", { Name = big and "BigHead" or "Head", Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = big and 0 or 1,
			BackgroundColor3 = C.panel, Text = "", AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = (key == "Select Method Farm") and 13 or 15, TextColor3 = C.text, -- chữ nhỏ lại cho ô Chọn kiểu Farm
			TextXAlignment = Enum.TextXAlignment.Left }, row)
		if big then
			corner(head, 8)
			stroke(head, C.border, 1)
			new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 36) }, head)
		end
		local chev = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, big and 28 or 0, 0, HEAD_H / 2), Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1, Text = "v", TextColor3 = C.orange, Font = Enum.Font.GothamBold, TextSize = 14,
		}, head)
		local list = new("Frame", { Position = UDim2.fromOffset(0, HEAD_H + 4), Size = UDim2.new(1, 0, 0, #METHODS * ITEM_H), BackgroundTransparency = 1 }, row)
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
		local cells = {}
		local function refresh()
			for name, c in pairs(cells) do
				local on = cfg[section][key] == name
				c.dot.BackgroundColor3 = on and C.orange or C.bg
				if c.btn then c.btn.BackgroundColor3 = C.orange; c.btn.BackgroundTransparency = on and (big and 0.05 or 0.35) or 1 end -- dòng đang chọn sáng màu cam
				c.text.TextColor3 = on and C.text or C.sub
				c.text.Text = (isVI() and (key == "Select Mastery Weapon" or key == "Select Method Farm" or key == "Mastery Farm Spot" or key == "Select Boss") and OPTION_VI[name]) or name
			end
			title()
		end
		local avail = ENV.HalloweenAvail and ENV.HalloweenAvail[key]
		local function resize()
			local shown = 0
			for name, c in pairs(cells) do
				local ok = true
				if avail then
					local okc, res = pcall(avail, name)
					ok = (not okc) or res == true or cfg[section][key] == name
				end
				c.btn.Visible = ok
				if ok then shown = shown + 1 end
			end
			list.Size = UDim2.new(1, 0, 0, shown * ITEM_H)
			row.Size = UDim2.new(1, 0, 0, isOpen and (HEAD_H + 4 + shown * ITEM_H) or HEAD_H)
			list.Visible = isOpen
			chev.Text = isOpen and "v" or ">"
		end
		for i, name in ipairs(METHODS) do
			local b = new("TextButton", { LayoutOrder = i, Size = UDim2.new(1, 0, 0, ITEM_H), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, list)
			local dot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.bg }, b)
			corner(dot, 6)
			stroke(dot, C.border, 1)
			local text = new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(big and 14 or 28, 0), Size = UDim2.new(1, big and -14 or -28, 1, 0),
				Font = Enum.Font.GothamBold, TextSize = (key == "Select Method Farm") and 13 or (big and 15 or 14), TextXAlignment = Enum.TextXAlignment.Left, Text = name,
			}, b)
			dot.Visible = not big
			cells[name] = { dot = dot, text = text, btn = b }
			corner(b, 6)
			b.MouseButton1Click:Connect(function()
				cfg[section][key] = name
				refresh()
				if key == "Select Method Farm" or key == "Select Boss" then pcall(haltFarmMotion) end -- đổi kiểu farm / boss: dừng ngay việc đang làm dở
				if key == "Select Boss" then
					for _, pf in ipairs((ENV.HalloweenPaint or {})[section .. "|" .. key] or {}) do pcall(pf) end
				end
				fireHook(key)
			end)
		end
		head.MouseButton1Click:Connect(function() isOpen = not isOpen; resize() end)
		refresh()
		resize()
		langRefreshers[#langRefreshers + 1] = refresh
		if key == "Select Boss" then -- ô chọn boss hiện ở cả tab Farm và tab Boss: đồng bộ 2 nơi
			ENV.HalloweenPaint = ENV.HalloweenPaint or {}
			local pk2 = section .. "|" .. key
			ENV.HalloweenPaint[pk2] = ENV.HalloweenPaint[pk2] or {}
			table.insert(ENV.HalloweenPaint[pk2], function() if row.Parent then refresh() end end)
		end
	elseif OPTIONS[key] and (section == "Customize" or key == "Select Weapon" or key == "Attack Speed" or key == "Awakened Boss Mode") then
		-- Bấm để chuyển qua lại giữa các lựa chọn
		local b = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(96, 22),
			BackgroundColor3 = C.bg, Text = tostring(value), TextColor3 = C.yellow,
			Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = true,
		}, row)
		corner(b, 6)
		stroke(b, C.border, 1)
		b.MouseButton1Click:Connect(function()
			local list, cur, idx = OPTIONS[key], cfg[section][key], 1
			for i, name in ipairs(list) do if name == cur then idx = i end end
			local nxt = list[idx % #list + 1]
			cfg[section][key] = nxt
			b.Text = nxt
			fireHook(key)
		end)
	else
		local box = new("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(76, 22),
			BackgroundColor3 = C.bg, Text = tostring(value), TextColor3 = C.yellow,
			Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
		}, row)
		corner(box, 6)
		stroke(box, C.border, 1)
		box.FocusLost:Connect(function()
			local cur = cfg[section][key]
			if type(cur) == "number" then
				local n = tonumber(box.Text)
				if not n then
					-- ô trống / không phải số: về số mặc định của tuỳ chọn này
					local d = ENV.HalloweenDefaults and ENV.HalloweenDefaults[section] and ENV.HalloweenDefaults[section][key]
					n = type(d) == "number" and d or cur
				end
				cfg[section][key] = n
				box.Text = tostring(n)
				fireHook(key)
			else
				cfg[section][key] = box.Text
				fireHook(key)
			end
		end)
	end
end

local function makeColumn(parent, xScale, xOffset)
	local col = new("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
		Position = UDim2.new(xScale, xOffset, 0, 0), Size = UDim2.new(0.5, -4, 1, 0),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, parent)
	new("UIListLayout", { Padding = UDim.new(0, 8) }, col)
	return col
end

local cardTitles = {} -- để đổi ngôn ngữ cho tiêu đề card
local function makeCard(col, titleText, section)
	local card = new("Frame", {
		Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
	}, col)
	corner(card, 12)
	fireStroke(card, 1)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, card)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	local t = label(card, titleText, 14, UDim2.new(), UDim2.new(1, 0, 0, 28), C.text, true)
	t.LayoutOrder = -1
	t.TextXAlignment = Enum.TextXAlignment.Center -- v22.8: tiêu đề nhóm ở giữa, gạch chân vàng như menu mẫu
	new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0.9, 0, 0, 1), BackgroundColor3 = C.orange, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, t)
	local chev = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.bg, Text = "v", TextColor3 = C.orange, Font = Enum.Font.GothamBold, TextSize = 12,
	}, t)
	corner(chev, 11)
	stroke(chev, C.border, 1)
	local open = true
	chev.MouseButton1Click:Connect(function()
		open = not open
		chev.Text = open and "v" or ">"
		for _, c in ipairs(card:GetChildren()) do
			if c:IsA("Frame") then c.Visible = open and c:GetAttribute("BranchHidden") ~= true end
		end
	end)
	cardTitles[#cardTitles + 1] = { label = t, section = section or titleText }
	return card
end

-- ===== Trang =====
local pages, current = {}, nil

-- Tab SeaEvent gom thêm các mục con, hiển thị theo đúng thứ tự này
local GROUPS = {
	SeaEvent = { "SeaEvent", "Boat", "Leviathan", "Mirage", "Kitsune" }, -- 2 mục đầu ở tab con [Sự kiện biển]; Leviathan / Mirage / Kitsune / Tiền sử ở tab con [Đảo]
	Race = { "Race", "Draco" }, -- Chủng tộc: gồm cả Draco
	Fruit = { "Fruit", "Raid", "Dungeon" }, -- Trái + Raid + Hầm ngục gộp 1 tab
	Farm = { "Farm", "Quest" }, -- Nhiệm vụ nằm ngay dưới Farm; Nguyên liệu / Thông thạo là tab riêng nằm trong tab Farm
	PvP = { "PvP", "Player" },    -- Người chơi nằm trong tab PvP
	-- Cài đặt cày gom: Kỹ năng, Chỉ số, Di chuyển, Haki, Quan sát, Né tránh
	["Setting Farm"] = { "Setting Farm", "Movement", "Haki", "Observation", "Escape" }, -- Kỹ năng tách ra tab "Hold and Select Skill"; Chỉ số nằm ở tab LocalPlayer
	-- Lấy vật phẩm gom: Kho đồ, Kiếm. Tab Võ đã bỏ vì mua võ nằm trong tab Cửa hàng (Melee vẫn ở MERGED nên không hiện thành tab riêng)
	Items = { "Items", "Inventory", "Sword", "Chest", "Fishing" }, -- mọi tab lấy vật phẩm gom thành 1
	Setting = { "Setting", "Customize" }, -- Setting gồm thêm card Tùy chỉnh (menu/logo)
}
local MERGED = {
	Quest = true, Player = true, Stats = true, Raid = true, Dungeon = true, Chest = true, Fishing = true, Movement = true, Haki = true, Observation = true,
	Escape = true, Draco = true, Inventory = true, Sword = true, Melee = true, Customize = true, Mirage = true, Kitsune = true, Leviathan = true, Boat = true } -- không hiện thành tab riêng

ENV.HalloweenAvail = ENV.HalloweenAvail or {} -- [khoá] = function(tên) -> true nếu lựa chọn đó có thật trong game / túi đồ lúc này
do
	local function norm(x) return (tostring(x):lower():gsub("[%s_%-]", "")) end
	local BOATS = { dinghy = true, sloop = true, beasthunter = true, guardian = true }
	local seen, scannedAt = nil, -1e9
	local function scanBoats()
		if os.clock() - scannedAt < 30 then return seen end
		scannedAt = os.clock()
		local found, any = {}, false
		for _, root in ipairs({ game:GetService("ReplicatedStorage"), workspace:FindFirstChild("Boats") }) do
			if root then
				local ok, list = pcall(function() return root:GetDescendants() end)
				if ok then
					for _, d in ipairs(list) do
						if d:IsA("Model") then
							local n = norm(d.Name)
							if BOATS[n] then found[n] = true; any = true end
						end
					end
				end
			end
		end
		seen = any and found or nil -- không dò được tên thuyền nào: không lọc (tránh mất hết lựa chọn)
		return seen
	end
	ENV.HalloweenAvail["Select Boat"] = function(name)
		local f = scanBoats()
		return f == nil or f[norm(name)] == true
	end
	-- Vũ khí dùng kỹ năng: chỉ hiện loại đang có trong túi / tay (Melee luôn có)
	ENV.HalloweenAvail["Select Weapons Use Skill"] = function(name)
		if name == "Farm Weapon" or name == "Melee" then return true end
		local pl = game:GetService("Players").LocalPlayer
		for _, holder in ipairs({ pl:FindFirstChildOfClass("Backpack"), pl.Character }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.ToolTip == name then return true end
				end
			end
		end
		return false
	end
end
ENV.HalloweenRaidList = function() -- BẢN 21: chỉ hiện các trái raid có trong game
	return { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }
end
local HIDDEN_KEYS = { -- ẩn khỏi menu (giá trị mặc định vẫn giữ)
	["Quick Enable"] = true, ["Run Diagnostics"] = true, -- ẩn khỏi menu (giá trị mặc định vẫn giữ)
	["Only Farm Ship Brigade"] = true, -- trùng với ô "Select Sea Events"
	["Select Boss"] = true, ["Language"] = true, ["Kill Selected Boss"] = true, ["Summon Selected Boss"] = true, -- đã chuyển sang tab LocalPlayer
	["Summon Dough King"] = true, ["Attack Dough King"] = true, ["Hop Find Dough King"] = true,
	["Attack Darkbeard"] = true, ["Summon Darkbeard"] = true, ["Hop Find Darkbeard"] = true, ["Attack Soul Reaper"] = true, ["Summon Soul Reaper"] = true, ["Hop Farm Soul Reaper"] = true,
	["Attack Rip Indra"] = true, ["Auto Summon Rip Indra"] = true, ["Farm Elite Indra"] = true, ["Hop Farm Elite Indra"] = true, ["Max Missing Tyrant Eyes"] = true, ["Hop Find Less Eyes for Tyrant"] = true, -- đã gom vào thẻ "Boss ..." của tab Farm
}
local function sortedKeys(data)
	local keys = {}
	for k, v in pairs(data) do
		local t = type(v)
		if (t == "boolean" or t == "number" or t == "string") and not HIDDEN_KEYS[k] then keys[#keys + 1] = k end
	end
	table.sort(keys)
	return keys
end

-- Bố cục theo yêu cầu: mỗi thẻ = { id, vi, en, items = { {nhóm cấu hình, khoá}, ... } }; sub = thẻ nằm ở tab con (Farm); all = lấy cả nhóm
local LAYOUTS = {
	["Setting Farm"] = {
		{ id = "SF_Attack", vi = "Đánh", en = "Attack", items = {
			{ "Setting Farm", "Use Skills + M1" }, { "Setting Farm", "Attack M1 Fruits" }, { "Setting Farm", "Attack without animation" },
			{ "Setting Farm", "Keep Weapon Equipped" }, { "Setting Farm", "Auto Click" }, { "Setting Farm", "M1 Continuous" }, { "Setting Farm", "Fast Attack" }, { "Setting Farm", "Attack Speed" },
			{ "Setting Farm", "Fast Attack Delay" }, { "Setting Farm", "Double Attack" }, { "Setting Farm", "Skill Delay" } } },
		{ id = "SF_Aura", vi = "Kill Aura", en = "Kill Aura", items = {
			{ "Setting Farm", "Kill Aura Only Raid And Volcano" }, { "Setting Farm", "Time Delay Kill" },
			{ "Setting Farm", "Kill Aura With DragonStorm" }, { "Setting Farm", "Fast Kill Aura Dragon Storm (RISK)" } } },
		{ id = "SF_Haki", vi = "Haki / Chủng tộc", en = "Haki / Race", items = {
			{ "Haki", "Auto Turn On Buso" }, { "Observation", "Auto Turn On Observation" }, { "Haki", "Auto Use Buso" }, { "Observation", "Auto Use Ken" },
			{ "Race", "Auto Turn On V3" }, { "Race", "Auto Turn On V4" } } },
		{ id = "SF_Move", vi = "Né / Di chuyển", en = "Dodge / Travel", items = {
			{ "Setting Farm", "Auto Dodge Skill Mobs" }, { "Movement", "Tween Safe if have Items" }, { "Movement", "Use Portal" },
			{ "Movement", "Use Home Point" }, { "Movement", "Reset Character" }, { "Movement", "Allow Fast Teleport" } } },
		{ id = "SF_Bring", vi = "Gom quái", en = "Bring mobs", items = { { "Farm", "Bring Mob" }, { "Farm", "Bring Mob Count" }, { "Farm", "Bring Mob Distance" }, { "Farm", "Pull To Open Spot" }, { "Farm", "Farm Multi Spots" }, { "Farm", "Kill Gathered Before Quest" }, { "Farm", "Pull Only Free Mobs" }, { "Farm", "Rotate Quest NPCs" }, { "Farm", "Kill All Mobs" } } },
	},
	Farm = {
		{ id = "FarmMain", vi = "Farm", en = "Farm", items = {
			{ "Farm", "Select Method Farm" }, { "Setting Farm", "Distance Farm Aura" }, { "Farm", "Auto Quest" },
			{ "Farm", "Ignore Summon and Attack Katakuri" }, { "Farm", "Ignore Summon and Attack Tyrant of the sky" }, { "Farm", "Start Farm" } } }, -- đã ẩn "Quick Enable" và "Run Diagnostics" khỏi menu (code vẫn giữ); Start Farm nằm cuối
		-- 2 thẻ boss đặt liền nhau: Katakuri (Cake Prince) rồi Chim (Tyrant of the Skies)
		{ id = "FarmKatakuri", vi = "Boss Katakuri", en = "Boss Katakuri", items = {
			{ "Hop", "Hop Find Katakuri" } } },
		{ id = "FarmTyrant", vi = "Boss Chim (Tyrant)", en = "Boss Tyrant of the Skies", items = {
			{ "Farm", "Break the Bottle and Summon Boss" }, { "Farm", "Use Skull Guitar for Bottles" },
			{ "Boss", "Max Missing Tyrant Eyes" }, { "Hop", "Hop Find Less Eyes for Tyrant" } } },
		{ id = "FarmSecret", vi = "Nhiệm vụ bí ẩn", en = "Mystery quest", items = {
			{ "Quest", "Auto Secret Quest" }, { "Quest", "Auto Secret Quest Side" }, { "Quest", "Auto Secret Quest Boss" },
			{ "Quest", "Auto Attack Secret Boss" }, { "Quest", "Auto Eat Fruit To Do Quest" } } },
		{ id = "Material", sub = "Material", items = { { "Farm", "Start Farm Material" }, { "Farm", "Select Material" } } },
		{ id = "Mastery", sub = "Mastery", items = { { "Farm", "Auto Farm 600 Mastery Melee" }, { "Farm", "Auto Farm 600 Mastery Sword" },
			{ "Farm", "Start Farm Mastery" }, { "Farm", "Select Mastery Weapon" }, { "Farm", "Mastery Farm Spot" }, { "Farm", "Mastery Health %" } } },
	},
	["Stack Farming"] = {
		{ id = "SK_World", vi = "Qua thế giới", en = "Travel worlds", items = {
			{ "Stack Farming", "Auto New World" }, { "Stack Farming", "Auto Third World" } } },
		{ id = "SK_Events", vi = "Sự kiện / Rương", en = "Events / Chests", items = {
			{ "Stack Farming", "Auto Factory" }, { "Chest", "Auto Chest" } } },
	},
	Boss = {
		{ id = "BossMain", vi = "Boss", en = "Boss", all = "Boss" },
		{ id = "BossDoughKing", vi = "Boss Dough King", en = "Boss Dough King", items = {
			{ "Boss", "Attack Dough King" }, { "Boss", "Summon Dough King" }, { "Hop", "Hop Find Dough King" } } },
		{ id = "BossDarkbeard", vi = "Boss Darkbeard", en = "Boss Darkbeard", items = {
			{ "Boss", "Attack Darkbeard" }, { "Boss", "Summon Darkbeard" }, { "Hop", "Hop Find Darkbeard" } } },
		{ id = "BossSoulReaper", vi = "Boss Soul Reaper", en = "Boss Soul Reaper", items = {
			{ "Boss", "Attack Soul Reaper" }, { "Boss", "Summon Soul Reaper" }, { "Hop", "Hop Farm Soul Reaper" } } },
		{ id = "BossRipIndra", vi = "Boss Rip Indra", en = "Boss Rip Indra", items = {
			{ "Boss", "Attack Rip Indra" }, { "Boss", "Auto Summon Rip Indra" }, { "Boss", "Farm Elite Indra" }, { "Hop", "Hop Farm Elite Indra" },
			{ "Boss", "Auto Elite Hunter" }, { "Hop", "Hop Server Elite Hunter" } } },
	},
	Items = {
		{ id = "ItemsMain", vi = "Vật phẩm", en = "Items", items = {
			{ "Items", "Auto Random Bone" }, { "Items", "Auto Trade Bone" }, { "Sword", "Auto Buy Legendary Sword" }, { "Haki", "Auto Buy Haki Color" }, { "Haki", "Auto Change Haki Color" }, { "Haki", "Haki Color Interval" }, { "Haki", "Auto Touch Pad Haki" },
			{ "Haki", "Auto Get Rainbow Haki" }, { "Sword", "Auto Soul Guitar" }, { "Sword", "Auto Yama" }, { "Sword", "Auto Tushita" },
			{ "Sword", "Auto CDK" }, { "Sword", "Auto TTK" }, { "Sword", "Auto Saber" }, { "Items", "Auto Craft Item Shark Anchor" } } },
		{ id = "Chest", all = "Chest" }, { id = "Fishing", all = "Fishing" },
	},
}
for _, sec in pairs(LAYOUTS) do
	for _, c in ipairs(sec) do
		if c.vi then TAB_VI[c.id] = c.vi; TAB_VI["@EN"][c.id] = c.en end
	end
end
TAB_VI.SF_Weapon, TAB_VI["@EN"].SF_Weapon = "Chọn vũ khí", "Select weapon"

local function buildLayout(section, colL, colR, hostB, rows)
	local used = { [colL] = 0, [colR] = 0 }
	if section == "Setting Farm" then
		local wcard = makeCard(colL, tabName("SF_Weapon"), "SF_Weapon")
		addRow(wcard, "Setting Farm", "Select Weapon", cfg["Setting Farm"]["Select Weapon"], rows)
		used[colL] = 12
	end
	if section == "Farm" and (cfg.Farm["Select Method Farm"] == "Farm Dough King" or cfg.Farm["Select Method Farm"] == "Farm Boss") then cfg.Farm["Select Method Farm"] = "Level Farm" end
	local bL, bR
	if hostB then bL, bR = makeColumn(hostB, 0, 0), makeColumn(hostB, 0.5, 4) end
	local claimed = {} -- v21: khoá đã có thẻ riêng thì thẻ "all" không hiện lại
	for _, c2 in ipairs(LAYOUTS[section]) do for _, it in ipairs(c2.items or {}) do claimed[it[1] .. "|" .. it[2]] = true end end
	for _, c in ipairs(LAYOUTS[section]) do
		local items = {}
		if c.all then
			for _, k in ipairs(sortedKeys(cfg[c.all] or {})) do if not claimed[c.all .. "|" .. k] then items[#items + 1] = { c.all, k } end end
		else
			for _, it in ipairs(c.items) do
				local data = cfg[it[1]]
				if type(data) == "table" and data[it[2]] ~= nil then items[#items + 1] = it end
			end
		end
		if #items > 0 then
			local col
			if c.sub and bL then col = c.sub == "Mastery" and bR or bL
			else col = used[colR] < used[colL] and colR or colL end
			local card = makeCard(col, tabName(c.id), c.id)
			for _, it in ipairs(items) do addRow(card, it[1], it[2], cfg[it[1]][it[2]], rows) end
			if not c.sub then used[col] = used[col] + #items + 2 end
		end
	end
end

local function buildPage(section)
	local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pageHolder)
	local rows = {}
	local host, hostB = page, nil
	if false then -- v22.8: đã bỏ tab con của Farm / Sea Event (gộp phẳng như video mẫu)
		-- Tab Farm có 2 tab con: [Farm] và [Nguyên liệu / Thông thạo]; tab Sự kiện biển: [Sự kiện biển] và [Đảo]
		host = new("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundTransparency = 1 }, page)
		hostB = new("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundTransparency = 1, Visible = false }, page)
		local bar = new("Frame", { Size = UDim2.new(1, -6, 0, 32), BackgroundTransparency = 1 }, page)
		local subBtns = {}
		local function showSub(which)
			host.Visible = which == 1
			hostB.Visible = which == 2
			for i, b in ipairs(subBtns) do
				b.BackgroundColor3 = i == which and Color3.fromRGB(120, 60, 10) or C.panel
			end
		end
		for i = 1, 2 do
			local b = new("TextButton", {
				Position = UDim2.new((i - 1) * 0.5, i == 1 and 0 or 3, 0, 0), Size = UDim2.new(0.5, -3, 1, 0),
				BackgroundColor3 = C.panel, AutoButtonColor = true, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, Text = "",
			}, bar)
			corner(b, 8)
			subBtns[i] = b
			b.MouseButton1Click:Connect(function() showSub(i) end)
		end
		local function subText()
			if section == "SeaEvent" then
				subBtns[1].Text = "🌊 " .. tabName("SeaEvent")
				subBtns[2].Text = "🏝 " .. tabName("Islands")
			else
				subBtns[1].Text = "🌾 " .. tabName("Farm")
				subBtns[2].Text = "🧪 " .. tabName("Material") .. " / " .. tabName("Mastery")
			end
		end
		subText()
		showSub(1)
		langRefreshers[#langRefreshers + 1] = subText
	end
	local colL = makeColumn(host, 0, 0)
	colL.Size = UDim2.new(1, -4, 1, 0) -- v22.8: 1 cột full chiều rộng như menu mẫu
	local colR = colL
	local groups = GROUPS[section]
	if LAYOUTS[section] then
		buildLayout(section, colL, colR, hostB, rows)
	elseif groups then
		local used = { [colL] = 0, [colR] = 0 }
		-- Tab Sự kiện biển: các đảo (Mirage / Kitsune / Tiền sử) nằm ở tab con [Đảo]
		local iL, iR, iUsed
		if section == "SeaEvent" and hostB then
			iL, iR = makeColumn(hostB, 0, 0), makeColumn(hostB, 0.5, 4)
			iUsed = { [iL] = 0, [iR] = 0 }
		end
		for _, g in ipairs(groups) do
			local data = cfg[g]
			if type(data) == "table" then
				local keys = sortedKeys(data)
				if g == "Setting Farm" then
					-- Chọn vũ khí nằm riêng ở đầu trang, dài ra, rồi mới tới các tuỳ chọn còn lại
					local wcard = makeCard(colL, isVI() and "Chọn vũ khí" or "Select weapon", g)
					addRow(wcard, g, "Select Weapon", data["Select Weapon"], rows)
					used[colL] = used[colL] + 12
					local rest = {}
					for _, k in ipairs(keys) do if k ~= "Select Weapon" and k ~= "Use Skills + M1" and k ~= "Use skill fast dont hold" and k ~= "Skill Delay" then rest[#rest + 1] = k end end
					keys = rest
				end
				if g == "Farm" then
					local pin, seen, ordered = { "Select Method Farm", "Auto Quest", "Ignore Summon and Attack Katakuri", "Ignore Summon and Attack Tyrant of the sky", "Auto Farm Level", "Select Monster", "Start Farm" }, {}, {}
					for _, k in ipairs(pin) do
						if data[k] ~= nil then ordered[#ordered + 1] = k; seen[k] = true end
					end
					for _, k in ipairs(keys) do if not seen[k] and k ~= "Auto Accept Quest Level" then ordered[#ordered + 1] = k end end
					keys = ordered
				end
				if g == "SeaEvent" then -- 4 ô chọn nằm trên cùng
					local pin, seen, ordered = { "Select Zone", "Select Sea Events", "Select Boat", "Select Weapons Use Skill" }, {}, {}
					for _, k in ipairs(pin) do if data[k] ~= nil then ordered[#ordered + 1] = k; seen[k] = true end end
					for _, k in ipairs(keys) do if not seen[k] then ordered[#ordered + 1] = k end end
					keys = ordered
				end
				local matKeys, masKeys
				if g == "Farm" then
					-- Nguyên liệu và Thông thạo: tách khỏi card Farm, đưa sang tab con riêng
					matKeys, masKeys = {}, {}
					for _, k in ipairs({ "Start Farm Material", "Select Material" }) do
						if data[k] ~= nil then matKeys[#matKeys + 1] = k end
					end
					for _, k in ipairs({ "Start Farm Mastery", "Select Mastery Weapon", "Mastery Farm Spot", "Mastery Health %" }) do
						if data[k] ~= nil then masKeys[#masKeys + 1] = k end
					end
					local skip, rest = {}, {}
					for _, k in ipairs(matKeys) do skip[k] = true end
					for _, k in ipairs(masKeys) do skip[k] = true end
					for _, k in ipairs(keys) do if not skip[k] then rest[#rest + 1] = k end end
					keys = rest
				end
				local isIsle = iL ~= nil and (g == "Leviathan" or g == "Mirage" or g == "Kitsune" or g == "Prehistoric")
				local col
				if isIsle then col = iUsed[iR] < iUsed[iL] and iR or iL
				else col = used[colR] < used[colL] and colR or colL end -- đặt vào cột đang ngắn hơn, giữ thứ tự
				local cname = (g == "Fruit" and section == "Fruit") and "FruitCard" or g
				local card = makeCard(col, tabName(cname), cname)
				for _, k in ipairs(keys) do addRow(card, g, k, data[k], rows) end
				if g == "Raid" then -- v18: cài đặt Raid trước đây nằm ở Stack Farming nay nằm trong thẻ Raid
					for _, k in ipairs({ "Auto Buy Raid Fruit", "Auto Start Raid And Attack", "Kill Aura Raid And Prehistoric" }) do
						local sfd = cfg["Stack Farming"]
						if sfd and sfd[k] ~= nil then addRow(card, "Stack Farming", k, sfd[k], rows); keys[#keys + 1] = k end
					end
				end
				if isIsle then iUsed[col] = iUsed[col] + #keys + 2 else used[col] = used[col] + #keys + 2 end
				if matKeys then -- v22.8: Nguyên liệu / Thông thạo nằm cùng trang Farm (không còn tab con)
					local mcard = makeCard(colL, tabName("Material"), "Material")
					for _, k in ipairs(matKeys) do addRow(mcard, g, k, data[k], rows) end
					local xcard = makeCard(colL, tabName("Mastery"), "Mastery")
					for _, k in ipairs(masKeys) do addRow(xcard, g, k, data[k], rows) end
				end
			end
		end
	else
		local data = cfg[section]
		local keys = sortedKeys(data)
		local half = math.ceil(#keys / 2)
		local cardL = makeCard(colL, tabName(section), section)
		for i, k in ipairs(keys) do
			addRow(cardL, section, k, data[k], rows)
		end
	end
	if section == "Setting" then
		-- Nút đưa mọi tuỳ chọn (số, công tắc, lựa chọn) về mặc định. Giữ lại: ngôn ngữ, link / tên file script, link webhook.
		local dcard = makeCard(colR, tabName("Defaults"), "Defaults")
		local drow = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, dcard)
		local dlbl = label(drow, "", 13, UDim2.fromOffset(0, 0), UDim2.new(1, -104, 1, 0))
		dlbl.TextWrapped = true
		dlbl.TextTruncate = Enum.TextTruncate.None
		local dbtn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(96, 26),
			BackgroundColor3 = C.orange, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 12, Text = "",
		}, drow)
		corner(dbtn, 6)
		local dstate, dtoken = "idle", 0
		local function dIdle()
			dstate = "idle"
			dlbl.Text = isVI() and "Đưa mọi tuỳ chọn về mặc định" or "Reset all options to default"
			dbtn.Text = isVI() and "Đặt lại" or "Reset"
			dbtn.BackgroundColor3 = C.orange
		end
		dIdle()
		langRefreshers[#langRefreshers + 1] = function() if dstate == "idle" then dIdle() end end
		rows[#rows + 1] = { frame = drow, name = "reset default mặc định đặt lại" }
		dbtn.MouseButton1Click:Connect(function()
			if dstate == "idle" then
				dstate = "confirm"; dtoken = dtoken + 1
				local my = dtoken
				dbtn.Text = isVI() and "Chắc chứ?" or "Sure?"
				dbtn.BackgroundColor3 = Color3.fromRGB(200, 50, 30)
				task.delay(3, function() if dtoken == my and dstate == "confirm" then dIdle() end end)
			elseif dstate == "confirm" then
				dstate = "busy"
				if ENV.HalloweenResetDefaults then pcall(ENV.HalloweenResetDefaults) end
			end
		end)
	end

	pages[section] = { frame = page, rows = rows }
end

-- ===== Tab Cửa hàng + Trạng thái & máy chủ (trang tự dựng, không phải công tắc) =====
cfg.Shop = cfg.Shop or {}
cfg.Status = cfg.Status or {}
cfg.Character = cfg.Character or { ["Select Team"] = "Pirates", ["Select Npc"] = "", ["Select Island"] = "" }
TAB_VI.Shop, TAB_VI.Status = "Cửa hàng", "Trang chủ"
TAB_VI.Defaults = "Mặc định"
if type(TAB_VI["@EN"]) == "table" then TAB_VI["@EN"].Defaults = "Defaults" end
TAB_VI.Skills, TAB_VI.Fruit, TAB_VI.FruitCard = "Giữ và chọn kỹ năng", "Trái / Raid / Hầm ngục", "Trái ác quỷ"
TAB_VI["Select Skill"], TAB_VI["Hold Skill"], TAB_VI["Skill Mode"] = "Chọn kỹ năng", "Giữ kỹ năng", "Chế độ kỹ năng"
VN_TEXT["Auto Farm Level"], VN_TEXT["Auto Quest"], VN_TEXT["Select Monster"] = "Tự farm cấp độ", "Tự nhận nhiệm vụ", "Chọn quái"
VN_TEXT["Fruit Shop"], VN_TEXT["Fruit Dealer"], VN_TEXT["Select Fruit Buy"] = "Tự mua ở Fruit Shop", "Tự mua ở Fruit Dealer", "Chọn trái để mua"
VN_TEXT["ESP Boat"], VN_TEXT["ESP NPC"] = "ESP Thuyền", "ESP NPC"
VN_TEXT["Show Item"], VN_TEXT["Spam Join"] = "Hiện vật phẩm", "Spam Join"
cfg.Farm["Auto Quest"], cfg.Farm["Accept Quest Once"] = true, true -- BẢN 19: nhận nhiệm vụ + làm xong mới nhận cái khác đã gộp vào "Bắt đầu farm" (không còn công tắc riêng)
cfg.Farm["Auto Accept Quest Level"] = true -- nhiệm vụ Farm Level luôn tự nhận (không còn công tắc); "Auto Quest" chỉ lo Katakuri / Bones / Tyrant
Hooks["Auto Quest"] = function() end
TAB_VI["Sea Travel"], TAB_VI.Weapons, TAB_VI["Skill Shop"] = "Di chuyển biển", "Vũ khí", "Cửa hàng kỹ năng"
TAB_VI.NPCs = "NPC"
TAB_VI.Character = "LocalPlayer"
TAB_VI.Server, TAB_VI.Events, TAB_VI.Teleport = "Máy chủ", "Sự kiện / Boss", "Dịch chuyển"
TAB_VI.Fly, TAB_VI.Island, TAB_VI.Language = "Bay", "Đảo", "Ngôn ngữ"
TAB_VI["Select Stats"], TAB_VI["Show Item"], TAB_VI.Team, TAB_VI.Timer = "Chọn chỉ số", "Hiện vật phẩm", "Phe", "Hẹn giờ"

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local function getRemote(name)
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	return folder and folder:FindFirstChild(name)
end

local eventDetectors = {} -- { vi, en, fn } dùng chung cho tab Trạng thái và thông báo sự kiện
local customPages = {} -- [tên tab] = hàm dựng trang
local localized = {}   -- nhãn đổi ngôn ngữ: { label, vi, en }

do
	local Lighting = game:GetService("Lighting")

	local function bi(lbl, vi, en)
		localized[#localized + 1] = { label = lbl, vi = vi, en = en or vi }
		lbl.Text = isVI() and vi or (en or vi)
	end
	local function newPage(section)
		local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pageHolder)
		local rows = {}
		pages[section] = { frame = page, rows = rows }
		return makeColumn(page, 0, 0), makeColumn(page, 0.5, 4), rows
	end

	-- ---------- CỬA HÀNG ----------
	-- { nhãn VI, nhãn EN, động từ VI, động từ EN, { tham số gửi CommonF } }
	-- LƯU Ý: tham số remote ghi theo trí nhớ, chưa kiểm chứng trong game. Sai thì chỉ không có gì xảy ra: sửa ngay ở bảng này.
	local SHOP = {
		{ "Teleport", "L", {
			-- Về điểm hồi sinh (nhà): đặt máu về 0 để hồi sinh tại điểm hồi sinh hiện tại
			{ "Về nhà (điểm hồi sinh)", "Go home (respawn point)", "Về", "Go", function()
				local ch = player.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hum then hum.Health = 0 return true end
				return false
			end },
		} },
		{ "Sea Travel", "L", {
			{ "Mua tin từ Spy (Leviathan)", "Buy info from Spy (Leviathan)", "Mua", "Buy", { "InfoLeviathan", "1" } },
			{ "Đưa thuyền đến vị trí hiện tại", "Bring boat to current position", "Đưa", "Bring", function()
				local ch = player.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local boats = workspace:FindFirstChild("Boats")
				if not (hrp and boats) then return false end
				for _, b in ipairs(boats:GetChildren()) do
					local ow = b:FindFirstChild("Owner")
					if b:IsA("Model") and ow and (ow.Value == player or tostring(ow.Value) == player.Name) then
						b:PivotTo(hrp.CFrame * CFrame.new(0, 5, -15))
						return true
					end
				end
				return false
			end },
			{ "Đến Biển 1", "Go to Sea 1", "Đi", "Go", { "TravelMain" } },
			{ "Đến Biển 2", "Go to Sea 2", "Đi", "Go", { "TravelDressrosa" } },
			{ "Đến Biển 3", "Go to Sea 3", "Đi", "Go", { "TravelZou" } },
		} },
		{ "Weapons", "L", {
			{ "Mua Dual Flintlock", "Buy Dual Flintlock", "Mua", "Buy", { "BuyItem", "Dual Flintlock" } },
			{ "Mua Cannon", "Buy Cannon", "Mua", "Buy", { "BuyItem", "Cannon" } },
		} },
		{ "Race", "L", {
			{ "Reroll tộc", "Reroll race", "Reroll", "Reroll", function()
				local r = getRemote("CommF_") or getRemote("CommonF")
				if not r then return false end
				local ok1 = pcall(function() return r:InvokeServer("BlackbeardReward", "Reroll", "1") end)
				local ok2 = pcall(function() return r:InvokeServer("BlackbeardReward", "Reroll", "2") end)
				return ok1 and ok2
			end },
			{ "Đặt lại chỉ số", "Reset stats", "Reset", "Reset", function()
				local r = getRemote("CommF_") or getRemote("CommonF")
				if not r then return false end
				local ok1 = pcall(function() return r:InvokeServer("BlackbeardReward", "Refund", "1") end)
				local ok2 = pcall(function() return r:InvokeServer("BlackbeardReward", "Refund", "2") end)
				return ok1 and ok2
			end },
			{ "Mua tộc Cyborg", "Buy Cyborg race", "Mua", "Buy", { "CyborgTrainer", "Buy" } },
			{ "Mua tộc Ghoul", "Buy Ghoul race", "Mua", "Buy", { "Ectoplasm", "Change", 4 } },
		} },
		{ "Skill Shop", "L", {
			{ "Nhảy trên không [10.000 Beli]", "Air Jump [10,000 Beli]", "Mua", "Buy", { "BuyHaki", "Geppo" } },
			{ "Buso Haki [25.000 Beli]", "Buso Haki [25,000 Beli]", "Mua", "Buy", { "BuyHaki", "Buso" } },
			{ "Soru [100.000 Beli]", "Soru [100,000 Beli]", "Mua", "Buy", { "BuyHaki", "Soru" } },
			{ "Ken Haki [750.000 Beli]", "Ken Haki [750,000 Beli]", "Mua", "Buy", { "KenTalk", "Buy" } },
		} },
		{ "Melee", "R", {
			{ "Black Leg", "Black Leg", "Mua", "Buy", { "BuyBlackLeg" } },
			{ "Fishman Karate", "Fishman Karate", "Mua", "Buy", { "BuyFishmanKarate" } },
			{ "Electro", "Electro", "Mua", "Buy", { "BuyElectro" } },
			{ "Dragon Breath", "Dragon Breath", "Mua", "Buy", { "BlackbeardReward", "DragonClaw", "2" } },
			{ "Superhuman", "Superhuman", "Mua", "Buy", { "BuySuperhuman" } },
			{ "Death Step", "Death Step", "Mua", "Buy", { "BuyDeathStep" } },
			{ "Sharkman Karate", "Sharkman Karate", "Mua", "Buy", { "BuySharkmanKarate" } },
			{ "Electric Claw", "Electric Claw", "Mua", "Buy", { "BuyElectricClaw" } },
			{ "Dragon Talon", "Dragon Talon", "Mua", "Buy", { "BuyDragonTalon" } },
			{ "Godhuman", "Godhuman", "Mua", "Buy", { "BuyGodhuman" } },
			{ "Sanguine Art", "Sanguine Art", "Mua", "Buy", { "BuySanguineArt" } },
		} },
	}

	-- Mua vật phẩm từ xa (không cần đứng gần NPC). Tên vật phẩm theo trí nhớ: sai tên thì server bỏ qua, sửa ngay ở các danh sách này.
	local function buyList(names)
		local t = {}
		for _, n in ipairs(names) do t[#t + 1] = { "Mua " .. n, "Buy " .. n, "Mua", "Buy", { "BuyItem", n } } end
		return t
	end
	TAB_VI.Swords, TAB_VI.Guns, TAB_VI.Accessories = "Kiếm", "Súng", "Phụ kiện"
	SHOP[#SHOP + 1] = { "Swords", "R", buyList({ "Cutlass", "Katana", "Iron Mace", "Triple Katana", "Pipe", "Dual-Headed Blade", "Bisento", "Soul Cane" }) }
	SHOP[#SHOP + 1] = { "Guns", "R", buyList({ "Slingshot", "Musket", "Flintlock", "Refined Slingshot", "Refined Flintlock", "Acidum Rifle" }) }
	TAB_VI.Boats, TAB_VI.Chips = "Thuyền", "Chip Raid"
	local function buyBoats(names)
		local t = {}
		for _, n in ipairs(names) do t[#t + 1] = { "Mua thuyền " .. n, "Buy boat " .. n, "Mua", "Buy", { "BuyBoat", n } } end
		return t
	end
	local function buyChips(names)
		local t = {}
		for _, n in ipairs(names) do t[#t + 1] = { "Chip Raid: " .. n, "Raid chip: " .. n, "Mua", "Buy", { "RaidsNpc", "Select", n } } end
		return t
	end
	SHOP[#SHOP + 1] = { "Accessories", "L", buyList({ "Black Cape", "Swordsman Hat", "Pink Coat", "Tomoe Ring", "Cool Shades", "Black Spikey Coat" }) }

	-- Thông tin mua võ: [tên remote] = { Beli, F (Fragments), yêu cầu VI, yêu cầu EN, quest = { các lệnh bắt đầu nhiệm vụ } }
	-- Giá và yêu cầu ghi theo trí nhớ (chỉ để tham khảo, server mới là nơi quyết định). Sai thì sửa ngay ở bảng này.
	-- Sau khi mua, số Beli / F bị trừ thật được đọc lại từ Data và báo cho bạn.
	local MELEE_INFO = {
		BuyBlackLeg = { 150000, 0 },
		BuyElectro = { 550000, 0 },
		BuyFishmanKarate = { 750000, 0 },
		["BlackbeardReward:DragonClaw"] = { 0, 1500 },
		BuySuperhuman = { 3000000, 0, "Cần thông thạo 300 của Black Leg, Electro, Fishman Karate, Dragon Claw", "Needs mastery 300 on Black Leg, Electro, Fishman Karate, Dragon Claw" },
		BuyDeathStep = { 2500000, 5000, "Cần Black Leg thông thạo 400 + nhiệm vụ Library Key (Sea 2)", "Needs Black Leg mastery 400 + the Library Key quest (Sea 2)" },
		BuySharkmanKarate = { 2500000, 5000, "Cần Fishman Karate thông thạo 400 + nhiệm vụ Water Key (Tide Keeper)", "Needs Fishman Karate mastery 400 + the Water Key quest (Tide Keeper)" },
		BuyElectricClaw = { 3000000, 5000, "Cần Electro thông thạo 400 + nhiệm vụ Previous Hero (Sea 3)", "Needs Electro mastery 400 + the Previous Hero quest (Sea 3)", quest = { { "BuyElectricClaw", "Start" } } },
		BuyDragonTalon = { 3000000, 5000, "Cần Dragon Claw thông thạo 400 + Fire Essence", "Needs Dragon Claw mastery 400 + Fire Essence" },
		BuyGodhuman = { 5000000, 5000, "Cần thông thạo 400 của các võ trước + nguyên liệu (xem thông báo server)", "Needs mastery 400 on the earlier styles + materials (see server message)" },
		BuySanguineArt = { 5000000, 5000, "Cần nguyên liệu (xem thông báo server)", "Needs materials (see server message)" },
	}
	ENV.HalloweenMeleeTool = { BuyBlackLeg = "Black Leg", BuyElectro = "Electro", BuyFishmanKarate = "Fishman Karate", ["BlackbeardReward:DragonClaw"] = "Dragon Claw",
		BuySuperhuman = "Superhuman", BuyDeathStep = "Death Step", BuySharkmanKarate = "Sharkman Karate", BuyElectricClaw = "Electric Claw",
		BuyDragonTalon = "Dragon Talon", BuyGodhuman = "Godhuman", BuySanguineArt = "Sanguine Art" }
	ENV.HalloweenOwnsTool = function(name)
		if not name then return false end
		local want = tostring(name):lower():gsub("[%s%-_]", "")
		for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
			if holder then
				for _, o in ipairs(holder:GetChildren()) do
					if o:IsA("Tool") and o.Name:lower():gsub("[%s%-_]", "") == want then return true end
				end
			end
		end
		return false
	end
	local meleeLast = {} -- [khoá võ] = { costAt, questAt, msg } để chế độ tự mua không báo lặp mỗi 10 giây
	local function playerMoney()
		local d = player:FindFirstChild("Data")
		local b, f = d and d:FindFirstChild("Beli"), d and d:FindFirstChild("Fragments")
		return b and tonumber(b.Value) or 0, f and tonumber(f.Value) or 0
	end
	-- item: dòng trong bảng SHOP (để lấy tên); auto: true khi do công tắc "Auto ..." gọi (giảm báo lặp)
	local function sendShop(args, item, auto)
		local r = getRemote("CommF_") or getRemote("CommonF")
		if not r then return false end
		local say = ENV.HalloweenNotify or function() end
		local fmt = ENV.HalloweenFmt or tostring
		local key = args[1] == "BlackbeardReward" and ("BlackbeardReward:" .. tostring(args[2])) or args[1]
		local info = MELEE_INFO[key]
		if not info then
			local ok, res = pcall(function() return r:InvokeServer(table.unpack(args)) end)
			say("Shop", (ok and "Server trả: " or "Lỗi: ") .. tostring(res), 4)
			return ok, ok, false
		end
		local vi = isVI()
		local name = item and (vi and item[1] or item[2]) or tostring(args[1]):gsub("^Buy", "")
		local last = meleeLast[key] or {}
		meleeLast[key] = last
		local beli0, frag0 = playerMoney()
		-- 1) số tiền cần + đang có
		if not auto or os.clock() - (last.costAt or -999) > 120 then
			last.costAt = os.clock()
			local needB, needF = info[1] or 0, info[2] or 0
			local enough = beli0 >= needB and frag0 >= needF
			local msg = (vi and "Mua " or "Buying ") .. name .. ": " .. (vi and "cần " or "needs ") .. fmt(needB) .. " Beli"
				.. (needF > 0 and (" + " .. fmt(needF) .. " ƒ") or "") .. (vi and " (giá tham khảo)" or " (approx.)") .. "\n"
				.. (vi and "Bạn có: " or "You have: ") .. fmt(beli0) .. " Beli, " .. fmt(frag0) .. " ƒ"
				.. (enough and " ✓" or (vi and " — có vẻ CHƯA ĐỦ" or " — looks NOT ENOUGH"))
			local req = vi and info[3] or info[4]
			if req and req ~= "" then msg = msg .. "\n" .. (vi and "Nhiệm vụ / yêu cầu: " or "Quest / requirement: ") .. req end
			say("Shop", msg, 9)
		end
		-- 2) làm nhiệm vụ của võ (các lệnh bắt đầu nhiệm vụ đã biết); chế độ tự mua chỉ thử lại sau 60 giây
		if info.quest and (not auto or os.clock() - (last.questAt or -999) > 60) then
			last.questAt = os.clock()
			for _, q in ipairs(info.quest) do
				local okq, resq = pcall(function() return r:InvokeServer(table.unpack(q)) end)
				if okq and resq ~= nil then say("Quest", (vi and "Nhiệm vụ " or "Quest ") .. name .. ": " .. tostring(resq), 7) end
			end
		end
		-- 3) mua, rồi báo kết quả + số tiền / F thật sự bị trừ
		local ok, res = pcall(function() return r:InvokeServer(table.unpack(args)) end)
		task.wait(0.6)
		local beli1, frag1 = playerMoney()
		local out = (ok and (vi and "Server trả: " or "Server replied: ") or (vi and "Lỗi: " or "Error: ")) .. tostring(res)
		local dB, dF = beli1 - beli0, frag1 - frag0
		if dB ~= 0 or dF ~= 0 then
			out = out .. "\nBeli: " .. fmt(beli0) .. " → " .. fmt(beli1) .. " (" .. (dB >= 0 and "+" or "") .. fmt(dB) .. ")"
				.. "\nƒ: " .. fmt(frag0) .. " → " .. fmt(frag1) .. " (" .. (dF >= 0 and "+" or "") .. fmt(dF) .. ")"
		else
			out = out .. "\n" .. (vi and "Còn: " or "Left: ") .. fmt(beli1) .. " Beli, " .. fmt(frag1) .. " ƒ"
		end
		-- mua thật sự thành công = Beli / F bị trừ, hoặc võ đã nằm trong người (không tin riêng việc server có trả lời)
		local bought = ok and (dB < 0 or dF < 0)
		local owned = ENV.HalloweenOwnsTool(ENV.HalloweenMeleeTool[key])
		if not bought and ok and not owned then
			out = out .. "\n" .. (vi and "→ CHƯA mua được (không bị trừ Beli / F, chưa có võ)." or "→ NOT bought (no Beli / F spent, style not owned).")
		end
		if not auto or out ~= last.msg then
			last.msg = out
			say("Shop", out, 8)
		end
		return ok, bought, owned
	end
	ENV.HalloweenShopSend = sendShop

	-- Mua xong tự trang bị: tìm vật phẩm vừa mua trong Backpack / tay nhân vật rồi cầm luôn.
	-- Chưa thấy trong Backpack thì thử nạp từ kho đồ bằng "LoadItem" (tên remote ghi theo trí nhớ, sai thì chỉ không nạp được).
	local EQUIP_GROUPS = { Weapons = true, Swords = true, Guns = true, Melee = true, Accessories = true }
	local EQUIP_ALIAS = { ["Dragon Breath"] = "Dragon Claw" } -- tên trên nút khác tên tool trong game
	local function normName(s) return (tostring(s):lower():gsub("[%s%-_]", "")) end
	local function boughtName(item)
		local args = item[5]
		if type(args) ~= "table" then return nil end
		if args[1] == "BuyItem" then return args[2] end
		return EQUIP_ALIAS[item[2]] or item[2] -- Melee: nhãn tiếng Anh = tên võ
	end
	local function findOwned(name, accessory)
		local want = normName(name)
		local holders = accessory and { player.Character } or { player.Character, player:FindFirstChildOfClass("Backpack") }
		for _, holder in ipairs(holders) do
			for _, o in ipairs(holder:GetChildren()) do
				if (accessory and o:IsA("Accessory") or (not accessory and o:IsA("Tool"))) and normName(o.Name) == want then return o end
			end
		end
	end
	local function waitOwned(name, accessory, seconds)
		local t0 = os.clock()
		repeat
			local o = findOwned(name, accessory)
			if o then return o end
			task.wait(0.4)
		until os.clock() - t0 > seconds
	end
	local function equipBought(item, grpName)
		if not EQUIP_GROUPS[grpName] then return end
		local name = boughtName(item)
		if not name then return end
		local accessory = grpName == "Accessories"
		local function notify(vi, en)
			if ENV.HalloweenNotify then ENV.HalloweenNotify("Shop", isVI() and vi or en, 4) end
		end
		local o = waitOwned(name, accessory, 3)
		if not o then
			local r = getRemote("CommF_") or getRemote("CommonF")
			if r then pcall(function() r:InvokeServer("LoadItem", name) end) end
			o = waitOwned(name, accessory, 2.5)
		end
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not o or not hum or hum.Health <= 0 then
			notify("Mua xong nhưng chưa trang bị được: " .. name, "Bought, but could not equip: " .. name)
			return
		end
		if not accessory and o.Parent ~= ch then pcall(function() hum:EquipTool(o) end) end
		notify("Đã trang bị: " .. name, "Equipped: " .. name)
	end

	-- Auto mua võ gọi cái này để võ mua xong được cầm luôn
	ENV.HalloweenEquipMelee = function(rem)
		local name = ENV.HalloweenMeleeTool[rem]
		if name then equipBought({ name, name, "", "", { rem } }, "Melee") end
	end

	-- Bấm lần 1 hỏi "Chắc chứ?", bấm lần 2 trong 3 giây mới gửi lệnh (tránh bấm nhầm tốn Beli / chuyển biển)
	local function addActionRow(card, rows, item, grpName)
		local viName, enName, viVerb, enVerb, args = item[1], item[2], item[3], item[4], item[5]
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, card)
		local lbl = label(row, "", 13, UDim2.fromOffset(0, 0), UDim2.new(1, -96, 1, 0))
		bi(lbl, viName, enName)
		rows[#rows + 1] = { frame = row, name = (viName .. " " .. enName):lower() }
		local btn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(88, 24),
			BackgroundColor3 = C.orange, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
			TextSize = 12, AutoButtonColor = true, Text = "",
		}, row)
		corner(btn, 6)
		local state, token = "idle", 0
		local function setIdle()
			state = "idle"
			btn.Text = isVI() and viVerb or enVerb
			btn.BackgroundColor3 = C.orange
		end
		setIdle()
		-- Mua đồ: bấm 1 lần là mua luôn. Chỉ hỏi "Chắc chứ?" với việc nguy hiểm / tốn kém (đổi biển, về nhà = chết, reroll / reset)
		local needConfirm = type(args) == "function" or (type(args) == "table" and tostring(args[1]):find("^Travel") ~= nil)
		local function run()
			state = "busy"; token = token + 1
			local my = token
			btn.Text = "..."
			btn.BackgroundColor3 = C.orange
			task.spawn(function()
				local ok, bought, owned
				if type(args) == "function" then
					local okc, res = pcall(args)
					ok = okc and res == true
				else
					ok, bought, owned = sendShop(args, item, false)
				end
				if type(args) == "table" then
					if grpName == "Melee" then
						ok = ok and (bought or owned) -- võ: chỉ báo thành công khi thật sự mua được / đã có
						if ok then task.spawn(equipBought, item, grpName) end
					elseif ok then
						task.spawn(equipBought, item, grpName) -- mua xong thì trang bị luôn
					end
				end
				btn.Text = ok and (isVI() and "Đã mua ✓" or "Done ✓") or (isVI() and "Chưa mua được" or "Not bought")
				btn.BackgroundColor3 = ok and Color3.fromRGB(60, 150, 60) or C.off
				task.wait(2)
				if token == my then setIdle() end
			end)
		end
		btn.MouseButton1Click:Connect(function()
			if state == "busy" then return end
			if needConfirm and state == "idle" then
				state = "confirm"; token = token + 1
				local my = token
				btn.Text = isVI() and "Chắc chứ?" or "Sure?"
				btn.BackgroundColor3 = Color3.fromRGB(200, 50, 30)
				task.delay(3, function() if token == my and state == "confirm" then setIdle() end end)
			else
				run()
			end
		end)
	end

	customPages.Shop = function(section)
		local colL, colR, rows = newPage(section)
		for _, grp in ipairs(SHOP) do
			local card = makeCard(grp[2] == "L" and colL or colR, tabName(grp[1]), grp[1])
			for _, item in ipairs(grp[3]) do addActionRow(card, rows, item, grp[1]) end
		end

		-- Nói chuyện NPC: kích hoạt ClickDetector / ProximityPrompt của NPC (cần executor có fireclickdetector / fireproximityprompt)
		local npcCard = makeCard(colR, tabName("NPCs"), "NPCs")
		local npcFolder = workspace:FindFirstChild("NPCs")
		local npcs = {}
		if npcFolder then
			for _, n in ipairs(npcFolder:GetChildren()) do npcs[#npcs + 1] = n end
			table.sort(npcs, function(a, b) return a.Name < b.Name end)
		end
		local function talk(npc)
			local cd = npc:FindFirstChildWhichIsA("ClickDetector", true)
			if cd and type(fireclickdetector) == "function" then fireclickdetector(cd) return true end
			local pp = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
			if pp and type(fireproximityprompt) == "function" then fireproximityprompt(pp) return true end
			return false
		end
		for _, npc in ipairs(npcs) do
			addActionRow(npcCard, rows, { npc.Name, npc.Name, "Nói", "Talk", function() return talk(npc) end })
		end
		if #npcs == 0 then
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, npcCard)
			local l = label(row, "", 12, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0), C.sub)
			bi(l, "Không tìm thấy NPC trong map (workspace.NPCs)", "No NPCs found (workspace.NPCs)")
		end
	end

	-- ---------- TRẠNG THÁI VÀ MÁY CHỦ ----------
	-- Tất cả đọc từ client, chỉ hiển thị. Tên object của game lấy theo trí nhớ nên có thể cần chỉnh.
	local statusRows = {}
	local GREEN = Color3.fromRGB(110, 225, 110)
	local function presence(v)
		return v and (isVI() and "Đã xuất hiện" or "Spawned") or (isVI() and "Chưa có" or "Not yet"), v
	end
	local function findIn(parent, needle)
		if not parent then return nil end
		for _, c in ipairs(parent:GetChildren()) do
			if c.Name:lower():find(needle, 1, true) then return c end
		end
	end
	local function mobPresent(names)
		local en = workspace:FindFirstChild("Enemies")
		for _, n in ipairs(names) do
			if (en and en:FindFirstChild(n)) or ReplicatedStorage:FindFirstChild(n) then return true end
		end
		return false
	end
	local function hasItem(name)
		local ch, bp = player.Character, player:FindFirstChildOfClass("Backpack")
		return (ch and ch:FindFirstChild(name)) or (bp and bp:FindFirstChild(name)) or workspace:FindFirstChild(name)
	end
	local MOON = { -- id texture mặt trăng -> % (theo trí nhớ, id lạ sẽ hiện nguyên số)
		["9709149431"] = "100%", ["9709149052"] = "75%", ["9709143733"] = "50%",
		["9709150401"] = "25%", ["9709139597"] = "0%",
	}
	-- Sự kiện sẽ báo bằng thông báo khi xuất hiện (tên object theo trí nhớ, chưa kiểm chứng)
	local function mapHas(needle) return findIn(workspace:FindFirstChild("Map"), needle) ~= nil end
	eventDetectors[#eventDetectors + 1] = { "Leviathan xuất hiện!", "Leviathan has appeared!", function()
		return findIn(workspace:FindFirstChild("SeaBeasts"), "leviathan") ~= nil
	end, 3 }
	eventDetectors[#eventDetectors + 1] = { "Núi lửa / Đảo Tiền Sử xuất hiện!", "Prehistoric Island (volcano) appeared!", function() return mapHas("prehistoric") end, 3 }
	eventDetectors[#eventDetectors + 1] = { "Đảo Mirage xuất hiện!", "Mirage Island has appeared!", function() return mapHas("mystic") end, 3 }
	eventDetectors[#eventDetectors + 1] = { "Frozen Dimension xuất hiện!", "Frozen Dimension has appeared!", function() return mapHas("frozen") end, 3 }
	-- 4 mục đầu (Leviathan, Tiền Sử, Mirage, Frozen) có thêm thông báo "có / không có" và tự bay ra: meta = { tên VI, tên EN, folder, từ khoá }
	eventDetectors[1].meta = { "Leviathan", "Leviathan", "SeaBeasts", "leviathan" }
	eventDetectors[2].meta = { "đảo Tiền Sử (núi lửa)", "Prehistoric Island", "Map", "prehistoric" }
	eventDetectors[3].meta = { "đảo Mirage", "Mirage Island", "Map", "mystic" }
	eventDetectors[4].meta = { "Frozen Dimension", "Frozen Dimension", "Map", "frozen" }
	eventDetectors[#eventDetectors + 1] = { "Elite Hunter xuất hiện!", "Elite Hunter has appeared!", function() return mobPresent({ "Diablo", "Urban", "Deandre" }) end, 300, false }
	eventDetectors[#eventDetectors + 1] = { "Tyrant of the Skies xuất hiện!", "Tyrant of the Skies has appeared!", function() return mobPresent({ "Tyrant of the Skies" }) end, 300, false }

	eventDetectors[#eventDetectors + 1] = { "Fist of Darkness / God's Chalice xuất hiện!", "Fist of Darkness / God's Chalice appeared!", function()
		return hasItem("Fist of Darkness") or hasItem("God's Chalice")
	end, 3 } -- chỉ hiện thông báo 3 giây

	local function hms(sec)
		sec = math.max(0, math.floor(sec))
		return string.format("%02d:%02d:%02d", sec // 3600, (sec // 60) % 60, sec % 60)
	end

	local function addStatusRow(card, rows, vi, en, fn)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, #vi > 28 and 44 or 30), BackgroundTransparency = 1 }, card)
		local lbl = label(row, "", 13, UDim2.fromOffset(0, 0), UDim2.new(0.58, 0, 1, 0))
		bi(lbl, vi, en)
		lbl.TextWrapped = true
		lbl.TextTruncate = Enum.TextTruncate.None
		if #vi > 28 then lbl.TextSize = 11 end
		local val = new("TextLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(0.42, 0, 1, 0), Font = Enum.Font.GothamBold, TextSize = 13, Text = "...",
			TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		rows[#rows + 1] = { frame = row, name = (vi .. " " .. en):lower() }
		statusRows[#statusRows + 1] = { label = val, fn = fn }
	end

	-- Cập nhật mỗi giây, chỉ khi đang mở đúng tab Trạng thái
	task.spawn(function()
		while gui.Parent do
			if current == "Status" and main.Visible then
				for _, r in ipairs(statusRows) do
					local ok, text, active = pcall(r.fn)
					if ok then
						r.label.Text = tostring(text)
						r.label.TextColor3 = active and GREEN or C.text
					else
						r.label.Text = "?"
						r.label.TextColor3 = C.sub
					end
				end
			end
			task.wait(1)
		end
	end)

	-- ---------- NHÂN VẬT (Character): đội, xuyên vật thể, dịch chuyển NPC / đảo theo từng sea ----------
	-- Danh sách NPC và đảo được quét trực tiếp từ map của sea đang đứng (mỗi sea là 1 place riêng) nên tự đổi theo sea:
	--   NPC  : workspace.NPCs + ReplicatedStorage.NPCs
	--   Đảo  : workspace._WorldOrigin.Locations
	-- Tên folder lấy theo trí nhớ về game, nếu game đổi tên thì sửa ở bảng CHAR_SRC bên dưới.
	local CHAR_SRC = { npcA = "NPCs", npcB = "NPCs", world = "_WorldOrigin", locations = "Locations" }
	local charCfg = cfg.Character
	local charTpToken = 0

	local function charPosOf(inst)
		if not inst then return nil end
		if inst:IsA("BasePart") then return inst.Position end
		local ok, pivot = pcall(function() return inst:GetPivot() end)
		return ok and pivot and pivot.Position or nil
	end
	-- Trùng tên thì đánh số 1, 2, 3 (xếp theo vị trí cho ổn định); đảo Cake luôn đứng đầu. map[nhãn] = { inst, pos } để bay đúng cái đã chọn
	local function charNumberDuplicates(items, map, cakeFirst)
		local byName, order = {}, {}
		for _, it in ipairs(items) do
			if not byName[it.name] then byName[it.name] = {}; order[#order + 1] = it.name end
			table.insert(byName[it.name], it)
		end
		table.sort(order, function(x, y)
			if cakeFirst then
				local cx, cy = x:lower():find("cake", 1, true) ~= nil, y:lower():find("cake", 1, true) ~= nil
				if cx ~= cy then return cx end
			end
			return x < y
		end)
		for k in pairs(map) do map[k] = nil end
		local out = {}
		for _, nm in ipairs(order) do
			local list = byName[nm]
			if #list > 1 then
				table.sort(list, function(x, y)
					if x.pos and y.pos then
						if math.abs(x.pos.X - y.pos.X) > 1 then return x.pos.X < y.pos.X end
						return x.pos.Z < y.pos.Z
					end
					return false
				end)
				for i, it in ipairs(list) do
					local lb = nm .. " " .. i
					out[#out + 1] = lb; map[lb] = it
				end
			else
				out[#out + 1] = nm; map[nm] = list[1]
			end
		end
		return out
	end
	local charNpcMap, charIslandMap = {}, {}
	-- NPC: chỉ lấy NPC đang có trong map của sea hiện tại (workspace.NPCs), không lấy kho NPC của mọi sea
	local function charScanNPCs()
		local items = {}
		local folder = workspace:FindFirstChild(CHAR_SRC.npcA)
		if folder then
			for _, n in ipairs(folder:GetChildren()) do
				local pos = charPosOf(n)
				if pos then items[#items + 1] = { name = n.Name, inst = n, pos = pos } end
			end
		end
		return charNumberDuplicates(items, charNpcMap, false)
	end
	local function charLocations()
		local w = workspace:FindFirstChild(CHAR_SRC.world)
		return w and w:FindFirstChild(CHAR_SRC.locations)
	end
	-- Đảo: chỉ các đảo đang có trong sea hiện tại; trùng tên thì "Tên 1", "Tên 2", "Tên 3"
	local function charScanIslands()
		local items = {}
		local loc = charLocations()
		if loc then
			for _, p in ipairs(loc:GetChildren()) do
				local pos = charPosOf(p)
				if pos then items[#items + 1] = { name = p.Name, inst = p, pos = pos } end
			end
		end
		return charNumberDuplicates(items, charIslandMap, true)
	end
	local function charResolve(map, rescan, label)
		label = tostring(label or ""):gsub("^%d+%.%s*", "") -- tương thích cấu hình cũ kiểu "1. Tên"
		local it = map[label]
		if not it or not it.inst.Parent then rescan(); it = map[label] end
		return it
	end
	local function charFindNPC(name)
		local it = charResolve(charNpcMap, charScanNPCs, name)
		if it then return charPosOf(it.inst) end
	end
	local function charFindIsland(name)
		local it = charResolve(charIslandMap, charScanIslands, name)
		if it then return charPosOf(it.inst) end
	end
	local function charFindByNeedle(needles)
		local loc = charLocations()
		local map = workspace:FindFirstChild("Map")
		for _, parent in ipairs({ loc, map }) do
			if parent then
				for _, c in ipairs(parent:GetChildren()) do
					local n = c.Name:lower()
					for _, nd in ipairs(needles) do
						if n:find(nd, 1, true) then return charPosOf(c) end
					end
				end
			end
		end
	end

	-- Bay tới vị trí (bản làm lại): có thể HỦY bất cứ lúc nào, luôn dọn sạch (không đứng hình / treo PlatformStand), hiện khoảng cách còn lại
	local charTpInfo = { dist = nil }
	local function charTeleport(pos)
		local ch = player.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then return false end
		charTpToken = charTpToken + 1
		local my = charTpToken
		local RTf = ENV.HalloweenRT
		if RTf then RTf.flyBusy = true end -- engine farm đứng yên khi đang bay, không kéo nhân vật về chỗ cũ
		local goal = pos + Vector3.new(0, 6, 0)
		-- đảo xa: dùng cổng dịch chuyển / Home Point của game để rút ngắn quãng bay (nếu bật "Use Portal")
		if (goal - hrp.Position).Magnitude > 900 and (cfg.Movement or {})["Use Portal"] ~= false and RTf and RTf.portalTravel then
			pcall(RTf.portalTravel, goal)
			ch = player.Character
			hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hrp or not hum or hum.Health <= 0 or charTpToken ~= my then
				if RTf and charTpToken == my then RTf.flyBusy = false end
				return false
			end
		end
		local mv = cfg.Movement or {}
		local speed = math.min(math.clamp(tonumber(mv["FastTween Speed"]) or 200, 100, 200), 200) -- tối đa 200 để server không kéo lại
		local changed = {}
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then changed[#changed + 1] = d; d.CanCollide = false end
		end
		local hold = Instance.new("BodyVelocity")
		hold.Velocity = Vector3.zero
		hold.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		hold.Parent = hrp
		local oldPlat = hum.PlatformStand
		hum.PlatformStand = true
		-- 3 chặng: lên cao -> bay ngang -> hạ xuống; mỗi khung hình đặt lại vị trí + xoá vận tốc
		local cruiseY = math.max(hrp.Position.Y, goal.Y) + 250
		local legs = { Vector3.new(hrp.Position.X, cruiseY, hrp.Position.Z), Vector3.new(goal.X, cruiseY, goal.Z), goal }
		local t0 = os.clock()
		local maxT = math.max(60, (goal - hrp.Position).Magnitude / speed * 1.6 + 30)
		local rot = hrp.CFrame - hrp.CFrame.Position
		for _, target in ipairs(legs) do
			while charTpToken == my and hrp.Parent and hum.Health > 0 and os.clock() - t0 < maxT do
				local delta = target - hrp.Position
				local dmag = delta.Magnitude
				charTpInfo.dist = (goal - hrp.Position).Magnitude
				if dmag <= 3 then break end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(dmag, speed * math.min(dt, 0.05))) * rot
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end
		local done = charTpToken == my and hrp.Parent ~= nil and hum.Health > 0
		if done then hrp.CFrame = CFrame.new(goal) * rot end
		-- dọn dẹp luôn chạy, kể cả khi bị hủy giữa đường
		pcall(function() hum.PlatformStand = oldPlat end)
		pcall(function() hold:Destroy() end)
		if hrp.Parent then hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero end
		charTpInfo.dist = nil
		if RTf and charTpToken == my then RTf.flyBusy = false; RTf.resetSpot = true end
		if not (cfg.Player and cfg.Player["Noclip"]) then
			for _, p in ipairs(changed) do if p.Parent then p.CanCollide = true end end
		end
		return done
	end

	-- Hàng nút bấm 1 lần (không hỏi xác nhận, dùng cho dịch chuyển)
	local function charButtonRow(card, rows, viName, enName, viVerb, enVerb, fn, cancelable)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, card)
		local lbl = label(row, "", 13, UDim2.fromOffset(0, 0), UDim2.new(1, -96, 1, 0))
		bi(lbl, viName, enName)
		rows[#rows + 1] = { frame = row, name = (viName .. " " .. enName):lower() }
		local btn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(88, 24),
			BackgroundColor3 = C.orange, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
			TextSize = 12, AutoButtonColor = true, Text = "",
		}, row)
		corner(btn, 6)
		local busy, running, cancelled, token = false, false, false, 0
		local function idle()
			busy = false
			btn.Text = isVI() and viVerb or enVerb
			btn.BackgroundColor3 = C.orange
		end
		idle()
		langRefreshers[#langRefreshers + 1] = function() if not busy then idle() end end
		btn.MouseButton1Click:Connect(function()
			if running and cancelable then -- đang bay: bấm lại = HỦY (nút đỏ thay cho "...")
				cancelled = true
				charTpToken = charTpToken + 1
				local RTc = ENV.HalloweenRT
				if RTc then RTc.flyBusy = false; RTc.resetSpot = true end
				return
			end
			if busy then return end
			busy, running, cancelled = true, true, false
			token = token + 1
			local my = token
			if cancelable then
				btn.BackgroundColor3 = Color3.fromRGB(220, 30, 30)
				btn.Text = isVI() and "✖ Hủy" or "✖ Cancel"
				task.spawn(function()
					while running and token == my and not cancelled do
						local d = charTpInfo.dist
						btn.Text = (isVI() and "✖ Hủy" or "✖ Cancel") .. (d and (" " .. math.floor(d)) or "")
						task.wait(0.25)
					end
				end)
			else
				btn.Text = "..."
			end
			task.spawn(function()
				local ok, res = pcall(fn)
				running = false
				local good = ok and res == true
				if cancelled then
					btn.Text = isVI() and "Đã hủy" or "Cancelled"
					btn.BackgroundColor3 = C.off
				else
					btn.Text = good and (isVI() and "Xong ✓" or "Done ✓") or (isVI() and "Lỗi" or "Error")
					btn.BackgroundColor3 = good and Color3.fromRGB(60, 150, 60) or C.off
				end
				task.wait(2)
				if token == my then idle() end
			end)
		end)
	end

	-- Ô thả xuống (chạm tiêu đề để mở / đóng, chạm 1 dòng để chọn); danh sách quét lại mỗi lần mở
	local function charDropdown(card, rows, viTitle, enTitle, key, getList, emptyVi, emptyEn)
		local ITEM_H, MAX_VIS = 30, 6
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, card)
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, row)
		local lbl = label(head, "", 14, UDim2.fromOffset(0, 0), UDim2.new(1, -30, 1, 0), C.sub, true)
		local chev = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1, Text = ">", TextColor3 = C.orange, Font = Enum.Font.GothamBold, TextSize = 14,
		}, head)
		local list = new("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.bg, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
		}, row)
		corner(list, 8)
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
		local isOpen, items = false, {}
		rows[#rows + 1] = { frame = row, name = (viTitle .. " " .. enTitle):lower() }

		local function title()
			local cur = charCfg[key]
			lbl.Text = (isVI() and viTitle or enTitle) .. ": " .. ((cur and cur ~= "") and cur or "-")
		end
		local function resize()
			local h = isOpen and (math.min(#items, MAX_VIS) * ITEM_H + (#items == 0 and ITEM_H or 0)) or 0
			list.Visible = isOpen
			list.Size = UDim2.new(1, 0, 0, h)
			row.Size = UDim2.new(1, 0, 0, isOpen and (42 + h) or 34)
			chev.Text = isOpen and "v" or ">"
		end
		local function rebuild()
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
			end
			items = getList()
			local found = false
			for _, n in ipairs(items) do if n == charCfg[key] then found = true end end
			if not found then charCfg[key] = items[1] or "" end -- giá trị cũ không có ở sea này: về mục đầu
			if #items == 0 then
				local e = label(list, isVI() and emptyVi or emptyEn, 12, UDim2.fromOffset(8, 0), UDim2.new(1, -8, 0, ITEM_H), C.sub)
				e.LayoutOrder = 0
			end
			for i, name in ipairs(items) do
				local b = new("TextButton", {
					LayoutOrder = i, Size = UDim2.new(1, 0, 0, ITEM_H), BackgroundTransparency = 1, AutoButtonColor = false,
					Text = "  " .. name, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextSize = 14,
					TextColor3 = (charCfg[key] == name) and C.orange or C.text,
				}, list)
				b.MouseButton1Click:Connect(function()
					charCfg[key] = name
					isOpen = false
					title(); resize()
				end)
			end
		end
		head.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			if isOpen then rebuild() end
			title(); resize()
		end)
		rebuild(); title(); resize()
		langRefreshers[#langRefreshers + 1] = title
		return row
	end

	-- ---------- LOCALPLAYER (v23): xem vật phẩm, mở shop / title / màu, chỉ số, đội, xuyên vật thể, NPC, đảo ----------
	customPages.Character = function(section)
		local colL, colR, rows = newPage(section)
		cfg.Stats = cfg.Stats or {}
		if charCfg["Show Item"] == nil then charCfg["Show Item"] = false end

		local function call(...)
			local r = getRemote("CommF_") or getRemote("CommonF")
			if not r then return false end
			local a = table.pack(...)
			return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
		end
		local function say(vi, en)
			if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, "LocalPlayer", isVI() and vi or en, 4) end
		end

		-- Show Item: liệt kê vật phẩm trong kho + túi đồ
		local itemCard = makeCard(colL, "Show Item", "Show Item")
		addRow(itemCard, "Character", "Show Item", charCfg["Show Item"] == true, rows)
		local listHolder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 100 }, itemCard)
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, listHolder)
		local function collectItems()
			local out, seen = {}, {}
			local function add(name, count)
				if not name or name == "" or seen[name] then return end
				seen[name] = true
				out[#out + 1] = (count and count > 1) and (name .. "  x" .. count) or name
			end
			local ok, inv = call("getInventory")
			if ok and type(inv) == "table" then
				for _, it in pairs(inv) do
					if type(it) == "table" then
						local nm = it.Name or it.name
						if nm then add(tostring(nm), tonumber(it.Count or it.count)) end
					elseif type(it) == "string" then
						add(it)
					end
				end
			end
			for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
				if holder then
					for _, t in ipairs(holder:GetChildren()) do if t:IsA("Tool") then add(t.Name) end end
				end
			end
			table.sort(out)
			return out
		end
		local function refreshItems()
			for _, c in ipairs(listHolder:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
			if not charCfg["Show Item"] then listHolder.Visible = false return end
			listHolder.Visible = true
			local items = collectItems()
			if #items == 0 then items = { isVI() and "(chưa có vật phẩm / server không trả kho)" or "(no items / server returned nothing)" } end
			for i = 1, math.min(#items, 80) do
				local l = label(listHolder, items[i], 12, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 18), C.text)
				l.LayoutOrder = i
			end
		end
		Hooks["Show Item"] = function() task.spawn(refreshItems) end

		-- Mở giao diện có sẵn của game (Main.FruitShop / Titles / Colors). Tên GUI + remote theo trí nhớ, chưa kiểm chứng trong game.
		local function openMain(guiName, vi, en, prepare)
			if prepare then prepare() end
			local main = playerGui:FindFirstChild("Main")
			local g = main and main:FindFirstChild(guiName)
			if not g then say("Không thấy giao diện " .. vi, "Could not find the " .. en .. " window") return false end
			g.Visible = true
			return true
		end
		local openCard = makeCard(colL, "Shop", "Shop")
		charButtonRow(openCard, rows, "Open Devil Fruit Shop", "Open Devil Fruit Shop", "Open", "Open", function()
			return openMain("FruitShop", "shop trái", "fruit shop", function() call("GetFruits", false) end)
		end)
		charButtonRow(openCard, rows, "Open Devil Fruit Shop Mirage", "Open Devil Fruit Shop Mirage", "Open", "Open", function()
			return openMain("FruitShop", "shop trái Mirage", "Mirage fruit shop", function() call("GetFruits", true) end)
		end)
		charButtonRow(openCard, rows, "Open Title", "Open Title", "Open", "Open", function()
			return openMain("Titles", "Title", "Titles", function() call("getTitles") end)
		end)
		charButtonRow(openCard, rows, "Open Color", "Open Color", "Open", "Open", function()
			return openMain("Colors", "bảng màu", "color window")
		end)

		-- Chỉ số
		local statCard = makeCard(colL, "Select Stats", "Select Stats")
		addRow(statCard, "Stats", "Auto Stats", cfg.Stats["Auto Stats"] == true, rows)
		for _, k in ipairs({ "Melee", "Defense", "Sword", "Gun", "Fruit" }) do
			addRow(statCard, "Stats", "Stat " .. k, cfg.Stats["Stat " .. k] == true, rows)
		end

		-- Đội + xuyên vật thể
		local teamCard = makeCard(colR, "Team", "Team")
		charDropdown(teamCard, rows, "Select Team", "Select Team", "Select Team", function() return { "Pirates", "Marines" } end, "", "")
		charButtonRow(teamCard, rows, "Change Team", "Change Team", "Change", "Change", function()
			return (call("SetTeam", charCfg["Select Team"]))
		end)
		addRow(teamCard, "Player", "Noclip", cfg.Player and cfg.Player["Noclip"] or false, rows)

		-- NPC
		local npcCard = makeCard(colR, "NPC", "NPCs")
		charDropdown(npcCard, rows, "Select NPC", "Select NPC", "Select Npc", charScanNPCs, "Không thấy NPC ở sea này", "No NPC found in this sea")
		charButtonRow(npcCard, rows, "Teleport To NPC", "Teleport To NPC", "Go", "Go", function()
			local name = charCfg["Select Npc"]
			local pos = name and charFindNPC(name)
			if not pos then say("Không tìm thấy vị trí NPC (chưa tải map?)", "NPC position not found (map not loaded?)") return false end
			return charTeleport(pos)
		end, true)

		-- Ngôn ngữ (chuyển từ tab Cài đặt sang đây)
		local langCard = makeCard(colR, "Language", "Language")
		addRow(langCard, "Setting", "Language", cfg.Setting["Language"], rows)

		-- Dừng bay (làm lại): bấm 1 lần là dừng HẲN.
		--  * huỷ mọi vòng bay đang chạy (farm, nhận nhiệm vụ, boss, raid, dịch chuyển tab Nhân vật...)
		--  * tắt các công tắc tự bay (Start Farm, Auto Farm..., Summon..., Fly) và đổi lại hình công tắc trên menu
		--  * gỡ BodyVelocity / BodyPosition / BodyGyro, bỏ neo, về trạng thái đứng bình thường
		local flyCard = makeCard(colR, "Fly", "Fly")
		charButtonRow(flyCard, rows, "Dừng bay (Click)", "Stop Fly (Click)", "Stop", "Stop", function()
			ENV.HalloweenRT = ENV.HalloweenRT or {}
			local RT = ENV.HalloweenRT
			RT.stopStamp = os.clock() -- mọi vòng bay bắt đầu TRƯỚC lúc này tự thoát
			charTpToken = charTpToken + 1
			RT.flyBusy, RT.bossSummoning, RT.seaFighting = false, false, false
			RT.resetSpot, RT.travelSince, RT.atSpawnSince = true, nil, nil
			local offKeys = { "Fly" }
			for secName, sec in pairs(cfg) do
				if type(sec) == "table" and secName ~= "Setting" and secName ~= "Customize" and secName ~= "Setting Farm" then
					for k, v in pairs(sec) do
						if v == true and type(k) == "string" and not k:find("^Ignore") and (k:find("^Start Farm") or k:find("^Auto Farm") or k:find("^Summon")
							or k:find("^Auto Elite") or k:find("^Auto Collect") or k:find("^Auto Chest") or k == "Fly") then
							sec[k] = false
							local list = ENV.HalloweenPaint and ENV.HalloweenPaint[secName .. "|" .. k]
							if list then for _, f in ipairs(list) do pcall(f, false) end end
							fireHook(k)
						end
					end
				end
			end
			if ENV.HalloweenStopFly then pcall(ENV.HalloweenStopFly) end
			local ch = player.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hrp then return false end
			for _, o in ipairs(hrp:GetChildren()) do
				if o:IsA("BodyVelocity") or o:IsA("BodyPosition") or o:IsA("BodyGyro") or o:IsA("BodyForce") or o:IsA("LinearVelocity")
					or o:IsA("AlignPosition") or o:IsA("AlignOrientation") or o:IsA("VectorForce") then o:Destroy() end
			end
			pcall(function() hrp.Anchored = false end)
			if hum then hum.PlatformStand = false; hum.Sit = false end
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			if ENV.HalloweenNotify then ENV.HalloweenNotify("Fly", isVI() and "Đã dừng bay và tắt các chế độ tự bay / farm" or "Stopped flying and turned off auto-fly / farm modes", 3) end
			return true
		end)

		-- Đảo
		local isleCard = makeCard(colR, "Island", "Island")
		charDropdown(isleCard, rows, "Select Island", "Select Island", "Select Island", charScanIslands, "Không thấy đảo ở sea này", "No island found in this sea")
		charButtonRow(isleCard, rows, "Teleport To Island", "Teleport To Island", "Go", "Go", function()
			local name = charCfg["Select Island"]
			local pos = name and charFindIsland(name)
			if not pos then return false end
			return charTeleport(pos)
		end, true)
		charButtonRow(isleCard, rows, "Teleport Mirage", "Teleport Mirage", "Go", "Go", function()
			local pos = charFindByNeedle({ "mirage", "mystic" })
			if not pos then say("Đảo Mirage chưa xuất hiện", "Mirage Island has not spawned") return false end
			return charTeleport(pos)
		end, true)
		charButtonRow(isleCard, rows, "Teleport Prehistoric Island", "Teleport Prehistoric Island", "Go", "Go", function()
			local pos = charFindByNeedle({ "prehistoric" })
			if not pos then say("Đảo Tiền Sử chưa xuất hiện", "Prehistoric Island has not spawned") return false end
			return charTeleport(pos)
		end, true)
		charButtonRow(isleCard, rows, "Reset rồi bay tới đảo đã chọn", "Reset then fly to selected island", "Go", "Go", function()
			local name = charCfg["Select Island"]
			if not name or name == "" then say("Chưa chọn đảo", "No island selected") return false end
			local old = player.Character
			local hum0 = old and old:FindFirstChildOfClass("Humanoid")
			if not hum0 or hum0.Health <= 0 then return false end
			charTpToken = charTpToken + 1
			local myTok = charTpToken
			if ENV.HalloweenHaltFarm then pcall(ENV.HalloweenHaltFarm) end
			hum0.Health = 0
			local t0, new = os.clock(), nil
			repeat
				task.wait(0.3)
				local c = player.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if c and c ~= old and h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") then new = c end
			until new or os.clock() - t0 > 25 or charTpToken ~= myTok
			if charTpToken ~= myTok or not new then return false end
			task.wait(2) -- chờ map tải quanh điểm hồi sinh
			if charTpToken ~= myTok then return false end
			local pos = charFindIsland(name)
			if not pos then say("Không thấy đảo ở sea này", "No island found in this sea") return false end
			return charTeleport(pos)
		end, true)
	end

	-- ---------- HOLD AND SELECT SKILL (v23): tách khỏi Setting Farm ----------
	customPages.Skills = function(section)
		local colL, colR, rows = newPage(section)
		local sk = cfg.Skills
		local sel = makeCard(colL, "Select Skill", "Select Skill")
		local KINDS = {
			{ "Select Skills Blox Fruit", "Trái ác quỷ (Blox Fruit)", "Blox Fruit", { "Z", "X", "C", "V", "F" } },
			{ "Select Skills Melee", "Cận chiến (Melee)", "Melee", { "Z", "X", "C", "V" } },
			{ "Select Skills Sword", "Kiếm (Sword)", "Sword", { "Z", "X", "C", "V" } },
			{ "Select Skills Gun", "Súng (Gun)", "Gun", { "Z", "X", "C", "V" } },
		}
		for _, kind in ipairs(KINDS) do
			sk[kind[1]] = sk[kind[1]] or {}
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1 }, sel)
			local lbl = label(row, "", 13, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 24), C.text, true)
			bi(lbl, kind[2], kind[3])
			local bar = new("Frame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, row)
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
			for i, k in ipairs(kind[4]) do
				local b = new("TextButton", {
					LayoutOrder = i, Size = UDim2.fromOffset(40, 28), Text = k, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
				}, bar)
				corner(b, 6)
				stroke(b, C.border, 1)
				local function paint()
					local on = sk[kind[1]][k] == true
					b.BackgroundColor3 = on and C.orange or C.bg
					b.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
				end
				paint()
				b.MouseButton1Click:Connect(function()
					sk[kind[1]][k] = not (sk[kind[1]][k] == true)
					paint()
				end)
			end
			rows[#rows + 1] = { frame = row, name = (kind[2] .. " " .. kind[3]):lower() }
		end

		local hold = makeCard(colR, "Hold Skill", "Hold Skill")
		addRow(hold, "Skills", "Holding Skill", sk["Holding Skill"] == true, rows)
		for _, k in ipairs({ "Hold Z", "Hold X", "Hold C", "Hold V" }) do
			addRow(hold, "Skills", k, tonumber(sk[k]) or 0, rows)
		end
		local mode = makeCard(colR, "Skill Mode", "Skill Mode")
		local sf = cfg["Setting Farm"]
		addRow(mode, "Setting Farm", "Use Skills + M1", sf["Use Skills + M1"] == true, rows)
		addRow(mode, "Setting Farm", "Use skill fast dont hold", sf["Use skill fast dont hold"] == true, rows)
		addRow(mode, "Setting Farm", "Skill Delay", tonumber(sf["Skill Delay"]) or 0, rows)
	end

	-- ---------- STATUS AND SERVER (v23) ----------
	do
		local TeleportService = game:GetService("TeleportService")
		local HttpService = game:GetService("HttpService")
		local UUID = "%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x"
		local stCfg = cfg.Status
		if stCfg["Spam Join"] == nil then stCfg["Spam Join"] = false end
		if stCfg["Input JobId"] == nil then stCfg["Input JobId"] = "" end

		local function say(vi, en)
			if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, "Server", isVI() and vi or en, 4) end
		end
		-- Nhận JobId (UUID): dán nguyên đoạn chữ cũng được, script tự lấy chuỗi UUID trong đó
		local function parseJobId(text)
			text = tostring(text or "")
			local id = text:match(UUID)
			if id then return id end
			local raw = (text:gsub("%s", ""):gsub("[\"']", ""))
			if #raw >= 8 then return raw end
			return nil
		end
		local function httpGet(url)
			local ok, body = pcall(function() return game:HttpGet(url) end)
			if ok and type(body) == "string" and body ~= "" then return body end
			local req = (type(syn) == "table" and syn.request) or http_request or request
			if type(req) == "function" then
				local ok2, res = pcall(req, { Url = url, Method = "GET" })
				if ok2 and type(res) == "table" and type(res.Body) == "string" then return res.Body end
			end
		end
		local function fetchServers(order)
			local list, cursor = {}, ""
			for _ = 1, 3 do
				local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s"):format(game.PlaceId, order, cursor ~= "" and ("&cursor=" .. cursor) or "")
				local body = httpGet(url)
				if not body then break end
				local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
				if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
				for _, sv in ipairs(data.data) do
					local playing, maxp = tonumber(sv.playing) or 0, tonumber(sv.maxPlayers) or 12
					if sv.id and sv.id ~= game.JobId and playing < maxp - 1 then list[#list + 1] = { id = sv.id, playing = playing } end
				end
				if type(data.nextPageCursor) ~= "string" then break end
				cursor = data.nextPageCursor
			end
			return list
		end
		local function joinId(id)
			if not id or id == game.JobId then return false end
			return (pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, player) end))
		end
		local hopping = false
		local function hopWith(lessPeople)
			if hopping then return false end
			hopping = true
			task.delay(15, function() hopping = false end)
			local list = fetchServers("Asc") -- Asc = server ít người trước
			if #list == 0 then
				say("Không lấy được danh sách server", "Could not get the server list")
				hopping = false
				return false
			end
			local pick
			if lessPeople then
				table.sort(list, function(a, b) return a.playing < b.playing end)
				local lowest = list[1].playing
				local pool = {}
				for _, s in ipairs(list) do if s.playing <= lowest + 1 then pool[#pool + 1] = s end end
				pick = pool[math.random(#pool)]
			else
				pick = list[math.random(#list)]
			end
			say("Đang sang server (" .. pick.playing .. " người)", "Hopping to a server (" .. pick.playing .. " players)")
			return joinId(pick.id)
		end

		-- Spam Join: cứ vài giây lại thử vào JobId đã nhập cho tới khi vào được
		task.spawn(function()
			while gui.Parent do
				if stCfg["Spam Join"] then
					local id = parseJobId(stCfg["Input JobId"])
					if id and id ~= game.JobId then joinId(id) end
					task.wait(2.5)
				else
					task.wait(0.5)
				end
			end
		end)
		pcall(function()
			TeleportService.TeleportInitFailed:Connect(function(_, result)
				if stCfg["Spam Join"] then say("Vào server lỗi: " .. tostring(result), "Join failed: " .. tostring(result)) end
			end)
		end)

		local function inputRow(card, rows, viName, enName, placeholder)
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1 }, card)
			local lbl = label(row, "", 12, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 28))
			bi(lbl, viName, enName)
			lbl.TextWrapped = true
			lbl.TextTruncate = Enum.TextTruncate.None
			local box = new("TextBox", {
				Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.bg,
				Text = tostring(stCfg["Input JobId"] or ""), PlaceholderText = placeholder or "", PlaceholderColor3 = C.sub,
				TextColor3 = C.yellow, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			corner(box, 6)
			stroke(box, C.border, 1)
			box.FocusLost:Connect(function() stCfg["Input JobId"] = box.Text end)
			rows[#rows + 1] = { frame = row, name = (viName .. " " .. enName):lower() }
			return box
		end

		-- Trang Status And Server (đặt ở cuối khối vì dùng charButtonRow)
		customPages.Status = function(section)
			-- v22.7: Trang chủ = thống kê máy chủ + nhân vật (ô thông tin), bên dưới giữ thẻ Sự kiện / Máy chủ như cũ
			local page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pageHolder)
			local rows = {}
			pages[section] = { frame = page, rows = rows }
			local scroll = new("ScrollingFrame", {
				BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			}, page)
			new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
			local ord = 0
			local function heading(vi, en)
				ord = ord + 1
				local h = label(scroll, "", 13, UDim2.new(), UDim2.new(1, 0, 0, 22), C.sub, true)
				h.LayoutOrder = ord
				bi(h, vi, en)
			end
			local function grid(tiles)
				ord = ord + 1
				local g = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = ord }, scroll)
				new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, 66), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, g)
				for i, t in ipairs(tiles) do
					local tile = new("Frame", { BackgroundColor3 = C.card, LayoutOrder = i }, g)
					corner(tile, 10)
					stroke(tile, C.border, 1)
					local lbl = label(tile, "", 11, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 16), C.sub)
					bi(lbl, t[1], t[2])
					local val = new("TextLabel", {
						BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 24), Font = Enum.Font.GothamBold,
						TextSize = 15, Text = "...", TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					}, tile)
					rows[#rows + 1] = { frame = tile, name = (t[1] .. " " .. t[2]):lower() }
					statusRows[#statusRows + 1] = { label = val, fn = t[3] }
				end
			end
			local function dur(sec)
				sec = math.max(0, math.floor(sec))
				local h, m, sc = sec // 3600, (sec // 60) % 60, sec % 60
				if isVI() then
					if h > 0 then return string.format("%d giờ %d phút %d giây", h, m, sc) end
					return string.format("%d phút %d giây", m, sc)
				end
				if h > 0 then return string.format("%d Hr(s), %d Min(s), %d Sec(s)", h, m, sc) end
				return string.format("%d Minute(s), %d Second(s)", m, sc)
			end
			local cache = {} -- giá trị hỏi server (không chặn giao diện): hỏi lại sau mỗi N giây
			local function ask(key, every, fn)
				local c = cache[key]
				if not c then c = { at = -1e9 }; cache[key] = c end
				if os.clock() - c.at > every then
					c.at = os.clock()
					task.spawn(function() local ok, v = pcall(fn); if ok then c.v = v end end)
				end
				return c.v
			end
			local function mark(v) return v and "✔" or "✘", v end

			heading("Thống kê máy chủ", "Server stats")
			grid({
				{ "Place Id", "Place Id", function() return tostring(game.PlaceId), false end },
				{ "Thời gian phiên", "Session time", function() return dur(time()), false end },
				{ "Tuổi máy chủ", "Server age", function() return dur(workspace.DistributedGameTime), false end },
			})
			heading("Thống kê nhân vật", "Character stats")
			grid({
				{ "Cấp độ", "Level", function()
					local d = player:FindFirstChild("Data")
					local lv = d and d:FindFirstChild("Level")
					return lv and tostring(lv.Value) or "?", false
				end },
				{ "Tiến độ Elite", "Elite Progress", function()
					local n = ask("elite", 20, function()
						local r = getRemote("CommF_")
						return r and tonumber(r:InvokeServer("EliteHunter", "Progress"))
					end)
					return n and tostring(n) or "?", false
				end },
				{ "Cấp Ken", "Ken Level", function()
					local vr = player:FindFirstChild("VisionRadius")
					return vr and (tostring(math.floor(tonumber(vr.Value) or 0)) .. " / 5000") or "?", false
				end },
				{ "Cake Prince", "Cake Prince", function()
					if mobPresent({ "Cake Prince" }) then return presence(true) end
					-- số quái còn phải đánh (cách server trả lời theo trí nhớ, chưa kiểm chứng): không đọc được thì hiện "?"
					local n = ask("cake", 8, function()
						local r = getRemote("CommF_")
						local res = r and r:InvokeServer("CakePrinceSpawner")
						return res ~= nil and tonumber(tostring(res):match("%d+")) or nil
					end)
					return n and ((isVI() and "Còn " or "Left: ") .. n) or "?", false
				end },
				{ "Đảo Mirage", "Mirage Island", function() return mark(findIn(workspace:FindFirstChild("Map"), "mystic") ~= nil) end },
				{ "Trăng", "Moon", function()
					-- đọc đúng mặt trăng đang có trong server: quét mọi Sky trong Lighting, ưu tiên cái có id trăng đã biết
					local id
					for _, o in ipairs(Lighting:GetChildren()) do
						if o:IsA("Sky") then
							local n = tostring(o.MoonTextureId):match("(%d%d%d%d%d+)")
							if n and (not id or MOON[n]) then id = n end
						end
					end
					if not id then return "?", false end
					local ct = Lighting.ClockTime
					local night = ct >= 18 or ct < 5.5
					local phase = MOON[id] or ((isVI() and "Trăng lạ " or "Unknown moon ") .. id)
					return phase .. (night and (isVI() and " (đêm)" or " (night)") or (isVI() and " (ngày)" or " (day)")), MOON[id] == "100%" and night
				end },
				{ "Đảo Tiền Sử", "Prehistoric Island", function() return mark(findIn(workspace:FindFirstChild("Map"), "prehistoric") ~= nil) end },
				{ "Boss thức tỉnh", "Awakened Bosses", function()
					local on = (cfg.Boss or {})["Auto Awakened Bosses"] == true
					return on and (isVI() and "Đang bật" or "On") or (isVI() and "Đang tắt" or "Off"), on
				end },
				{ "Chủng tộc", "Race", function()
					local d = player:FindFirstChild("Data")
					local r = d and d:FindFirstChild("Race")
					return r and tostring(r.Value) or "?", false
				end },
				{ "Trạng thái Spy", "Spy Status", function()
					-- KHÔNG gọi remote InfoLeviathan ở đây: lệnh đó là lệnh MUA tin (tốn Fragments). Chỉ đọc dấu hiệu có sẵn trong server.
					local map = workspace:FindFirstChild("Map")
					if findIn(workspace:FindFirstChild("SeaBeasts"), "leviathan") then return isVI() and "Leviathan đã ra" or "Leviathan is out", true end
					if findIn(map, "frozen") then return isVI() and "Đã mở Frozen Dimension" or "Frozen Dimension is open", true end
					return isVI() and "Chưa có tin" or "No info yet", false
				end },
				{ "Hạng tộc V4", "Race Tier", function()
					-- Chỉ ĐỌC chữ game đang hiển thị (dạng "Tier 7"), không gọi remote. Không thấy thì hiện tên tộc.
					local t = ask("tier", 15, function()
						local pg = player:FindFirstChildOfClass("PlayerGui")
						if not pg then return nil end
						for _, d in ipairs(pg:GetDescendants()) do
							if d:IsA("TextLabel") and d.Visible and d.Text ~= "" and #d.Text < 40 then
								local n = d.Text:match("[Tt]ier%s*:?%s*(%d+)") or d.Text:match("[Hh]ạng%s*:?%s*(%d+)")
								if n then return tonumber(n) end
							end
						end
						return nil
					end)
					if t then return "Tier " .. t .. " / 10", t >= 10 end
					local dd = player:FindFirstChild("Data")
					local r = dd and dd:FindFirstChild("Race")
					return r and tostring(r.Value) or "?", false
				end },
			})
			ord = ord + 1
			local both = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = ord }, scroll)
			local colL = new("Frame", { Size = UDim2.new(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, both)
			new("UIListLayout", { Padding = UDim.new(0, 8) }, colL)
			local colR = new("Frame", { Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, both)
			new("UIListLayout", { Padding = UDim.new(0, 8) }, colR)

			local timer = makeCard(colL, "Timer", "Timer")
			addStatusRow(timer, rows, "Fist of Darkness / God's Chalice: server đã đủ 4 tiếng chưa (dự tính)", "Fist of Darkness / God's Chalice: server 4h old yet? (estimate)", function()
				if hasItem("Fist of Darkness") or hasItem("God's Chalice") then return presence(true) end
				local need = 4 * 3600 -- server cần chạy đủ 4 tiếng
				local up = workspace.DistributedGameTime
				if up >= need then return isVI() and "Server đã đủ 4 tiếng" or "Server is over 4 hours old", true end
				local left = need - up
				return string.format((isVI() and "Chưa đủ 4 tiếng, còn ~%d:%02d:%02d" or "Under 4h, ~%d:%02d:%02d left"), left // 3600, (left % 3600) // 60, left % 60), false
			end)

			local ev = makeCard(colL, "Events", "Events")
			addStatusRow(ev, rows, "Elite Hunter", "Elite Hunter", function() return presence(mobPresent({ "Diablo", "Urban", "Deandre" })) end)
			addStatusRow(ev, rows, "Tyrant Eyes", "Tyrant Eyes", function()
				if mobPresent({ "Tyrant of the Skies" }) then return presence(true) end
				local n, en = 0, workspace:FindFirstChild("Enemies")
				if en then
					for _, m in ipairs(en:GetChildren()) do
						local nm = m.Name:lower()
						if nm:find("tyrant", 1, true) and nm:find("eye", 1, true) then n = n + 1 end
					end
				end
				return (isVI() and "Mắt còn: " or "Eyes left: ") .. n, n > 0
			end)
			addStatusRow(ev, rows, "Leviathan", "Leviathan", function() return presence(findIn(workspace:FindFirstChild("SeaBeasts"), "leviathan") ~= nil) end)

			local sv = makeCard(colR, "Server", "Server")
			inputRow(sv, rows, "Input JobId", "Input JobId", "JobId")
			addRow(sv, "Status", "Spam Join", stCfg["Spam Join"] == true, rows)
			charButtonRow(sv, rows, "Join JobId", "Join JobId", "Join", "Join", function()
				local id = parseJobId(stCfg["Input JobId"])
				if not id then say("Chưa nhập JobId hợp lệ", "Enter a valid JobId first") return false end
				return joinId(id)
			end)
			charButtonRow(sv, rows, "Copy JobId", "Copy JobId", "Copy", "Copy", function()
				if type(setclipboard) == "function" then setclipboard(game.JobId) return true end
				if type(toclipboard) == "function" then toclipboard(game.JobId) return true end
				say("Executor không hỗ trợ copy. JobId: " .. game.JobId, "Executor has no clipboard. JobId: " .. game.JobId)
				return false
			end)
			charButtonRow(sv, rows, "Hop Server", "Hop Server", "Hop", "Hop", function() return hopWith(false) end)
			charButtonRow(sv, rows, "Hop Server Less People", "Hop Server Less People", "Hop", "Hop", function() return hopWith(true) end)
		end
	end
end

local tabButtons = {}
local function selectTab(section)
	if current then
		pages[current].frame.Visible = false
		local ob = tabButtons[current]
		ob.BackgroundTransparency = 1
		local bar0 = ob:FindFirstChild("Bar"); if bar0 then bar0.Visible = false end
	end
	if not pages[section] then (customPages[section] or buildPage)(section) end
	current = section
	pages[section].frame.Visible = true
	if MENU.pageTitle then MENU.pageTitle.Text = tabName(section) end
	local nb = tabButtons[section]
	nb.BackgroundTransparency = 0.7 -- mục đang chọn: nền nhạt + vạch vàng bên trái (menu mẫu)
	local bar1 = nb:FindFirstChild("Bar"); if bar1 then bar1.Visible = true end
	search.Text = ""
end

-- Đưa mọi tuỳ chọn về giá trị mặc định ban đầu (ENV.HalloweenDefaults), áp dụng ngay (gọi hook), rồi dựng lại các trang menu.
ENV.HalloweenResetDefaults = function()
	local defs = ENV.HalloweenDefaults
	if type(defs) ~= "table" then return end
	local KEEP = { -- dữ liệu riêng của người dùng: không đặt lại
		Setting = { ["Language"] = true, ["Script URL"] = true, ["Script File"] = true, ["Auto Load Script"] = true },
		Webhook = { ["Fruit Webhook URL"] = true },
	}
	local function copy(v)
		if type(v) ~= "table" then return v end
		local t = {}
		for k, x in pairs(v) do t[k] = copy(x) end
		return t
	end
	local changed = {}
	for sectionName, sectionDef in pairs(defs) do
		local live = cfg[sectionName]
		if type(sectionDef) == "table" and type(live) == "table" then
			for key, dv in pairs(sectionDef) do
				if not (KEEP[sectionName] and KEEP[sectionName][key]) then
					if type(dv) == "table" then
						live[key] = copy(dv)
					elseif live[key] ~= dv then
						live[key] = dv
						changed[#changed + 1] = key
					end
				end
			end
		end
	end
	if type(cfg.Farm) == "table" then cfg.Farm["Auto Accept Quest Level"] = true; cfg.Farm["Auto Quest"] = true; cfg.Farm["Accept Quest Once"] = true end
	for _, key in ipairs(changed) do fireHook(key) end
	-- dựng lại các trang để công tắc / ô số hiện đúng giá trị mới
	local cur = current
	for name, p in pairs(pages) do
		pcall(function() p.frame:Destroy() end)
		pages[name] = nil
	end
	current = nil
	selectTab(cur or "Farm")
	if applyLanguage then pcall(applyLanguage) end
	if ENV.HalloweenNotify then
		ENV.HalloweenNotify("Setting", isVI() and "Đã đưa tất cả tuỳ chọn về mặc định." or "All options were reset to default.", 5)
	end
end

search:GetPropertyChangedSignal("Text"):Connect(function()
	if not current then return end
	local q = search.Text:lower()
	for _, r in ipairs(pages[current].rows) do
		r.frame.Visible = (q == "" or r.name:find(q, 1, true) ~= nil) and (not r.show or r.show())
	end
end)

local order = { -- v22.8: thứ tự giống video mẫu
	"Shop", "Status", "Character", "Setting Farm", "Skills", "Farm", "Stack Farming", "Boss",
	"Fruit", "SeaEvent", "Race", "Items", "Prehistoric", "ESP", "PvP", "Webhook", "Setting",
	"Hop", "Misc",
	"Melee", "Escape", "Stats", "Player", "Movement", "Quest", "Sword", "Inventory", "Haki", "Observation", "Draco", -- (các mục này đã gộp vào tab khác nên không hiện)
}
local icons = {
	Shop = "🛒", Status = "🏠", Character = "🧍", Skills = "🎯",
	Setting = "🌐", Farm = "🌾", ["Stack Farming"] = "📚", ["Setting Farm"] = "⚙", PvP = "⚔", Player = "👤",
	Movement = "📍", Quest = "📜", Boss = "💀", Fruit = "🍎", Sword = "🗡", Raid = "🔥",
	Fishing = "🎣", Chest = "📦", Items = "🎒", Hop = "🔄", ESP = "👁", Webhook = "🔔", Misc = "🎃",
	Escape = "🛡", Stats = "📊", Inventory = "🎒", Observation = "👁", Race = "🧬",
	SeaEvent = "🌊", Leviathan = "🐋", Mirage = "🌫", Kitsune = "🦊", Prehistoric = "🌋",
}

for _, section in ipairs(order) do
	if type(cfg[section]) == "table" and not MERGED[section] then
		local b = new("TextButton", {
			Size = UDim2.new(1, -4, 0, 34), BackgroundColor3 = C.card, BackgroundTransparency = 1, AutoButtonColor = false,
			Text = tabName(section), TextColor3 = C.text,
			Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, tabList)
		new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 6) }, b)
		corner(b, 6)
		new("Frame", { Name = "Bar", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -10, 0.5, 0), Size = UDim2.fromOffset(4, 20), BackgroundColor3 = C.orange, BorderSizePixel = 0, Visible = false }, b)
		tabButtons[section] = b
		b.MouseButton1Click:Connect(function() selectTab(section) end)
	end
end

applyLanguage = function()
	for section, b in pairs(tabButtons) do
		b.Text = tabName(section)
	end
	sideSearch.PlaceholderText = isVI() and "Tìm mục hoặc chức năng" or "Search section or Function"
	if MENU.pageTitle and current then MENU.pageTitle.Text = tabName(current) end
	for _, ct in ipairs(cardTitles) do ct.label.Text = tabName(ct.section) end
	for _, l in ipairs(localized) do l.label.Text = isVI() and l.vi or l.en end
	for _, f in ipairs(langRefreshers) do pcall(f) end
	search.PlaceholderText = isVI() and "Tìm kiếm" or "Search"
end
applyLanguage()
sideSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local q = sideSearch.Text:lower()
	for section, b in pairs(tabButtons) do
		b.Visible = q == "" or tabName(section):lower():find(q, 1, true) ~= nil or section:lower():find(q, 1, true) ~= nil
	end
	search.Text = sideSearch.Text -- đồng thời lọc các chức năng ở trang đang mở
end)
MENU.gotoTab = selectTab
selectTab("Status")

-- ===== Thông báo kiểu toast (góc dưới bên phải): logo Halloween + tiêu đề + nội dung + nút X =====
-- Dùng: ENV.HalloweenNotify("Tiêu đề phụ", "Nội dung", 6)  (giây; 0 = không tự tắt)
local notify
do
	local TOAST_MAX = 4
	local vp = gui.AbsoluteSize
	local W = math.clamp((vp.X > 0 and vp.X or 700) - 24, 240, 340)
	local holder = new("Frame", {
		Name = "HalloweenToasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.new(0, W, 1, -24), BackgroundTransparency = 1, Active = false, ZIndex = 200,
	}, gui)
	new("UIListLayout", {
		Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
	}, holder)
	local counter = 0

	notify = function(subtitle, text, duration)
		counter = counter + 1
		-- giữ tối đa TOAST_MAX thông báo: bỏ cái cũ nhất
		local existing = {}
		for _, c in ipairs(holder:GetChildren()) do
			if c:IsA("Frame") then existing[#existing + 1] = c end
		end
		table.sort(existing, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		while #existing >= TOAST_MAX do existing[1]:Destroy(); table.remove(existing, 1) end

		local wrap = new("Frame", {
			LayoutOrder = counter, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, ZIndex = 200,
		}, holder)
		local card = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(0, W + 20, 0, 0),
			BackgroundColor3 = C.bg, BackgroundTransparency = 0.05, ZIndex = 201,
		}, wrap)
		corner(card, 12)
		stroke(card, C.border, 2)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12),
		}, card)
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

		local head = new("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 202 }, card)
		local icon = new("ImageLabel", {
			Size = UDim2.fromOffset(34, 34), BackgroundColor3 = LOGO_ORANGE, Image = "rbxassetid://105974078675706",
			ScaleType = Enum.ScaleType.Fit, ZIndex = 203,
		}, head)
		corner(icon, 17)
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44 - 30, 1, 0),
			Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.text, RichText = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 203,
			Text = '<font color="#FF8C14">Halowin</font> ' .. (subtitle or ""),
		}, head)
		local close = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1, Text = "✕", TextColor3 = C.text, Font = Enum.Font.GothamBold,
			TextSize = 18, ZIndex = 204,
		}, head)
		new("TextLabel", {
			LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.text, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 202,
			Text = text or "",
		}, card)

		TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
		local dismissed = false
		local function dismiss()
			if dismissed then return end
			dismissed = true
			local tw = TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0, W + 20, 0, 0) })
			tw.Completed:Connect(function() if wrap.Parent then wrap:Destroy() end end)
			tw:Play()
		end
		close.MouseButton1Click:Connect(dismiss)
		local secs = duration == nil and 6 or duration
		if secs > 0 then task.delay(secs, dismiss) end
		return dismiss -- gọi để tắt thông báo bằng code
	end
end
-- v22.5: chống thông báo lặp (cùng tiêu đề + nội dung trong 8 giây chỉ hiện 1 lần, áp dụng cho farm boss / Sea Event / các tab khác)
local lastNote = {}
ENV.HalloweenNotify = function(...)
	local a = { ... }
	local key = tostring(a[1]) .. "|" .. tostring(a[2])
	local now = os.clock()
	if lastNote[key] and now - lastNote[key] < 8 then return end
	lastNote[key] = now
	pcall(notify, ...)
end

-- Thông báo khởi động (không có thanh loading)
if isVI() then
	notify("UI", "Menu đã sẵn sàng. Bấm nút logo ở cạnh trái màn hình để ẩn/hiện menu.", 8)
	task.delay(0.4, function() notify("", "Chúc bạn chơi vui! 🎃", 6) end)
else
	notify("UI", "Menu is ready. Press the logo button on the left of the screen to show/hide the menu.", 8)
	task.delay(0.4, function() notify("", "Have fun! 🎃", 6) end)
end

-- ===== Thông báo vật phẩm + sự kiện =====
-- Vật phẩm mới vào túi đồ -> báo 6 giây. Sự kiện/đảo xuất hiện -> báo và giữ cho tới khi sự kiện biến mất thì tự tắt (tối đa 5 phút).
do
	local function on(key) return cfg.Setting[key] ~= false end
	-- Thông báo đảo (Leviathan / Tiền Sử / Mirage / Frozen) chỉ hiện khi đang hop server tìm đảo VÀ bật "Tự bay ra đảo"
	local HOP_FIND = { "Auto Find Leviathan", "Auto Find Mirage", "Auto Find Prehistoric Island", "Auto Find Kitsune Island", "Hop Server Kitsune Island", "Auto Find Leviathan Gate" }
	local function islandNoticeOn()
		if cfg.Setting["Event Fly To Island"] ~= true then return false end
		for _, sec in pairs(cfg) do
			if type(sec) == "table" then
				for _, k in ipairs(HOP_FIND) do if sec[k] == true then return true end end
			end
		end
		return false
	end

	-- Vật phẩm: chỉ báo khi có vật phẩm MỚI vào túi đồ (nhặt hoặc boss rơi).
	-- Cầm / cất vũ khí chỉ chuyển cùng 1 vật phẩm giữa Character và Backpack (vừa bị lấy ra ở container kia) nên không báo.
	-- Hồi sinh làm game tạo lại cả túi đồ: 6 giây đầu sau khi nhân vật xuất hiện không báo.
	local removedAt = {}
	local graceUntil = os.clock() + 6
	local function noteTool(t, announce)
		if not t:IsA("Tool") or not announce or not on("Item Notifications") then return end
		if os.clock() < graceUntil then return end
		local gone = removedAt[t.Name]
		if gone and os.clock() - gone < 4 then return end
		-- chỉ báo vật phẩm MỚI: đang có sẵn 1 cái cùng tên thì bỏ qua
		for _, h in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
			if h then
				for _, o in ipairs(h:GetChildren()) do
					if o ~= t and o:IsA("Tool") and o.Name == t.Name then return end
				end
			end
		end
		notify("", (isVI() and "Đã nhận vật phẩm: " or "Item obtained: ") .. t.Name, 6)
	end
	local function watchContainer(c)
		track(c.ChildAdded:Connect(function(t) noteTool(t, true) end))
		track(c.ChildRemoved:Connect(function(t)
			if t:IsA("Tool") then removedAt[t.Name] = os.clock() end
		end))
	end
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then watchContainer(bp) end
	if player.Character then watchContainer(player.Character) end
	track(player.CharacterAdded:Connect(function(ch)
		graceUntil = os.clock() + 6
		watchContainer(ch)
		local newBp = player:WaitForChild("Backpack", 10)
		if newBp then watchContainer(newBp) end
	end))

	-- Trái ác quỷ rơi ngoài map
	track(workspace.ChildAdded:Connect(function(o)
		if o:IsA("Tool") and o.Name:find("Fruit", 1, true) and on("Event Notifications") then
			notify("", (isVI() and "Trái ác quỷ xuất hiện: " or "Fruit spawned: ") .. o.Name, 8)
		end
	end))

	-- Sự kiện / đảo
	local active = {} -- [i] = hàm tắt thông báo đang hiện
	local absentShown = {} -- [i] = đã báo "không có" cho mục này
	local function flyToMeta(m)
		local ch = player.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local folder = workspace:FindFirstChild(m[3])
		if not (hrp and folder) then return end
		local obj
		for _, c in ipairs(folder:GetChildren()) do
			if c.Name:lower():find(m[4], 1, true) then obj = c break end
		end
		local part = obj and (obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))
		if not part then return end
		local target = part.Position + Vector3.new(0, 150, 0)
		local dist = (hrp.Position - target).Magnitude
		game:GetService("TweenService"):Create(hrp, TweenInfo.new(math.max(0.5, dist / 200), Enum.EasingStyle.Linear), { CFrame = CFrame.new(target) }):Play()
	end
	task.spawn(function()
		task.wait(3) -- chờ game tải xong
		local scans = 0
		while gui.Parent do
			scans = scans + 1
			for i, ev in ipairs(eventDetectors) do
				local ok, present = pcall(ev[3])
				present = ok and present and true or false
				if ev.meta and not present and not absentShown[i] and scans >= 3 then
					absentShown[i] = true -- báo 1 lần: server này không có
					if on("Event Notifications") and islandNoticeOn() then
						notify("", isVI() and ("Không có " .. ev.meta[1] .. " ở server này") or ("No " .. ev.meta[2] .. " in this server"), 5)
					end
				elseif ev.meta and present then
					absentShown[i] = nil
				end
				if ev[5] == false then
					-- boss trong server: không hiện thông báo, chỉ hiện trong menu (tab Trạng thái và máy chủ)
				elseif present and not active[i] then
					if on("Event Notifications") and (not ev.meta or islandNoticeOn()) then
						local m = ev.meta
						active[i] = notify("", m and (isVI() and ("Có " .. m[1] .. " ở server này!") or ("Found " .. m[2] .. " in this server!")) or (isVI() and ev[1] or ev[2]), ev[4] or 300)
					else
						active[i] = function() end -- tắt thông báo thì vẫn đánh dấu đã thấy
					end
					if ev.meta and on("Event Fly To Island") then pcall(flyToMeta, ev.meta) end
				elseif not present and active[i] then
					pcall(active[i])
					active[i] = nil
				end
			end
			task.wait(2)
		end
	end)
end

-- ===== Hộp thoại cảnh báo khi xóa menu =====
local confirmOverlay
showDeleteConfirm = function()
	if confirmOverlay and confirmOverlay.Parent then return end
	local vi = isVI()
	confirmOverlay = new("Frame", {
		Name = "DeleteConfirm", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45, Active = true, ZIndex = 200,
	}, gui)
	local box = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 176), BackgroundColor3 = C.bg, ZIndex = 201,
	}, confirmOverlay)
	corner(box, 14)
	fireStroke(box, 2.5)
	new("UIScale", { Scale = math.clamp(menuScale.Scale + 0.1, 0.7, 1) }, box)
	local function t(text, size, y, h, col, bold)
		local l = label(box, text, size, UDim2.fromOffset(16, y), UDim2.new(1, -32, 0, h), col, bold)
		l.ZIndex = 202; l.TextWrapped = true; l.TextTruncate = Enum.TextTruncate.None
		l.TextYAlignment = Enum.TextYAlignment.Top
		return l
	end
	t(vi and "⚠ Cảnh báo" or "⚠ Warning", 18, 12, 26, C.yellow, true)
	t(vi and "Bạn có chắc muốn XÓA menu không? Menu sẽ bị xóa hẳn, muốn dùng lại phải chạy lại script."
		or "Are you sure you want to DELETE the menu? It will be removed completely and you must re-run the script to use it again.",
		13, 44, 66, C.text, false)
	local function btn(text, x, bg, cb)
		local b = new("TextButton", {
			Position = UDim2.new(x, x == 0 and 16 or 8, 1, -46), Size = UDim2.new(0.5, -24, 0, 34),
			BackgroundColor3 = bg, Text = text, TextColor3 = Color3.new(1, 1, 1),
			Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 202,
		}, box)
		corner(b, 10)
		stroke(b, C.border, 1)
		b.MouseButton1Click:Connect(cb)
		return b
	end
	btn(vi and "Hủy" or "Cancel", 0, C.panel, function() confirmOverlay:Destroy() end)
	btn(vi and "Xóa menu" or "Delete", 0.5, Color3.fromRGB(170, 40, 20), function()
		destroyMenu()
	end)
end

-- ===== Phím tắt ẩn/hiện menu =====
local keyName = (cfg.Setting and cfg.Setting["Menu Keybind"]) or "LeftControl"
local ok, keyCode = pcall(function() return Enum.KeyCode[keyName] end)
if not ok or not keyCode then keyCode = Enum.KeyCode.LeftControl end
if keyCode then
	track(UIS.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == keyCode then
			main.Visible = not main.Visible
		end
	end))
end

-- v22.5: tắt tự dịch của Roblox cho toàn bộ chữ trong menu (tránh "Aura" bị dịch thành "Cường Hóa")
pcall(function()
	local function noLoc(o) pcall(function() o.AutoLocalize = false end) end
	for _, d in ipairs(gui:GetDescendants()) do noLoc(d) end
	track(gui.DescendantAdded:Connect(noLoc))
end)

-- ===== MENU VISIBILITY SAFETY FIX =====
-- Khôi phục trạng thái hiển thị sau khi toàn bộ giao diện đã được tạo.
pcall(function()
	gui.Enabled = false -- Maru Beta là menu duy nhất; menu Halowin cũ luôn ẩn
	gui.DisplayOrder = 10000
	main.Visible = true
	main.Active = true
	if toggleButton then toggleButton.Visible = false end
	if logoGlow then logoGlow.Visible = false end
	if loaderGui and loaderGui.Parent then loaderGui:Destroy() end
end)

-- Các công tắc lưu trạng thái trong ENV.Halloween. Hiện chỉ gắn logic cho: tự bật Haki (Buso) và Haki Quan sát (Ken).

-- ===== Tự động bật Haki Vũ trang + Haki Quan sát =====
-- (ReplicatedStorage + getRemote được khai báo sớm hơn, ở phần tab Cửa hàng)
local function aliveCharacter()
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if ch and hum and hum.Health > 0 and ch:FindFirstChild("HumanoidRootPart") then return ch end
end

do -- bọc để không vượt giới hạn 200 biến local của Lua
local lastBuso, lastKen = 0, 0
local kenChar = nil -- nhân vật đã được bật Ken
-- Dấu hiệu Ken đang bật: ScreenGui.ImageLabel trong PlayerGui (theo trí nhớ, chưa kiểm chứng; sai thì chỉ bật lại theo chu kỳ 8 giây)
local function kenIsOn()
	local sg = playerGui:FindFirstChild("ScreenGui")
	return sg ~= nil and sg:FindFirstChild("ImageLabel") ~= nil
end
-- Remote thật của game: Buso = CommF_:InvokeServer("Buso"); Ken = CommE:FireServer("Ken", true). Giữ tên cũ làm dự phòng.
local function busoRemote() return getRemote("CommF_") or getRemote("CommonF") end
local function kenRemote() return getRemote("CommE") or getRemote("CommonE") end
-- force = true: bật ngay khi vừa mở menu / vừa bật công tắc / vừa bám quái, không chờ chu kỳ
local function hakiStep(force)
	local ch = aliveCharacter()
	if not ch then return end
	local now = os.clock()
	local RTh = ENV.HalloweenRT or {}
	local fighting = RTh.farmNeed or RTh.pvpNeed -- đang đánh: kiểm tra Haki dày hơn
	local hakiCfg, obsCfg = cfg.Haki or {}, cfg.Observation or {}

	-- Buso: chỉ gọi khi nhân vật chưa có "HasBuso" (remote này đảo trạng thái nên phải kiểm tra trước)
	if (hakiCfg["Auto Turn On Buso"] or hakiCfg["Auto Use Buso"]) and not ch:FindFirstChild("HasBuso") then
		local gap = force and 0.8 or (fighting and 1.5 or 3)
		if now - lastBuso > gap then
			local r = busoRemote()
			if r then
				lastBuso = now -- chỉ bắt đầu thời gian chờ khi đã tìm thấy Remote
				pcall(function() r:InvokeServer("Buso") end)
			end
		end
	end

	-- Quan sát (Ken): chỉ ghi nhận đã gửi lệnh khi Remote tồn tại; nếu thiếu Remote thì thử lại ở vòng sau.
	if obsCfg["Auto Turn On Observation"] or obsCfg["Auto Use Ken"] then
		local needOn = kenChar ~= ch or not kenIsOn()
		if needOn and now - lastKen > (force and 1 or 8) then
			local r = kenRemote()
			if r then
				lastKen = now
				local okKen = pcall(function() r:FireServer("Ken", true) end)
				if okKen then kenChar = ch end
			end
		end
	end
end

-- Mở menu lên (bấm logo, phím tắt, nút +) thì kiểm tra và bật lại Haki ngay
main:GetPropertyChangedSignal("Visible"):Connect(function()
	if main.Visible then task.defer(function() pcall(hakiStep, true) end) end
end)

-- Vũ khí: CHỈ cầm khi thật sự cần đánh (đang bám quái / đang đuổi người chơi).
-- Các chức năng không cần đánh (nhặt berry, Ken, đổi server...) thì cất vũ khí đi, không cầm.
-- Trạng thái dùng chung giữa các phần của script nằm trong ENV.HalloweenRT:
--   farmNeed / pvpNeed : đang cần đánh;  weaponOverride : ép loại vũ khí (vd Mastery);  scriptEquipped : tool do script cầm
ENV.HalloweenRT = ENV.HalloweenRT or {}
ENV.HalloweenRT.farmNeed, ENV.HalloweenRT.pvpNeed = false, false
ENV.HalloweenRT.weaponOverride, ENV.HalloweenRT.scriptEquipped = nil, nil
ENV.HalloweenRT.hakiStep = hakiStep -- để vòng farm gọi bật Haki ngay khi bám quái

local function heldTool(ch)
	for _, t in ipairs(ch:GetChildren()) do
		if t:IsA("Tool") then return t end
	end
end

local function equipStep()
	local RT = ENV.HalloweenRT
	local sf = cfg["Setting Farm"] or {}
	local ch = aliveCharacter()
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local held = heldTool(ch)
	local autoEquip = sf["Auto Equip Selected Weapon"] or RT.farmNeed == true
	local keepW = sf["Keep Weapon Equipped"] ~= false and RT.farmActive == true and not RT.flyBusy -- BẢN 29
	if not (RT.farmNeed or RT.pvpNeed or keepW) or not (autoEquip or keepW) then
		-- không cần đánh: cất vũ khí mà script đã cầm (không đụng vào đồ người chơi tự cầm)
		if held and RT.scriptEquipped and held == RT.scriptEquipped and RT.farmActive then hum:UnequipTools() end -- BẢN 19: chỉ cất khi farm còn chạy (Ken / nhặt đồ); tắt farm rồi thì giữ vũ khí đang cầm
		RT.scriptEquipped = nil
		return
	end
	local want = RT.weaponOverride or sf["Select Weapon"]
	RT.rotWeapon = nil
	if not RT.weaponOverride and sf["Rotate Weapons"] and type(sf["Rotate List"]) == "table" then
		local bpk = player:FindFirstChildOfClass("Backpack")
		local have = {}
		for _, t in ipairs(bpk and bpk:GetChildren() or {}) do if t:IsA("Tool") then have[t.ToolTip] = true end end
		if held then have[held.ToolTip] = true end
		local list = {}
		for _, n in ipairs(sf["Rotate List"]) do if have[n] then list[#list + 1] = n end end
		if #list > 0 then
			local iv = math.clamp(tonumber(sf["Rotate Interval"]) or 1.5, 0.3, 10)
			want = list[(math.floor(os.clock() / iv) % #list) + 1]
			RT.rotWeapon = want
		end
	end
	local byName = type(want) == "string" and want:match("^name:(.+)$") -- "name:xxx" = chọn đúng tên tool (vd Dragonstorm)
	if held and ((byName and held.Name:lower():find(byName, 1, true)) or (not byName and held.ToolTip == want)) then RT.scriptEquipped = held return end -- đã cầm đúng loại
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp then return end
	for _, t in ipairs(bp:GetChildren()) do
		if t:IsA("Tool") and ((byName and t.Name:lower():find(byName, 1, true)) or (not byName and t.ToolTip == want)) then
			hum:EquipTool(t) -- tự cất vũ khí đang cầm (loại cũ) rồi cầm loại mới
			RT.scriptEquipped = t
			return
		end
	end
end

task.spawn(function()
	while gui.Parent do
		pcall(hakiStep)
		task.wait(1)
	end
end)
task.spawn(function()
	while gui.Parent do
		pcall(equipStep)
		task.wait(0.25)
	end
end)
-- Đổi loại vũ khí trong menu: đổi ngay, loại cũ được cất
Hooks["Select Weapon"] = function() pcall(equipStep) end
-- Tắt rồi bật lại công tắc Quan sát thì cho phép bật Ken lại
Hooks["Auto Turn On Observation"] = function() kenChar = nil; lastKen = 0; pcall(hakiStep, true) end
Hooks["Auto Turn On Buso"] = function() lastBuso = 0; pcall(hakiStep, true) end
Hooks["Auto Use Ken"] = function() kenChar = nil; lastKen = 0; pcall(hakiStep, true) end
Hooks["Auto Use Buso"] = function() lastBuso = 0; pcall(hakiStep, true) end
end -- hết khối Haki

-- ===== BẢN 37: KHUNG NHIỆM VỤ BÍ ẨN (Auto Secret Quest / Boss / Side) =====
-- Chỉ là khung dùng chung: kiểm tra Sea + cấp, đọc tiến độ, chạy từng bước, xử lý lỗi, lưu tiến độ, báo trạng thái.
-- Nội dung từng nhiệm vụ nằm trong bảng đăng ký (ENV.HalloweenSecret.Register). Bảng đang TRỐNG vì chưa có dữ liệu thật từ game.
-- Mỗi nhiệm vụ: { id, group = "main" | "boss" | "side", name, sea = 1|2|3, minLevel, steps = { { name, run = function(ctx) return "done" | "wait" | "fail", lý do end } } }
-- Mỗi bước phải chạy ngắn, tự kiểm tra điều kiện (bước làm lại nhiều lần vẫn an toàn) và kiểm tra ctx.enabled() nếu có vòng chờ.
do
	local HttpService = game:GetService("HttpService")
	local FILE = "Halloween_SecretProgress.json"
	local SEC = ENV.HalloweenSecret or {}
	ENV.HalloweenSecret = SEC
	SEC.Quests = SEC.Quests or {}
	SEC.Status = SEC.Status or {}
	local GROUP_KEY = { main = "Auto Secret Quest", boss = "Auto Secret Quest Boss", side = "Auto Secret Quest Side" }
	local progress = SEC.Progress -- [id] = { step = số bước đã xong, done = true/nil }

	if not progress then
		progress = {}
		pcall(function()
			if type(isfile) == "function" and isfile(FILE) then
				local data = HttpService:JSONDecode(readfile(FILE))
				if type(data) == "table" then progress = data end
			end
		end)
		SEC.Progress = progress
	end
	local function save()
		pcall(function()
			if type(writefile) == "function" then writefile(FILE, HttpService:JSONEncode(progress)) end
		end)
	end

	local function toast(msg)
		pcall(function()
			local n = ENV.HalloweenNotify
			if n then n("Nhiệm vụ bí ẩn", msg, 6) end
		end)
	end

	function SEC.Register(def)
		if type(def) ~= "table" or not def.id or not GROUP_KEY[def.group] or type(def.steps) ~= "table" then return false end
		for i, q in ipairs(SEC.Quests) do if q.id == def.id then SEC.Quests[i] = def return true end end
		SEC.Quests[#SEC.Quests + 1] = def
		return true
	end
	function SEC.Reset(id) if id then progress[id] = nil else for k in pairs(progress) do progress[k] = nil end end save() end

	local function playerLv()
		local d = player:FindFirstChild("Data")
		local l = d and d:FindFirstChild("Level")
		return l and tonumber(l.Value) or 1
	end
	local function currentSea()
		local pid = game.PlaceId
		return (pid == 2753915549 and 1) or (pid == 4442272183 and 2) or (pid == 7449423635 and 3) or nil
	end

	-- hàm phụ cho các bước
	local ctx = { toast = toast }
	function ctx.sea() return currentSea() end
	function ctx.level() return playerLv() end
	function ctx.invoke(...)
		local args = table.pack(...)
		local r = getRemote("CommF_")
		if not r then return false, nil end
		return pcall(function() return r:InvokeServer(table.unpack(args, 1, args.n)) end)
	end
	function ctx.findNPC(name)
		local want = tostring(name):lower()
		-- Không dùng ipairs trên danh sách có phần tử nil: nếu workspace.NPCs chưa tồn tại,
		-- ipairs sẽ dừng và bỏ qua luôn ReplicatedStorage.NPCs.
		local folders = {
			workspace:FindFirstChild("NPCs"),
			game:GetService("ReplicatedStorage"):FindFirstChild("NPCs"),
		}
		for i = 1, 2 do
			local folder = folders[i]
			if folder then
				for _, n in ipairs(folder:GetChildren()) do
					if n.Name:lower():find(want, 1, true) then return n end
				end
			end
		end
	end
	function ctx.hasItem(name)
		local want = tostring(name):lower()
		-- Backpack/Character có thể tạm nil khi hồi sinh; kiểm tra từng nơi độc lập.
		local holders = { player.Character, player:FindFirstChildOfClass("Backpack") }
		for i = 1, 2 do
			local holder = holders[i]
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.Name:lower() == want then return true end
				end
			end
		end
		return false
	end
	function ctx.bossAlive(name)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb.Name:lower():find(tostring(name):lower(), 1, true) then return mb end
		end
	end

	local backoff = {} -- [id] = thời điểm được thử lại (sau khi lỗi)
	local warned = {}
	local function status(group, t)
		t.group, t.sea = group, currentSea()
		SEC.Status[group] = t
	end

	local function runGroup(group)
		local key = GROUP_KEY[group]
		if not (cfg.Quest or {})[key] then SEC.Status[group] = nil return end
		local sea, lv, now = currentSea(), playerLv(), os.clock()
		local any, pick = false, nil
		for _, q in ipairs(SEC.Quests) do
			if q.group == group then
				any = true
				local pr = progress[q.id] or {}
				if not pr.done and q.sea == sea and lv >= (q.minLevel or 0) and (backoff[q.id] or 0) <= now then pick = q break end
			end
		end
		if not any then
			status(group, { state = "Chưa có nhiệm vụ nào được đăng ký cho nhóm này" })
			if not warned[group] then warned[group] = true; toast("Nhóm \"" .. key .. "\" chưa có nhiệm vụ nào trong bảng đăng ký") end
			return
		end
		if not pick then
			status(group, { state = "Không có nhiệm vụ phù hợp (sai Sea, chưa đủ cấp, đã xong hoặc đang chờ thử lại)" })
			return
		end
		local pr = progress[pick.id] or { step = 0 }
		progress[pick.id] = pr
		local idx = (pr.step or 0) + 1
		if idx > #pick.steps then pr.done = true; save(); toast("Hoàn thành: " .. tostring(pick.name or pick.id)); return end
		local step = pick.steps[idx]
		status(group, { quest = pick.name or pick.id, step = tostring(step.name or idx) .. " (" .. idx .. "/" .. #pick.steps .. ")", state = "Đang làm" })
		local ok, res, reason = pcall(step.run, ctx)
		if not ok then res, reason = "fail", tostring(res) end
		if res == "done" then
			pr.step = idx; save()
		elseif res == "fail" then
			backoff[pick.id] = os.clock() + 30
			status(group, { quest = pick.name or pick.id, step = tostring(step.name or idx), state = "Lỗi: " .. tostring(reason or "không rõ") })
			toast((pick.name or pick.id) .. ": " .. tostring(reason or "bước thất bại") .. " (thử lại sau 30 giây)")
		else -- "wait": NPC chưa ra / boss chưa triệu hồi / thiếu vật phẩm...
			status(group, { quest = pick.name or pick.id, step = tostring(step.name or idx), state = "Chờ: " .. tostring(reason or "chưa đủ điều kiện") })
		end
	end

	ctx.enabled = function() -- bước dài dùng để biết còn được phép chạy không
		local q = cfg.Quest or {}
		return q["Auto Secret Quest"] or q["Auto Secret Quest Boss"] or q["Auto Secret Quest Side"]
	end

	task.spawn(function()
		while gui.Parent do
			for _, g in ipairs({ "main", "boss", "side" }) do pcall(runGroup, g) end
			task.wait(1)
		end
	end)
	for g, key in pairs(GROUP_KEY) do
		Hooks[key] = function() warned[g] = nil end -- bật lại công tắc: cho phép báo lại
	end
end

-- ===== Người chơi: tốc độ chạy, nhảy cao, đi trên nước, xuyên tường, bay =====
-- Chỉ chỉnh thuộc tính của nhân vật phía client, không gọi remote nào. Game có thể tự đặt lại giá trị.
do
	local FLY_SPEED = 200
	local orig = { speed = nil, jump = nil, waterSize = nil, water = nil }
	local noclipParts = {}
	local flyVel
	local function pcfg(k) return (cfg.Player or {})[k] end
	local function numCfg(k, lo, hi, d)
		local n = tonumber(pcfg(k)) or d
		return math.clamp(n, lo, hi)
	end

	local function stopFly()
		if flyVel then flyVel:Destroy(); flyVel = nil end
	end
	ENV.HalloweenStopFly = stopFly
	-- Game hay tự đặt lại WalkSpeed / JumpPower: nghe thay đổi và đặt lại ngay khi công tắc đang bật
	local watchedHum = setmetatable({}, { __mode = "k" })
	local function watchHum(hum)
		if watchedHum[hum] then return end
		watchedHum[hum] = true
		hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if pcfg("Change WalkSpeed") then
				local t = numCfg("Input WalkSpeed", 0, 500, 16)
				if hum.WalkSpeed ~= t then hum.WalkSpeed = t end
			end
		end)
		hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
			if pcfg("Change JumpPower") then
				local t = numCfg("Input JumpPower", 0, 500, 50)
				if hum.JumpPower ~= t then hum.JumpPower = t end
			end
		end)
	end
	local function restoreNoclip()
		for part in pairs(noclipParts) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(noclipParts)
	end

	track(RunService.Heartbeat:Connect(function()
		local ch = aliveCharacter()
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")

		-- Tốc độ chạy
		if hum then
			watchHum(hum)
			if pcfg("Change WalkSpeed") then
				orig.speed = orig.speed or hum.WalkSpeed
				hum.WalkSpeed = numCfg("Input WalkSpeed", 0, 500, 16)
			elseif orig.speed then
				hum.WalkSpeed = orig.speed
				orig.speed = nil
			end
			-- Nhảy cao
			if pcfg("Change JumpPower") then
				orig.jump = orig.jump or hum.JumpPower
				hum.UseJumpPower = true
				hum.JumpPower = numCfg("Input JumpPower", 0, 500, 50)
			elseif orig.jump then
				hum.JumpPower = orig.jump
				orig.jump = nil
			end
		end

		-- Đi trên mặt nước: làm dày mặt phẳng nước ở phía client để đứng lên được
		local map = workspace:FindFirstChild("Map")
		local water = map and map:FindFirstChild("WaterBase-Plane")
		if water and water:IsA("BasePart") then
			if pcfg("Walk On Water ") then
				if not orig.waterSize then orig.water, orig.waterSize = water, water.Size end
				water.Size = Vector3.new(1000, 112, 1000)
			elseif orig.waterSize and orig.water == water then
				water.Size = orig.waterSize
				orig.waterSize = nil
			end
		end

		-- Xuyên tường
		if ch and pcfg("Noclip") then
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("BasePart") and d.CanCollide then
					noclipParts[d] = true
					d.CanCollide = false
				end
			end
		elseif next(noclipParts) then
			restoreNoclip()
		end

		-- Bay
		if hum and hrp and pcfg("Fly") then
			if not flyVel or flyVel.Parent ~= hrp then
				stopFly()
				flyVel = Instance.new("BodyVelocity")
				flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				flyVel.Velocity = Vector3.zero
				flyVel.Parent = hrp
			end
			local cam = workspace.CurrentCamera
			local move = hum.MoveDirection
			local vel = Vector3.zero
			if cam and move.Magnitude > 0 then
				local look = cam.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				local fwd = flat.Magnitude > 0 and move:Dot(flat.Unit) or 0
				vel = move * FLY_SPEED + Vector3.new(0, look.Y * fwd * FLY_SPEED, 0)
			end
			flyVel.Velocity = flyVel.Velocity:Lerp(vel, 0.3) -- tăng/giảm tốc mượt
		else
			stopFly()
		end
	end))
end

-- ===== Fix Lag / Boost Fps / Clear Map (xóa đá) =====
-- Chỉ đổi thuộc tính hiển thị ở phía client và khôi phục lại khi tắt công tắc. Không xóa object thật.
do
	local Lighting = game:GetService("Lighting")

	-- Tạo một "tính năng" có thể bật/tắt: duyệt các object, ghi nhớ giá trị gốc để khôi phục
	local function feature(rootFn, applyOne, onStart, onStop)
		local f, recs, conn = { on = false }, {}, nil
		local function mark(inst, prop, value)
			local ok, old = pcall(function() return inst[prop] end)
			if not ok or old == value then return end
			local rec = recs[inst]
			if not rec then rec = {}; recs[inst] = rec end
			if rec[prop] == nil then rec[prop] = old end
			pcall(function() inst[prop] = value end)
		end
		function f.start()
			if f.on then return end
			f.on = true
			if onStart then pcall(onStart, mark) end
			local root = rootFn()
			if not root then return end
			task.spawn(function()
				local n = 0
				for _, d in ipairs(root:GetDescendants()) do
					if not f.on then return end
					pcall(applyOne, d, mark)
					n = n + 1
					if n % 400 == 0 then task.wait() end -- chia nhỏ để không đứng hình
				end
			end)
			conn = root.DescendantAdded:Connect(function(d)
				if f.on then pcall(applyOne, d, mark) end
			end)
		end
		function f.stop()
			if not f.on then return end
			f.on = false
			if conn then conn:Disconnect(); conn = nil end
			for inst, props in pairs(recs) do
				if inst.Parent then
					for prop, v in pairs(props) do pcall(function() inst[prop] = v end) end
				end
			end
			table.clear(recs)
			if onStop then pcall(onStop) end
		end
		return f
	end

	-- Fix Lag: tắt hiệu ứng, bóng đổ, hậu kỳ, hạ chất lượng đồ họa
	local origQuality
	local fixLag = feature(function() return workspace end, function(d, mark)
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire")
			or d:IsA("Smoke") or d:IsA("Sparkles") then
			mark(d, "Enabled", false)
		end
	end, function(mark)
		mark(Lighting, "GlobalShadows", false)
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("PostEffect") or e:IsA("Atmosphere") then pcall(function() mark(e, "Enabled", false) end) end
		end
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then mark(terrain, "WaterWaveSize", 0); mark(terrain, "WaterReflectance", 0) end
		pcall(function()
			local r = settings().Rendering
			origQuality = origQuality or r.QualityLevel
			r.QualityLevel = Enum.QualityLevel.Level01
		end)
	end, function()
		pcall(function()
			if origQuality then settings().Rendering.QualityLevel = origQuality; origQuality = nil end
		end)
	end)

	-- Boost Fps: vật liệu đơn giản, bỏ phản chiếu và decal/texture (bỏ qua nhân vật)
	local function isCharacterPart(d)
		return d:FindFirstAncestorOfClass("Model") and d:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid") ~= nil
	end
	local boost = feature(function() return workspace end, function(d, mark)
		if d:IsA("BasePart") and not d:IsA("Terrain") and not isCharacterPart(d) then
			mark(d, "Material", Enum.Material.SmoothPlastic)
			mark(d, "Reflectance", 0)
		elseif (d:IsA("Decal") or d:IsA("Texture")) and not isCharacterPart(d) then
			mark(d, "Transparency", 1)
		end
	end)

	-- Clear Map (xóa đá): ẩn hình các phần có tên rock / stone / boulder trong workspace.Map
	local function nameIsRock(n)
		n = n:lower()
		return n:find("rock", 1, true) or n:find("stone", 1, true) or n:find("boulder", 1, true)
	end
	local clearMap = feature(function() return workspace:FindFirstChild("Map") end, function(d, mark)
		if not d:IsA("BasePart") or d:IsA("Terrain") then return end
		local hit = nameIsRock(d.Name)
		local a = d.Parent
		for _ = 1, 3 do -- kiểm tra tên của tối đa 3 cấp cha (vd: Model "Rocks")
			if hit or not a or a == workspace then break end
			hit = nameIsRock(a.Name)
			a = a.Parent
		end
		if hit then
			mark(d, "Transparency", 1)
			for _, c in ipairs(d:GetChildren()) do
				if c:IsA("Decal") or c:IsA("Texture") then mark(c, "Transparency", 1) end
			end
		end
	end)

	local function bind(key, f)
		local function sync()
			if cfg.Setting[key] then f.start() else f.stop() end
		end
		Hooks[key] = sync
		sync() -- áp dụng giá trị đã lưu khi mở menu
	end
	bind("Fix Lag", fixLag)
	bind("Boost Fps", boost)
	bind("Clear Map", clearMap)
end

-- ===== ESP (viết lại v22.8): tên + khoảng cách + máu, nhãn chỉ được tạo khi ở trong tầm nhìn (đỡ lag) =====
-- Chỉ vẽ nhãn ở phía client. Tên object theo trí nhớ nên một số loại có thể không tìm thấy.
-- Loại thường quét 4 lần/giây; loại "nặng" (rương, berry, gear) quét 1 lần rồi nghe DescendantAdded.
-- Nhãn (BillboardGui / Highlight) chỉ tồn tại khi mục tiêu nằm trong maxDist của loại đó; ra xa thì huỷ nhãn.
do
	local ESP_ORANGE = Color3.fromRGB(255, 190, 120) -- ESP chỉ dùng 1 màu: cam nhạt
	local ESP_CATS = {
		{ key = "ESP Fruit", color = ESP_ORANGE, hl = true, maxDist = 1e9 },
		{ key = "ESP Boss", color = ESP_ORANGE, hl = true, maxDist = 1e9 },
		{ key = "ESP Island", color = ESP_ORANGE, maxDist = 1e9 },
		{ key = "ESP Boat", color = ESP_ORANGE, hl = true, maxDist = 1e9 },
		{ key = "ESP NPC", color = ESP_ORANGE, maxDist = 1e9 },
		{ key = "ESP Berry", color = ESP_ORANGE, heavy = true, needle = "berry", maxDist = 1e9 },
		{ key = "ESP Gear", color = ESP_ORANGE, heavy = true, needle = "gear", maxDist = 1e9 },
		{ key = "ESP Player", color = ESP_ORANGE, hl = true, maxDist = 1e9 },
		{ key = "ESP Monster", color = ESP_ORANGE, maxDist = 1e9, maxCount = 30 },
		{ key = "ESP Sea", color = ESP_ORANGE, hl = true, maxDist = 1e9 },
		{ key = "ESP Chest", color = ESP_ORANGE, heavy = true, needle = "chest", maxDist = 1e9 },
	}
	-- v17: bảng trái {tên (chữ thường), giá beli, màu gốc}. Giá càng cao thì màu càng đậm + viền tô đặc hơn.
	local FRUIT_INFO = {
		{ "rocket", 5000, 150, 150, 150 }, { "spin", 7500, 200, 160, 100 }, { "blade", 30000, 190, 190, 205 }, { "spring", 60000, 110, 110, 125 },
		{ "bomb", 80000, 130, 80, 60 }, { "smoke", 100000, 150, 150, 165 }, { "spike", 180000, 160, 160, 80 }, { "flame", 250000, 255, 100, 20 },
		{ "ice", 350000, 110, 200, 255 }, { "sand", 420000, 220, 190, 110 }, { "dark", 500000, 120, 50, 170 }, { "eagle", 550000, 230, 170, 60 },
		{ "diamond", 600000, 90, 220, 235 }, { "light", 650000, 255, 225, 60 }, { "rubber", 750000, 255, 110, 165 }, { "ghost", 940000, 170, 185, 255 },
		{ "magma", 960000, 230, 50, 20 }, { "quake", 1000000, 255, 205, 50 }, { "buddha", 1200000, 255, 185, 20 }, { "love", 1300000, 255, 70, 145 },
		{ "creation", 1400000, 80, 215, 135 }, { "spider", 1500000, 150, 20, 40 }, { "sound", 1700000, 120, 100, 255 }, { "phoenix", 1800000, 255, 140, 40 },
		{ "portal", 1900000, 180, 90, 255 }, { "rumble", 2100000, 60, 140, 255 }, { "pain", 2300000, 130, 10, 60 }, { "blizzard", 2400000, 140, 215, 255 },
		{ "gravity", 2500000, 130, 60, 220 }, { "mammoth", 2700000, 160, 110, 60 }, { "t-rex", 2700000, 60, 160, 60 }, { "trex", 2700000, 60, 160, 60 },
		{ "dough", 2800000, 255, 185, 120 }, { "shadow", 2900000, 40, 20, 60 }, { "venom", 3000000, 140, 40, 200 }, { "gas", 3200000, 110, 200, 120 },
		{ "control", 3400000, 60, 200, 200 }, { "spirit", 3400000, 110, 225, 225 }, { "dragon", 3500000, 230, 60, 40 }, { "leopard", 5000000, 230, 150, 40 },
		{ "yeti", 5000000, 165, 210, 255 }, { "kitsune", 8000000, 255, 110, 60 },
	}
	local function fruitStyle(name)
		local low = tostring(name):lower()
		for _, f in ipairs(FRUIT_INFO) do
			if low:find(f[1], 1, true) then
				local t = math.clamp(math.log10(f[2] / 5000) / math.log10(8000000 / 5000), 0, 1) -- 0 = rẻ nhất, 1 = đắt nhất
				local base = Color3.fromRGB(f[3], f[4], f[5])
				local c = Color3.new(1, 1, 1):Lerp(base, 0.3 + 0.7 * t) -- rẻ: nhạt gần trắng, đắt: đúng màu trái
				if t > 0.7 then c = c:Lerp(Color3.new(0, 0, 0), (t - 0.7) * 0.4) end -- rất đắt: tối thêm cho đậm
				return c, 0.8 - 0.45 * t
			end
		end
	end
	local folder = new("Folder", { Name = "HalloweenESP" }, playerGui)
	gui.Destroying:Connect(function() folder:Destroy() end)

	local entries = {} -- [target] = { cat, target, adornee, name, hum, bb, label, fill, hl, last }
	local hlCount, HL_MAX = 0, 28 -- Roblox chỉ vẽ tối đa ~31 viền sáng cùng lúc

	local function destroyView(e)
		if e.bb then e.bb:Destroy(); e.bb, e.label, e.fill = nil, nil, nil end
		if e.hl then e.hl:Destroy(); e.hl = nil; hlCount = hlCount - 1 end
		e.last = nil
	end
	local function removeEntry(target)
		local e = entries[target]
		if e then destroyView(e); entries[target] = nil end
	end
	local function partOf(o)
		if o:IsA("BasePart") then return o end
		if o:IsA("Model") then return o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end -- ưu tiên HRP để nhãn không nhảy theo hoạt ảnh
		if o:IsA("Tool") then return o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true) end
	end
	local function findHum(target)
		return target:FindFirstChildOfClass("Humanoid") or target:FindFirstChildWhichIsA("Humanoid", true)
	end

	-- Đăng ký mục tiêu (rẻ: chưa tạo nhãn). Nhãn được tạo ở vòng cập nhật khi mục tiêu vào tầm.
	local function addEntry(cat, target, name)
		if entries[target] then return end
		-- Không hiện ESP cho "mắt" của Tyrant (tên có cả "tyrant" và "eye"); boss Tyrant of the Skies vẫn hiện
		local low = (tostring(name) .. " " .. target.Name):lower()
		if low:find("tyrant", 1, true) and low:find("eye", 1, true) then return end
		local adornee = partOf(target)
		if not adornee then return end
		entries[target] = { cat = cat, target = target, adornee = adornee, name = tostring(name) }
	end

	local function makeView(e)
		local cat, target = e.cat, e.target
		local bb = new("BillboardGui", {
			Size = UDim2.fromOffset(300, 96), AlwaysOnTop = true, StudsOffset = Vector3.new(0, 3, 0),
			Adornee = e.adornee, LightInfluence = 0, ResetOnSpawn = false,
		}, folder)
		local lbl = new("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, cat.health and -10 or 0),
			Font = Enum.Font.Arcade, TextSize = 22, TextYAlignment = Enum.TextYAlignment.Bottom, -- chữ pixel (Arcade), trắng, viền đen; cỡ 22, khung đủ cao cho 3 dòng
			TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = Color3.new(0, 0, 0), Text = e.name,
		}, bb)
		local fill
		if cat.health then -- thanh máu nằm dưới chữ
			local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0.8, 0, 0, 7), BackgroundColor3 = Color3.fromRGB(30, 30, 30), BorderSizePixel = 0 }, bb)
			fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = ESP_ORANGE, BorderSizePixel = 0 }, bar)
		end
		local hl
		if cat.hl and hlCount < HL_MAX and (target:IsA("Model") or target:IsA("Tool")) then
			local okh, h = pcall(function()
				return new("Highlight", { Adornee = target, FillColor = cat.color, OutlineColor = cat.color, FillTransparency = 0.82, OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, folder)
			end)
			if okh and h then hl = h; hlCount = hlCount + 1 end
		end
		if cat.key == "ESP Fruit" then
			local fc, ftr = fruitStyle(e.name .. " " .. target.Name)
			if fc then
				lbl.TextColor3 = fc
				local lum = fc.R * 0.3 + fc.G * 0.59 + fc.B * 0.11
				lbl.TextStrokeColor3 = lum < 0.45 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0) -- màu đậm thì viền trắng cho dễ đọc
				if hl then hl.FillColor, hl.OutlineColor, hl.FillTransparency = fc, fc, ftr end
			end
		end
		e.bb, e.label, e.fill, e.hl = bb, lbl, fill, hl
	end

	local function isCharacterObj(o)
		local m = o:FindFirstAncestorOfClass("Model")
		return m and m:FindFirstChildOfClass("Humanoid") ~= nil
	end
	local function matchNeedle(cat, o)
		if not (o:IsA("BasePart") or o:IsA("Model")) then return false end
		if not o.Name:lower():find(cat.needle, 1, true) then return false end
		local p = o.Parent
		if p and p.Name:lower():find(cat.needle, 1, true) then return false end -- chỉ lấy object ngoài cùng
		return not isCharacterObj(o)
	end

	local EVENT_ISLANDS = { "mystic", "prehistoric", "kitsune", "frozen", "leviathan" }

	-- Quét nhẹ: trả về tập các target còn tồn tại của loại này
	local function scan(cat)
		local seen = {}
		local function add(target, name) seen[target] = true; addEntry(cat, target, name) end
		if cat.key == "ESP Fruit" then
			for _, o in ipairs(workspace:GetChildren()) do
				if (o:IsA("Tool") or o:IsA("Model")) and o.Name:lower():find("fruit", 1, true) and not o:FindFirstChildOfClass("Humanoid") then add(o, o.Name) end
			end
		elseif cat.key == "ESP Boss" then
			local en = workspace:FindFirstChild("Enemies")
			if en then
				for _, m in ipairs(en:GetChildren()) do
					local h = m:FindFirstChildOfClass("Humanoid")
					if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then
						for _, bn in ipairs(OPTIONS["Boss ESP List"]) do
							if bossNameIs(m.Name, bn == "Rip Indra" and "rip_indra" or bn) then add(m, m.Name == "rip_indra" and "Rip Indra" or m.Name); break end
						end
					end
				end
			end
		elseif cat.key == "ESP Player" then
			for _, plr in ipairs(Players:GetPlayers()) do
				local ch = plr.Character
				if plr ~= player and ch and ch.Parent and ch:FindFirstChildOfClass("Humanoid") and ch:FindFirstChild("HumanoidRootPart") then
					add(ch, (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name)
				end
			end
		elseif cat.key == "ESP Monster" then
			local en = workspace:FindFirstChild("Enemies")
			local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if en and me then
				local list = {}
				for _, m in ipairs(en:GetChildren()) do
					local r, h = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
					if r and h and h.Health > 0 then
						local d = (r.Position - me.Position).Magnitude
						if d <= cat.maxDist then list[#list + 1] = { m, d } end
					end
				end
				table.sort(list, function(x, y) return x[2] < y[2] end)
				for i = 1, math.min(#list, cat.maxCount) do add(list[i][1], list[i][1].Name) end
			end
		elseif cat.key == "ESP Sea" then
			for _, fname in ipairs({ "SeaBeasts", "Boats", "SeaEvents" }) do
				local f = workspace:FindFirstChild(fname)
				if f then
					for _, o in ipairs(f:GetChildren()) do
						if o:IsA("Model") or o:IsA("BasePart") then add(o, o.Name) end
					end
				end
			end
			local en = workspace:FindFirstChild("Enemies")
			if en then
				for _, m in ipairs(en:GetChildren()) do
					local n = m.Name:lower()
					if n:find("shark", 1, true) or n:find("leviathan", 1, true) or n:find("seabeast", 1, true)
						or n:find("sea beast", 1, true) or n:find("piranha", 1, true) then
						add(m, m.Name)
					end
				end
			end
		elseif cat.key == "ESP Boat" then
			local f = workspace:FindFirstChild("Boats")
			if f then
				for _, o in ipairs(f:GetChildren()) do
					if o:IsA("Model") or o:IsA("BasePart") then add(o, o.Name) end
				end
			end
		elseif cat.key == "ESP NPC" then
			local f = workspace:FindFirstChild("NPCs")
			if f then
				for _, o in ipairs(f:GetChildren()) do
					if o:IsA("Model") and partOf(o) then add(o, o.Name) end
				end
			end
		elseif cat.key == "ESP Island" then
			local w = workspace:FindFirstChild("_WorldOrigin")
			local locs = w and w:FindFirstChild("Locations")
			if locs then
				for _, o in ipairs(locs:GetChildren()) do add(o, o.Name) end
			end
			local map = workspace:FindFirstChild("Map")
			if map then -- đảo sự kiện (Mirage / Tiền sử / Kitsune / Frozen...) nằm trong Map; không có Locations thì lấy mọi đảo trong Map
				for _, o in ipairs(map:GetChildren()) do
					if (o:IsA("Model") or o:IsA("BasePart")) and partOf(o) then
						local n = o.Name:lower()
						local isEvent = false
						for _, w2 in ipairs(EVENT_ISLANDS) do if n:find(w2, 1, true) then isEvent = true break end end
						if isEvent or not locs then add(o, o.Name) end
					end
				end
			end
		end
		return seen
	end

	local function isOn(cat) return cfg.ESP and cfg.ESP[cat.key] == true end
	local function cleanCat(cat, seen)
		for target, e in pairs(entries) do
			if e.cat == cat and (not seen or not seen[target]) then removeEntry(target) end
		end
	end

	-- Loại nặng: quét toàn map đúng 1 lần (chia nhỏ), sau đó chỉ thêm khi có object mới xuất hiện
	local heavyScanned, descConn = {}, nil
	local function anyHeavyOn()
		for _, cat in ipairs(ESP_CATS) do
			if cat.heavy and isOn(cat) then return true end
		end
		return false
	end
	local function onDescAdded(o)
		if not (o:IsA("BasePart") or o:IsA("Model")) then return end
		for _, cat in ipairs(ESP_CATS) do
			if cat.heavy and isOn(cat) and heavyScanned[cat.key] and matchNeedle(cat, o) then
				addEntry(cat, o, o.Name)
			end
		end
	end
	local function initialHeavyScan(cat)
		heavyScanned[cat.key] = "running"
		task.spawn(function()
			local n = 0
			for _, o in ipairs(workspace:GetDescendants()) do
				n = n + 1
				if n % 1500 == 0 then task.wait() end
				if matchNeedle(cat, o) then addEntry(cat, o, o.Name) end
			end
			heavyScanned[cat.key] = true
		end)
	end

	local cycling = false
	local function cycle(tickN)
		if cycling then return end
		cycling = true
		local ok, err = pcall(function()
			for _, cat in ipairs(ESP_CATS) do
				if isOn(cat) then
					if cat.heavy then
						if not heavyScanned[cat.key] then initialHeavyScan(cat) end
					elseif cat.key ~= "ESP Monster" or tickN % 2 == 0 then
						local ok2, seen = pcall(scan, cat)
						if ok2 then cleanCat(cat, seen) end
					end
				else
					heavyScanned[cat.key] = nil
					cleanCat(cat, nil)
				end
			end
			if anyHeavyOn() then
				if not descConn then descConn = workspace.DescendantAdded:Connect(onDescAdded) end
			elseif descConn then
				descConn:Disconnect(); descConn = nil
			end
		end)
		cycling = false -- luôn nhả khoá, kể cả khi lỗi (trước đây lỗi giữa chừng có thể làm ESP đứng hẳn)
		if not ok and ENV.HalloweenDebug then warn("[Halloween ESP]", err) end
	end

	-- Bật công tắc là quét ngay, không chờ vòng lặp
	for _, cat in ipairs(ESP_CATS) do
		Hooks[cat.key] = function() cycle(0) end
	end
	local function watchPlayer(plr)
		plr.CharacterAdded:Connect(function() task.wait(0.2); cycle(0) end)
	end
	for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
	Players.PlayerAdded:Connect(watchPlayer)
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then enemies.ChildAdded:Connect(function() task.defer(cycle, 0) end) end

	task.spawn(function()
		local tickN = 0
		while gui.Parent do
			cycle(tickN)
			tickN = tickN + 1
			task.wait(0.25)
		end
		if descConn then descConn:Disconnect() end
	end)

	-- Cập nhật: tạo / huỷ nhãn theo khoảng cách, ghi lại chữ khi thay đổi. Duyệt trên bản sao để có thể nhường luồng giữa chừng.
	local function fmtDist(d)
		if d >= 1000 then return string.format("%.1fk m", d / 1000) end
		return math.floor(d) .. "m"
	end
	task.spawn(function()
		local VIEW_MAX = 150 -- tối đa số nhãn cùng lúc: mục tiêu gần nhất được ưu tiên, các nhãn xa hơn giới hạn này sẽ ẩn cho đỡ lag
		while gui.Parent do
			local ch = player.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local list = {}
			for target, e in pairs(entries) do
				if not target.Parent or not e.adornee.Parent then
					removeEntry(target)
				elseif hrp then
					e.dist = (e.adornee.Position - hrp.Position).Magnitude
					list[#list + 1] = e
				end
			end
			table.sort(list, function(a, b) return a.dist < b.dist end)
			for i, e in ipairs(list) do
				local target = e.target
				if entries[target] == e then
					if i > VIEW_MAX or e.dist > (e.cat.maxDist or 1e9) then
						if e.bb then destroyView(e) end
					else
						if not e.bb then makeView(e) end
						if e.cat.health and (not e.hum or not e.hum.Parent) then e.hum = findHum(target) end
						local txt = e.name .. "\n" .. fmtDist(e.dist)
						local hum = e.hum
						if hum then
							txt = txt .. "\n❤ " .. math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
							if e.fill and hum.MaxHealth > 0 then
								e.fill.Size = UDim2.fromScale(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 1)
							end
						end
						if txt ~= e.last and e.label then e.last = txt; e.label.Text = txt end
					end
				end
				if i % 60 == 0 then task.wait() end
			end
			task.wait(0.15)
		end
	end)
end

-- ===== Rương: bay tới rương gần nhất, nhặt xong (hoặc rương biến mất) là bay ngay sang rương khác =====
do
	local CollectionService = game:GetService("CollectionService")
	local busy = false
	local skip = {} -- [part] = thời điểm hết hạn bỏ qua (rương vừa nhặt / không tới được)
	local function skipFor(part, sec) skip[part] = os.clock() + sec end
	local function chestValid(p)
		return p and p.Parent and p:IsDescendantOf(workspace) and not (skip[p] and skip[p] > os.clock())
	end
	local function chestParts()
		local list, seen = {}, {}
		local function add(o)
			local p = o:IsA("BasePart") and o or (o:IsA("Model") and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)))
			if p and not seen[p] and chestValid(p) then seen[p] = true; list[#list + 1] = p end
		end
		local ok, tagged = pcall(function() return CollectionService:GetTagged("_ChestTagged") end)
		if ok then for _, o in ipairs(tagged) do add(o) end end
		local cm = workspace:FindFirstChild("ChestModels")
		if cm then for _, o in ipairs(cm:GetChildren()) do add(o) end end
		if #list == 0 then
			for _, o in ipairs(workspace:GetChildren()) do
				if o.Name:lower():find("chest", 1, true) and (o:IsA("Model") or o:IsA("BasePart")) then add(o) end
			end
		end
		for p, t in pairs(skip) do if t <= os.clock() or not p.Parent then skip[p] = nil end end
		return list
	end
	local function nearest(hrp)
		local best, bd
		for _, p in ipairs(chestParts()) do
			local d = (p.Position - hrp.Position).Magnitude
			if not bd or d < bd then best, bd = p, d end
		end
		return best, bd
	end
	local function chestActive()
		local c = cfg.Chest or {}
		return c["Auto Chest"] or c["Auto Chest Hop"]
	end

	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local collected, hopping, lastJob = 0, false, game.JobId
	local hopToken = 0 -- tăng lên khi tắt Auto Chest Hop để huỷ lần hop đang chạy
	local function hopWanted() return (cfg.Chest or {})["Auto Chest Hop"] == true end

	-- Tìm 1 server bất kỳ trong game này (còn chỗ, khác server hiện tại) rồi dịch chuyển sang
	local function httpGet(url)
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and body ~= "" then return body end
		local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
		if req then
			local ok2, res = pcall(req, { Url = url, Method = "GET" })
			if ok2 and type(res) == "table" and res.Body then return res.Body end
		end
	end
	local function hopRandomServer()
		if hopping then return end
		hopping = true
		hopToken = hopToken + 1
		local myToken = hopToken
		local servers = {}
		local cursor = ""
		for _ = 1, 3 do -- tối đa 3 trang x 100 server
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			if cursor ~= "" then url = url .. "&cursor=" .. cursor end
			local body = httpGet(url)
			if not hopWanted() or myToken ~= hopToken then hopping = false; return end
			local ok, data = pcall(function() return body and HttpService:JSONDecode(body) end)
			if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
			for _, sv in ipairs(data.data) do
				if sv.id ~= game.JobId and sv.id ~= lastJob and (sv.playing or 0) < (sv.maxPlayers or 12) - 1 then
					servers[#servers + 1] = sv.id
				end
			end
			cursor = data.nextPageCursor or ""
			if cursor == "" then break end
		end
		if not hopWanted() or myToken ~= hopToken then hopping = false; return end
		local okTp
		if #servers > 0 then
			okTp = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(#servers)], player)
			end)
		else -- không lấy được danh sách: để Roblox tự chọn server
			okTp = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
		end
		task.delay(12, function() if myToken == hopToken then hopping = false end end) -- thử lại nếu dịch chuyển thất bại
		return okTp
	end

	-- Bay tới rương theo từng khung hình. Trả về: "reached" | "gone" | "stopped" | "timeout"
	local function flyTo(hrp, target, speed)
		local t0 = os.clock()
		while true do
			if not chestActive() or not hrp.Parent then return "stopped" end
			if not chestValid(target) then return "gone" end -- rương mất giữa chừng
			local goal = target.Position + Vector3.new(0, 3, 0)
			local delta = goal - hrp.Position
			local dist = delta.Magnitude
			if dist <= 4 then return "reached" end
			if os.clock() - t0 > 25 then return "timeout" end
			local dt = RunService.Heartbeat:Wait()
			local newPos = hrp.Position + delta.Unit * math.min(dist, speed * math.min(dt, 0.1))
			hrp.CFrame = CFrame.new(newPos) * (hrp.CFrame - hrp.CFrame.Position)
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	end

	local function step()
		local ch = aliveCharacter()
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local target = nearest(hrp)
		if not target then return end
		local speed = math.clamp(tonumber((cfg.Chest or {})["Chest Fly Speed"]) or 200, 50, 600)
		busy = true
		local res = flyTo(hrp, target, speed)
		if res == "reached" and chestValid(target) and hrp.Parent then
			hrp.CFrame = target.CFrame
			if type(firetouchinterest) == "function" then
				pcall(firetouchinterest, hrp, target, 0)
				pcall(firetouchinterest, hrp, target, 1)
			end
			-- chờ rương biến mất (đã nhặt); tối đa 0.8s rồi bỏ qua rương này 30s
			local t0 = os.clock()
			while chestValid(target) and os.clock() - t0 < 0.8 and chestActive() do
				hrp.CFrame = target.CFrame
				task.wait(0.05)
			end
			skipFor(target, 30)
			collected = collected + 1
		elseif res == "timeout" then
			skipFor(target, 60) -- không tới được thì thử rương khác
		end
		busy = false -- "gone": quay lại chọn rương khác ngay, không chờ
	end

	task.spawn(function()
		while gui.Parent do
			local c = cfg.Chest or {}
			local hopOn = c["Auto Chest Hop"]
			if chestActive() and not busy and not hopping then
				local ch = aliveCharacter()
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				if hrp then
					local limit = math.max(1, tonumber(c["Value Collect Chest to Hop"]) or 20)
					local left = nearest(hrp)
					if hopOn and (collected >= limit or not left) then
						collected = 0
						pcall(hopRandomServer)
					else
						pcall(step)
						busy = false
						if left then task.wait() else task.wait(0.3) end
					end
				else
					task.wait(0.3)
				end
			else
				task.wait(0.3)
			end
		end
	end)
	Hooks["Auto Chest Hop"] = function()
		if not hopWanted() then
			hopToken = hopToken + 1 -- huỷ hop đang chờ
			hopping = false
			collected = 0
		end
	end
end

-- ===== Giữ logo để xem các chức năng đang bật =====
local num -- khai báo trước: dùng lại ở phía sau
do -- bọc để không vượt giới hạn 200 biến local của Lua
local panelToken = 0
local PANEL_W = 340
local ON_GREEN = Color3.fromRGB(80, 220, 120)
activePanel = new("Frame", {
	Name = "HalloweenActiveList", Visible = false, BackgroundColor3 = C.bg,
	Size = UDim2.fromOffset(PANEL_W, 320), ZIndex = 60,
}, gui)
corner(activePanel, 20)
stroke(activePanel, C.border, 1.5)
local function pLabel(text, size, pos, sz, col, bold, align)
	return new("TextLabel", {
		BackgroundTransparency = 1, Position = pos, Size = sz, Text = text, TextSize = size, TextColor3 = col,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham, TextXAlignment = align or Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 61,
	}, activePanel)
end
pLabel("Halowin", 18, UDim2.fromOffset(18, 14), UDim2.new(1, -100, 0, 22), C.text, true)
local panelSub = pLabel("", 13, UDim2.fromOffset(18, 38), UDim2.new(1, -100, 0, 18), C.sub)
local panelAv = new("ImageLabel", { Position = UDim2.new(1, -58, 0, 12), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = C.card, ZIndex = 61 }, activePanel)
corner(panelAv, 20)
task.spawn(function()
	local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok then panelAv.Image = img end
end)
pLabel(player.Name, 10, UDim2.new(1, -178, 0, 54), UDim2.fromOffset(160, 14), C.sub, false, Enum.TextXAlignment.Right)
local panelList = new("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(12, 76),
	Size = UDim2.new(1, -24, 1, -76 - 64), ScrollBarThickness = 3, ScrollBarImageColor3 = C.orange,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 61,
}, activePanel)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, panelList)
local openBtn = new("TextButton", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12), Size = UDim2.new(0.62, -14, 0, 40),
	BackgroundColor3 = C.orange, TextColor3 = C.bg, Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 61, Text = "",
}, activePanel)
corner(openBtn, 12)
local closeBtn2 = new("TextButton", {
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.62, 2, 1, -12), Size = UDim2.new(0.38, -14, 0, 40),
	BackgroundColor3 = C.card, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 61, Text = "",
}, activePanel)
corner(closeBtn2, 12)

-- Gom các công tắc: items = đang bật, total = tổng số công tắc (không tính Customize)
local function collectActive()
	local items, total = {}, 0
	local function addSection(sec, top)
		local data = cfg[sec]
		if type(data) ~= "table" then return end
		for _, k in ipairs(sortedKeys(data)) do
			if type(data[k]) == "boolean" then
				total = total + 1
				if data[k] == true then items[#items + 1] = { sec = sec, key = k, tab = top } end
			end
		end
	end
	for _, sec in ipairs(order) do
		if not MERGED[sec] then -- tab đã gộp được duyệt qua GROUPS của tab cha
			local top = tabName(sec)
			addSection(sec, top)
			for _, g in ipairs(GROUPS[sec] or {}) do
				if g ~= sec and g ~= "Customize" then addSection(g, top) end -- Customize chỉ là tuỳ chỉnh giao diện logo/menu
			end
		end
	end
	return items, total
end

local function placeActivePanel(w, h)
	local vp = gui.AbsoluteSize
	local ap, as = toggleButton.AbsolutePosition, toggleButton.AbsoluteSize
	local onLeftHalf = (ap.X + as.X / 2) < vp.X / 2
	local x = onLeftHalf and (ap.X + as.X + 10) or (ap.X - w - 10)
	local y = ap.Y + as.Y / 2 - h / 2
	x = math.clamp(x, 8, math.max(8, vp.X - w - 8))
	y = math.clamp(y, 8, math.max(8, vp.Y - h - 8))
	activePanel.Position = UDim2.fromOffset(x, y)
end

hideActivePanel = function()
	panelToken = panelToken + 1
	activePanel.Visible = false
end
openBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	hideActivePanel()
end)
closeBtn2.MouseButton1Click:Connect(function() hideActivePanel() end)

local function refreshPanelCount()
	local items, total = collectActive()
	panelSub.Text = (isVI() and "Bật " or "On ") .. #items .. " · " .. (isVI() and "Tổng " or "Total ") .. total
end

-- Bảng "chức năng đang bật": mỗi dòng có nút Bật / Tắt, bấm là đổi ngay (giống công tắc trong menu)
showActivePanel = function()
	for _, c in ipairs(panelList:GetChildren()) do
		if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
	end
	openBtn.Text = isVI() and "Mở Giao Diện" or "Open Menu"
	closeBtn2.Text = isVI() and "Đóng" or "Close"
	refreshPanelCount()
	local items = collectActive()
	if #items == 0 then
		new("TextLabel", {
			LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 40), Font = Enum.Font.Gotham, TextSize = 13,
			TextColor3 = C.sub, ZIndex = 62, Text = isVI() and "Chưa có chức năng nào bật" or "No feature is on",
		}, panelList)
	end
	for i, it in ipairs(items) do
		local row = new("Frame", { LayoutOrder = i, Size = UDim2.new(1, -6, 0, 60), BackgroundColor3 = C.card, ZIndex = 62 }, panelList)
		corner(row, 14)
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -96, 0, 22), Text = rowName(it.key),
			Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 63,
		}, row)
		local subText = it.tab
		if tabName(it.sec) ~= it.tab then subText = tabName(it.sec) .. " · " .. it.tab end
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -96, 0, 16), Text = subText,
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 63,
		}, row)
		local btn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(64, 34),
			BackgroundColor3 = C.panel, Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 63, Text = "",
		}, row)
		corner(btn, 10)
		local function paintBtn()
			local on = cfg[it.sec] and cfg[it.sec][it.key] == true
			btn.Text = on and (isVI() and "Bật" or "On") or (isVI() and "Tắt" or "Off")
			btn.TextColor3 = on and ON_GREEN or C.sub
		end
		paintBtn()
		btn.MouseButton1Click:Connect(function()
			ENV.HalloweenSetToggle(it.sec, it.key, not (cfg[it.sec] and cfg[it.sec][it.key] == true))
			paintBtn()
			refreshPanelCount()
		end)
	end
	local h = 76 + math.min(math.max(#items, 1), 5) * 66 + 64
	activePanel.Size = UDim2.fromOffset(PANEL_W, h)
	placeActivePanel(PANEL_W, h)
	activePanel.Visible = true
	panelToken = panelToken + 1
end

-- ===== Tùy chỉnh vị trí menu / logo =====
local MENU_ANCHOR = {
	["Center"] = { 0.5, 0.5 }, ["Top Left"] = { 0, 0 }, ["Top"] = { 0.5, 0 }, ["Top Right"] = { 1, 0 },
	["Bottom Left"] = { 0, 1 }, ["Bottom"] = { 0.5, 1 }, ["Bottom Right"] = { 1, 1 },
}
function num(key, default, lo, hi)
	local n = tonumber(cfg.Customize[key]) or default
	return math.clamp(n, lo, hi)
end

local function applyMenuPosition()
	local a = MENU_ANCHOR[cfg.Customize["Menu Position"]] or MENU_ANCHOR.Center
	local sc = menuScale.Scale
	local halfW, halfH = (MENU.W / 2) * sc, (main.Size.Y.Offset / 2) * sc
	local ox = a[1] == 0 and (halfW + 8) or (a[1] == 1 and -(halfW + 8)) or 0
	local oy = a[2] == 0 and (halfH + 8) or (a[2] == 1 and -(halfH + 8)) or 0
	local pos = UDim2.new(a[1], ox + num("Menu Offset X", 0, -2000, 2000), a[2], oy + num("Menu Offset Y", 0, -2000, 2000))
	if collapsed then expandedPos = pos else main.Position = pos end -- đang thu nhỏ: giữ thanh ở trên cùng, áp vị trí mới khi mở lại
end

local function applyLogoSize()
	local s = num("Logo Size", 44, 28, 90)
	toggleButton.Size = UDim2.fromOffset(s, s) -- hình tròn: rộng = cao
end

local function applyLogoPosition()
	local s = num("Logo Size", 44, 28, 90)
	local m = s / 2 + 12
	local p = cfg.Customize["Logo Position"]
	if p == "Right" then toggleButton.AnchorPoint, toggleButton.Position = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0)
	elseif p == "Top" then toggleButton.AnchorPoint, toggleButton.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0, m)
	elseif p == "Bottom" then toggleButton.AnchorPoint, toggleButton.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, -m)
	else toggleButton.AnchorPoint, toggleButton.Position = Vector2.new(0, 0.5), UDim2.new(0, 12, 0.5, 0) end
end

Hooks["Menu Position"] = applyMenuPosition
Hooks["Menu Offset X"] = applyMenuPosition
Hooks["Menu Offset Y"] = applyMenuPosition
Hooks["Menu Scale"] = function()
	userScale = num("Menu Scale", 100, 50, 130) / 100
	fitMenuToScreen()
	applyMenuPosition()
end
Hooks["Logo Position"] = applyLogoPosition
Hooks["Logo Size"] = function() applyLogoSize(); applyLogoPosition() end

-- ===== Xóa thông báo (Setting > Remove Notifications) =====
-- Ẩn các ScreenGui thông báo của game (tên có chữ "notif"); tắt công tắc hoặc xóa menu sẽ khôi phục lại.
local notifHidden, notifConn = {}, nil
local function isNotifGui(o)
	return o ~= gui and o:IsA("ScreenGui") and o.Name:lower():find("notif", 1, true) ~= nil
end
local function hideNotif(o)
	if o.Enabled then notifHidden[o] = true; o.Enabled = false end
end
local function applyNotifications()
	if cfg.Setting["Remove Notifications"] then
		for _, o in ipairs(playerGui:GetChildren()) do
			if isNotifGui(o) then hideNotif(o) end
		end
		if not notifConn then
			notifConn = playerGui.ChildAdded:Connect(function(o)
				task.defer(function()
					if cfg.Setting["Remove Notifications"] and isNotifGui(o) then hideNotif(o) end
				end)
			end)
		end
	else
		if notifConn then notifConn:Disconnect(); notifConn = nil end
		for o in pairs(notifHidden) do
			if o.Parent then o.Enabled = true end
		end
		table.clear(notifHidden)
	end
end
Hooks["Remove Notifications"] = applyNotifications
restoreNotifications = function()
	if notifConn then notifConn:Disconnect(); notifConn = nil end
	for o in pairs(notifHidden) do
		if o.Parent then o.Enabled = true end
	end
	table.clear(notifHidden)
end

-- Áp dụng giá trị đã lưu khi mở menu
userScale = num("Menu Scale", 100, 50, 130) / 100
fitMenuToScreen()
applyMenuPosition()
applyLogoSize()
applyLogoPosition()
applyNotifications()
end -- hết khối giải phóng biến local (menu / thông báo)

-- ===== Auto Load Script: lưu cấu hình + tự chạy lại script sau khi teleport / đổi server =====
-- Cần executor hỗ trợ queue_on_teleport, writefile, readfile. Đặt file script vào thư mục workspace
-- (tên khớp "Script File") hoặc nhập link raw vào "Script URL".
do
	local HttpService = game:GetService("HttpService")
	local CONFIG_FILE = "Halowinscript_Config.json"
	local queueFn = (type(queue_on_teleport) == "function" and queue_on_teleport)
		or (type(syn) == "table" and syn.queue_on_teleport) or (type(fluxus) == "table" and fluxus.queue_on_teleport)

	local lastSaved
	local function saveConfig()
		if type(writefile) ~= "function" then return end
		local ok, enc = pcall(function() return HttpService:JSONEncode(cfg) end)
		if ok and enc ~= lastSaved then
			if pcall(writefile, CONFIG_FILE, enc) then lastSaved = enc end
		end
	end

	local function buildLoader()
		local st = cfg.Setting
		local url = tostring(st["Script URL"] or "")
		local file = tostring(st["Script File"] or "")
		return ([[
repeat task.wait() until game:IsLoaded()
repeat task.wait() until game:GetService("Players").LocalPlayer
task.wait(3)
local GE = (type(getgenv) == "function" and getgenv()) or _G
if game.JobId ~= "" and GE.__HaloAutoLoadJob == game.JobId then return end -- đã tự chạy trong server này: không chạy lần 2
GE.__HaloAutoLoadJob = game.JobId
local HS = game:GetService("HttpService")
local on = false
pcall(function()
	if isfile(%q) then on = HS:JSONDecode(readfile(%q)).Setting["Auto Load Script"] == true end
end)
if not on then return end
local src
local url, file = %q, %q
if url ~= "" then
	local ok, r = pcall(function() return game:HttpGet(url) end)
	if ok then src = r end
end
if not src and file ~= "" and isfile and isfile(file) then src = readfile(file) end
-- không thấy file theo tên đã ghi: tự tìm file Halowinscript*.lua (số phiên bản lớn nhất) trong thư mục workspace
if not src and type(listfiles) == "function" then
	local best, bestN = nil, -1
	for _, dir in ipairs({ "", "." }) do
		local okL, list = pcall(listfiles, dir)
		if okL and type(list) == "table" then
			for _, f in ipairs(list) do
				local nm = tostring(f):gsub("\\", "/"):match("([^/]+)$")
				if nm and nm:lower():find("^halowin") and nm:lower():find("%%.lua$") then
					local n = tonumber(nm:match("(%%d+)%%.lua$")) or 0
					if n > bestN then best, bestN = f, n end
				end
			end
		end
		if best then break end
	end
	if best then pcall(function() src = readfile(best) end) end
end
if src then
	local f, e = loadstring(src)
	if f then
		local okRun, eRun = pcall(f)
		if not okRun then warn("[Halowinscript] lỗi khi chạy lại: " .. tostring(eRun)) end
	else
		warn("[Halowinscript] không nạp được script: " .. tostring(e))
	end
else
	warn("[Halowinscript] không tìm thấy file script để chạy lại (đặt file Halowinscript*.lua vào thư mục workspace)")
end
]]):format(CONFIG_FILE, CONFIG_FILE, url, file)
	end

	local queued = false
	local function queueReload()
		if not queueFn or queued or not cfg.Setting["Auto Load Script"] then return end
		saveConfig()
		if pcall(queueFn, buildLoader()) then queued = true end
	end

	Hooks["Auto Load Script"] = function() saveConfig(); queueReload() end
	Hooks["Script URL"] = function() queued = false; saveConfig(); queueReload() end
	Hooks["Script File"] = Hooks["Script URL"]

	track(player.OnTeleport:Connect(function()
		saveConfig()
		queueReload() -- đã xếp hàng từ trước thì không xếp thêm (tránh chạy 2 lần)
	end))
	-- Xếp hàng ngay khi vừa chạy script nếu đã bật sẵn: trước đây chỉ xếp lúc bấm công tắc / lúc đang teleport nên hay không kịp chạy lại
	task.defer(queueReload)

	task.spawn(function() -- lưu cấu hình định kỳ để giữ lại các công tắc đã bật
		while gui.Parent do
			saveConfig()
			task.wait(3)
		end
	end)
	queueReload()
end

-- ===== Ẩn chữ "Chết Gần Đây - Đã tắt PvP" (và bảng trạng thái PvP tương tự) hiện giữa màn hình / trên đầu nhân vật =====
do
	local PAT = { "chết gần đây", "recently died", "đã tắt pvp", "pvp disabled", "pvp is off" }
	local function isBanner(t)
		t = tostring(t or ""):lower()
		for _, k in ipairs(PAT) do if t:find(k, 1, true) then return true end end
		return false
	end
	local function hideIn(root)
		if not root then return end
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("TextLabel") and isBanner(d.Text) then
				pcall(function()
					d.Visible = false
					d.TextTransparency = 1
					local bb = d:FindFirstAncestorWhichIsA("BillboardGui")
					if bb then bb.Enabled = false end
				end)
			end
		end
	end
	task.spawn(function()
		while gui.Parent do
			if (cfg.Setting or {})["Hide PvP Banner"] ~= false then
				pcall(hideIn, player.Character)
				pcall(hideIn, playerGui:FindFirstChild("Main"))
			end
			task.wait(0.5)
		end
	end)
end

-- ===== Farm: cày quái, nhận nhiệm vụ, bay lại gần chỗ quái và bắt đầu đánh =====
-- Dùng vũ khí và kỹ năng đã chọn ở Setting Farm / Skills. Chưa thử trong game: tên quái, tên nhiệm vụ và remote theo trí nhớ.
do
	local VIM = game:GetService("VirtualInputManager")
	local VU = game:GetService("VirtualUser")
	local RT = ENV.HalloweenRT
	local CollectionService = game:GetService("CollectionService")
	local function commF() return getRemote("CommF_") or getRemote("CommonF") end

	-- ===== M1 không click màn hình =====
	-- Gửi thẳng đòn đánh thường lên server (RegisterAttack + RegisterHit) cho quái trong tầm, kèm tool:Activate().
	-- KHÔNG dùng VirtualUser / VirtualInputManager nên không có click chuột ảo lên màn hình.
	do
		local okNet, Net = pcall(function() return game:GetService("ReplicatedStorage"):WaitForChild("Modules", 3):WaitForChild("Net", 3) end)
		local regAttack = okNet and Net and Net:FindFirstChild("RE/RegisterAttack")
		local regHit = okNet and Net and Net:FindFirstChild("RE/RegisterHit")
		local HIT_PARTS = { "RightLowerArm", "RightUpperArm", "LeftLowerArm", "LeftUpperArm", "RightHand", "LeftHand", "HumanoidRootPart" }
		RT.m1Hit = function(tool, range, noActivate)
			if tool and not noActivate then pcall(function() tool:Activate() end) end -- noActivate = Fast Attack: chỉ gửi đòn đánh, không bấm M1
			if not (regAttack and regHit) then return end
			local ch = player.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			local en = workspace:FindFirstChild("Enemies")
			if not (root and en) then return end
			range = range or 60
			-- BẢN 28 / v21: đánh nhiều con cùng lúc (tối đa 30 con trong tầm), nhịp đánh nhanh
			local targets, first = {}, nil
			for _, mb in ipairs(en:GetChildren()) do
				local h = mb:FindFirstChildOfClass("Humanoid")
				local r = mb:FindFirstChild("HumanoidRootPart")
				if h and r and h.Health > 0 and (r.Position - root.Position).Magnitude <= range then
					local part
					for _, n in ipairs(HIT_PARTS) do part = mb:FindFirstChild(n); if part then break end end
					part = part or r
					targets[#targets + 1] = { mb, part }
					first = first or part
					if #targets >= 30 then break end
				end
			end
			if not first then return end
			pcall(function() regAttack:FireServer(0) end)
			pcall(function() regHit:FireServer(first, targets) end)
		end
	end

	-- Nhiệm vụ Sea 1: { cấp tối thiểu, tên nhiệm vụ, số thứ tự, tên quái }
	local SEA1 = {
		{ 1, "BanditQuest1", 1, "Bandit" }, { 10, "JungleQuest", 1, "Monkey" }, { 15, "JungleQuest", 2, "Gorilla" },
		{ 30, "BuggyQuest1", 1, "Pirate" }, { 40, "BuggyQuest1", 2, "Brute" }, { 60, "DesertQuest", 1, "Desert Bandit" },
		{ 75, "DesertQuest", 2, "Desert Officer" }, { 90, "SnowQuest", 1, "Snow Bandit" }, { 100, "SnowQuest", 2, "Snowman" },
		{ 120, "MarineQuest2", 1, "Chief Petty Officer" }, { 150, "SkyQuest", 1, "Sky Bandit" }, { 175, "SkyQuest", 2, "Dark Master" },
		{ 190, "PrisonerQuest", 1, "Prisoner" }, { 210, "PrisonerQuest", 2, "Dangerous Prisoner" },
		{ 250, "ColosseumQuest", 1, "Toga Warrior" }, { 275, "ColosseumQuest", 2, "Gladiator" },
		{ 300, "MagmaQuest", 1, "Military Soldier" }, { 325, "MagmaQuest", 2, "Military Spy" },
		{ 375, "FishmanQuest", 1, "Fishman Warrior" }, { 400, "FishmanQuest", 2, "Fishman Commando" },
		{ 450, "SkyExp1Quest", 1, "God's Guard" }, { 475, "SkyExp1Quest", 2, "Shanda" },
		{ 525, "SkyExp2Quest", 1, "Royal Squad" }, { 550, "SkyExp2Quest", 2, "Royal Soldier" },
		{ 625, "FountainQuest", 1, "Galley Pirate" }, { 650, "FountainQuest", 2, "Galley Captain" },
	}
	local SEA2 = {
		{ 700, "Area1Quest", 1, "Raider" }, { 725, "Area1Quest", 2, "Mercenary" }, { 775, "Area2Quest", 1, "Swan Pirate" },
		{ 800, "Area2Quest", 2, "Factory Staff" }, { 875, "MarineQuest3", 1, "Marine Lieutenant" }, { 900, "MarineQuest3", 2, "Marine Captain" },
		{ 950, "ZombieQuest", 1, "Zombie" }, { 975, "ZombieQuest", 2, "Vampire" }, { 1000, "SnowMountainQuest", 1, "Snow Trooper" },
		{ 1050, "SnowMountainQuest", 2, "Winter Warrior" }, { 1100, "IceSideQuest", 1, "Lab Subordinate" }, { 1125, "IceSideQuest", 2, "Horned Warrior" },
		{ 1175, "FireSideQuest", 1, "Magma Ninja" }, { 1200, "FireSideQuest", 2, "Lava Pirate" }, { 1250, "ShipQuest1", 1, "Ship Deckhand" },
		{ 1275, "ShipQuest1", 2, "Ship Engineer" }, { 1300, "ShipQuest2", 1, "Ship Steward" }, { 1325, "ShipQuest2", 2, "Ship Officer" },
		{ 1350, "FrostQuest", 1, "Arctic Warrior" }, { 1375, "FrostQuest", 2, "Snow Lurker" }, { 1425, "ForgottenQuest", 1, "Sea Soldier" },
		{ 1450, "ForgottenQuest", 2, "Water Fighter" },
	}
	local SEA3 = {
		{ 1500, "PiratePortQuest", 1, "Pirate Millionaire" }, { 1525, "PiratePortQuest", 2, "Pistol Billionaire" },
		{ 1575, "AmazonQuest", 1, "Dragon Crew Warrior" }, { 1600, "AmazonQuest", 2, "Dragon Crew Archer" },
		{ 1625, "AmazonQuest2", 1, "Female Islander" }, { 1650, "AmazonQuest2", 2, "Giant Islander" },
		{ 1700, "MarineTreeIsland", 1, "Marine Commodore" }, { 1725, "MarineTreeIsland", 2, "Marine Rear Admiral" },
		{ 1775, "DeepForestIsland3", 1, "Fishman Raider" }, { 1800, "DeepForestIsland3", 2, "Fishman Captain" },
		{ 1825, "DeepForestIsland", 1, "Forest Pirate" }, { 1850, "DeepForestIsland", 2, "Mythological Pirate" },
		{ 1900, "DeepForestIsland2", 1, "Jungle Pirate" }, { 1925, "DeepForestIsland2", 2, "Musketeer Pirate" },
		{ 1975, "HauntedQuest1", 1, "Reborn Skeleton" }, { 2000, "HauntedQuest1", 2, "Living Zombie" },
		{ 2025, "HauntedQuest2", 1, "Demonic Soul" }, { 2050, "HauntedQuest2", 2, "Posessed Mummy" },
		{ 2075, "NutsIslandQuest", 1, "Peanut Scout" }, { 2100, "NutsIslandQuest", 2, "Peanut President" },
		{ 2125, "IceCreamIslandQuest", 1, "Ice Cream Chef" }, { 2150, "IceCreamIslandQuest", 2, "Ice Cream Commander" },
		{ 2200, "CakeQuest1", 1, "Cookie Crafter" }, { 2225, "CakeQuest1", 2, "Cake Guard" },
		{ 2250, "CakeQuest2", 1, "Baking Staff" }, { 2275, "CakeQuest2", 2, "Head Baker" },
		{ 2300, "ChocQuest1", 1, "Cocoa Warrior" }, { 2325, "ChocQuest1", 2, "Chocolate Bar Battler" },
		{ 2350, "ChocQuest2", 1, "Sweet Thief" }, { 2375, "ChocQuest2", 2, "Candy Rebel" },
		{ 2400, "CandyQuest1", 1, "Candy Pirate" }, { 2425, "CandyQuest1", 2, "Snow Demon" },
		{ 2450, "TikiQuest1", 1, "Isle Outlaw" }, { 2475, "TikiQuest1", 2, "Island Boy" },
		{ 2500, "TikiQuest2", 1, "Sun-kissed Warrior" }, { 2525, "TikiQuest2", 2, "Isle Champion" },
		{ 2550, "TikiQuest3", 1, "Serpent Hunter" }, { 2575, "TikiQuest3", 2, "Skull Slayer" },
	}
	local function playerLevel()
		local d = player:FindFirstChild("Data")
		local l = d and d:FindFirstChild("Level")
		return l and tonumber(l.Value) or 1
	end
	local function questTable()
		local pid = ENV.HalloweenPid()
		return (pid == 2753915549 and SEA1) or (pid == 4442272183 and SEA2) or (pid == 7449423635 and SEA3) or nil
	end
	-- Farm Bones / Katakuri / Tyrant: CHỈ nhận nhiệm vụ ở đúng 3 NPC (Lâu Đài Bóng Tối 2, Bánh Kem 2, Tiki 3), không dùng NPC nhiệm vụ nào khác
	local SPECIAL_NPC = { HauntedQuest = "HauntedQuest2", CakeQuest = "CakeQuest2", TikiQuest = "TikiQuest3" }
	-- Nhiệm vụ phù hợp cấp hiện tại; prefixes (nếu có) giới hạn theo nhóm nhiệm vụ
	local function questFor(level, prefixes)
		local tbl = questTable()
		if not tbl then return nil end
		local pick, first
		for _, q in ipairs(tbl) do
			local okPrefix = not prefixes
			if prefixes then
				for _, pf in ipairs(prefixes) do if q[2]:sub(1, #pf) == pf and (not SPECIAL_NPC[pf] or q[2] == SPECIAL_NPC[pf]) then okPrefix = true end end
			end
			if okPrefix then
				first = first or q
				if level >= q[1] then pick = q end
			end
		end
		return pick or first
	end
	local qCache = { t = -1, v = false }
	local function questActive()
		-- BẢN 29: nhiệm vụ còn hiệu lực khi bảng còn hiện, HOẶC chữ tiến độ "(x/y)" còn x < y; chỉ coi là xong khi đủ số quái hoặc bảng mất liên tục > 4 giây
		local now = os.clock()
		if now - qCache.t < 0.25 then return qCache.v end
		local RTq = ENV.HalloweenRT
		local v = false
		local main = playerGui:FindFirstChild("Main")
		local q = main and main:FindFirstChild("Quest")
		local pa, pb
		if q then
			local a, b
			for _, d in ipairs(q:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					local x, y = tostring(d.Text):match("(%d+)%s*/%s*(%d+)")
					if x then a, b = tonumber(x), tonumber(y) break end
				end
			end
			pa, pb = a, b
			if a and b then
				if a < b then v = true end -- chưa đủ số quái: chưa xong, dù bảng chớp tắt
			elseif q.Visible then v = true end
		end
		if v and RTq then RTq.qLastActive = now end
		if not v and RTq then
			if RTq.questAcceptedAt and now - RTq.questAcceptedAt < 6 then v = true end -- vừa nhận: bảng hiện trễ
			local doneByCount = false
			if q then
				for _, d in ipairs(q:GetDescendants()) do
					if d:IsA("TextLabel") then
						local x, y = tostring(d.Text):match("(%d+)%s*/%s*(%d+)")
						if x and tonumber(x) >= tonumber(y) then doneByCount = true break end
					end
				end
			end
			if not v and not doneByCount and RTq.qLastActive and now - RTq.qLastActive < 2 then v = true end -- bảng chớp tắt thoáng qua
		end
		-- BẢN 30: KHOÁ NHIỆM VỤ. Có nhiệm vụ đang làm (script nhận hoặc nhận tay) thì coi là CHƯA XONG cho tới khi:
		--  (a) bảng ghi đủ số quái (x >= y), hoặc (b) bảng biến mất LIÊN TỤC > 6 giây khi đã làm gần đủ (x >= y-1), hoặc (c) bảng mất liên tục > 90 giây (bị bỏ / mất thật).
		-- Bảng chớp / ẩn / hồi sinh / hết quái chờ spawn đều KHÔNG mở khoá, nên không nhận nhiệm vụ khác giữa chừng.
		if RTq then
			local lock = RTq.questLock
			if lock then
				if pa and pb then
					if lock.a and pa < lock.a then lock.a = nil end -- số quái tụt về (nhiệm vụ mới thay thế): đọc lại từ đầu
					lock.a, lock.b = pa, pb
				end
				if pa and pb and pa >= pb then
					RTq.questLock = nil; RTq.questDoneAt = now; v = false -- đủ số quái: xong thật
				elseif v then
					lock.goneAt = nil
				else
					lock.goneAt = lock.goneAt or now
					local gone = now - lock.goneAt
					local near = lock.a and lock.b and lock.a >= lock.b - 1
					v = true -- bảng ẩn tạm: vẫn coi là đang làm nhiệm vụ. Chỉ mở khoá khi đủ số quái (x/y) hoặc game báo hoàn thành; không tính giây
				end
			elseif v then
				RTq.questLock = { key = "manual", at = now } -- nhiệm vụ có sẵn (nhận tay / từ lần trước): cũng giữ, không nhận cái khác
			end
		end
		qCache.t, qCache.v = now, v
		return v
	end
	-- v22.8: chỉ cho phép gửi lệnh nhận nhiệm vụ khi bảng nhiệm vụ đã thật sự trống:
	--  * tiến độ còn x < y  => chưa xong, không nhận;  * bảng còn hiện (Main.Quest.Visible) => chờ server ẩn bảng (tối đa 1,5 giây sau khi xong)
	function RT.questReadyToAccept()
		local a, b = RT.questProgress()
		if a and b and a < b then RT.qVisSince = nil return false end
		local main = playerGui:FindFirstChild("Main")
		local q = main and main:FindFirstChild("Quest")
		if q and q.Visible then
			RT.qVisSince = RT.qVisSince or os.clock()
			if os.clock() - RT.qVisSince < 1.5 then return false end
		else
			RT.qVisSince = nil
		end
		return true
	end
	-- v22.6: đọc tiến độ nhiệm vụ (x/y) trên bảng; trả về nil nếu không đọc được
	function RT.questProgress()
		local main = playerGui:FindFirstChild("Main")
		local q = main and main:FindFirstChild("Quest")
		if not q then return nil end
		for _, d in ipairs(q:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local x, y = tostring(d.Text):match("(%d+)%s*/%s*(%d+)")
				if x then return tonumber(x), tonumber(y) end
			end
		end
		return nil
	end

	-- Nhiệm vụ của từng boss (ghi theo trí nhớ, chưa thử trong game; sai thì sửa ở đây). Boss không có trong bảng thì dùng nhiệm vụ theo cấp.
	-- Dạng: [tên boss] = { tên nhiệm vụ, số thứ tự }
	ENV.HalloweenBossQuest = {
		["Gorilla King"] = { "JungleQuest", 3 }, ["Bobby"] = { "BuggyQuest1", 3 }, ["Yeti"] = { "SnowQuest", 3 },
		["Vice Admiral"] = { "MarineQuest2", 2 }, ["Warden"] = { "ImpelQuest", 1 }, ["Chief Warden"] = { "ImpelQuest", 2 }, ["Swan"] = { "ImpelQuest", 3 },
		["Magma Admiral"] = { "MagmaQuest", 3 }, ["Fishman Lord"] = { "FishmanQuest", 3 }, ["Wysper"] = { "SkyExp1Quest", 3 },
		["Thunder God"] = { "SkyExp2Quest", 3 }, ["Cyborg"] = { "FountainQuest", 3 }, ["Diamond"] = { "Area1Quest", 3 },
		["Jeremy"] = { "Area2Quest", 3 }, ["Fajita"] = { "MarineQuest3", 3 }, ["Smoke Admiral"] = { "IceSideQuest", 3 },
		["Tide Keeper"] = { "ForgottenQuest", 3 }, ["Stone"] = { "PiratePortQuest", 3 }, ["Island Empress"] = { "AmazonQuest2", 3 },
		["Kilo Admiral"] = { "MarineTreeIsland", 3 }, ["Captain Elephant"] = { "DeepForestIsland", 3 },
		["Beautiful Pirate"] = { "DeepForestIsland2", 3 }, ["Cake Queen"] = { "IceCreamIslandQuest", 3 },
	}
	ENV.HalloweenBossQuestFor = function(bossName)
		if not bossName then return nil end
		local want = tostring(bossName):lower()
		for n, v in pairs(ENV.HalloweenBossQuest) do
			if n:lower() == want then return { 0, v[1], v[2], n } end
		end
	end

	local BONE_MOBS = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
	-- Katakuri (Cake Prince) xuất hiện sau khi cày quái đảo Cake / Chocolate; Tyrant of the Skies ở đảo Tiki Outpost.
	-- Ghi theo trí nhớ, chưa thử trong game.
	local CAKE_MOBS = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker", "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel" }
	local CAKE_LAND_MOBS = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
	local TYRANT_MOBS = { "Isle Outlaw", "Island Boy", "Sun-kissed Warrior", "Isle Champion", "Serpent Hunter", "Skull Slayer" } -- quái đảo Tiki Outpost
	local function enemyPresent(prefix)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") and bossNameIs(mb.Name, prefix) then return mb.Name end
		end
	end
	-- Nguyên liệu -> quái rơi ra nó (gom đủ 3 sea; quái không có ở sea hiện tại sẽ tự bị bỏ qua). Ghi theo trí nhớ, sai thì sửa ở đây.
	local MATERIAL_MOBS = {
		["Magma Ore"] = { "Military Soldier", "Military Spy", "Lava Pirate", "Magma Ninja" },
		["Fish Tail"] = { "Fishman Warrior", "Fishman Commando", "Fishman Raider", "Fishman Captain" },
		["Scrap Metal"] = { "Pirate", "Brute", "Mercenary", "Swan Pirate", "Factory Staff" },
		["Leather"] = { "Brute", "Marine Captain", "Jungle Pirate", "Forest Pirate" },
		["Angel Wings"] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" },
		["Mystic Droplet"] = { "Sea Soldier", "Water Fighter" },
		["Radioactive Material"] = { "Factory Staff" },
		["Vampire Fangs"] = { "Vampire" },
		["Demonic Wisp"] = { "Demonic Soul" },
		["Conjured Cocoa"] = { "Cocoa Warrior", "Chocolate Bar Battler" },
		["Dragon Scale"] = { "Dragon Crew Warrior", "Dragon Crew Archer" },
		["Gunpowder"] = { "Pistol Billionaire" },
		["Mini Tusk"] = { "Mythological Pirate" },
	}

	-- Xác định đang farm kiểu nào. Trả về { mobs, quest, weapon, noAttack, aura } hoặc nil
	-- Chạy đúng 1 kiểu: "Start Farm" (Level / Bones / Aura) được ưu tiên, sau đó tới "Start Farm Material", rồi "Start Farm Mastery".
	-- Thông thạo của vũ khí loại kind (Melee / Sword): lấy tool đầu tiên đang có, không có tool nào thì coi như đủ 600 để không farm
	local function masteryOf(kind)
		for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.ToolTip == kind then
						local lv = t:FindFirstChild("Level")
						return lv and tonumber(lv.Value) or 0
					end
				end
			end
		end
		return 600
	end

		-- ===== Nhiệm vụ thông minh =====
	-- Luôn ưu tiên nhiệm vụ CAO NHẤT hợp cấp. Nếu quái của nhiệm vụ đó chưa spawn (đang trống / chưa ra đủ) hơn vài giây
	-- thì nhận nhiệm vụ cao thứ hai (rồi thứ ba...) có quái đang sống. Đang làm dở nhiệm vụ nào mà quái của nó còn thì GIỮ NGUYÊN,
	-- xong nhiệm vụ mới xét lại từ nhiệm vụ cao nhất. sameGroup = true: chỉ đổi trong cùng 1 nhóm nhiệm vụ (cùng NPC / đảo) — dùng cho farm Level.
	do
	local SQ = { cur = {}, lowSince = {} }
	local SQ_MIN_ALIVE = 1 -- số quái đang sống tối thiểu để coi là "đã spawn"
	local SQ_WAIT = 4      -- giây chờ quái nhiệm vụ cao nhất spawn trước khi chuyển sang nhiệm vụ kế
	local function sqAlive(mobName)
		local en = workspace:FindFirstChild("Enemies")
		local n = 0
		if en then
			for _, mb in ipairs(en:GetChildren()) do
				local h = mb:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") and bossNameIs(mb.Name, mobName) then n = n + 1 end
			end
		end
		return n
	end
	function RT.smartQuest(level, prefixes, sameGroup)
		local tbl = questTable()
		if not tbl then return nil end
		-- BẢN 34: đã nhận nhiệm vụ nào thì GIỮ ĐÚNG nhiệm vụ + quái đó cho tới khi xong.
		-- Trước đây quái nhiệm vụ chưa spawn kịp > 4 giây là script đổi sang nhiệm vụ / quái khác (sang bãi khác) dù nhiệm vụ cũ chưa xong.
		do
			local acc = RT.acceptedQuest
			if acc then
				if not questActive() then
					RT.acceptedQuest, RT.accNoMobAt = nil, nil -- nhiệm vụ đã xong / mất thật: xét lại từ đầu
				else
					local okGroup, inTbl = true, false
					for _, e in ipairs(tbl) do if e[2] == acc[2] and e[3] == acc[3] then inTbl = true end end
					if prefixes then
						okGroup = false
						for _, pf in ipairs(prefixes) do if acc[2]:sub(1, #pf) == pf then okGroup = true end end
					end
					if okGroup and inTbl then
						if sqAlive(acc[4]) >= 1 then RT.accNoMobAt = nil else RT.accNoMobAt = RT.accNoMobAt or os.clock() end
						-- v22.6: đã nhận nhiệm vụ thì GIỮ tới khi xong. Chỉ thả khi chưa đánh được con nào (0/y) và quái không ra suốt 240 giây
						local pa0 = RT.questProgress()
						if not RT.accNoMobAt or (pa0 and pa0 > 0) or os.clock() - RT.accNoMobAt < 240 then return acc end
						RT.acceptedQuest, RT.accNoMobAt = nil, nil
					end
				end
			end
		end
		local list = {}
		for _, q in ipairs(tbl) do
			local okPrefix = not prefixes
			if prefixes then
				for _, pf in ipairs(prefixes) do if q[2]:sub(1, #pf) == pf and (not SPECIAL_NPC[pf] or q[2] == SPECIAL_NPC[pf]) then okPrefix = true end end
			end
			if okPrefix and level >= q[1] then list[#list + 1] = q end
		end
		if #list == 0 then return questFor(level, prefixes) end
		table.sort(list, function(a, b) return a[1] > b[1] end)
		local top = list[1]
		if sameGroup then
			local same = {}
			for _, q in ipairs(list) do if q[2] == top[2] then same[#same + 1] = q end end
			list = same
		end
		local gkey = table.concat(prefixes or { "*" }, ",") .. (sameGroup and ("|" .. top[2]) or "")
		local now = os.clock()
		-- đang làm dở nhiệm vụ này và quái của nó còn: giữ nguyên, không bỏ giữa chừng
		local cur = SQ.cur[gkey]
		if cur and questActive() and sqAlive(cur[4]) >= 1 then return cur end
		-- nhiệm vụ cao nhất có quái -> dùng luôn
		if sqAlive(top[4]) >= SQ_MIN_ALIVE then
			SQ.lowSince[gkey] = nil
			SQ.cur[gkey] = top
			return top
		end
		-- quái nhiệm vụ cao nhất chưa spawn: chờ một chút (có thể do map chưa tải), rồi qua nhiệm vụ kế tiếp có quái
		SQ.lowSince[gkey] = SQ.lowSince[gkey] or now
		if now - SQ.lowSince[gkey] >= SQ_WAIT then
			for i = 2, #list do
				if sqAlive(list[i][4]) >= SQ_MIN_ALIVE then
					SQ.cur[gkey] = list[i]
					return list[i]
				end
			end
		end
		SQ.cur[gkey] = top
		return top
	end
	end

	-- BẢN 33: xoay vòng NPC nhiệm vụ cho Farm Bones / Katakuri / Tyrant (chim). Trước đây luôn nhận lại nhiệm vụ CAO NHẤT của 1 NPC;
	-- giờ xong nhiệm vụ nào thì đi nhận nhiệm vụ kế tiếp trong nhóm (NPC khác), bỏ qua nhiệm vụ nhận hỏng (60 giây) hoặc quái chưa spawn.
	do
		local base = RT.smartQuest
		local function aliveOf(name)
			local en, n = workspace:FindFirstChild("Enemies"), 0
			if en then
				for _, mb in ipairs(en:GetChildren()) do
					local h = mb:FindFirstChildOfClass("Humanoid")
					if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") and bossNameIs(mb.Name, name) then n = n + 1 end
				end
			end
			return n
		end
		RT.smartQuest = function(level, prefixes, sameGroup)
			local q = base(level, prefixes, sameGroup)
			if (cfg.Farm or {})["Rotate Quest NPCs"] == false or sameGroup or not prefixes or not q then return q end
			local pf = prefixes[1]
			local acc = RT.specialAccepted
			if acc and acc[2]:sub(1, #pf) == pf then
				if questActive() then return acc end -- đang làm dở: giữ nguyên
				RT.rotLast = RT.rotLast or {}
				RT.rotLast[pf] = acc[2] .. acc[3]
				RT.specialAccepted = nil
			end
			local last = RT.rotLast and RT.rotLast[pf]
			if not last then return q end
			local list = {}
			for _, e in ipairs(questTable() or {}) do
				if e[2]:sub(1, #pf) == pf and level >= e[1] and (not SPECIAL_NPC[pf] or e[2] == SPECIAL_NPC[pf]) then list[#list + 1] = e end
			end
			if #list <= 1 then return q end
			table.sort(list, function(a, b) return a[1] < b[1] end)
			local idx = 0
			for i, e in ipairs(list) do if e[2] .. e[3] == last then idx = i end end
			local now = os.clock()
			for step = 1, #list do
				local e = list[(idx + step - 1) % #list + 1]
				if not (RT.rotBad and (RT.rotBad[e[2] .. e[3]] or 0) > now) and aliveOf(e[4]) >= 1 then return e end
			end
			return q
		end
	end

	RT.levelMobs = function(q) -- v21: Farm Level đánh hết quái cùng NPC / cùng đảo (quái nhiệm vụ ưu tiên trước)
		if not q then return nil end
		if (cfg.Farm or {})["Kill All Mobs"] == false then return { q[4] } end
		local names = { q[4] }
		for _, e in ipairs(questTable() or {}) do
			if e[2] == q[2] and e[4] ~= q[4] then names[#names + 1] = e[4] end
		end
		return names
	end
	local function baseMode()
		if RT.flyBusy then return nil end -- Raid / nhặt Trái đang tự bay: engine farm đứng yên, không kéo nhân vật về điểm cũ
		local bm = RT.bossMode and RT.bossMode()
		-- BẢN 31: còn quái đã gom chưa chết thì đánh hết rồi mới chuyển sang boss (đã vào trận boss thì giữ nguyên)
		if bm and not (RT.bossLatchAt and os.clock() - RT.bossLatchAt < 3) and RT.gatheredAlive and RT.gatheredAlive() then bm = nil end
		if bm then RT.bossLatchAt = os.clock(); bm.boss = true return bm end -- boss đang có mặt: ưu tiên đánh boss (đánh dấu để vẫn nhận nhiệm vụ theo level)
		if RT.bossSummoning then return nil end -- đang đi triệu hồi boss: dừng farm thường
		local rm = RT.raidMode and RT.raidMode()
		if rm then return rm end -- đang trong Raid
		local f = cfg.Farm or {}
		local lv = playerLevel()
					if f["Auto Farm Level"] and not f["Start Farm"] then
				local q = RT.smartQuest(lv, nil, true)
			local sel = f["Select Monster"]
			if sel and sel ~= "" and sel ~= "Auto (by level)" then
				local qq
				for _, e in ipairs(questTable() or {}) do if e[4] == sel then qq = e end end
				return { quest = qq, mobs = { sel }, questKind = "level" }
			end
			return { quest = q, mobs = RT.levelMobs(q), prefer = q and q[4], questKind = "level" }
		end
		if f["Start Farm"] then
			local method = f["Select Method Farm"]
			local useQuest = f["Auto Quest"] ~= false -- chỉ Bones / Katakuri / Tyrant mới dùng công tắc này
			if method == "Farm Bones" then
								-- Nhiệm vụ thông minh: nhận nhiệm vụ cao nhất; quái của nó chưa spawn thì nhận nhiệm vụ cao thứ hai
				local q = RT.smartQuest(lv, { "HauntedQuest" })
				-- Xương rơi từ cả 4 loại quái Haunted Castle: đánh con nào gần nhất, nhưng ưu tiên quái của nhiệm vụ đang làm (prefer)
				return { quest = useQuest and q or nil, mobs = BONE_MOBS, prefer = q and q[4], questKind = "special" }
			elseif method == "Farm Katakuri" then
				local boss = enemyPresent("Cake Prince")
				if boss then return { mobs = { boss } } end -- Katakuri đã xuất hiện: đánh luôn
				if f["Ignore Summon and Attack Katakuri"] then return nil end -- chỉ đánh khi có, không cày để gọi
				-- Chỉ farm 1 đảo (Cake Land): nhiệm vụ CakeQuest, đánh cả 4 loại quái của đảo này, không chạy sang đảo Chocolate
								local q = RT.smartQuest(lv, { "CakeQuest" })
				return { quest = useQuest and q or nil, mobs = CAKE_LAND_MOBS, prefer = q and q[4], questKind = "special" }
			elseif method == "Farm Tyrant of the Skies" then
				local boss = enemyPresent("Tyrant of the Skies")
				if boss then return { mobs = { boss } } end
				-- Chưa có Tyrant: đánh các "mắt Tyrant" trước (hết mắt thì Tyrant mới ra); tên mắt nhận theo mẫu "tyrant" + "eye" trong workspace.Enemies
				local enE = workspace:FindFirstChild("Enemies")
				if enE then
					for _, m in ipairs(enE:GetChildren()) do
						local nm = m.Name:lower()
						local h = m:FindFirstChildOfClass("Humanoid")
						if nm:find("tyrant", 1, true) and nm:find("eye", 1, true) and h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then
							return { mobs = { m.Name } }
						end
					end
				end
				if f["Ignore Summon and Attack Tyrant of the sky"] then return nil end
				-- chưa có Tyrant: cày quái đảo Tiki Outpost chờ (nhiệm vụ TikiQuest; việc gọi Tyrant ra chưa được làm)
								local q = RT.smartQuest(lv, { "TikiQuest" })
				return { quest = useQuest and q or nil, mobs = TYRANT_MOBS, prefer = q and q[4], questKind = "special" } -- BẢN 30: đánh toàn bộ quái đảo Tiki, ưu tiên quái nhiệm vụ
			elseif method == "Farm Dough King" then
				-- Chỉ làm đúng việc này: vòng triệu hồi (tab Boss) tự gọi Dough King bằng Sweet Chalice, có boss thì đánh, không farm gì khác
				local boss = enemyPresent("Dough King")
				if boss then return { mobs = { boss } } end
				return nil
			elseif method == "Farm Boss" then
				-- Chỉ farm boss đã chọn (Select Boss): vòng triệu hồi (nếu bật "Summon Selected Boss") + RT.bossMode lo gọi và đánh; chưa có boss thì đứng chờ
				local sel = tostring((cfg.Boss or {})["Select Boss"] or "")
				local boss = sel ~= "" and enemyPresent(sel == "Rip Indra" and "rip_indra" or sel)
				if boss then return { mobs = { boss } } end
				return nil
			elseif method == "Aura Farm" then
				return { aura = true }
			end
					local q = RT.smartQuest(lv, nil, true) -- Level Farm: nhận nhiệm vụ cấp độ khi farm level
			return { quest = q, mobs = RT.levelMobs(q), prefer = q and q[4], questKind = "level" }
		elseif f["Start Farm Material"] then
			return { mobs = MATERIAL_MOBS[f["Select Material"]] or MATERIAL_MOBS["Magma Ore"], material = true }
		elseif (f["Auto Farm 600 Mastery Melee"] and masteryOf("Melee") < 600) or (f["Auto Farm 600 Mastery Sword"] and masteryOf("Sword") < 600) then
			local w = (f["Auto Farm 600 Mastery Melee"] and masteryOf("Melee") < 600) and "Melee" or "Sword"
			return { weapon = w, healthPct = tonumber(f["Mastery Health %"]) } -- cầm đúng loại vũ khí, farm quái theo cấp cho tới khi đạt 600
		elseif f["Start Farm Mastery"] then
			-- Thông thạo: cầm trái hoặc súng theo lựa chọn, tự hồi máu khi dưới % đã đặt
			return { weapon = f["Select Mastery Weapon"] == "Gun" and "Gun" or "Blox Fruit", healthPct = tonumber(f["Mastery Health %"]) }
		elseif f["Auto Farm Ken"] then
			return { noAttack = true } -- đứng sát quái để luyện Ken, không đánh
		end
	end

	local function activeMode()
		local mode = baseMode()
		-- BẢN 34: Bones / Katakuri / Tyrant đang làm nhiệm vụ đã nhận mà quái của nó còn sống -> chỉ đánh đúng loại quái đó (đứng 1 bãi, tính tiến độ nhiệm vụ)
		-- v22.6: đã nhận nhiệm vụ (Level / Bones / Katakuri / Tyrant) thì CHỈ đánh đúng quái nhiệm vụ cho tới khi xong, không đổi sang quái / bãi khác.
		-- Quái nhiệm vụ chưa hồi sinh: đánh luôn quái gần trong bãi, vẫn giữ nhiệm vụ.
		if mode and not mode.boss and mode.quest and mode.mobs and (mode.questKind == "special" or mode.questKind == "level") then
			local acc = RT.acceptedQuest
			if acc and mode.quest[2] == acc[2] and mode.quest[3] == acc[3] and questActive() then
				-- v22.6b: còn quái đã gom / quái gần thì đánh hết trước (kể cả quái khác loại); hết quái gom mà quái nhiệm vụ đã ra thì mới đánh quái nhiệm vụ.
				-- Quái nhiệm vụ chưa ra: đánh luôn quái gần trong bãi, không chờ.
				if enemyPresent(acc[4]) and not (RT.gatheredAlive and RT.gatheredAlive()) then
					mode.mobs, mode.prefer = { acc[4] }, acc[4]
				end
			else
				RT.qMobMissAt = nil
			end
		end
		-- chỉ farm Mastery mới tự lấy quái nhiệm vụ theo cấp; Aura không bay qua đảo nhiệm vụ
		if mode and mode.weapon and not mode.quest and not mode.mobs then
			local spot = (cfg.Farm or {})["Mastery Farm Spot"] or "Level"
			local lv = playerLevel()
			if spot == "Katakuri" then
				local boss = enemyPresent("Cake Prince")
				if boss then mode.mobs = { boss } else mode.quest, mode.mobs, mode.questKind = RT.smartQuest(lv, { "CakeQuest" }), CAKE_LAND_MOBS, "special" end
			elseif spot == "Bones" then
				mode.quest, mode.mobs, mode.questKind = RT.smartQuest(lv, { "HauntedQuest" }), BONE_MOBS, "special"
				mode.prefer = mode.quest and mode.quest[4]
			elseif spot == "Tyrant of the Skies" then
				local boss = enemyPresent("Tyrant of the Skies")
				if boss then mode.mobs = { boss } else
										local q = RT.smartQuest(lv, { "TikiQuest" })
					mode.quest, mode.mobs, mode.questKind = q, TYRANT_MOBS, "special"; mode.prefer = q and q[4] -- BẢN 30: đánh toàn bộ quái Tiki
				end
			else
								local q = RT.smartQuest(lv, nil, true)
				if q then mode.quest, mode.mobs, mode.questKind, mode.prefer = q, RT.levelMobs(q), "level", q[4] end
			end
		end
		return mode
	end

	local function validMob(mb)
		local h = mb and mb.Parent and mb:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 or h.MaxHealth <= 0 then return false end
		local r = mb:FindFirstChild("HumanoidRootPart")
		if not r or not r.Parent then return false end
		-- BẢN 19: loại "quái ảo" = xác / model chưa tải đủ / toạ độ hỏng / chìm dưới map
		if h:GetState() == Enum.HumanoidStateType.Dead then return false end
		if r.Anchored or h.Health > h.MaxHealth * 1.05 then return false end -- v18: quái neo cứng / máu vô lý = quái ảo (bù nhìn, model giữ chỗ)
		local pp = r.Position
		if pp ~= pp or pp.Y < -500 then return false end
		local nParts = 0
		for _, c in ipairs(mb:GetChildren()) do
			if c:IsA("BasePart") then nParts = nParts + 1; if nParts >= 2 then break end end
		end
		if nParts < 2 then -- quái có thân nằm trong thư mục / model con: đếm cả các bộ phận lồng bên trong
			for _, d in ipairs(mb:GetDescendants()) do
				if d:IsA("BasePart") then nParts = nParts + 1; if nParts >= 2 then break end end
			end
		end
		if nParts < 2 then return false end
		-- BẢN 19: nhãn tên (gắn ở HumanoidRootPart) nằm xa thân quái = quái ảo (chỉ thấy nhãn, không thấy thân). Quái vừa được kéo thì cho 1,5 giây để thân đuổi kịp
		local hd = mb:FindFirstChild("Head")
		if hd and hd:IsA("BasePart") and (hd.Position - r.Position).Magnitude > 25 then
			local pa = RT.pulledAt and RT.pulledAt[mb]
			if not (pa and os.clock() - pa < 1.5) then return false end
		end
		return r
	end
	local function nameMatches(name, list)
		if not list then return true end
		for _, n in ipairs(list) do if bossNameIs(name, n) then return true end end
		return false
	end
	local badMob = {} -- quái đánh mãi không mất máu (kẹt / bất tử): bỏ qua 30 giây
	task.spawn(function() -- dọn mục đã hết hạn / quái đã biến mất để bảng không phình mãi
		while gui.Parent do
			task.wait(20)
			for mb, t in pairs(badMob) do
				if t < os.clock() or not mb.Parent then badMob[mb] = nil end
			end
		end
	end)
	-- BẢN 31: theo dõi quái đã gom. RT.gatheredAt chỉ ghi quái thường (không ghi boss).
	RT.gatheredAt = RT.gatheredAt or setmetatable({}, { __mode = "k" })
	RT.gatheredAlive = function(hrp)
		if (cfg.Farm or {})["Kill Gathered Before Quest"] == false then return false end
		local en = workspace:FindFirstChild("Enemies")
		if not en then return false end
		if not hrp then local c0 = aliveCharacter(); hrp = c0 and c0:FindFirstChild("HumanoidRootPart") end
		if not hrp then return false end
		local now = os.clock()
		for mb, t in pairs(RT.gatheredAt) do
			if now - t < 12 and mb.Parent == en and not (badMob[mb] and badMob[mb] > now) and validMob(mb) then
				local r = mb:FindFirstChild("HumanoidRootPart")
				if r and (r.Position - hrp.Position).Magnitude < 150 then return true end
			end
		end
		return false
	end
	-- BẢN 31: "chỉ kéo quái không bị kéo về nơi spawn": quái đã kéo >1,2 giây mà bị server đẩy ngược xa chỗ vừa đặt (>60 stud) = đang bị kéo về spawn -> bỏ qua 20 giây
	do
	local pullLog = setmetatable({}, { __mode = "k" })
	local leashed = setmetatable({}, { __mode = "k" })
	-- v22.8: nhớ điểm xuất hiện (spawn) của từng quái lần đầu thấy; kéo quái xa điểm đó quá ~290 stud thì server kéo ngược lại => "quái ảo".
	local spawnAt = setmetatable({}, { __mode = "k" })
	RT.spawnOk = function(mb, dest)
		local r = mb and mb:FindFirstChild("HumanoidRootPart")
		if not r then return false end
		if not spawnAt[mb] then spawnAt[mb] = r.Position end -- lần đầu thấy: quái chưa bị mình kéo nên đang ở gần điểm spawn
		return (spawnAt[mb] - dest).Magnitude <= 290
	end
	RT.canPull = function(mb)
		if (cfg.Farm or {})["Pull Only Free Mobs"] == false then return true end
		local now = os.clock()
		if leashed[mb] and leashed[mb] > now then return false end
		local lg, r = pullLog[mb], mb:FindFirstChild("HumanoidRootPart")
		if lg and r then
			if now - lg.last > 6 then pullLog[mb] = nil
			elseif now - lg.first > 1.2 and (r.Position - lg.pos).Magnitude > 60 then
				leashed[mb] = now + 20; pullLog[mb] = nil
				return false
			end
		end
		return true
	end
	RT.notePull = function(mb, pos, isBoss)
		local now = os.clock()
		local lg = pullLog[mb]
		if lg and now - lg.last <= 6 then lg.last, lg.pos = now, pos else pullLog[mb] = { first = now, last = now, pos = pos } end
		if not isBoss then RT.gatheredAt[mb] = now end
	end
	end
	-- BẢN 34: chọn điểm đứng "trống" để kéo quái ra: ít vật cản (tường / cây / mái che), ít quái loại khác xung quanh,
	-- và không quá xa bãi quái (<= 60 stud) để quái không bị server kéo ngược về chỗ spawn. Lỗi gì thì trả nil -> dùng chỗ con quái như cũ.
	do
	-- v22.6e: điểm gom = tâm CỤM quái đông nhất (cùng loại nhiệm vụ) quanh quái đang nhắm, không lấy theo 1 con quái đầu tiên
	RT.clusterCenter = function(center, names)
		local ok, res = pcall(function()
			local en = workspace:FindFirstChild("Enemies")
			if not en then return nil end
			local list = {}
			for _, mb in ipairs(en:GetChildren()) do
				if nameMatches(mb.Name, names) and validMob(mb) then
					local pp = mb.HumanoidRootPart.Position
					if (pp - center).Magnitude <= 200 and math.abs(pp.Y - center.Y) < 60 then list[#list + 1] = pp end
				end
			end
			if #list < 2 then return nil end
			local bestN, bestSet, bestD = 0, nil, nil
			for i = 1, #list do
				local set = {}
				for j = 1, #list do if (list[j] - list[i]).Magnitude <= 35 then set[#set + 1] = list[j] end end
				local d = (list[i] - center).Magnitude
				if #set > bestN or (#set == bestN and bestD and d < bestD) then bestN, bestSet, bestD = #set, set, d end
			end
			if not bestSet then return nil end
			local sum = Vector3.zero
			for _, v in ipairs(bestSet) do sum = sum + v end
			return sum / #bestSet
		end)
		return ok and typeof(res) == "Vector3" and res or nil
	end
	RT.openSpot = function(center, names)
		local ok, res = pcall(function()
			local en = workspace:FindFirstChild("Enemies")
			local ignore = {}
			if en then ignore[#ignore + 1] = en end
			if player.Character then ignore[#ignore + 1] = player.Character end
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = ignore
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Exclude
			op.FilterDescendantsInstances = ignore
			local others = {}
			if en then
				for _, mb in ipairs(en:GetChildren()) do
					local r, h = mb:FindFirstChild("HumanoidRootPart"), mb:FindFirstChildOfClass("Humanoid")
					if r and h and h.Health > 0 and not nameMatches(mb.Name, names) then others[#others + 1] = r.Position end
				end
			end
			local function score(pos)
				local obstacles = #workspace:GetPartBoundsInRadius(pos + Vector3.new(0, 9, 0), 11, op)
				local crowd = 0
				for _, op2 in ipairs(others) do if (op2 - pos).Magnitude < 40 then crowd = crowd + 1 end end
				return obstacles * 2 + crowd * 3 + (pos - center).Magnitude / 20
			end
			local best, bestScore = center, score(center)
			for _, radius in ipairs({ 30, 60 }) do
				for k = 0, 7 do
					local a = k * math.pi / 4
					local c = center + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
					local hit = workspace:Raycast(c + Vector3.new(0, 60, 0), Vector3.new(0, -160, 0), rp)
					if hit and hit.Material ~= Enum.Material.Water and math.abs(hit.Position.Y - center.Y) < 25 then
						local cand = hit.Position + Vector3.new(0, 3, 0)
						local sc = score(cand)
						if sc < bestScore then best, bestScore = cand, sc end
					end
				end
			end
			return best
		end)
		return ok and typeof(res) == "Vector3" and res or nil
	end
	end
	local function pickMob(hrp, names)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return end
		local best, bd
		for _, mb in ipairs(en:GetChildren()) do
			if validMob(mb) and nameMatches(mb.Name, names) and not (badMob[mb] and badMob[mb] > os.clock()) then
				local d = (mb.HumanoidRootPart.Position - hrp.Position).Magnitude
				if not bd or d < bd then best, bd = mb, d end
			end
		end
		return best
	end
	-- Chưa có quái trong tầm tải map: tìm điểm hồi sinh của quái đó để bay lại gần.
	-- LỖI ĐÃ SỬA ("Không thấy chỗ hồi sinh của ... ở sea này", đứng yên): trước đây chỉ tìm BasePart nằm trực tiếp trong EnemySpawns.
	-- Giờ: (1) tìm cả Model / thư mục con, khớp tên không phân biệt hoa thường; (2) không có thì lấy vị trí con quái đang sống trong Enemies;
	-- (3) vẫn không có thì bay tới toạ độ dự phòng của đảo (theo trí nhớ) để map tải quái ra.
	local findSpawn -- (khai báo 1 local; các hàm phụ nằm trong khối do ... end để không tốn thêm biến local cho hàm chính)
	do
	local FALLBACK_POS = {
		["reborn skeleton"] = Vector3.new(-9515, 142, 5535), ["living zombie"] = Vector3.new(-9515, 142, 5535),
		["demonic soul"] = Vector3.new(-9515, 142, 5535), ["posessed mummy"] = Vector3.new(-9515, 142, 5535), -- Haunted Castle
		["dragon crew warrior"] = Vector3.new(5661, 1013, -335), ["dragon crew archer"] = Vector3.new(5661, 1013, -335),
		["female islander"] = Vector3.new(5661, 1013, -335), ["giant islander"] = Vector3.new(5661, 1013, -335), -- Hydra Island
		["cookie crafter"] = Vector3.new(-1928, 60, -12842), ["cake guard"] = Vector3.new(-1928, 60, -12842),
		["baking staff"] = Vector3.new(-1928, 60, -12842), ["head baker"] = Vector3.new(-1928, 60, -12842), -- Cake Land
	}
	local FALLBACK_SP = {}
	local function fallbackSpawn(names)
		if not names then return end
		for _, n in ipairs(names) do
			local nk = tostring(n):lower()
			local npcP = RT.mobNearNpc and RT.mobNearNpc[nk]
			if npcP and not FALLBACK_POS[nk] and not questActive() then -- v21: đang làm nhiệm vụ thì KHÔNG bay về NPC -- không thấy điểm hồi sinh: bay tới chỗ NPC vừa nhận nhiệm vụ (quái cùng đảo) để map tải quái ra
				local c = FALLBACK_SP["npc:" .. nk]
				if not c then c = { Name = n, fallback = true }; FALLBACK_SP["npc:" .. nk] = c end
				c.Position = npcP
				return c
			end
			local v = FALLBACK_POS[nk]
			if v then
				FALLBACK_SP[n] = FALLBACK_SP[n] or { Position = v, Name = n, fallback = true }
				return FALLBACK_SP[n]
			end
		end
	end
	local function spawnPart(o)
		if o:IsA("BasePart") then return o end
		if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end
	end
	findSpawn = function(hrp, names, useSkip)
		local wo = workspace:FindFirstChild("_WorldOrigin")
		local sp = wo and wo:FindFirstChild("EnemySpawns")
		local best, bd
		local function nameHas(nm)
			if not names then return true end
			nm = nm:lower()
			for _, n in ipairs(names) do if nm:find(tostring(n):lower(), 1, true) then return true end end
			return false
		end
		local function consider(list)
			for _, o in ipairs(list) do
				local part = spawnPart(o)
				if part and nameHas(o.Name) then
					local skipped = useSkip and RT.spawnSkip and RT.spawnSkip[part] and RT.spawnSkip[part] > os.clock()
					if not skipped then
						local d = (part.Position - hrp.Position).Magnitude
						if not bd or d < bd then best, bd = part, d end
					end
				end
			end
		end
		if sp then
			consider(sp:GetChildren())
			if not best then consider(sp:GetDescendants()) end
		end
		if not best and useSkip and RT.spawnSkip and next(RT.spawnSkip) then -- đã bỏ qua hết các điểm: xoá danh sách, thử lại từ đầu
			RT.spawnSkip = {}
			return findSpawn(hrp, names, false)
		end
		if best then
			-- FIX bay qua lại giữa các đảo: giữ nguyên điểm đã chọn (tối đa 120 giây) thay vì chọn lại "gần nhất" mỗi khung hình
			if useSkip and names then
				local lk = table.concat(names, ",")
				local L = RT.spawnLock
				if L and L.key == lk and L.part and L.part.Parent and os.clock() < L.untilT
					and not (RT.spawnSkip and RT.spawnSkip[L.part] and RT.spawnSkip[L.part] > os.clock()) then
					return L.part
				end
				RT.spawnLock = { key = lk, part = best, untilT = os.clock() + 120 }
			end
			return best
		end
		-- (2) quái đang sống ở bất kỳ đâu trong Enemies
		local en = workspace:FindFirstChild("Enemies")
		if en then
			for _, mb in ipairs(en:GetChildren()) do
				local r = mb:FindFirstChild("HumanoidRootPart")
				local h = mb:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 and nameHas(mb.Name) then
					local d = (r.Position - hrp.Position).Magnitude
					if not bd or d < bd then best, bd = r, d end
				end
			end
			if best then return best end
		end
		-- (3) toạ độ dự phòng của đảo
		local fb = fallbackSpawn(names)
		if fb and not (useSkip and RT.spawnSkip and RT.spawnSkip[fb] and RT.spawnSkip[fb] > os.clock()) then return fb end
	end
	end

	-- ===== Nhiều bãi quái (Bones / Katakuri / Chim): gom các điểm hồi sinh gần nhau thành "bãi", đi lần lượt từng bãi =====
	do
		local campCache = {}
		local function buildCamps(names)
			local wo = workspace:FindFirstChild("_WorldOrigin")
			local sp = wo and wo:FindFirstChild("EnemySpawns")
			local pts = {}
			if sp then
				for _, o in ipairs(sp:GetDescendants()) do
					local part = (o:IsA("BasePart") and o) or (o:IsA("Model") and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)))
					if part then
						local nm = o.Name:lower()
						for _, n in ipairs(names or {}) do
							if nm:find(tostring(n):lower(), 1, true) then pts[#pts + 1] = part.Position break end
						end
					end
				end
			end
			local camps = {}
			for _, pt in ipairs(pts) do
				local placed = false
				for _, c in ipairs(camps) do
					if (c.pos - pt).Magnitude < 150 then
						c.n = c.n + 1; c.sum = c.sum + pt; c.pos = c.sum / c.n; placed = true
						break
					end
				end
				if not placed then camps[#camps + 1] = { pos = pt, sum = pt, n = 1 } end
			end
			return camps
		end
		RT.campTarget = function(hrp, mode)
			local key = table.concat(mode.mobs or {}, ",")
			local c = campCache[key]
			if not c or os.clock() - c.at > 30 then
				c = { camps = buildCamps(mode.mobs), at = os.clock(), idx = c and c.idx }
				campCache[key] = c
			end
			if #c.camps < 2 then return nil end -- chỉ có 1 bãi: giữ cách farm cũ
			if not c.idx or c.idx > #c.camps then
				local bi, bd = 1, nil
				for i, cp in ipairs(c.camps) do
					local d = (cp.pos - hrp.Position).Magnitude
					if not bd or d < bd then bi, bd = i, d end
				end
				c.idx = bi
			end
			return c.camps[c.idx].pos
		end
		RT.campNext = function(mode, from)
			local c = campCache[table.concat(mode.mobs or {}, ",")]
			if not (c and #c.camps > 0) then return end
			c.visited = c.visited or {}
			c.visited[c.idx or 0] = os.clock()
			-- v22.4: sang bãi GẦN NHẤT chưa ghé gần đây (không đi theo thứ tự -> hết bay vòng qua lại trên biển)
			local bi, bd
			for i, cp in ipairs(c.camps) do
				if i ~= c.idx and os.clock() - (c.visited[i] or -1e9) > 45 then
					local d = from and (cp.pos - from).Magnitude or i
					if not bd or d < bd then bi, bd = i, d end
				end
			end
			c.idx = bi or ((c.idx or 0) % #c.camps + 1)
		end
	end

	local function pressKey(name, hold)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc then return end
		pcall(function()
			VIM:SendKeyEvent(true, kc, false, game)
			task.wait(math.max(0.05, tonumber(hold) or 0.05))
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
	-- Thời gian giữ phím kỹ năng (giây): chỉ khi bật "Holding Skill" và không bật "Use skill fast dont hold"
	local function skillHold(name)
		local sk, sf = cfg.Skills or {}, cfg["Setting Farm"] or {}
		if sk["Holding Skill"] and not sf["Use skill fast dont hold"] then return tonumber(sk["Hold " .. name]) or 0 end
		return 0
	end
	local SKILL_KEY = { Melee = "Select Skills Melee", ["Blox Fruit"] = "Select Skills Blox Fruit", Sword = "Select Skills Sword", Gun = "Select Skills Gun" }
	local function selectedSkills()
		local sf = cfg["Setting Farm"] or {}
		local set = (cfg.Skills or {})[SKILL_KEY[RT.weaponOverride or RT.rotWeapon or sf["Select Weapon"]] or ""] or {}
		local out = {}
		for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do
			if set[k] then out[#out + 1] = k end
		end
		return out
	end

	-- Bắt thông báo "hoàn thành nhiệm vụ" của game: có thông báo thì mở khoá để nhận nhiệm vụ khác.
	-- (Cách phát hiện theo chữ trên màn hình, chưa kiểm chứng trong game; ngoài ra vẫn dùng bảng x/y đủ số quái như cũ.)
	do
		local function onText(d)
			local ok, t = pcall(function() return d.Text end)
			if not ok or type(t) ~= "string" or #t > 120 then return end
			local l = t:lower()
			if (l:find("quest", 1, true) or l:find("nhiệm vụ", 1, true)) and (l:find("complete", 1, true) or l:find("hoàn thành", 1, true)) then
				local R = ENV.HalloweenRT
				if R and R.questLock then R.questLock = nil; R.questDoneAt = os.clock() end
			end
		end
		pcall(function()
			playerGui.DescendantAdded:Connect(function(d)
				if d:IsA("TextLabel") then
					onText(d)
					d:GetPropertyChangedSignal("Text"):Connect(function() onText(d) end)
				end
			end)
		end)
	end

	-- ===== Nhận nhiệm vụ khi farm =====
	local lastQuest = 0
	local acceptedKey = nil -- nhiệm vụ do script đã nhận (nhớ theo mã, KHÔNG so tên hiển thị vì game có thể đang để tiếng Việt)
	local npcPos = {} -- [tên nhiệm vụ] = vị trí NPC đã nhận được
	local abandonedAt = {}
	local function questTitle()
		local ok, t = pcall(function()
			return playerGui.Main.Quest.Container.QuestTitle.Title.Text
		end)
		return ok and t or nil
	end
	-- Sau Home Teleport (reset nhân vật) HumanoidRootPart cũ bị huỷ: lấy lại cái mới để việc nhận nhiệm vụ không dừng giữa chừng
	local function freshRoot(h)
		if h and h.Parent then return h end
		local ch = aliveCharacter()
		return ch and ch:FindFirstChild("HumanoidRootPart") or h
	end

	-- ===== v22.8: giám sát nhiệm vụ ở luồng RIÊNG (0,3 giây/lần), tách khỏi vòng farm / gom quái =====
	-- Tham khảo mẫu "DangLamDungNhiemVu": bảng Quest đang hiện thì so tiêu đề với nhiệm vụ mình cần.
	-- Khác mẫu: không so thẳng với tên quái tiếng Anh vì game có thể để tiếng Việt. Thay vào đó nhớ tiêu đề
	-- thật của nhiệm vụ lúc script nhận (RT.acceptedTitle), nên đúng cả khi game đổi ngôn ngữ.
	-- return true = đúng nhiệm vụ, false = đang dính nhiệm vụ khác, nil = chưa đủ dữ liệu để kết luận
	function RT.questMatchesTarget(mobName)
		local main = playerGui:FindFirstChild("Main")
		local qf = main and main:FindFirstChild("Quest")
		if not (qf and qf.Visible) then return nil end
		local t = questTitle()
		if not t or t == "" then return nil end
		if RT.acceptedTitle and t == RT.acceptedTitle then return true end
		if mobName and t:lower():find(tostring(mobName):lower(), 1, true) then return true end
		if RT.acceptedTitle then return false end
		return nil
	end
	local wrongSince
	task.spawn(function()
		while gui.Parent do
			task.wait(0.3)
			pcall(function()
				-- nhân vật chết / vừa hồi sinh: bỏ qua, tránh đọc nhầm bảng nhiệm vụ cũ
				local ch = aliveCharacter()
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health <= 0 then wrongSince = nil return end
				if not RT.acceptedQuest or (RT.questAcceptedAt and os.clock() - RT.questAcceptedAt < 4) then wrongSince = nil return end
				if RT.questMatchesTarget(RT.acceptedMob) ~= false then wrongSince = nil return end
				-- đang dính nhiệm vụ khác (nhận nhầm / còn nhiệm vụ cũ). Có tiến độ x > 0 thì KHÔNG huỷ (không mất công đánh)
				local a = RT.questProgress()
				if a and a > 0 then wrongSince = nil return end
				wrongSince = wrongSince or os.clock()
				if os.clock() - wrongSince < 1.2 then return end -- phải sai liên tục >1,2 giây mới huỷ
				wrongSince = nil
				local rr = commF()
				if rr then pcall(function() return rr:InvokeServer("AbandonQuest") end) end
				task.wait(0.4)
				RT.acceptedQuest, RT.acceptedMob, RT.questLock, RT.questAcceptedAt, RT.accNoMobAt, RT.acceptedTitle = nil, nil, nil, nil, nil, nil
				qCache.t = -1
			end)
		end
	end)
	local function flyToPos(hrp, pos, timeout)
		local RTq = ENV.HalloweenRT
		if (pos - hrp.Position).Magnitude > 900 and RTq.portalTravel then
			pcall(RTq.portalTravel, pos)
			hrp = freshRoot(hrp)
		end
		if (cfg.Farm or {})["Farm Level Quest Fly"] == false then -- tắt bay: dịch thẳng tới NPC
			if hrp.Parent then hrp.CFrame = CFrame.new(pos); hrp.AssemblyLinearVelocity = Vector3.zero end
			return true
		end
				if not hrp or not hrp.Parent then return false end
		local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
		-- NPC xa (vài nghìn stud): thời gian bay phải đủ theo quãng đường, không cắt cứng 25 giây như trước (nguyên nhân hay hỏng nhận nhiệm vụ)
		timeout = math.clamp(math.max(timeout or 25, (pos - hrp.Position).Magnitude / speed + 12), 25, 240)
		local t0 = os.clock()
		local far = (pos - hrp.Position).Magnitude > 800 -- BẢN 32: chỉ tính là bay qua đảo khi quãng đường > 800 stud
		while hrp.Parent and os.clock() - t0 < timeout and (ENV.HalloweenRT.stopStamp or 0) < t0 do
			if far then ENV.HalloweenRT.islandFlyAt = os.clock() end
			local delta = pos - hrp.Position
			if delta.Magnitude <= 4 then return true end
			local dt = RunService.Heartbeat:Wait()
			hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		return false
	end
	-- NPC nhận nhiệm vụ: ưu tiên NPC trong workspace.NPCs (đã tải thật), tên khớp tên nhiệm vụ, rồi tới NPC gần chỗ quái nhất.
	-- Chỉ trả tối đa 2 NPC, bỏ NPC trùng vị trí và NPC đã thử hỏng gần đây để KHÔNG bay qua lại giữa nhiều NPC.
	local badNpc = {} -- [tên nhiệm vụ .. "|" .. vị trí làm tròn] = thời điểm được thử lại
	local function npcKey(q, pos)
		return q[2] .. q[3] .. "|" .. math.floor(pos.X / 10) .. "," .. math.floor(pos.Z / 10)
	end
	local function findNpcCandidates(hrp, q)
		local out = {}
		local ref = hrp.Position
		local sp = findSpawn(hrp, { q[4] })
		if sp then ref = sp.Position end
		local ISLAND_R = 1500 -- chỉ nhận nhiệm vụ ở NPC CÙNG ĐẢO với quái (trong bán kính này quanh điểm hồi sinh quái), không bay sang đảo khác
		local pref = q[2]:gsub("%d+$", ""):gsub("Quest$", ""):lower()
		local qnum = q[2]:match("(%d+)$") -- BẢN 20: NPC đúng số (CakeQuest2 -> "Cake Quest Giver 2", TikiQuest3 -> "... 3")
		local NOT_QUEST = { "submarine", "boat", "ship", "dealer", "shop", "merchant", "trader", "blacksmith", "enhanc", "barista", "luxury", "fruit", "gun", "sword", "haki", "sailor", "captain", "angler", "craft", "wenlocktoad", "bartender", "banker", "trainer", "teacher", "master" }
		local seen = {}
		for fi, folder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			if folder then
				for _, n in ipairs(folder:GetChildren()) do
					local ok, pos = pcall(function() return n:GetPivot().Position end)
					local lowName = n.Name:lower()
						local skipNpc = false
						for _, w in ipairs(NOT_QUEST) do if lowName:find(w, 1, true) then skipNpc = true break end end -- BẢN 18: bỏ NPC không phải NPC nhiệm vụ (tàu ngầm, cửa hàng...)
						if ok and pos and not skipNpc and not (badNpc[npcKey(q, pos)] and os.clock() < badNpc[npcKey(q, pos)]) then
						local k = math.floor(pos.X / 6) .. "," .. math.floor(pos.Y / 6) .. "," .. math.floor(pos.Z / 6)
						if not seen[k] then
							seen[k] = true
							local d = (pos - ref).Magnitude
							if d <= ISLAND_R then -- khác đảo thì bỏ
								if fi == 2 then d = d + 500 end -- NPC trong ReplicatedStorage (chưa tải) xếp sau
								if pref ~= "" and n.Name:lower():find(pref, 1, true) then d = d - 1e6 end
								if lowName:find("quest", 1, true) then d = d - 5e5 end
								if qnum and pref ~= "" and lowName:find(pref, 1, true) and (lowName:gsub("[^%w]", "")):match(qnum .. "$") then d = d - 3e6 end -- BẢN 20: trùng cả tên đảo và số thứ tự -> chọn NPC này trước
								out[#out + 1] = { pos = pos, d = d }
							end
						end
					end
				end
			end
		end
		table.sort(out, function(x, y) return x.d < y.d end)
		while #out > 4 do table.remove(out) end -- tối đa 2 NPC: NPC tốt nhất trước, hỏng mới thử NPC thứ hai
		return out
	end
	-- Tìm ĐÚNG NPC nhiệm vụ của Bones / Katakuri / Tyrant theo tên (Lâu Đài Bóng Tối / Bánh Kem / Tiki + số thứ tự). Không tìm NPC khác.
	local SPECIAL_KW = { HauntedQuest = { "haunted", "bóng tối", "bong toi" }, CakeQuest = { "cake", "bánh kem", "banh kem" }, TikiQuest = { "tiki" } }
	local function findSpecialNpc(q)
		local grp = q[2]
		local pf, num = grp:gsub("%d+$", ""), grp:match("(%d+)$")
		local kws = SPECIAL_KW[pf]
		if not kws or not num then return nil end
		local function hasKw(t)
			t = tostring(t or ""):lower()
			for _, kw in ipairs(kws) do if t:find(kw, 1, true) then return true end end
			return false
		end
		local function trailNum(t) return tostring(t or ""):match("(%d+)%s*$") end
		local function isQuestWord(t)
			t = tostring(t or ""):lower()
			return t:find("quest", 1, true) or t:find("giver", 1, true) or t:find("nhiệm vụ", 1, true) or t:find("nhiem vu", 1, true)
		end
		for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			if folder then
				-- 1) tên model / tên hiển thị: có tên đảo + chữ quest/giver + đúng số
				for pass = 1, 3 do
					for _, n in ipairs(folder:GetChildren()) do
						local texts = { n.Name }
						local hum = n:FindFirstChildOfClass("Humanoid")
						if hum and hum.DisplayName ~= "" then texts[#texts + 1] = hum.DisplayName end
						if pass == 3 then
							pcall(function()
								for _, d in ipairs(n:GetDescendants()) do
									if d:IsA("TextLabel") and d.Text ~= "" then texts[#texts + 1] = d.Text end
								end
							end)
						end
						for _, t in ipairs(texts) do
							if hasKw(t) and trailNum(t) == num and (pass >= 2 or isQuestWord(t)) then
								local ok, pos = pcall(function() return n:GetPivot().Position end)
								if ok and pos then return { pos = pos, model = n } end
							end
						end
					end
				end
			end
		end
		return nil
	end
	local questFailUntil = {}
	-- Đã đứng sát NPC: bấm nút "Tương tác" (ProximityPrompt) của NPC gần nhất nếu executor hỗ trợ
	local function pokeNpc(pos)
		if type(fireproximityprompt) ~= "function" then return end
		local folder = workspace:FindFirstChild("NPCs")
		if not folder then return end
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local par = d.Parent
				local pp = par and (par:IsA("BasePart") and par.Position or (par:IsA("Model") and par:GetPivot().Position))
				if pp and (pp - pos).Magnitude <= 15 then pcall(fireproximityprompt, d) return end
			end
		end
	end
	RT.pokeNpcPlus = function(pos, onlyModel)
		-- BẢN 31: tìm nút "Tương tác" (ProximityPrompt) quanh NPC bằng vùng không gian (không chỉ thư mục NPCs); không có fireproximityprompt thì giữ nút bằng InputHoldBegin/End
		local found, seen = {}, {}
		local function add(d)
			if d:IsA("ProximityPrompt") and not seen[d] then
				seen[d] = true
				local par = d.Parent
				local pp = par and (par:IsA("BasePart") and par.Position or (par:IsA("Model") and par:GetPivot().Position) or (par:IsA("Attachment") and par.WorldPosition))
				if pp and (pp - pos).Magnitude <= 25 then found[#found + 1] = { d, (pp - pos).Magnitude } end
			end
		end
		if onlyModel and onlyModel.Parent then
			-- đã biết đúng NPC: chỉ bấm nút "Tương tác" của chính NPC này, không đụng NPC / cửa hàng khác ở gần
			pcall(function() for _, d in ipairs(onlyModel:GetDescendants()) do add(d) end end)
		else
			pcall(function()
				for _, part in ipairs(workspace:GetPartBoundsInRadius(pos, 25)) do
					for _, d in ipairs(part:GetChildren()) do add(d) end
					local m = part:FindFirstAncestorOfClass("Model")
					if m then for _, d in ipairs(m:GetDescendants()) do add(d) end end
				end
			end)
			local folder = workspace:FindFirstChild("NPCs")
			if folder then for _, d in ipairs(folder:GetDescendants()) do add(d) end end
		end
		table.sort(found, function(x, y) return x[2] < y[2] end)
		for i = 1, math.min(#found, 2) do
			local d = found[i][1]
			pcall(function() d.MaxActivationDistance = math.max(d.MaxActivationDistance, 30); d.RequiresLineOfSight = false; d.HoldDuration = 0 end)
			if type(fireproximityprompt) == "function" then
				pcall(fireproximityprompt, d)
			else
				pcall(function() d:InputHoldBegin(); task.wait(0.15); d:InputHoldEnd() end)
			end
		end
		if #found > 0 then task.wait(0.15) end
	end
	local function handleQuest(mode, hrp)
		if not mode.boss and mode.questKind ~= "special" and mode.questKind ~= "level" then return end -- chỉ nhận nhiệm vụ khi Farm Level / nhiệm vụ đặc biệt / boss được bật Auto Accept Boss Quest
		-- v21: Farm Bones / Katakuri / Tyrant (chim) CHỈ nhận nhiệm vụ ở đúng 3 NPC (Lâu Đài Bóng Tối 2 / Bánh Kem 2 / Tiki 3), kể cả khi đang đánh boss giữa chừng
		do
			local fmq = cfg.Farm or {}
			local spPrefix = fmq["Start Farm"] and ({ ["Farm Bones"] = "HauntedQuest", ["Farm Katakuri"] = "CakeQuest", ["Farm Tyrant of the Skies"] = "TikiQuest" })[fmq["Select Method Farm"]]
			if spPrefix and mode.questKind ~= "special" then
				local sq = questFor(playerLevel(), { spPrefix })
				if not sq then return end
				mode.quest, mode.questKind = sq, "special"
			end
		end
		-- đang làm nhiệm vụ: chỉ farm, không lại gần NPC. Nhiệm vụ xong (hết nhiệm vụ) thì sau tối đa 6 giây dọn quái đã gom là bay lại NPC nhận nhiệm vụ mới
		if questActive() then RT.noQuestSince = nil elseif not RT.noQuestSince then RT.noQuestSince = os.clock() end
		-- v22.6: bảng còn ghi chưa đủ số quái (vd 6/8) thì TUYỆT ĐỐI không bay lại NPC / không nhận nhiệm vụ mới: farm tiếp tới khi đủ
		do
			local pa1, pb1 = RT.questProgress()
			if pa1 and pb1 and pa1 < pb1 then RT.questSeen = os.clock() return end
		end
		if RT.gatheredAlive and RT.gatheredAlive(hrp) and not (RT.noQuestSince and os.clock() - RT.noQuestSince > 25) then return end -- BẢN 31: còn quái đã gom -> đánh hết rồi mới bay đi nhận nhiệm vụ
		local q = mode.quest
		local bossQuest = false
		if not q and mode.boss then q = ENV.HalloweenBossQuestFor(mode.mobs and mode.mobs[1]) or questFor(playerLevel()); bossQuest = true end -- đang farm boss: nhận nhiệm vụ theo level nếu bật "Auto Accept Boss Quest"
		if not q then return end
		if playerLevel() < (q[1] or 0) then return end -- chưa đủ cấp thì KHÔNG nhận nhiệm vụ (chỉ đánh quái)
		-- BẢN 19: nhận nhiệm vụ nằm trong "Bắt đầu farm": chưa bấm bắt đầu farm (hoặc đã tắt) thì KHÔNG nhận nhiệm vụ, tránh nhận xong đứng yên không đánh
		do
			local fm = cfg.Farm or {}
			if not (fm["Start Farm"] or fm["Start Farm Material"] or fm["Start Farm Mastery"] or fm["Auto Farm Level"] or fm["Auto Farm 600 Mastery Melee"] or fm["Auto Farm 600 Mastery Sword"]) then return end
		end
		if bossQuest then
			if not (cfg.Quest or {})["Auto Accept Boss Quest"] then return end
		elseif mode.questKind == "special" then
			if (cfg.Farm or {})["Auto Quest"] == false then return end
		elseif not (cfg.Farm or {})["Auto Accept Quest Level"] then
			return
		end
		if questActive() then -- đang có nhiệm vụ: chỉ farm quái, không đổi / bỏ / bay lại NPC; xong nhiệm vụ mới nhận cái khác
			RT.questSeen = os.clock()
			return
		end
		if mode.boss and questActive() then return end -- farm boss: đã có nhiệm vụ thì giữ nguyên, không bỏ / đổi giữa trận
		if questActive() then RT.questSeen = os.clock() end
		-- bảng nhiệm vụ chớp tắt thoáng qua (hồi sinh / chuyển cảnh) không được coi là "mất nhiệm vụ" rồi bay lại NPC
		if not questActive() and os.clock() - (RT.questSeen or -1e9) < 2.5 then return end
		if os.clock() - lastQuest < 3 then return end
		-- v21: vừa nhận nhiệm vụ thì 30 giây đầu KHÔNG quay lại NPC, trừ khi bảng đã báo đủ số quái / nhiệm vụ đã xong thật
		if RT.questAcceptedAt and not (RT.questDoneAt and RT.questDoneAt >= RT.questAcceptedAt) then return end -- đã nhận nhiệm vụ: KHÔNG về NPC cho tới khi nhiệm vụ xong (không tính giây)
		if RT.questLock and questActive() then RT.questSeen = os.clock() return end -- BẢN 30: nhiệm vụ cũ chưa xong -> không nhận / không bỏ
		local r = commF()
		if not r then return end
		local key = q[2] .. q[3]
		if not questActive() then acceptedKey = nil end
		-- BẢN 18: đã nhận nhiệm vụ nhóm này rồi thì KHÔNG bay về NPC nữa (trừ khi bật "Xong nhiệm vụ bay về NPC nhận lại"): cứ ở lại đánh quái
		if false and not questActive() then -- BẢN 20: luôn bay về NPC nhận lại nhiệm vụ khi đang farm
			for k in pairs(RT.questOnce or {}) do
				if k:sub(1, #q[2]) == q[2] then return end
			end
		end
		if questActive() then
			local t = questTitle()
			-- Lỗi cũ: so tên nhiệm vụ tiếng Anh với chữ hiển thị tiếng Việt -> luôn "khác" -> bỏ nhiệm vụ rồi bay lại NPC lặp mãi.
			-- Giờ: nhiệm vụ đã nhận bằng script và trùng mã -> giữ nguyên. Chỉ so tên khi chữ hiển thị là tiếng Anh thuần (ASCII).
			local sameQuest
			if acceptedKey then
				sameQuest = (acceptedKey == key)
			elseif not t or t == "" or t:find("[\128-\255]") then
				sameQuest = true -- không đọc được tên (tiếng Việt): coi như đúng, không bỏ nhiệm vụ
			else
				sameQuest = t:lower():find(q[4]:lower(), 1, true) ~= nil
			end
			-- đang làm dở nhiệm vụ đã nhận và quái của nó còn: GIỮ NGUYÊN, đánh tiếp ngay, không bay lại NPC để đổi nhiệm vụ
			local oldMob, oldAlive = RT.acceptedMob, false
			if oldMob then
				local enQ = workspace:FindFirstChild("Enemies")
				if enQ then
					for _, mbQ in ipairs(enQ:GetChildren()) do
						local hQ = mbQ:FindFirstChildOfClass("Humanoid")
						if hQ and hQ.Health > 0 and bossNameIs(mbQ.Name, oldMob) then oldAlive = true break end
					end
				end
			end
			if not sameQuest and oldAlive then
				mode.prefer = oldMob
				if mode.questKind == "level" then mode.mobs = { oldMob } end
				return
			end
			return -- v18: đã có nhiệm vụ thì giữ nguyên và farm luôn, không bỏ / không đổi / không nhận lại
		end
		if os.clock() < (questFailUntil[key] or 0) then return end -- vừa thất bại: farm tiếp, không bay đi bay lại
		lastQuest = os.clock()
		-- Nhận nhiệm vụ: LUÔN bay sát NPC trước (cách <= 5 stud), đứng yên rồi mới bấm nhận. Mỗi NPC chỉ ghé 1 lần / vòng.
		local function accept(pos, qo, npcModel)
			local q = qo or q -- BẢN 32: nhận được cả nhiệm vụ thay thế cùng nhóm
			if playerLevel() < (q[1] or 0) then return false end -- chưa đủ cấp: không nhận
			local key = qo and (qo[2] .. qo[3]) or key
			local special = mode.questKind == "special" -- BẢN 32: chỉ Farm Bones / Katakuri / Tyrant (chim) dùng cách nhận mới
			hrp = freshRoot(hrp)
			if not hrp or not hrp.Parent then return false end
			if not pos then return false end -- không có vị trí NPC thì không nhận (không nhận nhiệm vụ từ xa)
			if pos then
				local stand = pos + Vector3.new(0, 2, 0)
				for _ = 1, 2 do -- bay tới, nếu chưa đủ sát thì bay thêm 1 lần nữa
					if (stand - hrp.Position).Magnitude <= 5 then break end
					if not flyToPos(hrp, stand, 25) then return false end
					hrp = freshRoot(hrp)
					if not hrp or not hrp.Parent then return false end
				end
				if (stand - hrp.Position).Magnitude > 12 then return false end -- vẫn chưa tới nơi: không bấm nhận
				hrp.AssemblyLinearVelocity = Vector3.zero
				task.wait(0.1) -- đứng yên cho server nhận vị trí
			end
			if special and (not npcModel or not npcModel.Parent or not npcModel:IsDescendantOf(workspace)) then
				local n2 = findSpecialNpc(q) -- tới nơi NPC đã tải: lấy lại đúng NPC trong workspace để bấm đúng nút Tương tác
				if n2 then npcModel = n2.model end
			end
			for attempt = 1, 1 do -- v18: nhận 1 lần, thất bại thì farm tiếp rồi thử lại sau (questFailUntil)
				hrp = freshRoot(hrp)
				if pos and hrp and hrp.Parent and (pos - hrp.Position).Magnitude > 12 then
					hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) -- bị đẩy ra xa thì kéo lại sát NPC
					hrp.AssemblyLinearVelocity = Vector3.zero
					task.wait(0.3)
				end
				if RT.questLock and (not special or questActive()) then return false end
				if attempt > 1 and questActive() then break end
				-- v17: gọi StartQuest TRƯỚC (đứng sát NPC là đủ), chờ ngắn; chưa nhận được mới bấm nút "Tương tác" rồi gọi lại. Tránh đứng chờ lâu ở NPC như trong video.
				local function tryStart(maxWait)
					if questActive() then return end -- v22.6e: đã có nhiệm vụ thì không gọi nhận lại
					-- v22.8: chờ bảng nhiệm vụ cũ ẩn hẳn (server cần ~0,2-0,5 giây) rồi mới gửi lệnh, không spam khi chưa xong
					local tG = os.clock()
					while not RT.questReadyToAccept() and os.clock() - tG < 2 do task.wait(0.1); qCache.t = -1 end
					if not RT.questReadyToAccept() or questActive() then return end
					pcall(function() return r:InvokeServer("StartQuest", q[2], q[3]) end)
					local tW = os.clock()
					repeat
						task.wait(0.05)
						qCache.t = -1
					until questActive() or os.clock() - tW >= maxWait
				end
				tryStart(1.0) -- v18: không bấm "Tương tác" nữa, chỉ gọi nhận nhiệm vụ 1 lần khi đã đứng sát NPC
				if questActive() then
					RT.questAcceptedAt = os.clock(); RT.questLock = { key = key, at = os.clock() }; qCache.t = -1
					if special then
						RT.specialAccepted = q
						if RT.setHome and (cfg.Movement or {})["Home Teleport Auto Set Spawn"] ~= false then task.spawn(pcall, RT.setHome) end -- v22.4: đứng cạnh NPC thì đặt điểm nhà luôn
					end
					acceptedKey = key; RT.questOnce = RT.questOnce or {}; RT.questOnce[key] = true
					RT.acceptedMob = q[4]; RT.acceptedQuest = q; RT.accNoMobAt = nil; RT.questChanged = true
					task.delay(0.6, function() RT.acceptedTitle = questTitle() end) -- v22.8: nhớ tiêu đề thật (đúng cả khi game tiếng Việt)
					RT.mobNearNpc = RT.mobNearNpc or {}; if pos then RT.mobNearNpc[tostring(q[4]):lower()] = pos end
					return true
				end
				-- Remote trả lỗi / false / nil mà bảng nhiệm vụ không hiện: thử lại có giới hạn,
				-- không đánh dấu acceptedKey giả khiến script tưởng đã nhận nhiệm vụ.
			end
			return false
		end
		-- (đã bỏ bước nhận từ xa: chỉ nhận nhiệm vụ khi đã đứng sát NPC)
		if mode.questKind ~= "special" then
			-- 1) NPC đã từng nhận được nhiệm vụ này (nhớ vị trí) -> bay thẳng tới đó
			local known = npcPos[q[2]]
			if known then
				if accept(known) then return end
				questFailUntil[key] = os.clock() + 20 -- BẢN 24: không bay sang NPC khác, farm quái luôn rồi thử lại sau
			else
				for _, c in ipairs(findNpcCandidates(hrp, q)) do
					hrp = freshRoot(hrp)
					if not hrp or not hrp.Parent then return end
					if accept(c.pos) then npcPos[q[2]] = c.pos; return end
					badNpc[npcKey(q, c.pos)] = os.clock() + 30
					break -- BẢN 24: chỉ thử NPC tốt nhất 1 lần
				end
			end
			questFailUntil[key] = os.clock() + 20
			return
		end
		-- Bones / Katakuri / Tyrant: CHỈ đi tới đúng NPC của nhiệm vụ này (Lâu Đài Bóng Tối 2 / Bánh Kem 2 / Tiki 3), không dò NPC nào khác.
		-- Không tìm thấy NPC thì thôi (farm quái tiếp, thử lại sau); không đổi sang NPC nhiệm vụ khác.
		local npc = findSpecialNpc(q)
		local known = npc and npc.pos or npcPos[q[2]]
		if not known then
			questFailUntil[key] = os.clock() + 15
			return
		end
		if accept(known, nil, npc and npc.model) then npcPos[q[2]] = known; return end
		do -- bảng nhiệm vụ có thể hiện trễ: chờ thêm, đã có nhiệm vụ rồi thì GIỮ NGUYÊN, không nhận nhiệm vụ khác
			local tW = os.clock()
			repeat task.wait(0.2); qCache.t = -1 until questActive() or os.clock() - tW > 3
			if questActive() then
				RT.questAcceptedAt = os.clock(); RT.questLock = RT.questLock or { key = key, at = os.clock() }
				acceptedKey = key; RT.acceptedMob = q[4]; RT.specialAccepted = q; RT.acceptedQuest = q; RT.accNoMobAt = nil; RT.questChanged = true
				return
			end
		end
		-- thật sự chưa nhận được: thử nhiệm vụ còn lại của chính NPC (nếu đủ cấp)
		for _, e in ipairs(questTable() or {}) do
			if e[2] == q[2] and e[3] ~= q[3] and playerLevel() >= e[1] then
				if accept(known, e, npc and npc.model) then npcPos[q[2]] = known; return end
				break
			end
		end
		questFailUntil[key] = os.clock() + 60 -- v21: 20 -> 60 giây, không chạy lại NPC liên tục
	end

	-- BẢN 19: bật "Bắt đầu farm" = bắt đầu chu trình nhiệm vụ mới: quên nhiệm vụ đã nhận lần trước để nhận lại ngay (nếu chưa có nhiệm vụ đang làm)
	Hooks["Start Farm"] = function()
		if (cfg.Farm or {})["Start Farm"] == true then
			RT.questOnce, RT.questSeen, RT.acceptedMob, RT.questLock, RT.questAcceptedAt = {}, nil, nil, nil, nil
			acceptedKey, lastQuest = nil, 0
			for k in pairs(questFailUntil) do questFailUntil[k] = nil end
		end
	end

	-- ===== Máu: xuống dưới mức % đã đặt thì bay lên cao tránh đòn, hồi đủ máu mới đánh tiếp =====
	local healing, healPos, healSince, healCool = false, nil, 0, 0
	local HEAL_MAX = 15 -- giây: hồi máu quá lâu thì thôi, quay lại farm (tránh đứng im trên cao mãi)
	local function healthPct()
		local ch = aliveCharacter()
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum or hum.MaxHealth <= 0 then return 100 end
		return hum.Health / hum.MaxHealth * 100
	end
	-- Trả về true nếu đang né / hồi máu (bên gọi phải dừng đánh)
	local function healStep(hrp, lowPct)
		local pct = healthPct()
		if not healing then
			if pct >= lowPct or (os.clock() < healCool and pct > 15) then return false end
			healing, healSince = true, os.clock()
			healPos = hrp.Position + Vector3.new(0, tonumber((cfg.Movement or {})["Protect Height"]) or 200, 0)
		elseif pct >= math.min(math.max(lowPct + 30, 85), 99) then
			healing, healPos = false, nil
			return false
		elseif os.clock() - healSince > HEAL_MAX then
			healing, healPos = false, nil
			healCool = os.clock() + 20 -- 20 giây sau mới hồi máu lại (trừ khi máu còn dưới 15%)
			return false
		end
		hrp.CFrame = CFrame.new(healPos)
		hrp.AssemblyLinearVelocity = Vector3.zero
		return true
	end

	local current -- quái đang đánh
	local attackAllowed = true

	-- Đang giao chiến? (bám quái đang farm, hoặc đang đuổi người chơi ở tab PvP)
	local function engaged()
		if attackAllowed and current and validMob(current) then return true end
		return RT.pvpEngaged == true
	end

	-- Tốc độ đánh: "Attack Speed" chọn nhanh theo mức; Custom thì lấy theo ô "Fast Attack Delay"
	local ATTACK_PRESET = { Slow = 0.15, Normal = 0.08, Fast = 0.03, Max = 0, Turbo = 0 } -- 0 = đánh mỗi khung hình
	local function attackDelay(sf)
		local p = ATTACK_PRESET[sf["Attack Speed"]]
		if p then return p end
		return sf["Fast Attack"] and math.clamp(tonumber(sf["Fast Attack Delay"]) or 0.03, 0, 0.3) or 0.08
	end

	-- Đánh thường (M1): bấm liên tục. Phải đang cầm vũ khí và đang giao chiến. Không dùng kỹ năng.
	-- Fast Attack: nhịp đánh = Fast Attack Delay (mặc định 0.03s). Double Attack: mỗi nhịp đánh 2 lần.
	task.spawn(function()
		-- Quét quái gần (tối đa 10 lần/giây) để M1 liên tục chỉ đánh khi có quái trong tầm, không vung vào không khí
		local nearUntil, lastScan = 0, 0
		local function enemyNear(range)
			local now = os.clock()
			if now - lastScan < 0.1 then return now < nearUntil end
			lastScan = now
			local ch0 = aliveCharacter()
			local root0 = ch0 and ch0:FindFirstChild("HumanoidRootPart")
			local en0 = workspace:FindFirstChild("Enemies")
			if root0 and en0 then
				for _, mb in ipairs(en0:GetChildren()) do
					local h0 = mb:FindFirstChildOfClass("Humanoid")
					local r0 = mb:FindFirstChild("HumanoidRootPart")
					if h0 and r0 and h0.Health > 0 and (r0.Position - root0.Position).Magnitude <= range then
						nearUntil = now + 0.3
						return true
					end
				end
			end
			nearUntil = 0
			return false
		end
		local npcNearAt, npcNearV = 0, false
		local function nearNpc() -- v18: đứng trong 30 stud quanh NPC thì không click ảo vào màn hình (click trúng NPC = mở thoại / đổi nhiệm vụ)
			local now = os.clock()
			if now - npcNearAt < 0.5 then return npcNearV end
			npcNearAt, npcNearV = now, false
			local ch0 = aliveCharacter()
			local root0 = ch0 and ch0:FindFirstChild("HumanoidRootPart")
			local folder = workspace:FindFirstChild("NPCs")
			if root0 and folder then
				for _, n in ipairs(folder:GetChildren()) do
					local ok, cf = pcall(function() return n:GetPivot() end)
					if ok and (cf.Position - root0.Position).Magnitude <= 30 then npcNearV = true break end
				end
			end
			return npcNearV
		end
		local function swingOnce(tool, sf)
			-- v22.5: KHÔNG còn click ảo lên màn hình. M1 = tool:Activate() (chỉ khi bật "M1"); Fast Attack = script tự đánh bằng remote, không động tới M1
			-- M1 chỉ chạy khi bật "Tự động click"; Fast Attack chạy riêng, không phụ thuộc M1
			if sf["M1 No Click"] ~= false and sf["Auto Click"] ~= false and not (tool.ToolTip == "Blox Fruit" and sf["Attack M1 Fruits"] == false) then -- trái: M1 vẫn theo ô "Đánh thường dùng trái", Fast Attack thì luôn đánh
				pcall(function() tool:Activate() end)
			end
			if sf["Fast Attack"] and RT.m1Hit then
				RT.m1Hit(tool, 80, true)
			end
		end
		while gui.Parent do
			local sf = cfg["Setting Farm"] or {}
			local ch = aliveCharacter()
			local tool = ch and ch:FindFirstChildOfClass("Tool")
			local held = tool and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword" or tool.ToolTip == "Gun" or tool.ToolTip == "Blox Fruit")
			if (sf["Auto Click"] ~= false or sf["Fast Attack"]) and sf["M1 Continuous"] ~= false then
				-- M1 đánh liên tục: mỗi khung hình 1 nhịp (Double Attack / Turbo / Max = 2 nhịp), chỉ khi cầm vũ khí và có quái trong tầm / đang bám quái
				if held and (sf["Fast Attack"] or not (tool.ToolTip == "Blox Fruit" and sf["Attack M1 Fruits"] == false)) and engaged() and (sf["M1 No Click"] ~= false or sf["Fast Attack"]) then
					local m = sf["Attack Speed"]
					local n = (m == "Turbo" or m == "Max" or sf["Double Attack"]) and 2 or 1
					for _ = 1, n do swingOnce(tool, sf) end
					RunService.Heartbeat:Wait()
				else
					task.wait(0.05)
				end
			elseif (sf["Auto Click"] ~= false or sf["Fast Attack"]) and held and (sf["Fast Attack"] or not (tool.ToolTip == "Blox Fruit" and sf["Attack M1 Fruits"] == false)) and engaged() and (sf["M1 No Click"] ~= false or sf["Fast Attack"]) then -- BẢN 39: chỉ đánh khi đang giao chiến / có quái trong tầm (trước đây vung liên tục cả khi không có quái)
				-- Số lần Activate mỗi nhịp: Turbo 5, Max 3, Double Attack 2, còn lại 1
				local mode_ = sf["Attack Speed"]
				local hits = mode_ == "Turbo" and 5 or (mode_ == "Max" and 3) or (sf["Double Attack"] and 2 or 1)
				for _ = 1, hits do swingOnce(tool, sf) end
				local dly = attackDelay(sf)
				if dly <= 0.02 then RunService.Heartbeat:Wait() else task.wait(dly) end
			else
				task.wait(0.15)
			end
		end
	end)

	-- Kỹ năng: CHỈ dùng khi bật "Use Skills + M1" (mặc định tắt = chỉ đánh thường), hoặc "Use Skill when Kill Player" ở PvP
	task.spawn(function()
		local i = 0
		while gui.Parent do
			local sf = cfg["Setting Farm"] or {}
			local farmSkill = sf["Use Skills + M1"] and attackAllowed and current and validMob(current)
			local pvpSkill = RT.pvpEngaged and (cfg.PvP or {})["Use Skill when Kill Player"]
			if farmSkill or pvpSkill then
				local keys = selectedSkills()
				if #keys > 0 then
					i = i % #keys + 1
					pressKey(keys[i], skillHold(keys[i]))
				end
				local sd = tonumber(sf["Skill Delay"]) or 0
				task.wait(sd > 0 and math.clamp(sd, 0.05, 3) or ((sf["Attack Speed"] == "Max" or sf["Attack Speed"] == "Turbo") and 0.08 or (sf["Fast Attack"] and 0.15 or 0.35)))
			else
				task.wait(0.2)
			end
		end
	end)

	-- ===== Né đòn quái / boss =====
	-- Phát hiện: (1) mất máu đột ngột, (2) quái / boss trong tầm đang phát hoạt ảnh ra đòn.
	-- Khi né: lệch khỏi điểm đánh ~0.6 giây rồi tự quay lại. Quái thường và boss đều trong workspace.Enemies nên cùng được xử lý.
	local dodgeUntil, dodgeOff, lastDodge = 0, Vector3.zero, 0
	local function dodgeVec()
		if os.clock() < dodgeUntil then return dodgeOff end
		-- v21: Natural Movement - lượn nhẹ quanh quái + nhấp nhô thay vì đứng đơ một điểm (biên độ nhỏ, vẫn trong tầm đánh)
		-- Đã xoá chuyển động lượn quanh quái (làm nhân vật quay tròn khi farm): luôn đứng yên trên đầu quái
		return Vector3.zero
	end
	local ATTACK_PRIO = { Action = true, Action2 = true, Action3 = true, Action4 = true }
	local function mobAttacking(mb)
		local h = mb:FindFirstChildOfClass("Humanoid")
		local an = (h and h:FindFirstChildOfClass("Animator")) or mb:FindFirstChildWhichIsA("Animator", true)
		if not an then return false end
		for _, t in ipairs(an:GetPlayingAnimationTracks()) do
			if not t.Looped and ATTACK_PRIO[t.Priority.Name] and t.TimePosition < 0.45 then return true end
		end
		return false
	end
	task.spawn(function()
		local lastHp
		while gui.Parent do
			local sf = cfg["Setting Farm"] or {}
			local ch = aliveCharacter()
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if sf["Auto Dodge Skill Mobs"] and hrp and hum and (RT.farmNeed or RT.pvpNeed) and not healing then
				local cd = sf["Dodge No CD"] and 0.25 or math.clamp(tonumber(sf["Dodge Cooldown"]) or 1.2, 0.25, 10)
				local threat = false
				local hp = hum.Health
				if lastHp and lastHp - hp > hum.MaxHealth * 0.04 then threat = true end
				lastHp = hp
				if not threat then
					local en = workspace:FindFirstChild("Enemies")
					local range = math.clamp(tonumber(sf["Dodge Range"]) or 60, 10, 300)
					if en then
						for _, mb in ipairs(en:GetChildren()) do
							local r = mb:FindFirstChild("HumanoidRootPart")
							local h = mb:FindFirstChildOfClass("Humanoid")
							if r and h and h.Health > 0 and (r.Position - hrp.Position).Magnitude <= range and mobAttacking(mb) then
								threat = true
								break
							end
						end
					end
				end
				if threat and os.clock() - lastDodge >= cd then
					lastDodge = os.clock()
					local ang, d = math.random() * math.pi * 2, math.clamp(tonumber(sf["Dodge Distance"]) or 25, 8, 80)
					dodgeOff = Vector3.new(math.cos(ang) * d, d * 0.6, math.sin(ang) * d)
					dodgeUntil = os.clock() + 0.6
				end
			else
				lastHp = nil
			end
			task.wait(0.1)
		end
	end)

	-- CFrame đứng thẳng: giữ hướng nhìn ngang về phía lookPos, không chúi đầu xuống dù đang bay trên cao
	local function uprightCF(hrp, pos, lookPos)
		local flat = Vector3.new(lookPos.X, pos.Y, lookPos.Z)
		if (flat - pos).Magnitude > 0.5 then return CFrame.lookAt(pos, flat) end
		local lv = hrp.CFrame.LookVector
		return CFrame.new(pos) * CFrame.Angles(0, math.atan2(-lv.X, -lv.Z), 0)
	end

	-- Bay tới (có giới hạn tốc độ) rồi đứng trên đầu điểm point, nhìn về phía look
	local function hoverStep(hrp, point, look, up, speed)
		local dt = RunService.Heartbeat:Wait()
		local sfo = cfg["Setting Farm"] or {}
		local goal = point + Vector3.new(0, up, 0) + dodgeVec() -- cố định: đứng ngay trên đầu quái (không lệch X / Z)
		local delta = goal - hrp.Position
		local dist = delta.Magnitude
		local pos = dist <= 2 and goal or (hrp.Position + delta.Unit * math.min(dist, speed * math.min(dt, 0.1)))
		hrp.CFrame = uprightCF(hrp, pos, look or point)
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
	local farmSpot, farmKey, noMobSince = nil, nil, nil -- điểm đứng đánh cố định
	RT.lastNoMobNotify = 0

	-- Vòng chính: nhận nhiệm vụ → tìm quái (hoặc bay tới chỗ quái hồi sinh) → gom quái → bay sát và bám quái
	RT.FS = { posKey = nil, lastHakiMob = nil, mob = nil, hp = nil, since = 0 }
	-- Sau khi hồi sinh, bỏ mục tiêu / điểm đứng cũ và giải phóng các khóa di chuyển còn sót.
	-- Vòng farm sẽ tự tìm lại quái và chọn bãi từ vị trí nhân vật mới.
	track(player.CharacterAdded:Connect(function()
		current, attackAllowed = nil, true
		farmSpot, farmKey, noMobSince = nil, nil, nil
		RT.FS.mob, RT.FS.hp, RT.FS.since, RT.FS.lastHakiMob = nil, nil, os.clock(), nil
		RT.stopStamp = os.clock()
		RT.farmNeed, RT.weaponOverride = false, nil
		RT.farmActive, RT.flyBusy, RT.bossSummoning, RT.seaFighting = false, false, false, false
		RT.resetSpot, RT.travelSince, RT.atSpawnSince = true, nil, nil
		RT.noOwnSince, RT.chaseUntil, RT.campArriveAt = nil, nil, nil
		RT.gatherWaitSince, RT.qMobMissAt = nil, nil
		for mbx in pairs(RT.gatheredAt or {}) do RT.gatheredAt[mbx] = nil end -- v22.6e: hồi sinh: bỏ trạng thái quái đã gom cũ, chọn lại bãi
		task.delay(1, function()
			if gui.Parent then RT.resetSpot = true end
		end)
	end))
	-- BẢN 19: quái ảo = chỉ có nhãn tên, không có bộ phận nào nhìn thấy được (hoặc thân nằm xa nhãn). Trả true nếu là quái ảo.
	function RT.FS.isGhost(mb)
		local r = mb and mb:FindFirstChild("HumanoidRootPart")
		if not r then return true end
		local pa = RT.pulledAt and RT.pulledAt[mb]
		if pa and os.clock() - pa < 1.5 then return false end -- vừa kéo: chờ thân đuổi kịp
		local seen, n = false, 0
		for _, d in ipairs(mb:GetDescendants()) do
			if d:IsA("BasePart") and d ~= r then
				n = n + 1
				if d.Transparency < 0.9 and (d.Position - r.Position).Magnitude <= 40 then seen = true break end
				if n >= 60 then break end
			end
		end
		return not seen
	end
	-- FIX gom quái: trước đây 1 lệnh lỗi là cả khối bị bỏ (kể cả setsimulationradius); giờ mỗi lệnh 1 pcall riêng, thử math.huge rồi 1e9
-- v22.6c: kiểm tra quyền vật lý THẬT của quái. Executor không có isnetworkowner thì trước đây bỏ qua kiểm tra => kéo ảo.
-- Giờ: isnetworkowner (nếu có) VÀ ReceiveAge ~ 0 (phần do máy mình mô phỏng); không đọc được gì thì coi là KHÔNG có quyền (không kéo).
RT.ownsPhys = function(root)
	if not root or not root.Parent then return false end
	if type(isnetworkowner) == "function" then
		local ok, own = pcall(isnetworkowner, root)
		if ok then return own == true end -- v22.6d: có isnetworkowner thì tin nó (không chặn thêm bằng ReceiveAge)
	end
	local okR, ra = pcall(function() return root.ReceiveAge end)
	if okR and type(ra) == "number" then return ra <= 0.1 end
	return false
end
RT.simUp = function()
	if type(sethiddenproperty) == "function" then
		for _, v in ipairs({ math.huge, 1e9 }) do
			local ok1 = pcall(sethiddenproperty, player, "SimulationRadius", v)
			local ok2 = pcall(sethiddenproperty, player, "MaximumSimulationRadius", v)
			if ok1 or ok2 then break end
		end
	end
	if type(setsimulationradius) == "function" then
		if not pcall(setsimulationradius, math.huge, math.huge) then pcall(setsimulationradius, 1e9, 1e9) end
	end
	pcall(function() player.SimulationRadius = 1e9 end)
end
function RT.farmTick()
			local mode = activeMode()
			-- v22.6d: log chẩn đoán mỗi 5 giây (xem trong console): nhiệm vụ, tiến độ, quái gom / quyền vật lý
			if mode and os.clock() - (RT.dbgAt or 0) > 5 then
				RT.dbgAt = os.clock()
				local pa, pb = RT.questProgress()
				local st = RT.pullStats or {}
				local ac = RT.acceptedQuest
				warn(string.format("[Halloween] quest=%s acc=%s tiendo=%s/%s mobs=%s | gom: thay=%s hopLe=%s thu=%s keo=%s khongQuyen=%s biKeoNguoc=%s | isnetworkowner=%s",
					tostring(questActive()), tostring(ac and ac[4]), tostring(pa), tostring(pb), tostring(mode.mobs and table.concat(mode.mobs, ",")),
					tostring(st.seen), tostring(st.valid), tostring(st.attempted), tostring(st.pulled), tostring(st.noOwner), tostring(st.leashed),
					tostring(type(isnetworkowner) == "function")))
			end
			if os.clock() - (RT.simAt or 0) > 1 then -- BẢN 18: để server nhận vị trí quái mình kéo về (không có thì quái không gom được)
				RT.simAt = os.clock()
				RT.simUp()
			end
			local ch = aliveCharacter()
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			-- gỡ các trạng thái làm nhân vật không nhúc nhích được: ngồi, PlatformStand, bị neo (Teleport Y đã tắt)
			if mode and ch and hrp then
				local hum0 = ch:FindFirstChildOfClass("Humanoid")
				if hum0 and hum0.Sit then hum0.Sit = false end
				if hum0 and hum0.PlatformStand then hum0.PlatformStand = false end
				if hrp.Anchored and not (cfg.Movement or {})["Teleport Y"] then hrp.Anchored = false end
			end
			local resting = false
			if mode and hrp then
				local lowPct = math.clamp(tonumber(mode.healthPct) or tonumber((cfg["Setting Farm"] or {})["Health %"]) or 40, 5, 90)
				resting = healStep(hrp, lowPct) -- máu thấp: bay lên cao hồi máu
			end
			if not mode or not hrp then
				current, attackAllowed = nil, true
				RT.farmNeed, RT.weaponOverride = false, nil
				if RT.farmActive then
					-- BẢN 19: vừa tắt farm: trả lại va chạm (đã tắt để xuyên vật cản) => nhân vật rơi xuống và đứng trên mặt đất, không lọt xuyên map; vũ khí vẫn cầm
					RT.farmActive = false
					if not (cfg.Player or {})["Noclip"] then
						for part in pairs(RT.farmNoclipParts or {}) do
							if part.Parent then part.CanCollide = true end
							RT.farmNoclipParts[part] = nil
						end
					end
					if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
				end
				task.wait(0.3)
			elseif resting then
				RT.farmNeed = false -- đang né đòn: không cần cầm vũ khí
				task.wait(0.2)
			else
				local f, sf = cfg.Farm or {}, cfg["Setting Farm"] or {}
				attackAllowed = not mode.noAttack
				RT.weaponOverride = mode.weapon
				-- xuyên vật cản trong lúc farm / bay giữa các đảo
				if os.clock() - (RT.farmNoclipAt or 0) > 0.4 then
					RT.farmNoclipAt = os.clock()
					RT.farmNoclipParts = RT.farmNoclipParts or {}
					for _, d in ipairs(ch:GetDescendants()) do
						if d:IsA("BasePart") and d.CanCollide then RT.farmNoclipParts[d] = true; d.CanCollide = false end
					end
				end
				RT.farmActive = true
				if f["Bring Mob"] and os.clock() - (RT.simAt or 0) > 1 then
					RT.simAt = os.clock() -- gom quái: mở rộng vùng mô phỏng vật lý để quái kéo về đúng chỗ (không bị server kéo ngược)
					RT.simUp()
				end
				-- nhận nhiệm vụ
				-- v22.6e: chống nhận lặp (không chạy 2 lần cùng lúc)
				if not RT.acceptBusy then
					RT.acceptBusy = true
					pcall(handleQuest, mode, hrp)
					RT.acceptBusy = false
				end
				-- v22.6e: vừa nhận nhiệm vụ mới, hoặc bị đưa sang đảo khác (>1500 stud) => xoá mục tiêu, điểm gom và trạng thái quái đã gom cũ
				if RT.questChanged or (farmSpot and (hrp.Position - farmSpot).Magnitude > 1500) then
					RT.questChanged = false
					current, farmSpot, noMobSince = nil, nil, nil
					RT.FS.mob, RT.noOwnSince, RT.chaseUntil, RT.gatherWaitSince, RT.qMobMissAt = nil, nil, nil, nil, nil
					for mbx in pairs(RT.gatheredAt) do RT.gatheredAt[mbx] = nil end
				end
								-- ưu tiên quái của nhiệm vụ đang làm (nếu đã có mặt) để tính tiến độ nhiệm vụ
				if mode.prefer and not (RT.gatheredAlive and RT.gatheredAlive(hrp)) and not (validMob(current) and bossNameIs(current.Name, mode.prefer)) then
					local pm = pickMob(hrp, { mode.prefer })
					if pm then current = pm end
				end
				-- v22.5: nhiệm vụ Bones/Katakuri/Tyrant kẹt (quái nhiệm vụ không xuất hiện > 25 giây trong khi đang đánh quái khác)
				-- => bỏ nhiệm vụ cũ, lần sau nhận lại nhiệm vụ đúng loại quái đang đánh
				if mode.questKind == "special" and mode.prefer and RT.acceptedQuest and questActive() then
					if pickMob(hrp, { mode.prefer }) then
						RT.preferMissSince = nil
					elseif validMob(current) and not bossNameIs(current.Name, mode.prefer) then
						-- v22.5b: đọc tiến độ nhiệm vụ (x/y); tiến độ còn tăng thì KHÔNG bỏ nhiệm vụ (quái nhiệm vụ chết xong hồi sinh chậm là bình thường)
						local prog
						local mq = playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Quest")
						if mq then
							for _, d in ipairs(mq:GetDescendants()) do
								if d:IsA("TextLabel") or d:IsA("TextButton") then
									local x = tostring(d.Text):match("(%d+)%s*/%s*%d+")
									if x then prog = tonumber(x) break end
								end
							end
						end
						if prog ~= RT.lastQuestProg then
							RT.lastQuestProg = prog
							RT.preferMissSince = os.clock()
						end
						RT.preferMissSince = RT.preferMissSince or os.clock()
						-- v22.6: đã có tiến độ (x > 0) thì KHÔNG bao giờ bỏ nhiệm vụ; chỉ bỏ khi 0/y và 240 giây không có quái
						if (prog or 0) == 0 and os.clock() - RT.preferMissSince > 240 then
							RT.preferMissSince = nil
							local rr = commF()
							if rr then pcall(function() return rr:InvokeServer("AbandonQuest") end) end
							task.wait(0.3)
							if not questActive() then
								RT.acceptedQuest, RT.acceptedMob, RT.questLock, RT.questAcceptedAt, RT.accNoMobAt = nil, nil, nil, nil, nil
							end
						end
					else
						RT.preferMissSince = nil
					end
				else
					RT.preferMissSince = nil
				end
				if not validMob(current) or not nameMatches(current.Name, mode.mobs) then
					current = pickMob(hrp, mode.mobs)
				end
				local auraRange = math.clamp(tonumber(sf["Distance Farm Aura"]) or 300, 30, 1000)
				if mode.aura and current and (current.HumanoidRootPart.Position - hrp.Position).Magnitude > auraRange then current = nil end
				if current then
					RT.travelSince = nil; RT.noSpawnAt = nil
					local cr = current:FindFirstChild("HumanoidRootPart")
					local chum = current:FindFirstChildOfClass("Humanoid")
					-- vừa bám quái mới: bật Haki ngay
					if RT.hakiStep and RT.FS.lastHakiMob ~= current then RT.FS.lastHakiMob = current; task.spawn(pcall, RT.hakiStep, true) end
					if cr then RT.lastFarmPos = cr.Position; RT.FS.posKey = table.concat(mode.mobs or {}, ",") end
					-- chống kẹt: đứng sát quái 12 giây mà quái không mất máu => bỏ qua quái này 30 giây, chọn con khác
					if RT.FS.mob ~= current then
						RT.FS.mob, RT.FS.hp, RT.FS.since = current, chum and chum.Health, os.clock()
					elseif chum and RT.FS.hp and chum.Health < RT.FS.hp - 0.5 then
						RT.FS.hp, RT.FS.since = chum.Health, os.clock()
					elseif attackAllowed and cr and os.clock() - RT.FS.since > (mode.boss and 12 or 7) and (cr.Position - hrp.Position).Magnitude < 80 then
						badMob[current] = os.clock() + (mode.boss and 30 or 90) -- BẢN 19: quái thường đánh 7 giây không mất máu = quái ảo, bỏ 90 giây
						RT.FS.mob, current = nil, nil
					end
				end
				-- BẢN 19: quái đang đánh là quái ảo (chỉ có nhãn, không thấy thân) => bỏ qua 90 giây, chọn con khác (kiểm tra 2 lần/giây)
				if current and attackAllowed and not mode.boss and os.clock() - (RT.FS.ghostAt or 0) > 0.5 then
					RT.FS.ghostAt = os.clock()
					if RT.FS.isGhost(current) then badMob[current] = os.clock() + 90; RT.FS.mob, current = nil, nil end
				end
				RT.farmNeed = attackAllowed and current ~= nil -- chỉ cầm vũ khí khi có quái để đánh (Ken / nhặt đồ thì không cầm)
				local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
				local up = math.clamp(tonumber(sf["Distance Y"]) or 15, 5, 30) -- quá cao thì không chạm quái nên không đánh được
				-- Farm 1 chỗ: đứng yên 1 điểm, gom quái về đó đánh (cần Bring Mob). Ken / tắt công tắc thì giữ kiểu đuổi theo quái.
				local oneSpot = mode.aura or (f["Farm At One Spot"] ~= false and f["Bring Mob"] and not mode.noAttack and not (RT.chaseUntil and os.clock() < RT.chaseUntil))
				local key = table.concat(mode.mobs or {}, ",")
				if key ~= farmKey then farmKey, farmSpot = key, nil end
				if RT.resetSpot then RT.resetSpot, farmSpot = false, nil end -- Raid: sang đảo khác thì chọn lại điểm đứng -- đổi nhiệm vụ / loại quái: chọn điểm mới
				if not oneSpot then farmSpot = nil end
				if mode.aura and not farmSpot then farmSpot = hrp.Position - Vector3.new(0, up, 0) end -- Aura: đứng nguyên chỗ đang đứng
				if not current then
					local camp = (mode.questKind == "special" and f["Farm Multi Spots"] ~= false) and RT.campTarget(hrp, mode) or nil
					if camp then
						-- hết quái ở bãi này: đứng chờ tối đa 3 giây rồi bay sang bãi kế tiếp
						farmSpot, noMobSince = nil, nil
						local goal = camp + Vector3.new(0, up + 5, 0)
						local delta = goal - hrp.Position
						if delta.Magnitude <= 60 then
							RT.campArriveAt = RT.campArriveAt or os.clock()
							if os.clock() - RT.campArriveAt > 6 then RT.campNext(mode, hrp.Position); RT.campArriveAt = nil end
							hrp.CFrame = CFrame.new(goal)
							hrp.AssemblyLinearVelocity = Vector3.zero
							task.wait(0.1)
						else
							RT.campArriveAt = nil
							local dt = RunService.Heartbeat:Wait()
							RT.travelSince = RT.travelSince or os.clock()
							if delta.Magnitude > 800 then RT.islandFlyAt = os.clock() end
							if delta.Magnitude > 900 and RT.portalTravel and RT.portalTravel(goal) then
								RT.travelSince = nil
							else
								hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
								hrp.AssemblyLinearVelocity = Vector3.zero
							end
						end
					elseif farmSpot and (mode.aura or os.clock() - (noMobSince or os.clock()) < 6) then
						-- hết quái: đứng chờ quái hồi sinh ngay tại điểm
						noMobSince = noMobSince or os.clock()
						hoverStep(hrp, farmSpot, nil, up, speed)
					else
						farmSpot, noMobSince = nil, nil
						-- BẢN 26: hết quái mà đang ở gần chỗ farm / điểm hồi sinh (<= 400 stud) thì ĐỨNG YÊN chờ quái ra rồi mới đánh; chỉ bay tới điểm hồi sinh khi đang ở xa
						local standStill = false
						do
							local sp0 = findSpawn(hrp, mode.mobs, true)
							local ref = RT.lastFarmPos or (sp0 and sp0.Position)
							if ref and (ref - hrp.Position).Magnitude <= 400 then standStill = true end
						end
						local sp = (not standStill) and findSpawn(hrp, mode.mobs, true) or nil
						if sp then
							-- tới điểm hồi sinh mà vẫn không có quái quá 6 giây (bị người khác đánh hết / chưa tải): bỏ điểm này 25 giây, bay sang điểm khác
							if (sp.Position + Vector3.new(0, 20, 0) - hrp.Position).Magnitude <= 40 then
								RT.atSpawnSince = RT.atSpawnSince or os.clock()
								if os.clock() - RT.atSpawnSince > 6 then
									RT.spawnSkip = RT.spawnSkip or {}
									RT.spawnSkip[sp] = os.clock() + 25
									RT.atSpawnSince = nil
									sp = findSpawn(hrp, mode.mobs, true) or sp
								end
							else
								RT.atSpawnSince = nil
							end
							local dt = RunService.Heartbeat:Wait()
							local goal = sp.Position + Vector3.new(0, up + 5, 0)
							local delta = goal - hrp.Position
							RT.travelSince = RT.travelSince or os.clock()
							if delta.Magnitude > 800 then RT.islandFlyAt = os.clock() end
							RT.noSpawnAt = nil
							if delta.Magnitude > 900 and RT.portalTravel and RT.portalTravel(goal) then
								RT.travelSince = nil -- vừa dùng cổng / Home Teleport: tính lại quãng đường từ chỗ mới
							elseif delta.Magnitude > 3 then
								hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
								hrp.AssemblyLinearVelocity = Vector3.zero
							end
						else
							-- không thấy chỗ hồi sinh của quái đã chọn (thường do sai sea): báo 1 lần mỗi 30 giây
							RT.noSpawnAt = RT.noSpawnAt or os.clock()
							local fb = RT.lastFarmPos
							if fb and RT.FS.posKey == table.concat(mode.mobs or {}, ",") then
								hoverStep(hrp, fb, nil, up, speed) -- quay lại / giữ chỗ vừa đánh quái, chờ quái hồi sinh
							else
								task.wait(0.5)
							end
						end
					end
				elseif oneSpot then
					noMobSince = nil
					local cpos = current.HumanoidRootPart.Position
					if not mode.aura and (not farmSpot or (cpos - farmSpot).Magnitude > 350) then
						local cc0 = (RT.clusterCenter and RT.clusterCenter(cpos, mode.mobs)) or cpos -- v22.6e: tâm cụm quái
						farmSpot = (f["Pull To Open Spot"] ~= false and RT.openSpot and RT.openSpot(cc0, mode.mobs)) or cc0 -- BẢN 34: kéo quái ra chỗ trống
					end -- quái ở xa điểm cũ: dời điểm tới chỗ quái
					-- gom quái nhiệm vụ về đúng điểm đứng
					local en, n, max = workspace:FindFirstChild("Enemies"), 0, tonumber(f["Bring Mob Count"]) or 6
					local st = { seen = 0, valid = 0, attempted = 0, pulled = 0, leashed = 0, noOwner = 0 }
					local function pullOne(mb)
						local root = mb and mb:FindFirstChild("HumanoidRootPart")
						if not root then return false end
						local hum0 = mb:FindFirstChildOfClass("Humanoid") -- v22.8: kiểm tra lại ngay trước khi kéo, quái vừa chết (Health <= 0) thì bỏ
						if not hum0 or hum0.Health <= 0 then return false end
						st.attempted = st.attempted + 1
						-- Không dịch chuyển cục bộ khi client không sở hữu vật lý của quái:
						-- làm vậy chỉ khiến quái biến mất ở máy người chơi nhưng server vẫn giữ vị trí cũ.
						if not RT.ownsPhys(root) then
							st.noOwner = st.noOwner + 1 -- chưa có quyền vật lý thì KHÔNG kéo (kéo sẽ chỉ "ảo" trên máy mình)
							return false
						end
						local moved = pcall(function()
							root.AssemblyLinearVelocity = Vector3.zero -- v22.8: triệt vận tốc TRƯỚC khi ép vị trí để quái không bị văng
							root.AssemblyAngularVelocity = Vector3.zero
							local ang = (n % 10) * (math.pi * 2 / 10) -- v22.5: rải quái thành vòng quanh điểm gom, không chồng 1 điểm
							mb:PivotTo(CFrame.new(farmSpot + Vector3.new(math.cos(ang) * 2.5, 0, math.sin(ang) * 2.5)))
							root.CanCollide = false
							for _, bp in ipairs(mb:GetChildren()) do if bp:IsA("BasePart") then bp.CanCollide = false end end
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
							if f["Expand Mob Hitbox"] ~= false then root.Size = Vector3.new(50, 50, 50) end -- mở rộng hitbox vừa phải để đánh trúng cả cụm (tắt: Expand Mob Hitbox = false)
							local h = mb:FindFirstChildOfClass("Humanoid")
							if h then h.WalkSpeed = 0; h.JumpPower = 0; h.PlatformStand = false; h.AutoRotate = false; pcall(function() h:Move(Vector3.zero) end) end
						end)
						-- Chỉ tính là gom thành công nếu mô hình thực sự tới gần điểm đích.
						local actuallyMoved = moved and root.Parent and (root.Position - farmSpot).Magnitude <= 12
						if not actuallyMoved then return false end
						RT.notePull(mb, farmSpot, mode.boss)
						RT.pulledAt = RT.pulledAt or setmetatable({}, { __mode = "k" })
						RT.pulledAt[mb] = os.clock()
						n = n + 1; st.pulled = st.pulled + 1
						return true
					end
					if en then
						local skipped = {}
						for _, mb in ipairs(en:GetChildren()) do
							if nameMatches(mb.Name, mode.mobs) then
								st.seen = st.seen + 1
								if validMob(mb) then
									local dist = (mb.HumanoidRootPart.Position - farmSpot).Magnitude
									if dist < (mode.aura and auraRange or ((sethiddenproperty or setsimulationradius) and math.clamp(tonumber(f["Bring Mob Distance"]) or 300, 50, 300) or 250)) and (n < max or dist < 250) then
										st.valid = st.valid + 1
										if RT.canPull(mb) and RT.spawnOk(mb, farmSpot) then pullOne(mb) else st.leashed = st.leashed + 1; skipped[#skipped + 1] = mb end
									end
								end
							end
						end
						-- bộ lọc "quái bị kéo ngược" không được loại hết mục tiêu: không kéo được con nào thì kéo thử cả các con bị lọc
						if n == 0 then for _, mb in ipairs(skipped) do if n < max and RT.spawnOk(mb, farmSpot) then pullOne(mb) end end end
					end
					RT.pullStats = st
					-- Nếu mọi lần thử gom đều thất bại vì không có quyền sở hữu vật lý,
					-- giữ bộ đếm liên tục; sau 10 giây chuyển sang đuổi theo quái trong 60 giây.
					if st.attempted > 0 and st.pulled == 0 and (st.noOwner == st.attempted) then
						-- v22.6: chỉ tính giờ khi đã tới điểm gom (đang bay tới bãi thì chưa thể có quyền vật lý); không có quyền sau 3 giây => áp sát quái để nhận quyền
						if (hrp.Position - farmSpot).Magnitude <= 80 then
							RT.noOwnSince = RT.noOwnSince or os.clock()
							if os.clock() - RT.noOwnSince >= 3 then
								RT.chaseUntil, RT.noOwnSince, RT.resetSpot = os.clock() + 25, nil, true
							end
						else
							RT.noOwnSince = nil
						end
					else
						RT.noOwnSince = nil
					end
					-- v22.6e: chưa có quái nào về tới điểm gom thì chưa đánh lẻ (chờ tối đa 3 giây rồi đánh bình thường)
					if not mode.aura and st.valid > 0 then
						local arrived = false
						for mb2, t2 in pairs(RT.gatheredAt) do
							if os.clock() - t2 < 3 and mb2.Parent and validMob(mb2) then
								local r2 = mb2:FindFirstChild("HumanoidRootPart")
								if r2 and (r2.Position - farmSpot).Magnitude <= 30 then arrived = true break end
							end
						end
						if arrived then RT.gatherWaitSince = nil
						else
							RT.gatherWaitSince = RT.gatherWaitSince or os.clock()
							if os.clock() - RT.gatherWaitSince < 3 then attackAllowed = false end
						end
					else
						RT.gatherWaitSince = nil
					end
					hoverStep(hrp, farmSpot, farmSpot, math.min(up, 8), speed) -- v22.5: kiểu vd2 - đứng sát đám quái đã gom (tối đa 8 stud phía trên)
				else
					noMobSince = nil
					-- gom quái cùng loại (cùng tên hoặc thuộc danh sách quái của kiểu farm) về chỗ quái đang đánh; gần nhất trước
					if f["Bring Mob"] then
						local en, max = workspace:FindFirstChild("Enemies"), tonumber(f["Bring Mob Count"]) or 6
						local chrp = current:FindFirstChild("HumanoidRootPart")
						if en and chrp then
							local list = {}
							for _, mb in ipairs(en:GetChildren()) do
								if mb ~= current and validMob(mb) and math.abs(mb.HumanoidRootPart.Position.Y - chrp.Position.Y) < 80 and (mb.Name == current.Name or nameMatches(mb.Name, mode.mobs)) then
									local d = (mb.HumanoidRootPart.Position - chrp.Position).Magnitude
									if d < ((sethiddenproperty or setsimulationradius) and math.clamp(tonumber(f["Bring Mob Distance"]) or 300, 50, 300) or 250) then list[#list + 1] = { mb, d } end
								end
							end
							table.sort(list, function(a, b) return a[2] < b[2] end)
							local tryN, noOwnN, okN = 0, 0, 0 -- đếm: thử kéo / chưa có quyền mạng / kéo thật thành công
							for i = 1, #list do
								if i > max and list[i][2] > 250 then break end -- BẢN 26: đủ số quái đã chọn, kéo thêm quái ở gần (<120 stud)
								local mb = list[i][1]
								if RT.canPull(mb) and RT.spawnOk(mb, chrp.Position) then
								pcall(function()
									local r = mb.HumanoidRootPart
									local hum1 = mb:FindFirstChildOfClass("Humanoid")
									if not hum1 or hum1.Health <= 0 then return end -- v22.8: bỏ xác quái đang chờ biến mất
									tryN = tryN + 1
									-- chưa có quyền vật lý thì KHÔNG kéo (kéo sẽ chỉ "ảo" trên máy mình, server vẫn giữ vị trí cũ)
									if not RT.ownsPhys(r) then noOwnN = noOwnN + 1; return end
									-- v18: không bỏ qua quái chưa có quyền mạng nữa (trước đây bị bỏ qua => không gom được); kéo luôn, quyền mạng sẽ về nhờ vùng mô phỏng đã mở rộng
									r.AssemblyLinearVelocity = Vector3.zero -- v22.8: triệt vận tốc trước khi ép vị trí
									r.AssemblyAngularVelocity = Vector3.zero
									r.CFrame = chrp.CFrame * CFrame.new((i % 3 - 1) * 2, 0, (math.floor(i / 3) % 3 - 1) * 2)
									local movedNear = (r.Position - chrp.Position).Magnitude <= 12
									if not movedNear then return end -- không ghi nhận gom thành công nếu vị trí chưa đổi thật
									r.CanCollide = false
									for _, bp in ipairs(mb:GetChildren()) do if bp:IsA("BasePart") then bp.CanCollide = false end end
									r.AssemblyLinearVelocity = Vector3.zero
									r.AssemblyAngularVelocity = Vector3.zero
									if f["Expand Mob Hitbox"] ~= false then r.Size = Vector3.new(50, 50, 50) end
									local h = mb:FindFirstChildOfClass("Humanoid")
									if h then h.WalkSpeed = 0; h.JumpPower = 0; h.AutoRotate = false end -- đứng yên, không chạy lại chỗ cũ
									RT.pulledAt = RT.pulledAt or setmetatable({}, { __mode = "k" })
									RT.pulledAt[mb] = os.clock()
									RT.notePull(mb, chrp.Position, mode.boss)
									okN = okN + 1
								end)
								end
							end
							-- không có quyền mạng với con nào: giữ bộ đếm, sau 10 giây chuyển sang đuổi theo quái (như nhánh gom nhiệm vụ)
							if tryN > 0 and okN == 0 and noOwnN == tryN then
								RT.noOwnSince = RT.noOwnSince or os.clock()
								if os.clock() - RT.noOwnSince >= 6 then
									RT.chaseUntil, RT.noOwnSince, RT.resetSpot = os.clock() + 25, nil, true
								end
							elseif okN > 0 then
								RT.noOwnSince = nil
							end
						end
					end
					-- bay lại gần và bám trên đầu quái (Ken: đứng sát bên cạnh)
					local mhrp = current:FindFirstChild("HumanoidRootPart")
					if mhrp then
						local dt = RunService.Heartbeat:Wait()
						local off = mode.noAttack and Vector3.new(0, 0, 6) or Vector3.new(0, up, 0)
						local goal = mhrp.Position + off + dodgeVec()
						local delta = goal - hrp.Position
						local dist = delta.Magnitude
						local pos = dist <= 2 and goal or (hrp.Position + delta.Unit * math.min(dist, speed * math.min(dt, 0.1)))
						hrp.CFrame = uprightCF(hrp, pos, mhrp.Position)
						hrp.AssemblyLinearVelocity = Vector3.zero
					end
				end
			end
	end
	-- Lỗi bất kỳ trong 1 vòng chỉ bỏ qua vòng đó (trước đây lỗi làm chết cả luồng farm => nhân vật đứng yên mãi)
	task.spawn(function()
		local lastErr = 0
		while gui.Parent do
			local t0 = os.clock()
			local ok, err = pcall(RT.farmTick)
			if not ok then
				if os.clock() - lastErr > 10 then lastErr = os.clock(); warn("[Halloween] lỗi vòng farm: " .. tostring(err)) end
				task.wait(0.2)
			elseif os.clock() - t0 < 0.005 then
				task.wait() -- vòng không có chỗ nghỉ nào: nhường 1 khung hình, không treo game
			end
		end
	end)

	-- Auto Accept Quest Fishing: khi chưa có nhiệm vụ và không đang đánh, bay tới NPC Angler rồi bấm nói chuyện để nhận nhiệm vụ.
	-- Chưa thử trong game: tên NPC (chứa "angler" / "fishing") và cách nhận theo trí nhớ. Không thấy NPC / không nhận được thì thử lại sau 60 giây.
	task.spawn(function()
		local lastTry, failUntil = 0, 0
		while gui.Parent do
			task.wait(2)
			pcall(function()
				if not (cfg.Fishing or {})["Auto Accept Quest Fishing"] then return end
				if questActive() or os.clock() < failUntil or os.clock() - lastTry < 10 then return end
				if RT.farmNeed or RT.pvpNeed or RT.flyBusy or RT.bossSummoning then return end
				local ch = aliveCharacter()
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				if not hrp then return end
				lastTry = os.clock()
				local npc
				for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
					if folder then
						for _, n in ipairs(folder:GetChildren()) do
							local nm = n.Name:lower()
							if nm:find("angler", 1, true) or nm:find("fishing", 1, true) then npc = n; break end
						end
					end
					if npc then break end
				end
				if not npc then
					failUntil = os.clock() + 60
					if ENV.HalloweenNotify then ENV.HalloweenNotify("Câu cá", "Không thấy NPC Angler ở sea này", 4) end
					return
				end
				local okp, pos = pcall(function() return npc:GetPivot().Position end)
				if not okp or not pos then failUntil = os.clock() + 60 return end
				flyToPos(hrp, pos + Vector3.new(0, 3, 0), 40)
				local cd = npc:FindFirstChildWhichIsA("ClickDetector", true)
				local pp = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
				if cd and type(fireclickdetector) == "function" then pcall(fireclickdetector, cd)
				elseif pp and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pp) end
				task.wait(1.5)
				if questActive() then
					if ENV.HalloweenNotify then ENV.HalloweenNotify("Câu cá", "Đã nhận nhiệm vụ câu cá", 4) end
				else
					failUntil = os.clock() + 60
					if ENV.HalloweenNotify then ENV.HalloweenNotify("Câu cá", "Chưa nhận được nhiệm vụ câu cá, thử lại sau 60 giây", 4) end
				end
			end)
		end
	end)

	-- Auto Collect Berry: bay tới từng bụi berry và nhặt
	RT.berrySkip = {}
	task.spawn(function()
		while gui.Parent do
			local on = (cfg.Farm or {})["Auto Collect Berry"]
			local ch = aliveCharacter()
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if on and hrp then
				local best, bd
				local list = {}
				local ok, tagged = pcall(function() return CollectionService:GetTagged("BerryBush") end)
				if ok then for _, o in ipairs(tagged) do list[#list + 1] = o end end
				local folder = workspace:FindFirstChild("BerryBushes")
				if folder then for _, o in ipairs(folder:GetChildren()) do list[#list + 1] = o end end
				for _, o in ipairs(list) do
					local pt = o:IsA("BasePart") and o or (o:IsA("Model") and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)))
					if pt and pt.Parent and not (RT.berrySkip[pt] and RT.berrySkip[pt] > os.clock()) then
						local d = (pt.Position - hrp.Position).Magnitude
						if not bd or d < bd then best, bd = pt, d end
					end
				end
				if best then
					local t0, speed = os.clock(), math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
					while (cfg.Farm or {})["Auto Collect Berry"] and best.Parent and hrp.Parent and os.clock() - t0 < 20 and (ENV.HalloweenRT.stopStamp or 0) < t0 do
						local delta = best.Position + Vector3.new(0, 3, 0) - hrp.Position
						if delta.Magnitude <= 4 then break end
						local dt = RunService.Heartbeat:Wait()
						hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
						hrp.AssemblyLinearVelocity = Vector3.zero
					end
					if best.Parent then
						hrp.CFrame = best.CFrame
						if type(firetouchinterest) == "function" then
							pcall(firetouchinterest, hrp, best, 0); pcall(firetouchinterest, hrp, best, 1)
						end
						if type(fireproximityprompt) == "function" then
							for _, d in ipairs(best.Parent:GetDescendants()) do
								if d:IsA("ProximityPrompt") then pcall(fireproximityprompt, d) end
							end
						end
						task.wait(0.4)
						RT.berrySkip[best] = os.clock() + 30
					end
				else
					task.wait(1)
				end
			else
				task.wait(0.5)
			end
		end
	end)

	-- ===== PvP =====
	;(function()
	-- Allow Attack Players: công tắc tổng, tắt thì không nhắm / không đuổi / không đánh người chơi nào.
	-- Auto Turn On PvP: tự bật PvP khi đang bị tắt.
	-- Auto Kill Player V4: bay tới người chơi gần nhất, bám sát và đánh thường (M1). Đang farm quái thì tạm không chạy.
	-- Use Skill when Kill Player: khi đang bám người chơi thì dùng thêm kỹ năng đã chọn.
	-- % Health Player: máu của MÌNH xuống dưới mức này thì bay lên cao hồi máu, đủ máu mới đánh tiếp.
	-- Auto Aimbot / Auto Aimbot Gun (chỉ khi cầm súng) / Aimbot Skill (chỉ khi đang giữ phím Z X C V F):
	--   xoay camera nhắm người chơi gần nhất trong tầm "Distance Farm Aura". Aim Soru Body: nhắm vào thân thay vì đầu.
	local function pvp() return cfg.PvP or {} end
	local function playerRoot(pl)
		local ch = pl and pl.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		local r = ch and ch:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 and not ch:FindFirstChildOfClass("ForceField") then return r, h end
	end
	local function pickPlayer(hrp, maxDist)
		local best, bd
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= player then
				local r = playerRoot(pl)
				if r then
					local d = (r.Position - hrp.Position).Magnitude
					if d <= maxDist and (not bd or d < bd) then best, bd = pl, d end
				end
			end
		end
		return best
	end

	-- Tự bật PvP
	task.spawn(function()
		while gui.Parent do
			if pvp()["Auto Turn On PvP"] then
				local main = playerGui:FindFirstChild("Main")
				local off = main and main:FindFirstChild("PvpDisabled")
				if off and off.Visible then
					local r = commF()
					if r then pcall(function() r:InvokeServer("EnablePvp") end) end
				end
				task.wait(3)
			else
				task.wait(1)
			end
		end
	end)

	-- Bay tới và đánh người chơi
	local pvpTarget
	task.spawn(function()
		while gui.Parent do
			local p = pvp()
			local ch = aliveCharacter()
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if not (p["Allow Attack Players"] and p["Auto Kill Player V4"] and hrp) or activeMode() then
				pvpTarget, RT.pvpTarget, RT.pvpEngaged, RT.pvpNeed = nil, nil, false, false
				task.wait(0.3)
			elseif healStep(hrp, math.clamp(tonumber(p["% Health Player"]) or 40, 5, 90)) then
				RT.pvpEngaged, RT.pvpNeed = false, false
				task.wait(0.2)
			else
				if not playerRoot(pvpTarget) then pvpTarget = pickPlayer(hrp, 5000) end
				RT.pvpTarget = pvpTarget
				local tr = playerRoot(pvpTarget)
				if not tr then
					RT.pvpEngaged, RT.pvpNeed = false, false
					task.wait(0.5)
				else
					RT.pvpNeed = true
					local dt = RunService.Heartbeat:Wait()
					local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
					local goal = (tr.CFrame * CFrame.new(0, 1, 4)).Position -- đứng sau lưng mục tiêu
					local delta = goal - hrp.Position
					local dist = delta.Magnitude
					local pos = dist <= 2 and goal or (hrp.Position + delta.Unit * math.min(dist, speed * math.min(dt, 0.1)))
					hrp.CFrame = uprightCF(hrp, pos, tr.Position)
					hrp.AssemblyLinearVelocity = Vector3.zero
					RT.pvpEngaged = dist < 12
				end
			end
		end
	end)

	-- Aimbot (xoay camera)
	track(RunService.RenderStepped:Connect(function()
		local p = pvp()
		if not p["Allow Attack Players"] then return end
		if not (p["Auto Aimbot"] or p["Auto Aimbot Gun"] or p["Aimbot Skill"]) then return end
		local ch = aliveCharacter()
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local tool = ch:FindFirstChildOfClass("Tool")
		local active = p["Auto Aimbot"] or (p["Auto Aimbot Gun"] and tool and tool.ToolTip == "Gun")
		if not active and p["Aimbot Skill"] then
			for _, k in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }) do
				if UIS:IsKeyDown(k) then active = true break end
			end
		end
		if not active then return end
		local range = math.clamp(tonumber((cfg["Setting Farm"] or {})["Distance Farm Aura"]) or 300, 50, 5000)
		local pl = (RT.pvpTarget and playerRoot(RT.pvpTarget) and RT.pvpTarget) or pickPlayer(hrp, range)
		local r = pl and playerRoot(pl)
		if not r then return end
		local part = (not p["Aim Soru Body"] and pl.Character:FindFirstChild("Head")) or r
		local cam = workspace.CurrentCamera
		if cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position) end
	end))
	end)()
end

-- ===== Đánh không hoạt ảnh (Setting Farm > Attack without animation) — viết lại =====
-- Khi đang bám quái để đánh (RT.farmNeed) và công tắc bật: dừng MỌI hoạt ảnh của nhân vật ngay lập tức.
--  1) AnimationPlayed: dừng hoạt ảnh ngay khi vừa phát.
--  2) Mỗi khung hình (RenderStepped + Heartbeat): dừng lại các hoạt ảnh còn sót / phát lại, nên hoạt ảnh đánh, cầm vũ khí, chạy, nhảy đều không hiện.
--  3) Tự gắn lại khi nhân vật hồi sinh hoặc Animator bị tạo mới. Tắt công tắc / hết quái thì hoạt ảnh trở lại bình thường.
do
	local conn, hooked
	local function enabled()
		local RT = ENV.HalloweenRT
		return (cfg["Setting Farm"] or {})["Attack without animation"] == true and RT ~= nil and RT.farmNeed == true
	end
	local function animatorOf(ch)
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return nil end
		return hum:FindFirstChildOfClass("Animator")
	end
	local function hook(an)
		if hooked == an then return end
		if conn then conn:Disconnect() end
		hooked = an
		conn = an.AnimationPlayed:Connect(function(track)
			if enabled() then pcall(function() track:Stop(0) end) end
		end)
	end
	local function step()
		if not enabled() then return end
		local an = animatorOf(player.Character)
		if not an then return end
		hook(an)
		for _, t in ipairs(an:GetPlayingAnimationTracks()) do
			pcall(function() t:Stop(0) end)
		end
	end
	RunService.RenderStepped:Connect(step)
	RunService.Heartbeat:Connect(step)
end

-- ===== Sea Event: chọn cấp biển 1-6, chọn thuyền, mua thuyền, lái ra biển =====
do
	local function commF() return getRemote("CommF_") or getRemote("CommonF") end
	local BOAT_ID = {
		["Dinghy"] = "Dinghy", ["Sloop"] = "Sloop", ["Beast Hunter"] = "Beast Hunter", ["Guardian"] = "Guardian",
		["Pirate Brigade"] = "PirateBrigade", ["Pirate Grand Brigade"] = "PirateGrandBrigade",
		["Marine Brigade"] = "MarineBrigade", ["Marine Grand Brigade"] = "MarineGrandBrigade",
	}
	local function myBoat()
		local boats = workspace:FindFirstChild("Boats")
		if not boats then return end
		for _, b in ipairs(boats:GetChildren()) do
			local owner = b:FindFirstChild("Owner")
			if owner and (owner.Value == player or owner.Value == player.Name) then return b end
		end
	end
	local function seatOf(boat)
		return boat and (boat:FindFirstChildWhichIsA("VehicleSeat", true) or boat:FindFirstChildWhichIsA("Seat", true))
	end
	local lastBuy, origin, buyIdx = 0, nil, 0
	local BOAT_CAND = { ["Beast Hunter"] = { "BeastHunter", "Beast Hunter" } } -- thử lần lượt 2 cách gọi tên, cái nào ra thuyền thì dùng
	task.spawn(function()
		while gui.Parent do
			local se, bt = cfg.SeaEvent or {}, cfg.Boat or {}
			local auto = se["Auto Sea Event"]
			local want = (auto or se["Auto Buy Selected Boat"] or se["Auto Enter Sea Event"]) and not se["Auto Sea Event With Friend"] -- cùng bạn: không mua / không lái thuyền riêng
			if want and ENV.HalloweenRT.seaFighting then
				task.wait(0.3) -- đang bay lên đánh Sea Beast / tàu: không lái, không kéo nhân vật về ghế
			elseif want then
				local boat = myBoat()
				if not boat and (auto or se["Auto Buy Selected Boat"]) and os.clock() - lastBuy > 6 then
					lastBuy = os.clock()
					local r = commF()
					local cands = BOAT_CAND[se["Select Boat"]] or { BOAT_ID[se["Select Boat"]] or se["Select Boat"] }
					buyIdx = buyIdx % #cands + 1
					if r then pcall(function() r:InvokeServer("BuyBoat", cands[buyIdx]) end) end
				end
				if boat and (auto or se["Auto Enter Sea Event"]) then
					local ch = aliveCharacter()
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					local seat, root = seatOf(boat), boat.PrimaryPart or seatOf(boat)
					if hrp and seat and root then
						local hum = ch:FindFirstChildOfClass("Humanoid")
						if hum and hum.SeatPart ~= seat then hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0) end
						origin = origin or root.Position
						local level = tonumber(se["Select Zone"]) or 1
						local target = level * (tonumber(se["Sea Level Distance"]) or 2000)
						local RTs = ENV.HalloweenRT
						local untilEvent = se["Tween Until Have Sea Event"] and RTs.seaEventPresent and not RTs.seaEventPresent()
						if (root.Position - origin).Magnitude < target or untilEvent then
							local speed = math.clamp(tonumber(bt["Speed Boat Auto Drive"]) or 300, 50, 600)
							local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
							local dt = RunService.Heartbeat:Wait()
							pcall(function()
								boat:PivotTo(boat:GetPivot() + look.Unit * speed * math.min(dt, 0.1))
							end)
						else
							origin = nil -- tới nơi, chờ sự kiện xuất hiện
							task.wait(1)
						end
					else
						task.wait(0.5)
					end
				else
					task.wait(0.5)
				end
			else
				origin = nil
				task.wait(0.5)
			end
		end
	end)
end

-- ===== Bổ sung tính năng: màn hình (White/Black/Full Bright), Stats, Fruit, Boss, Elite Hunter, Hop khi hết quái, qua sea =====
-- Remote và tên vật phẩm theo trí nhớ về Blox Fruits (chưa chạy thử trong game): sai tên thì server bỏ qua, sửa ngay ở đây.
do
	local Lighting = game:GetService("Lighting")
	local GuiService = game:GetService("GuiService")
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local RT = ENV.HalloweenRT
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function level()
		local d = player:FindFirstChild("Data")
		local l = d and d:FindFirstChild("Level")
		return l and tonumber(l.Value) or 1
	end
	local function notify(t, m) if ENV.HalloweenNotify then ENV.HalloweenNotify(t, m, 5) end end
	local function sec(name) return cfg[name] or {} end

	-- ---------- Hop server (dùng chung) ----------
	local lastHop = 0
	local function hopServer()
		-- "Time Hop Server" = số giây tối thiểu giữa 2 lần đổi server (tối thiểu 25 giây để không bị chặn vì đổi liên tục)
		local gap = math.max(25, tonumber((cfg.Hop or {})["Time Hop Server"]) or 25)
		if os.clock() - lastHop < gap then return end
		lastHop = os.clock()
		local hp = cfg.Hop or {}
		local jid = (tostring(hp["Job Id"] or ""):gsub("%s", ""))
		if jid ~= "" and jid ~= game.JobId then -- đã nhập Job Id: luôn vào đúng server đó
			pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, jid, player) end)
			return
		end
		if hp["Random Hop No Web"] then -- không gọi web: để Roblox tự chọn server
			pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			return
		end
		task.spawn(function()
			local ids = {}
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
			local ok, body = pcall(function() return game:HttpGet(url) end)
			if ok and type(body) == "string" then
				local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
				if ok2 and type(data) == "table" and type(data.data) == "table" then
					for _, sv in ipairs(data.data) do
						if sv.id ~= game.JobId and (sv.playing or 0) < (sv.maxPlayers or 12) - 1 then ids[#ids + 1] = sv.id end
					end
				end
			end
			if #ids > 0 then
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, ids[math.random(#ids)], player) end)
			else
				pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			end
		end)
	end
	RT.hopServer = hopServer

	-- Bay thẳng tới vị trí (xuyên vật cản), dừng khi stopFn() trả true
	local function flyTo(pos, speed, stopFn, timeout)
		local t0 = os.clock()
		while os.clock() - t0 < (timeout or 25) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
			local _, hrp = alive()
			if not hrp or (stopFn and stopFn()) then return false end
			local delta = pos - hrp.Position
			if delta.Magnitude <= 4 then return true end
			local dt = RunService.Heartbeat:Wait()
			hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		return false
	end
	local function flySpeed() return math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200) end

	-- ---------- Setting: White / Black screen, Full Bright, tự vào lại khi bị ngắt kết nối ----------
	local overlay
	local function setOverlay(color)
		if not color then
			if overlay then overlay:Destroy(); overlay = nil; pcall(function() RunService:Set3dRenderingEnabled(true) end) end
			return
		end
		if not overlay then
			overlay = Instance.new("ScreenGui")
			overlay.Name = "HalloweenScreen"; overlay.IgnoreGuiInset = true; overlay.DisplayOrder = -1000; overlay.ResetOnSpawn = false
			local f = Instance.new("Frame")
			f.Name = "F"; f.Size = UDim2.fromScale(1, 1); f.BorderSizePixel = 0; f.Parent = overlay
			overlay.Parent = gui.Parent
		end
		overlay.F.BackgroundColor3 = color
		pcall(function() RunService:Set3dRenderingEnabled(false) end)
	end
	local lightOrig
	local function setFullBright(on)
		if on then
			if not lightOrig then
				lightOrig = { Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient }
			end
			Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = 2, 14, 1e5, false
			Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		elseif lightOrig then
			Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient = table.unpack(lightOrig)
			lightOrig = nil
		end
	end
	track(GuiService.ErrorMessageChanged:Connect(function()
		if sec("Setting")["Auto rejoin Disconnect"] then
			task.wait(2)
			pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
		end
	end))
	-- ---------- Ẩn mưa (Setting > Hide Rain): tắt hiệu ứng hạt / âm thanh có tên "rain", khôi phục khi tắt công tắc ----------
	do
		local saved, conns, on = {}, {}, false
		local function isRain(d)
			local n = d.Name:lower()
			return n:find("rain", 1, true) ~= nil or n:find("drizzle", 1, true) ~= nil
		end
		local function hide(d)
			if not isRain(d) then return end
			if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
				if saved[d] == nil then saved[d] = d.Enabled end
				pcall(function() d.Enabled = false end)
			elseif d:IsA("Sound") then
				if saved[d] == nil then saved[d] = d.Volume end
				pcall(function() d.Volume = 0 end)
			end
		end
		local function start()
			on = true
			for _, root in ipairs({ workspace, game:GetService("Lighting") }) do
				conns[#conns + 1] = root.DescendantAdded:Connect(function(d) if on then hide(d) end end)
			end
			task.spawn(function()
				local n = 0
				for _, root in ipairs({ workspace, game:GetService("Lighting") }) do
					for _, d in ipairs(root:GetDescendants()) do
						if not on then return end
						hide(d)
						n = n + 1
						if n % 400 == 0 then task.wait() end
					end
				end
			end)
		end
		local function stop()
			on = false
			for _, c in ipairs(conns) do c:Disconnect() end
			table.clear(conns)
			for d, v in pairs(saved) do
				if d.Parent then pcall(function() if d:IsA("Sound") then d.Volume = v else d.Enabled = v end end) end
			end
			table.clear(saved)
		end
		task.spawn(function()
			while gui.Parent do
				local ss = sec("Setting")
				local want = ss["Hide Rain"] == true or ss["Fix Lag"] == true or ss["No Fog"] == true -- Giảm lag / No Fog cũng ẩn mưa
				if want and not on then pcall(start) elseif not want and on then pcall(stop) end
				task.wait(1)
			end
			pcall(stop)
		end)
	end
	-- ---------- Chống AFK (Setting > Anti AFK) ----------
	do
		local VirtualUser = game:GetService("VirtualUser")
		track(player.Idled:Connect(function()
			if sec("Setting")["Anti AFK"] == false then return end
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end))
	end
	-- Không sương mù: đẩy Fog ra xa + Atmosphere về 0; tắt công tắc thì trả lại giá trị cũ
	local fogOrig
	local function setNoFog(on)
		if on then
			if not fogOrig then
				fogOrig = { Lighting.FogStart, Lighting.FogEnd, {} }
				for _, a in ipairs(Lighting:GetChildren()) do
					if a:IsA("Atmosphere") then fogOrig[3][a] = { a.Density, a.Haze } end
				end
			end
			Lighting.FogStart, Lighting.FogEnd = 1e9, 1e9 -- gán lại mỗi 0.5s vì game tự đổi sương theo vùng / sea
			for _, a in ipairs(Lighting:GetChildren()) do
				if a:IsA("Atmosphere") then
					if not fogOrig[3][a] then fogOrig[3][a] = { a.Density, a.Haze } end
					a.Density, a.Haze = 0, 0
				end
			end
		elseif fogOrig then
			Lighting.FogStart, Lighting.FogEnd = fogOrig[1], fogOrig[2]
			for a, v in pairs(fogOrig[3]) do
				if a.Parent then a.Density, a.Haze = v[1], v[2] end
			end
			fogOrig = nil
		end
	end
	task.spawn(function()
		while gui.Parent do
			local s = sec("Setting")
			if s["White Screen"] then setOverlay(Color3.new(1, 1, 1))
			elseif s["Black Screen"] then setOverlay(Color3.new(0, 0, 0))
			else setOverlay(nil) end
			setFullBright(s["Full Bright"] == true)
			pcall(setNoFog, s["No Fog"] == true)
			task.wait(0.5)
		end
		setOverlay(nil); setFullBright(false); pcall(setNoFog, false)
	end)

	-- ---------- Stats: tự cộng điểm ----------
	local STAT_NAME = { Melee = "Melee", Defense = "Defense", Sword = "Sword", Gun = "Gun", Fruit = "Demon Fruit" }
	task.spawn(function()
		while gui.Parent do
			local st = sec("Stats")
			if st["Auto Stats"] then
				local d = player:FindFirstChild("Data")
				local pts = d and d:FindFirstChild("Points")
				local r = remote()
				local points = pts and tonumber(pts.Value) or 0
				if r and points > 0 then
					local chosen = {}
					for k, game_name in pairs(STAT_NAME) do
						if st["Stat " .. k] then chosen[#chosen + 1] = game_name end
					end
					if #chosen == 0 and type(st["Select Stats"]) == "table" then
						for k, v in pairs(st["Select Stats"]) do
							if v then chosen[#chosen + 1] = STAT_NAME[k] or k end
						end
					end
					if #chosen > 0 then
						local each = math.max(1, math.floor(points / #chosen))
						for _, n in ipairs(chosen) do
							pcall(function() r:InvokeServer("AddPoint", n, each) end)
						end
					end
				end
			end
			task.wait(2)
		end
	end)

	-- ---------- Fruit ----------
	local fruitTries = setmetatable({}, { __mode = "k" }) -- [part] = { n = số lần thử, skipUntil = thời điểm thử lại }
	local function findFruit(hrp, natural)
		local best, bd
		for _, o in ipairs(workspace:GetChildren()) do
			if (o:IsA("Tool") or (o:IsA("Model") and not o:FindFirstChildOfClass("Humanoid"))) and o.Name:find("Fruit") then
				local part = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true)
				local tr = part and fruitTries[part]
				if part and not (tr and tr.skipUntil and os.clock() < tr.skipUntil) then
					local skip = false
					if natural then -- trái rơi tự nhiên: bỏ trái đang nằm sát người chơi khác (trái người chơi thả)
						for _, pl in ipairs(Players:GetPlayers()) do
							local c = pl ~= player and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
							if c and (c.Position - part.Position).Magnitude < 40 then skip = true end
						end
					end
					if not skip then
						local dd = (part.Position - hrp.Position).Magnitude
						local maxd = tonumber(sec("Fruit")["Fruit Max Distance"]) or 0
						if (not bd or dd < bd) and (maxd <= 0 or dd <= maxd) then best, bd = part, dd end
					end
				end
			end
		end
		return best
	end
	local noFruitSince
	task.spawn(function()
		while gui.Parent do
			local fr = sec("Fruit")
			local want = fr["Teleport To Fruit"] or fr["Instant Collect Fruit (RISK)"] or fr["Auto Find Fruit"] or fr["Teleport To Fruit [ Hop Server ]"]
			local _, hrp = alive()
			if want and hrp then
				local part = findFruit(hrp, fr["Teleport To Fruit Natural Only"])
				if part then
					noFruitSince = nil
					local function stop()
						local f = sec("Fruit")
						return not part.Parent or not (f["Teleport To Fruit"] or f["Instant Collect Fruit (RISK)"] or f["Auto Find Fruit"] or f["Teleport To Fruit [ Hop Server ]"])
					end
					-- thử nhặt 1 trái quá 4 lần mà vẫn còn đó (đầy kho / không nhặt được): bỏ qua 60 giây, không kẹt mãi ở 1 trái
					local tr = fruitTries[part] or { n = 0 }
					tr.n = tr.n + 1
					if tr.n > 4 then tr.n, tr.skipUntil = 0, os.clock() + 60 end
					fruitTries[part] = tr
					if fr["Instant Collect Fruit (RISK)"] then
						hrp.CFrame = part.CFrame
					else
						RT.flyBusy = true
						pcall(flyTo, part.Position + Vector3.new(0, 3, 0), flySpeed(), stop, 40)
						RT.flyBusy = false
						if part.Parent then
							local _, h2 = alive()
							if h2 then h2.CFrame = part.CFrame end
						end
					end
					if part.Parent and type(firetouchinterest) == "function" then
						local _, h3 = alive()
						if h3 then pcall(firetouchinterest, h3, part, 0); pcall(firetouchinterest, h3, part, 1) end
					end
					task.wait(0.5)
				else
					noFruitSince = noFruitSince or os.clock()
					if (fr["Auto Find Fruit"] or fr["Teleport To Fruit [ Hop Server ]"]) and os.clock() - noFruitSince > 10 then
						noFruitSince = nil
						hopServer()
					end
				end
			else
				noFruitSince = nil
			end
			task.wait(0.5)
		end
	end)
	-- Cất trái vào kho / mua trái ngẫu nhiên
	local storeTried = {}
	local lastRandom = 0
	task.spawn(function()
		while gui.Parent do
			local fr = sec("Fruit")
			local r = remote()
			if r and fr["Auto Store Fruit"] and not sec("Fruit")["Auto Unstore Fruit"] then -- bật Unstore thì không Store (tránh cất rồi lại lấy ra liên tục)
				local ch = player.Character
				local bp = player:FindFirstChildOfClass("Backpack")
				for _, holder in ipairs({ bp, ch }) do
					if holder then
						for _, t in ipairs(holder:GetChildren()) do
							if t:IsA("Tool") and t.Name:find("Fruit") and os.clock() - (storeTried[t] or -99) > 30 then
								storeTried[t] = os.clock()
								local orig = t:GetAttribute("OriginalName") or t.Name
								local okS = pcall(function() return r:InvokeServer("StoreFruit", orig, t) end)
								if okS and RT.webhook then RT.webhook("Store Fruit", orig) end
							end
						end
					end
				end
			end
			local dataF = player:FindFirstChild("Data")
			local beliV = dataF and dataF:FindFirstChild("Beli")
			local enoughBeli = not (beliV and tonumber(beliV.Value) and tonumber(beliV.Value) < 25000) -- BẢN 20: không đủ Beli thì không quay
			if r and enoughBeli and fr["Random Devil Fruit"] and os.clock() - lastRandom > 20 then
				lastRandom = os.clock()
				local okR, res = pcall(function() return r:InvokeServer("Cousin", "Buy") end)
				if okR and RT.webhook then RT.webhook("Random Fruit", tostring(res)) end
			end
			task.wait(2)
		end
	end)

	-- ---------- Boss: Kill Boss / Kill All Boss / Elite Hunter (dùng chung engine farm: RT.bossMode) ----------
	local BOSSES = {
		"Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral",
		"Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert", "Greybeard", "Diamond", "Jeremy", "Fajita",
		"Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper",
		"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma",
		"Dough King", "Cake Prince", "rip_indra", "Soul Reaper", "Deandre", "Diablo", "Urban", "Tyrant of the Skies",
	}
	local ELITE = { "Deandre", "Diablo", "Urban" }
	local function presentBoss(list)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") then
				for _, n in ipairs(list) do
					if bossNameIs(mb.Name, n) then return mb.Name end
				end
			end
		end
	end
	RT.bossMode = function()
		local b = sec("Boss")
		if b["Auto Elite Hunter"] then
			local n = presentBoss(ELITE)
			if n then return { mobs = { n } } end
		end
		if b["Kill All Boss"] or b["Kill Boss"] then
			local n = presentBoss(BOSSES)
			if n then return { mobs = { n } } end
		end
	end
	-- Elite Hunter (chỉ Sea 3): chưa có nhiệm vụ thì bay tới NPC rồi xin nhiệm vụ; có nhiệm vụ rồi thì bay tới chỗ Elite
	-- (Deandre / Diablo / Urban) cho tới khi nó tải ra workspace.Enemies, sau đó RT.bossMode lo đánh.
	-- LỖI ĐÃ SỬA: Elite mới sinh nằm trong ReplicatedStorage cho tới khi người chơi lại gần; trước đây chỉ tìm trong workspace.Enemies
	-- nên nhân vật đứng chờ mãi, không bay tới và không đánh Elite.
	local lastEliteMsg
	local RepStorage = game:GetService("ReplicatedStorage")
	local function eliteAnywhere() -- Elite đang có trong server (kể cả chưa tải ra gần): tên + model
		for _, n in ipairs(ELITE) do
			local m = RepStorage:FindFirstChild(n)
			if m then return n, m end
		end
	end
	local function eliteQuestShown()
		local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
		local qf = main and main:FindFirstChild("Quest")
		if qf and qf.Visible then
			for _, d in ipairs(qf:GetDescendants()) do
				if d:IsA("TextLabel") then
					for _, n in ipairs(ELITE) do if d.Text:find(n, 1, true) then return true end end
				end
			end
		end
		return false
	end
	-- Bảng nhiệm vụ ẩn tạm (điện thoại): coi như còn nhiệm vụ thêm 90 giây sau lần thấy cuối nếu Elite vẫn còn trong server
	local eliteSeenAt = -1e9
	local function eliteActive()
		if eliteQuestShown() then eliteSeenAt = os.clock() return true end
		return os.clock() - eliteSeenAt < 90 and (presentBoss(ELITE) ~= nil or eliteAnywhere() ~= nil)
	end
	task.spawn(function()
		while gui.Parent do
			pcall(function()
				if not sec("Boss")["Auto Elite Hunter"] or ENV.HalloweenPid() ~= 7449423635 or presentBoss(ELITE) or RT.flyBusy then return end
				local _, hrp = alive()
				if eliteActive() then
					local ename, emodel = eliteAnywhere()
					local root = emodel and (emodel:FindFirstChild("HumanoidRootPart") or emodel.PrimaryPart)
					if root and hrp then
						RT.flyBusy = true
						pcall(flyTo, root.Position + Vector3.new(0, 30, 0), flySpeed(), function()
							return not sec("Boss")["Auto Elite Hunter"] or presentBoss(ELITE) ~= nil
						end, 60)
						RT.flyBusy = false
						if lastEliteMsg ~= "fly:" .. ename then
							lastEliteMsg = "fly:" .. ename
							notify("Elite Hunter", (isVI() and "Đang bay tới " or "Flying to ") .. ename)
						end
					end
					return -- có nhiệm vụ: bay tới Elite, hoặc chờ Elite xuất hiện
				end
				local npcs = workspace:FindFirstChild("NPCs")
				local npc = npcs and npcs:FindFirstChild("Elite Hunter")
				if npc and hrp then
					local okp, pv = pcall(function() return npc:GetPivot().Position end)
					if okp and (pv - hrp.Position).Magnitude > 40 then
						RT.flyBusy = true
						pcall(flyTo, pv + Vector3.new(0, 4, 0), flySpeed(), function() return not sec("Boss")["Auto Elite Hunter"] end, 60)
						RT.flyBusy = false
					end
				end
				local r = remote()
				if r then
					local ok2, res = pcall(function() return r:InvokeServer("EliteHunter") end)
					if ok2 and res ~= nil and tostring(res) ~= lastEliteMsg then
						lastEliteMsg = tostring(res)
						notify("Elite Hunter", lastEliteMsg)
					end
				end
			end)
			task.wait(8)
		end
	end)

	-- ---------- Farm: đổi server khi không có quái ----------
	task.spawn(function()
		while gui.Parent do
			if sec("Farm")["Hop Server When No Mob"] and RT.noSpawnAt and os.clock() - RT.noSpawnAt > 12 then
				RT.noSpawnAt = nil
				notify("Farm", "Hết quái, đang đổi server...")
				hopServer()
			end
			task.wait(2)
		end
	end)
end

-- ===== Bổ sung đợt 2: Melee, Sword (kiếm huyền thoại), Items (Bone), Race, Kitsune / Mirage / Tiền sử, Hop tìm boss, Webhook =====
-- Remote theo trí nhớ về Blox Fruits (chưa chạy thử trong game). Server từ chối (thiếu Beli, chưa đủ điều kiện) thì không có gì xảy ra.
do
	local HttpService = game:GetService("HttpService")
	local VIM = game:GetService("VirtualInputManager")
	local RT = ENV.HalloweenRT
	local startedAt = os.clock()
	local function sec(name) return cfg[name] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function inv(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				pcall(fn)
				task.wait(interval)
			end
		end)
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp end
	end
	local function notify(t, m) if ENV.HalloweenNotify then ENV.HalloweenNotify(t, m, 5) end end

	-- ---------- Melee: tự mua võ khi bật (server tự từ chối nếu chưa đủ điều kiện / Beli) ----------
	local MELEE = {
		["Auto Death Step"] = "BuyDeathStep", ["Auto Dragon Talon"] = "BuyDragonTalon", ["Auto Electric Claw"] = "BuyElectricClaw",
		["Auto Godhuman"] = "BuyGodhuman", ["Auto Superhuman"] = "BuySuperhuman", ["Auto Sharkman Karate"] = "BuySharkmanKarate",
	}
	every(10, function()
		for flag, rem in pairs(MELEE) do
			if sec("Melee")[flag] then
				-- dùng chung đường mua của tab Cửa hàng: báo số Beli / ƒ cần có, nhiệm vụ của võ và kết quả (không báo lặp)
				if ENV.HalloweenShopSend then
					local okc, ok, bought, owned = pcall(ENV.HalloweenShopSend, { rem }, nil, true)
					if okc and ok and (bought or owned) and ENV.HalloweenEquipMelee then task.spawn(ENV.HalloweenEquipMelee, rem) end
				else inv(rem) end
			end
		end
	end)

	-- ---------- Sword: mua kiếm huyền thoại ở NPC (3 kiểu xoay vòng theo server) ----------
	every(15, function()
		if sec("Sword")["Auto Buy Legendary Sword"] then
			for i = 1, 3 do inv("LegendarySwordDealer", tostring(i)) end
		end
	end)

	-- ---------- Items: quay Bone ngẫu nhiên ----------
	every(3, function()
		if sec("Items")["Auto Random Bone"] or sec("Items")["Auto Trade Bone"] then
			-- BẢN 20: chỉ quay khi đủ 50 xương (mỗi lần quay tốn 50), không spam server khi thiếu
			local rr = remote()
			local okB, bones = false, nil
			if rr then okB, bones = pcall(function() return rr:InvokeServer("Bones", "Check") end) end
			if okB and tonumber(bones) and tonumber(bones) < 50 then return end
			inv("Bones", "Buy", 1, 1)
		end
	end)

	-- ---------- Race: lấy Cyborg / Ghoul, tự bật V3 (T) / V4 (Y) khi đầy năng lượng ----------
	every(15, function()
		local rc = sec("Race")
		if rc["Auto Get Cyborg"] then inv("CyborgTrainer", "Buy") end
		if rc["Auto Get Ghoul"] then inv("Ectoplasm", "Change", 4) end
	end)
	local function pressKey(name)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc then return end
		pcall(function()
			VIM:SendKeyEvent(true, kc, false, game)
			task.wait(0.1)
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
	-- BẢN 29: bật V3 (T) / V4 (Y) tách riêng: đủ năng lượng thì thử V4 trước, không được (chưa có V4 / không bật) thì bật V3; thêm gọi remote ActivateAbility cho V3
	do
	local UIS = game:GetService("UserInputService")
	local function typing() return UIS:GetFocusedTextBox() ~= nil end
	local function fireAbility()
		pcall(function()
			local rs = game:GetService("ReplicatedStorage")
			local rem = rs:FindFirstChild("Remotes") and rs.Remotes:FindFirstChild("CommE")
			if rem then rem:FireServer("ActivateAbility") end
		end)
	end
	-- Điện thoại: bấm NÚT có sẵn trên màn hình game (không gửi phím). Tìm nút theo tên / chữ (v3, v4, hoặc chữ T / Y); không thấy nút thì dùng phím như cũ
	-- và ghi danh sách nút đang hiện ra file Halloween_RaceButtonDump.txt (tối đa 2 lần) để chỉnh lại cho đúng tên thật.
	local GuiService = game:GetService("GuiService")
	local function btnVisible(b)
		local o = b
		while o and o:IsA("GuiObject") do
			if not o.Visible then return false end
			o = o.Parent
		end
		local sg = b:FindFirstAncestorOfClass("ScreenGui")
		return sg == nil or sg.Enabled
	end
	local function labelText(b)
		local t = b:IsA("TextButton") and b.Text or ""
		if t == "" then
			for _, d in ipairs(b:GetDescendants()) do
				if d:IsA("TextLabel") and d.Text ~= "" then t = d.Text break end
		end
		end
		return t:lower():gsub("%s+", "")
	end
	local raceBtn, dumps = {}, 0
	local function dumpButtons(force)
		if true then return end -- v10: không dò nút / không báo / không sao chép clipboard nữa (không thấy nút thì dùng phím T/Y + remote)
		if dumps >= 2 and not force then return end
		dumps = dumps + 1
		pcall(function()
			local lines, n = { "Race buttons dump " .. os.date("%H:%M:%S") }, 0
			for _, d in ipairs(playerGui:GetDescendants()) do
				if n >= 120 then break end
				local nmL = d.Name:lower()
				local named = d:IsA("GuiObject") and not d:IsA("GuiButton") and (nmL:find("race", 1, true) or nmL:find("ability", 1, true) or nmL:find("transform", 1, true) or nmL:find("awaken", 1, true) or nmL:find("v3", 1, true) or nmL:find("v4", 1, true))
				if (d:IsA("GuiButton") or named) and btnVisible(d) then
					n = n + 1
					local img = d:IsA("ImageButton") and (" image=" .. tostring(d.Image)) or ""
					lines[#lines + 1] = d.ClassName .. " " .. d:GetFullName() .. " text=" .. tostring(labelText(d)) .. img .. " pos=" .. tostring(d.AbsolutePosition) .. " size=" .. tostring(d.AbsoluteSize)
				end
			end
			pcall(function()
				lines[#lines + 1] = "-- ContextActionService bound actions:"
				for name, d in pairs(game:GetService("ContextActionService"):GetAllBoundActionInfo()) do
					local ks = {}
					for _, it in ipairs(type(d) == "table" and d.inputTypes or {}) do ks[#ks + 1] = tostring(it) end
					lines[#lines + 1] = "  " .. tostring(name) .. " keys=" .. table.concat(ks, ",")
				end
			end)
			local txt = table.concat(lines, "\n")
			print(txt)
			if type(writefile) == "function" then pcall(writefile, "Halloween_RaceButtonDump.txt", txt) end
			if type(setclipboard) == "function" then pcall(setclipboard, txt) end
			if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, "Race", "Không thấy nút V3/V4 trong game. Đã sao chép " .. n .. " nút vào clipboard (và file Halloween_RaceButtonDump.txt) - dán gửi lại để chỉnh", 8) end
		end)
	end
	-- Nút trên điện thoại do ContextActionService tạo: tìm theo PHÍM đã gán (V3 = T, V4 = Y) nên không cần biết tên / hình nút
	local CAS = game:GetService("ContextActionService")
	local function casButton(keyCode, patterns)
		local ok, info = pcall(function() return CAS:GetAllBoundActionInfo() end)
		if not ok or type(info) ~= "table" then return nil end
		for name, d in pairs(info) do
			local hit = false
			for _, it in ipairs(type(d) == "table" and d.inputTypes or {}) do if it == keyCode then hit = true break end end
			if not hit then
				local nl = tostring(name):lower()
				for _, pt in ipairs(patterns) do if nl:find(pt, 1, true) then hit = true break end end
			end
			if hit then
				local okb, btn = pcall(function() return CAS:GetButton(name) end)
				if okb and btn and btn:IsA("GuiButton") and btnVisible(btn) then return btn end
			end
		end
	end
	local function findRaceButton(which)
		local c = raceBtn[which]
		if c and c.Parent and btnVisible(c) then return c end
		raceBtn[which] = nil
		local cb = (which == "V3") and casButton(Enum.KeyCode.T, { "v3" }) or casButton(Enum.KeyCode.Y, { "v4", "awaken", "transform" })
		if cb then raceBtn[which] = cb return cb end
		-- V3 = nút hình người gồng 2 tay lên trời; V4 = nút "Thức tỉnh" (không phải phím)
		local syn = (which == "V3") and { "v3" } or { "v4", "awaken", "thứctỉnh", "thuctinh", "transform" }
		local key, hint = syn[1], (which == "V3" and "t" or "y")
		local function hasSyn(str)
			for _, k in ipairs(syn) do if str:find(k, 1, true) then return true end end
			return false
		end
		local best, bestScore = nil, 1
		for _, d in ipairs(playerGui:GetDescendants()) do
			if d:IsA("GuiObject") and (d:IsA("GuiButton") or hasSyn(d.Name:lower())) and btnVisible(d) then
				local nm, tx = d.Name:lower(), labelText(d)
				local sc = 0
				if hasSyn(nm) then sc = sc + 3 end
				if tx == key or hasSyn(tx) then sc = sc + 2 end
				if tx == hint and (nm:find("race", 1, true) or nm:find("ability", 1, true) or nm:find("transform", 1, true) or nm:find("skill", 1, true)) then sc = sc + 2 end
				if sc > bestScore then best, bestScore = d, sc end
			end
		end
		if best then raceBtn[which] = best end
		return best
	end
	local function clickButton(b)
		if type(firesignal) == "function" then
			local ok1 = pcall(firesignal, b.MouseButton1Click)
			local ok2 = pcall(firesignal, b.Activated)
			if ok1 or ok2 then return true end
		end
		local ok = pcall(function()
			local p, sz = b.AbsolutePosition, b.AbsoluteSize
			local sg = b:FindFirstAncestorOfClass("ScreenGui")
			local inset = (sg and sg.IgnoreGuiInset) and Vector2.zero or GuiService:GetGuiInset()
			local x, y = p.X + sz.X / 2 + inset.X, p.Y + sz.Y / 2 + inset.Y
			VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
			task.wait(0.05)
			VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
		end)
		return ok
	end
	-- ghi danh sách nút trên màn hình 1 lần sau khi vào game (để biết tên thật của nút V3 / V4 trên điện thoại)
	task.spawn(function()
		task.wait(20)
		local rc0 = sec("Race")
		if (rc0["Auto Turn On V3"] or rc0["Auto Turn On V4"]) and not (findRaceButton("V3") and findRaceButton("V4")) then dumpButtons(true) end
	end)
	local function pressRace(which, keyName)
		local b = findRaceButton(which)
		if b and clickButton(b) then return true end
		dumpButtons()
		if not typing() then pressKey(keyName) end
		return false
	end
	local function fireV3()
		if pressRace("V3", "T") then return end -- bấm được nút thì thôi; không có nút mới dùng phím + remote như cũ
		fireAbility()
	end
	ENV.HalloweenRaceFns = { pressRace = pressRace, fireV3 = fireV3 } -- Stack Farming dùng lại
	-- BẢN 31: sửa không bật được V3 / V4: kiểm tra mỗi 1 giây, V4 gửi cả phím Y lẫn remote ActivateAbility, chống spam 3 giây, không gõ phím khi đang gõ chat
	local lastRaceTry, raceRetry = 0, 1
	local v4Miss, v4NextTry = 0, 0
	-- đang bật V3 / V4? (RaceTransformed có thể luôn tồn tại dạng BoolValue = false khi chưa bật)
	local function raceOn(ch)
		local rt = ch:FindFirstChild("RaceTransformed")
		if not rt then return false end
		if rt:IsA("BoolValue") then return rt.Value == true end
		return true
	end
	every(1, function()
		local rc = sec("Race")
		if true then return end -- v18: vòng sửa V3/V4 (khối Stack Farming) luôn chạy, vòng cũ nghỉ
		local wantV3, wantV4, forced = rc["Auto Turn On V3"], rc["Auto Turn On V4"], sec("Mirage")["Turn On Race"]
		if not (wantV3 or wantV4 or forced) then return end
		local ch = alive()
		if not ch then return end
		local e = ch:FindFirstChild("RaceEnergy")
		local ev = e and tonumber(e.Value)
		if not ev or ev < 0.98 then raceRetry = 1 return end -- chưa đủ nộ: chờ
		if os.clock() - lastRaceTry < raceRetry then return end
		lastRaceTry = os.clock()
		if forced then
			fireV3(); task.wait(0.6)
			pressRace("V4", "Y")
			return
		end
		if raceOn(ch) then return end -- đang bật rồi
		-- đã bật được = nộ tụt xuống hoặc nhân vật vào trạng thái biến hình
		local function worked()
			local v = tonumber(e.Value)
			return (not e.Parent) or (v and v < 0.9) or raceOn(ch)
		end
		-- mỗi chu kỳ chỉ thử MỘT thứ (không bấm Y rồi T liền nhau). V4 thử không được 2 lần liên tiếp (chưa có V4 / còn hồi chiêu)
		-- thì chuyển sang V3, và 60 giây sau mới thử V4 lại. V4 chỉ nhấn phím Y; remote ActivateAbility chỉ dùng cho V3.
		local useV4 = wantV4 and (not wantV3 or v4Miss < 2 or os.clock() > v4NextTry)
		if useV4 then
			pressRace("V4", "Y")
			task.wait(1.0)
			if worked() then v4Miss = 0; raceRetry = 1 return end
			v4Miss = v4Miss + 1
			if v4Miss >= 2 then v4NextTry = os.clock() + 60 end
		elseif wantV3 then
			fireV3()
			task.wait(1.0)
			if worked() then raceRetry = 1 return end
		end
		raceRetry = 4 -- đủ nộ mà chưa bật được (còn hồi chiêu): 4 giây thử lại, hết hồi là tự bật
	end)
	end

	-- ---------- Tìm đảo / boss theo từng server ----------
	local function flyTo(pos, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		while os.clock() - t0 < (timeout or 40) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
			local _, hrp = alive()
			if not hrp then return false end
			local delta = pos - hrp.Position
			if delta.Magnitude <= 6 then return true end
			local dt = RunService.Heartbeat:Wait()
			hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		return false
	end
	-- ---------- Bay đến chỗ an toàn khi có vật phẩm ----------
	-- Khi trong người có Fist of Darkness / God's Chalice / Sweet Chalice: dừng farm, bay lên cao 400 stud rồi đứng yên (BodyVelocity = 0)
	-- cho tới khi vật phẩm không còn (dùng hết / mất). Tắt công tắc thì thả xuống bình thường.
	local SAFE_ITEMS = { "Fist of Darkness", "God's Chalice", "Sweet Chalice" }
	local safeHold, safeVel
	local function carryingSafeItem()
		for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
			if holder then for _, n in ipairs(SAFE_ITEMS) do if holder:FindFirstChild(n) then return true end end end
		end
		return false
	end
	local function releaseSafe()
		if safeVel then safeVel:Destroy(); safeVel = nil end
		if safeHold then safeHold = false; RT.flyBusy = false end
	end
	every(2, function()
		if not sec("Movement")["Tween Safe if have Items"] or not carryingSafeItem() then releaseSafe() return end
		local _, hrp = alive()
		if not hrp then return end
		if not safeHold then
			safeHold = true
			RT.flyBusy = true -- engine farm đứng yên trong lúc bay
			flyTo(hrp.Position + Vector3.new(0, 400, 0), 25)
		end
		if not (safeVel and safeVel.Parent) then
			safeVel = Instance.new("BodyVelocity")
			safeVel.Velocity = Vector3.zero
			safeVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
			safeVel.Parent = hrp
		end
	end)

	-- ---------- Auto Saber (Sea 1) ----------
	-- Remote theo script công khai (chưa kiểm chứng trong game): CommF_ "ProQuestProgress" + SickMan / GetCup / FillCup / RichSon / PlaceRelic.
	-- Làm các bước: Sick Man (ly nước) -> Rich Man -> đánh Mob Leader -> nhận Relic -> đặt Relic -> đánh Saber Expert.
	-- CHƯA làm: bước nút ở Jungle và đuốc sa mạc (phải xong từ trước), và đứng dưới nhũ băng để đổ đầy ly (FillCup chỉ gọi remote, cần đứng đúng chỗ).
	local function npcPos(name)
		for _, parent in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			local m = parent and parent:FindFirstChild(name)
			if m then
				local ok, pv = pcall(function() return m:GetPivot().Position end)
				if ok then return pv end
			end
		end
	end
	local function hasTool(name)
		local ch, bp = player.Character, player:FindFirstChildOfClass("Backpack")
		return (ch and ch:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
	end
	local function equipByName(name)
		local t = hasTool(name)
		local hum = alive()
		if t and hum then hum:EquipTool(t) end
	end
	local saberBusy = false
	every(3, function()
		RT.saberTarget = nil
		if not sec("Sword")["Auto Saber"] or saberBusy or hasTool("Saber") then return end
		local r = remote()
		if not r then return end
		saberBusy = true
		local function q(...)
			local a = table.pack(...)
			local ok, res = pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
			return ok and res or nil
		end
		pcall(function()
			local en = workspace:FindFirstChild("Enemies")
			if en and en:FindFirstChild("Saber Expert") then RT.saberTarget = "Saber Expert" return end
			local sick = q("ProQuestProgress", "SickMan")
			if sick ~= 0 then
				if not hasTool("Cup") then q("ProQuestProgress", "GetCup") end
				equipByName("Cup")
				local cup = player.Character and player.Character:FindFirstChild("Cup")
				if cup then q("ProQuestProgress", "FillCup", cup) end
				local pos = npcPos("Sick Man")
				if pos then flyTo(pos + Vector3.new(0, 3, 4), 40) end
				q("ProQuestProgress", "SickMan")
				return
			end
			local rich = q("ProQuestProgress", "RichSon")
			if rich == nil then
				local pos = npcPos("Rich Man")
				if pos then flyTo(pos + Vector3.new(0, 3, 4), 40) end
				q("ProQuestProgress", "RichSon") -- nhận nhiệm vụ
			elseif rich == 0 then
				RT.saberTarget = "Mob Leader" -- engine farm tự bay tới và đánh (RT.bossMode ở cuối file)
			elseif rich == 1 then
				q("ProQuestProgress", "RichSon") -- nhận Relic
				equipByName("Relic")
				flyTo(Vector3.new(-1404.9, 30, 3.8), 40) -- chỗ đặt Relic ở Jungle (toạ độ lấy từ script công khai)
				q("ProQuestProgress", "PlaceRelic")
			end
		end)
		saberBusy = false
	end)

	local function findIsland(needles)
		local w = workspace:FindFirstChild("_WorldOrigin")
		local loc = w and w:FindFirstChild("Locations")
		local map = workspace:FindFirstChild("Map")
		for _, parent in ipairs({ loc, map }) do
			if parent then
				for _, c in ipairs(parent:GetChildren()) do
					local n = c.Name:lower()
					for _, nd in ipairs(needles) do
						if n:find(nd, 1, true) then
							if c:IsA("BasePart") then return c.Position end
							local ok, pv = pcall(function() return c:GetPivot().Position end)
							if ok then return pv end
						end
					end
				end
			end
		end
	end
	local function hop() if RT.hopServer then RT.hopServer() end end
	local visited = {}
	local ISLANDS = {
		{ tab = "Kitsune", tp = "Teleport To Kitsune Island", find = { "Hop Server Kitsune Island", "Auto Find Kitsune Island" }, needles = { "kitsune" }, label = "Kitsune" },
		{ tab = "Mirage", tp = "Teleport To Mirage", find = { "Auto Find Mirage" }, needles = { "mirage", "mystic" }, label = "Mirage" },
		{ tab = "Prehistoric", tp = nil, find = { "Auto Find Prehistoric Island" }, needles = { "prehistoric" }, label = "Đảo Tiền Sử" },
	}
	every(3, function()
		for _, isl in ipairs(ISLANDS) do
			local s = sec(isl.tab)
			local wantFind = false
			for _, k in ipairs(isl.find) do if s[k] then wantFind = true end end
			local wantTp = (isl.tp and s[isl.tp]) or wantFind
			if wantTp or wantFind then
				local pos = findIsland(isl.needles)
				if pos then
					if os.clock() - (visited[isl.label] or -999) > 90 then
						visited[isl.label] = os.clock()
						notify("Tìm đảo", isl.label .. " đã xuất hiện, đang bay tới.")
						RT.flyBusy = true -- engine farm đứng yên trong lúc bay tới đảo (tránh 2 luồng giằng nhau)
						pcall(flyTo, pos + Vector3.new(0, isl.tab == "Mirage" and (tonumber(sec("Mirage")["Mirage Fly Height"]) or 80) or 80, 0), 60)
						RT.flyBusy = false
					end
				elseif wantFind and os.clock() - startedAt > 12 then
					notify("Tìm đảo", "Chưa có " .. isl.label .. ", đổi server...")
					hop()
				end
			end
		end
	end)

	-- Hop tìm boss: đổi server tới khi có boss; có mặt thì RT.bossMode lo đánh
	local HOPBOSS = {
		["Hop Find Darkbeard"] = { "Darkbeard" }, ["Hop Find Dough King"] = { "Dough King" }, ["Hop Find Katakuri"] = { "Cake Prince", "Katakuri" },
		["Hop Farm Soul Reaper"] = { "Soul Reaper" }, ["Hop Farm Elite Indra"] = { "rip_indra" },
		["Hop Server Elite Hunter"] = { "Deandre", "Diablo", "Urban" },
		["Hop Server Find Boss"] = { "Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan",
			"Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert", "Greybeard", "Diamond", "Jeremy",
			"Fajita", "Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper",
			"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Cake Prince", "Dough King",
			"rip_indra", "Soul Reaper", "Tyrant of the Skies" },
	}
	local function presentBoss(list)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") then
				for _, n in ipairs(list) do
					if bossNameIs(mb.Name, n) then return mb.Name end
				end
			end
		end
	end
	local prevBoss = RT.bossMode
	RT.bossMode = function()
		local m = prevBoss and prevBoss()
		if m then return m end
		for flag, list in pairs(HOPBOSS) do
			if sec("Hop")[flag] then
				local n = presentBoss(list)
				if n then return { mobs = { n } } end
			end
		end
	end
	-- v21: Đổi server săn Elite: không có Elite (đang ở server, hoặc đã nằm sẵn trong ReplicatedStorage) thì sau 5 giây đổi server mới
	do
		local noEliteSince
		every(1, function()
			if not sec("Hop")["Hop Server Elite Hunter"] then noEliteSince = nil return end
			if ENV.HalloweenPid() ~= 7449423635 then return end -- Elite Hunter chỉ có ở Sea 3
			local list = HOPBOSS["Hop Server Elite Hunter"]
			local found = presentBoss(list) ~= nil
			if not found then
				local rs = game:GetService("ReplicatedStorage")
				for _, n in ipairs(list) do if rs:FindFirstChild(n) then found = true break end end
			end
			if found then noEliteSince = nil return end
			noEliteSince = noEliteSince or os.clock()
			if os.clock() - noEliteSince >= 5 and os.clock() - startedAt >= 5 then
				noEliteSince = nil
				notify("Hop", "Chưa có Elite, đổi server mới...")
				hop()
			end
		end)
	end
	every(4, function()
		if os.clock() - startedAt < 15 then return end
		for flag, list in pairs(HOPBOSS) do
			if flag ~= "Hop Server Elite Hunter" and sec("Hop")[flag] and not presentBoss(list) then
				notify("Hop", "Chưa thấy boss, đổi server...")
				hop()
				return
			end
		end
	end)

	-- ---------- Webhook Discord ----------
	local function post(title, desc)
		local wh = sec("Webhook")
		local url = wh["Fruit Webhook URL"]
		if type(url) ~= "string" or url == "" then return end
		local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
		if not req then return end
		local body = HttpService:JSONEncode({
			content = wh["Ping Discord"] and "@everyone" or nil,
			embeds = { { title = title, description = desc, color = 16750848 } },
		})
		pcall(req, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
	end
	RT.webhook = function(kind, detail)
		if sec("Webhook")["Webhook " .. kind] then
			task.spawn(post, kind, tostring(detail) .. "\n" .. player.Name .. "\nJobId: " .. game.JobId)
		end
	end
	local seenFruit, wasUp = {}, {}
	every(2, function()
		if sec("Webhook")["Webhook Find Fruit"] then
			for _, o in ipairs(workspace:GetChildren()) do
				if (o:IsA("Tool") or o:IsA("Model")) and o.Name:find("Fruit") and not seenFruit[o] then
					seenFruit[o] = true
					RT.webhook("Find Fruit", o.Name)
				end
			end
		end
		for _, e in ipairs({ { "Find Mirage", { "mirage", "mystic" } }, { "Find Prehistoric Island", { "prehistoric" } } }) do
			local up = findIsland(e[2]) ~= nil
			if up and not wasUp[e[1]] then RT.webhook(e[1], e[1] .. " đã xuất hiện") end
			wasUp[e[1]] = up
		end
	end)
end

-- ===== Bổ sung đợt 3: Fruit (săn shop, lấy trái từ kho), Haki màu, Boat (mua, tốc độ, bay) =====
-- Remote theo trí nhớ (chưa chạy thử trong game). Mọi lệnh gửi lên server đều có pcall, sai tên thì không có gì xảy ra.
do
	local RT = ENV.HalloweenRT
	local function sec(name) return cfg[name] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function call(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Halloween]", err) end
				task.wait(interval)
			end
		end)
	end
	local function beli()
		local d = player:FindFirstChild("Data")
		local b = d and d:FindFirstChild("Beli")
		return b and tonumber(b.Value) or 0
	end
	local function notify(t, m) if ENV.HalloweenNotify then ENV.HalloweenNotify(t, m, 5) end end

	-- ---------- Fruit: săn trái trong shop (giá tối đa lấy từ ô "Fruit Price", để trống = không giới hạn) ----------
	local lastBuy = {}
	every(20, function()
		local fr = sec("Fruit")
		if not fr["Buy Blox Fruit Sniper Shop"] then return end
		local ok, list = call("GetFruits")
		if not ok or type(list) ~= "table" then return end
		local maxPrice = tonumber((tostring(fr["Fruit Price"] or ""):gsub("[^%d]", ""))) or math.huge
		for _, f in pairs(list) do
			if type(f) == "table" and f.OnSale and f.Name and tonumber(f.Price) then
				local price = tonumber(f.Price)
				if price <= maxPrice and price <= beli() and os.clock() - (lastBuy[f.Name] or -999) > 60 then
					lastBuy[f.Name] = os.clock()
					local ok2 = call("PurchaseRawFruit", f.Name, false)
					if ok2 then notify("Fruit", "Thử mua " .. tostring(f.Name) .. " (" .. tostring(price) .. ")") end
				end
			end
		end
	end)
	-- Lấy trái trong kho ra (lần lượt từng trái)
	every(5, function()
		if not sec("Fruit")["Auto Unstore Fruit"] then return end
		for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.Name:find("Fruit") then return end -- đang cầm / có sẵn 1 trái: chưa lấy thêm
				end
			end
		end
		local ok, inv = call("getInventoryFruits")
		if not ok or type(inv) ~= "table" then return end
		for _, f in pairs(inv) do
			local name = type(f) == "table" and (f.Name or f.name) or (type(f) == "string" and f)
			if name then
				call("LoadFruit", name)
				return
			end
		end
	end)


	-- ---------- Haki v21: tự đổi màu Haki + tự chạm bục Haki (CHƯA thử trong game: remote getColors / activateColor và tên bục theo trí nhớ) ----------
	do
		local colorIdx = 0
		local FALLBACK = { "Pure Red", "Snow White", "Winter Sky", "Rose Pink", "Neon Green", "Plump Purple", "Oyster" }
		every(5, function()
			local hk = sec("Haki")
			if not hk["Auto Change Haki Color"] then return end
			local iv = math.clamp(tonumber(hk["Haki Color Interval"]) or 120, 30, 3600)
			if os.clock() - (RT.hakiColorAt or -1e9) < iv then return end
			RT.hakiColorAt = os.clock()
			local names = {}
			local ok, list = call("getColors")
			if ok and type(list) == "table" then
				for _, e in pairs(list) do
					if type(e) == "table" and e.Name and (e.Unlocked == true or e.Unlocked == 1) then names[#names + 1] = tostring(e.Name) end
				end
			end
			if #names == 0 then names = FALLBACK end
			colorIdx = colorIdx % #names + 1
			call("activateColor", names[colorIdx])
			notify("Haki", "Thử đổi màu Haki: " .. names[colorIdx])
		end)

		local pads, padsAt, padSkip = {}, -1e9, {}
		local function hakiRelated(d)
			local a = d
			for _ = 1, 5 do
				if not a or a == workspace then break end
				local n = a.Name:lower()
				if n:find("haki", 1, true) or n:find("color", 1, true) then return true end
				a = a.Parent
			end
			return false
		end
		every(3, function()
			if not sec("Haki")["Auto Touch Pad Haki"] then return end
			if RT.farmNeed or RT.flyBusy or RT.bossSummoning or RT.seaFighting then return end
			local ch = player.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			if os.clock() - padsAt > 60 then -- quét bục 1 phút / lần (Map rất lớn)
				padsAt, pads = os.clock(), {}
				local n = 0
				for _, root in ipairs({ workspace:FindFirstChild("Map"), workspace:FindFirstChild("NPCs") }) do
					if root then
						for _, d in ipairs(root:GetDescendants()) do
							if d:IsA("BasePart") and d.Name:lower():find("pad", 1, true) and hakiRelated(d) then pads[#pads + 1] = d end
							n = n + 1
							if n % 500 == 0 then task.wait() end
						end
					end
				end
				if #pads == 0 then notify("Haki", "Không thấy bục Haki ở sea / server này") end
			end
			local best, bd
			for _, p in ipairs(pads) do
				if p.Parent and not (padSkip[p] and padSkip[p] > os.clock()) then
					local d = (p.Position - hrp.Position).Magnitude
					if not bd or d < bd then best, bd = p, d end
				end
			end
			if not best then return end
			RT.flyBusy = true
			local okRun, err = pcall(function()
				local t0, speed = os.clock(), math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
				while best.Parent and hrp.Parent and os.clock() - t0 < 40 and sec("Haki")["Auto Touch Pad Haki"] do
					local delta = best.Position + Vector3.new(0, 3, 0) - hrp.Position
					if delta.Magnitude <= 4 then break end
					local dt = RunService.Heartbeat:Wait()
					hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
					hrp.AssemblyLinearVelocity = Vector3.zero
				end
				if best.Parent and hrp.Parent then
					hrp.CFrame = best.CFrame * CFrame.new(0, 3, 0)
					if type(firetouchinterest) == "function" then
						pcall(firetouchinterest, hrp, best, 0); pcall(firetouchinterest, hrp, best, 1)
					end
					task.wait(0.6)
				end
			end)
			RT.flyBusy = false
			padSkip[best] = os.clock() + 120
			if not okRun and ENV.HalloweenDebug then warn("[Halloween] pad:", err) end
		end)
	end
	-- ---------- Haki: mua màu Haki ngẫu nhiên ----------
	every(20, function()
		if sec("Haki")["Auto Buy Haki Color"] then call("ColorsDealer", "2") end
	end)

	-- ---------- Boat ----------
	local function myBoat()
		local boats = workspace:FindFirstChild("Boats")
		if not boats then return nil end
		for _, b in ipairs(boats:GetChildren()) do
			local o = b:FindFirstChild("Owner")
			if o and (o.Value == player or o.Value == player.Name) then return b end
		end
	end
	every(10, function()
		local bt = sec("Boat")
		if bt["Auto Buy Boat Beast Hunter"] and not myBoat() then
			call("BuyBoat", "BeastHunter")
		end
	end)
	local function seatedBoat()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if seat and seat:IsA("VehicleSeat") then
			return seat, seat:FindFirstAncestorOfClass("Model")
		end
	end
	local baseY
	task.spawn(function()
		while gui.Parent do
			local bt = sec("Boat")
			local seat, boat = seatedBoat()
			if seat and boat then
				if bt["Change Speed Boat"] then
					seat.MaxSpeed = math.clamp(tonumber(bt["Value Speed Boat"]) or 200, 10, 1000)
				end
				if bt["Fly Boat"] then
					local dt = RunService.Heartbeat:Wait()
					local pv = boat:GetPivot()
					baseY = baseY or pv.Position.Y
					local speed = math.clamp(tonumber(bt["Value Speed Fly Boat"]) or 250, 10, 1000)
					local height = tonumber(bt["Fly Height"]) or 100
					local fwd = pv.LookVector * Vector3.new(1, 0, 1)
					local pos = pv.Position
					if fwd.Magnitude > 0.01 then pos = pos + fwd.Unit * (seat.ThrottleFloat or 0) * speed * math.min(dt, 0.1) end
					pos = Vector3.new(pos.X, baseY + height, pos.Z)
					local rot = pv - pv.Position
					rot = rot * CFrame.Angles(0, -(seat.SteerFloat or 0) * dt * 1.2, 0)
					pcall(function() boat:PivotTo(CFrame.new(pos) * rot) end)
					seat.AssemblyLinearVelocity = Vector3.zero
				else
					baseY = nil
					task.wait(0.2)
				end
			else
				baseY = nil
				task.wait(0.5)
			end
		end
	end)
end

-- ===== Raid: mua chip → bấm nút khởi động → bay qua từng đảo và đánh quái (dùng chung engine farm, kiểu Aura) =====
-- Tên chip ghi ở ô "Raid Chip": Flame, Ice, Quake, Light, Dark, String, Rumble, Magma, Human: Buddha, Sand, Bird: Phoenix, Dough.
-- Đường dẫn nút khởi động, tên đảo (Island 1-5) và remote theo trí nhớ, chưa chạy thử trong game.
do
	local RT = ENV.HalloweenRT
	local function sec(name) return cfg[name] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and hrp then return ch, hrp end
	end
	local function notify(t, m) if ENV.HalloweenNotify then ENV.HalloweenNotify(t, m, 5) end end
	local function raidWanted()
		if (cfg["Stack Farming"] or {})["Auto Start Raid And Attack"] or (cfg.Raid or {})["Auto Start Raid"] then return false end -- Stack Farming lo Raid, vòng cũ nghỉ
		local r = sec("Raid")
		return r["Auto Raid"] or r["Auto Multi Raid"] or r["Auto Castle Raid"]
	end
	local function raidActive()
		local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
		local t = main and main:FindFirstChild("Timer")
		if t and t.Visible then return true end
		local w = workspace:FindFirstChild("_WorldOrigin")
		local loc = w and w:FindFirstChild("Locations")
		return loc ~= nil and loc:FindFirstChild("Island 1") ~= nil
	end
	local function hasChip()
		for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if holder and holder:FindFirstChild("Special Microchip") then return true end
		end
		return false
	end
	local function flyTo(pos, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		RT.flyBusy = true
		local ok, res = pcall(function()
			while os.clock() - t0 < (timeout or 30) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
				local _, hrp = alive()
				if not hrp then return false end
				local delta = pos - hrp.Position
				if delta.Magnitude <= 6 then return true end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			return false
		end)
		RT.flyBusy = false
		return ok and res or false
	end
	local summonCD
	local function findSummonButton()
		if summonCD and summonCD.Parent then return summonCD end
		local map = workspace:FindFirstChild("Map")
		if not map then return nil end
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("ClickDetector") and d:FindFirstAncestor("RaidSummon") or (d:IsA("ClickDetector") and d:FindFirstAncestor("RaidSummon2")) then
				summonCD = d
				return d
			end
		end
	end
	local function island(i)
		local w = workspace:FindFirstChild("_WorldOrigin")
		local loc = w and w:FindFirstChild("Locations")
		local p = loc and loc:FindFirstChild("Island " .. i)
		return p and p:IsA("BasePart") and p.Position or nil
	end
	local function enemiesNear(pos, range)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return false end
		for _, mb in ipairs(en:GetChildren()) do
			local h, r = mb:FindFirstChildOfClass("Humanoid"), mb:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 and (r.Position - pos).Magnitude <= range then return true end
		end
		return false
	end

	local idx, lastEnemySeen, inRaid = 1, os.clock(), false
	RT.raidMode = function()
		if raidWanted() and inRaid then return { aura = true } end
	end
	task.spawn(function()
		local lastBuy, lastStart = -999, -999
		while gui.Parent do
			local ok, err = pcall(function()
				if not raidWanted() then inRaid = false; return end
				local _, hrp = alive()
				if not hrp then return end
				local active = raidActive()
				if not active then
					inRaid, idx = false, 1
					-- chưa vào raid: mua chip rồi bấm nút khởi động
					if not hasChip() and os.clock() - lastBuy > 15 then
						lastBuy = os.clock()
						local r, chip = remote(), tostring(sec("Raid")["Raid Chip"] or "Flame")
						if r and chip ~= "Chưa có trái Raid" then pcall(function() r:InvokeServer("RaidsNpc", "Select", chip) end) end
						notify("Raid", "Mua chip " .. chip)
						task.wait(1.5)
					end
					local r = sec("Raid")
					if hasChip() and (r["Auto Start Raid"] or r["Auto Raid"] or r["Auto Multi Raid"] or r["Auto Castle Raid"]) and os.clock() - lastStart > 20 then
						local cd = findSummonButton()
						local part = cd and cd.Parent
						if part and part:IsA("BasePart") then
							lastStart = os.clock()
							flyTo(part.Position + Vector3.new(0, 4, 0), 40)
							if type(fireclickdetector) == "function" then pcall(fireclickdetector, cd) end
							notify("Raid", "Đã bấm nút khởi động Raid")
							task.wait(3)
						else
							lastStart = os.clock() - 10
							notify("Raid", "Không thấy nút khởi động Raid ở sea này (hoặc đứng quá xa để map tải)")
						end
					end
				else
					inRaid = true
					-- trong raid: đứng ở đảo hiện tại đánh hết quái, hết quái thì sang đảo kế
					local pos = island(idx)
					if pos then
						if enemiesNear(hrp.Position, 350) then
							lastEnemySeen = os.clock()
						elseif os.clock() - lastEnemySeen > 4 then
							if (hrp.Position - pos).Magnitude > 200 then
								RT.resetSpot = true
								flyTo(pos + Vector3.new(0, 40, 0), 40)
								lastEnemySeen = os.clock()
							elseif idx < 5 then
								idx = idx + 1
								RT.resetSpot = true
								lastEnemySeen = os.clock()
							end
						end
					end
				end
			end)
			if not ok and ENV.HalloweenDebug then warn("[Halloween Raid]", err) end
			task.wait(1)
		end
	end)
end

-- ===== Du hành nhanh (v13): cổng dịch chuyển Sea 3 + Home Teleport =====
-- Remote "requestEntrance" / "SetSpawnPoint" và toạ độ cổng viết theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game.
-- Cổng nào không dịch chuyển được (nhân vật không dịch > 300 stud) sẽ bị bỏ qua 2 phút rồi tự quay về bay thường.
-- Muốn dùng toạ độ riêng: đặt ENV.HalloweenGates = { { name = "...", pos = Vector3.new(x, y, z) }, ... } trước khi chạy script.
do
	local RT = ENV.HalloweenRT
	local SEA3 = ENV.HalloweenPid() == 7449423635
	local MIN_GAIN = 800 -- chỉ dùng cổng / Home khi tiết kiệm ít nhất chừng này stud so với bay thẳng

	local GATES = ENV.HalloweenGates or {
		{ name = "Port Town",       pos = Vector3.new(-290, 6, 5343) },
		{ name = "Haunted Castle",  pos = Vector3.new(-9515, 142, 5535) },
		{ name = "Castle on Sea",   pos = Vector3.new(-5075, 314, -3150) },
		{ name = "Great Tree",      pos = Vector3.new(2681, 1682, -7190) },
		{ name = "Floating Turtle", pos = Vector3.new(-12463, 375, -7523) },
		{ name = "Hydra Island",    pos = Vector3.new(5661, 1013, -335) },
	}

	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function mv() return cfg.Movement or {} end
	local function note(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 4) end end

	local failedUntil = {}   -- [tên cổng] = os.clock() tới khi thử lại
	local homePos            -- vị trí đã đặt SetSpawnPoint (điểm "nhà")
	local lastSet = -1e9
	local homeFailUntil, homeBad = 0, 0
	local homeBtnBad, homeBtnFails = false, 0
	local busy = false

	-- Đặt điểm hồi sinh tại chỗ đang đứng
	local function setHome()
		local _, hrp = alive()
		local r = remote()
		if not hrp or not r then return false end
		lastSet = os.clock()
		local ok = pcall(function() r:InvokeServer("SetSpawnPoint") end)
		if ok then homePos = hrp.Position end
		return ok
	end

	-- Cổng: gọi requestEntrance, coi là thành công nếu nhân vật bị dịch đi xa
	local function tryGate(g)
		local _, hrp = alive()
		local r = remote()
		if not hrp or not r then return false end
		local before = hrp.Position
		task.spawn(function() pcall(function() r:InvokeServer("requestEntrance", g.pos) end) end)
		local t0 = os.clock()
		while os.clock() - t0 < 2.5 do
			task.wait(0.1)
			local _, h = alive()
			if not h then return false end
			if (h.Position - before).Magnitude > 300 then
				task.wait(0.4) -- chờ map tải quanh điểm đến
				return true
			end
		end
		failedUntil[g.name] = os.clock() + 30
		return false
	end

	-- BẢN 32: Use Home Point = dùng nút về nhà mặc định của game (remote TeleportToSpawn, chưa chạy thử): nhanh hơn reset; hỏng 2 lần thì bỏ trong phiên này
	local function tryHomeButton()
		local _, hrp = alive()
		local r = remote()
		if not hrp or not r then return false end
		local before = hrp.Position
		task.spawn(function() pcall(function() r:InvokeServer("TeleportToSpawn") end) end)
		local t0 = os.clock()
		while os.clock() - t0 < 4 do
			task.wait(0.15)
			local _, h = alive()
			if not h then return false end
			if (h.Position - before).Magnitude > 300 then task.wait(0.5) return true end
		end
		homeBtnFails = homeBtnFails + 1
		if homeBtnFails >= 2 then homeBtnBad = true end
		return false
	end

	-- Reset Character: reset nhân vật để hồi sinh tại điểm nhà (khu vực gần mục tiêu nhất đã đặt)
	local function tryHome()
		local _, hrp, hum = alive()
		if not hum then return false end
		local before, target = hrp.Position, homePos
		hum.Health = 0
		local newHrp
		local t0 = os.clock()
		repeat
			task.wait(0.25)
			local _, h = alive()
			if h and h ~= hrp then newHrp = h end
		until newHrp or os.clock() - t0 > 15
		if not newHrp then homeFailUntil = os.clock() + 120; return false end
		task.wait(0.6)
		local landed = newHrp.Position
		if (landed - before).Magnitude < 300 or (target and (landed - target).Magnitude > 800) then
			-- hồi sinh không đúng điểm nhà: bỏ điểm này, quá 2 lần thì tắt Home Teleport cho phiên này
			homePos = nil
			homeBad = homeBad + 1
			homeFailUntil = os.clock() + (homeBad >= 2 and 1e9 or 120)
			return false
		end
		return true
	end

	RT.setHome = setHome
	-- Trả true nếu đã dịch chuyển (bên gọi tính lại quãng đường từ vị trí mới)
	function RT.portalTravel(goal)
		local m = mv()
		if busy or m["Allow Fast Teleport"] == false then return false end
		if (cfg["Setting Farm"] or {})["Auto Farm Portal Sea 3"] == false then return false end
		local _, hrp = alive()
		if not hrp then return false end
		local direct = (goal - hrp.Position).Magnitude
		if direct < MIN_GAIN then return false end
		local now = os.clock()
		local kind, gate, left = nil, nil, direct - MIN_GAIN
		if SEA3 and m["Use Portal"] then
			for _, g in ipairs(GATES) do
				local d = (goal - g.pos).Magnitude
				if d < left and (failedUntil[g.name] or 0) < now then kind, gate, left = "portal", g, d end
			end
		end
		if (m["Use Home Point"] or m["Reset Character"] ~= false) and homePos and now > homeFailUntil then
			local d = (goal - homePos).Magnitude
			if d < left then kind, gate, left = "home", nil, d end
		end
		if not kind then return false end
		busy = true
		local ok = false
		local good, err = pcall(function()
			if kind == "portal" then ok = tryGate(gate)
			else
				if m["Use Home Point"] and not homeBtnBad then ok = tryHomeButton() end
				if not ok and m["Reset Character"] ~= false then ok = tryHome() end
				if not ok then homeFailUntil = math.max(homeFailUntil, os.clock() + 60) end
			end
		end)
		busy = false
		if not good and ENV.HalloweenDebug then warn("[Halloween Travel]", err) end
		if ok then
			RT.portalDoneAt = os.clock()
			RT.resetSpot = true -- vừa dịch chuyển: chọn lại điểm đứng / đường bay từ vị trí mới
			note("Di chuyển", kind == "portal" and ("Dùng cổng: " .. gate.name) or "Dùng Home Point / Reset")
		end
		return ok
	end

	-- Đụng cổng ngoài ý muốn khi đang farm (bị hất đi xa > 600 stud trong 0.3 giây mà không phải do script dùng cổng / Home):
	-- huỷ chuyến bay cũ, chọn lại điểm đứng; chỗ farm xa thì vòng farm tự dùng cổng (portalTravel) để quay lại, vd boss Tyrant ở đảo Hydra.
	task.spawn(function()
		local last
		while gui.Parent do
			task.wait(0.3)
			pcall(function()
				local _, hrp = alive()
				if not hrp then last = nil return end
				if last and not busy and RT.farmNeed and not mv()["Teleport Y"] and (hrp.Position - last).Magnitude > 600
					and os.clock() - (RT.portalDoneAt or -1e9) > 3 then
					RT.stopStamp = os.clock()
					RT.flyBusy, RT.resetSpot = false, true
					note("Cổng", "Bị dịch chuyển ngoài ý muốn, tính lại đường tới chỗ farm")
				end
				last = hrp.Position
			end)
		end
	end)

	-- Tự đặt điểm nhà khi đã đánh quái liên tục ở một chỗ (để Home Teleport có đích gần nơi farm)
	task.spawn(function()
		local since
		while gui.Parent do
			task.wait(2)
			pcall(function()
				local m = mv()
				if not ((m["Use Home Point"] or m["Reset Character"] ~= false) and m["Home Teleport Auto Set Spawn"] ~= false and m["Allow Fast Teleport"] ~= false) then since = nil return end
				local _, hrp = alive()
				if not hrp or not RT.farmNeed then since = nil return end
				since = since or os.clock()
				if os.clock() - since > 15 and os.clock() - lastSet > 120 and (not homePos or (hrp.Position - homePos).Magnitude > 400) then
					setHome()
				end
			end)
		end
	end)

	-- Teleport Y: nâng nhân vật lên cao "Distance Teleport Y" stud (neo lại để không rơi), tắt thì trả về chỗ cũ
	local liftBack
	local function applyLift()
		local _, hrp = alive()
		if not hrp then return end
		local m = mv()
		if m["Teleport Y"] then
			liftBack = liftBack or hrp.CFrame
			hrp.Anchored = true
			hrp.CFrame = liftBack + Vector3.new(0, math.clamp(tonumber(m["Distance Teleport Y"]) or 800, 10, 5000), 0)
		elseif liftBack then
			hrp.CFrame = liftBack
			hrp.Anchored = false
			hrp.AssemblyLinearVelocity = Vector3.zero
			liftBack = nil
		end
	end
	Hooks["Teleport Y"] = applyLift
	Hooks["Distance Teleport Y"] = function() if liftBack then applyLift() end end
end

-- ===== Triệu hồi boss trong Farm + tự qua Sea theo level (v13) =====
-- Remote, toạ độ bàn thờ và tên vật phẩm theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game: sai thì server bỏ qua / không có boss xuất hiện.
-- Vòng triệu hồi chỉ chạy khi bật "Summon ..." ở tab Boss; boss xuất hiện thì RT.bossMode tự đánh.
do
	local RT = ENV.HalloweenRT
	local function sec(n) return cfg[n] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function inv(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function notify(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 5) end end
	local function findTool(name)
		for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.Name == name then return t end
				end
			end
		end
	end
	local function bossPresent(enemy)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") and bossNameIs(mb.Name, enemy) then return mb.Name end
		end
	end

	local SEA = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 }
	local curSea = SEA[ENV.HalloweenPid()]
	local BOSS = {
		["Dough King"]  = { enemy = "Dough King",  item = "Sweet Chalice",   sea = 3, call = { "CakePrinceSpawner" }, spot = Vector3.new(-2077, 252, -12373), sumKey = "Summon Dough King",     atkKey = "Attack Dough King" },
		["Cake Prince"] = { enemy = "Cake Prince", sea = 3, noItem = true, calls = { { "CakePrinceSpawner", true } }, sumKey = "Summon Cake Prince", atkKey = "Attack Cake Prince" }, -- Katakuri: gọi khi đã đủ quái (server tự từ chối nếu chưa đủ)
		["Darkbeard"]   = { enemy = "Darkbeard",   item = "Fist of Darkness", sea = 2, spot = Vector3.new(3780, 22, -3500),   sumKey = "Summon Darkbeard",      atkKey = "Attack Darkbeard" },
		["Soul Reaper"] = { enemy = "Soul Reaper", item = "Hallow Essence",   sea = 3, spot = Vector3.new(-9515, 142, 5535),  sumKey = "Summon Soul Reaper",    atkKey = "Attack Soul Reaper" },
		["Rip Indra"]   = { enemy = "rip_indra",   item = "God's Chalice",    sea = 3, spot = Vector3.new(-5556, 313, -2970), sumKey = "Auto Summon Rip Indra", atkKey = "Attack Rip Indra" },
		-- Order (Law, Sea 2): không cần vật phẩm hay bàn thờ, mua Microchip (1) rồi khởi động (2) bằng remote BlackbeardReward
		["Order"]       = { enemy = "Order",       sea = 2, noItem = true, calls = { { "BlackbeardReward", "Microchip", "1" }, { "BlackbeardReward", "Microchip", "2" } }, sumKey = "Summon Law", atkKey = "Attack Law" },
	}

	local function lawOn(b) return b["Auto Farm Law Boss"] or (cfg.Raid or {})["Auto Buy Chip and Attack Law"] end
	local function isSelected(b, name, d) local sel = b["Select Boss"]; return sel == name or sel == d.enemy end
	local function methodIs(name) -- đang chọn kiểu farm riêng cho boss này (Farm Dough King) và đã bấm Start Farm
		local f = cfg.Farm or {}
		return f["Start Farm"] and f["Select Method Farm"] == "Farm " .. name
	end
	local function farmingBoss(name) -- BẢN 20: chỉ tự triệu hồi khi đang bấm Bắt đầu farm đúng kiểu
		local f = cfg.Farm or {}
		if not f["Start Farm"] then return false end
		if name == "Cake Prince" then return f["Select Method Farm"] == "Farm Katakuri" and not f["Ignore Summon and Attack Katakuri"] end
		return false
	end
	local function wantSummon(name, d, b)
		if farmingBoss(name) then return true end
		if methodIs(name) then return true end
		-- Đang farm boss (Kill Boss / Kill All Boss): tự triệu hồi khi đủ điều kiện = đúng Sea + có sẵn vật phẩm triệu hồi trong túi.
		-- Order (Law) tốn ƒ để mua Microchip nên không tự gọi kiểu này (bật "Summon Law" nếu muốn).
		if (b["Kill All Boss"] or b["Kill Boss"]) and not d.noItem and d.sea == curSea and findTool(d.item) then return true end
		if b[d.sumKey] then return true end
		if b["Select Boss"] ~= "Off" and isSelected(b, name, d) then return true end
		return name == "Order" and lawOn(b) == true
	end
	local function wantAttack(name, d, b)
		if farmingBoss(name) then return true end
		if methodIs(name) then return true end
		if b[d.atkKey] then return true end
		if b["Select Boss"] ~= "Off" and isSelected(b, name, d) then return true end
		if name == "Order" and lawOn(b) then return true end
		return name == "Rip Indra" and b["Farm Elite Indra"] == true
	end

	local function flyTo(pos, stop, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
		if RT.portalTravel then pcall(RT.portalTravel, pos) end
		while os.clock() - t0 < (timeout or 40) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
			local _, hrp = alive()
			if not hrp or (stop and stop()) then return false end
			local delta = pos - hrp.Position
			if delta.Magnitude <= 6 then return true end
			local dt = RunService.Heartbeat:Wait()
			hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		return false
	end

	-- Tìm bàn thờ / bệ gần điểm đến rồi kích hoạt (ProximityPrompt, ClickDetector hoặc chạm)
	local ALTAR_WORDS = { "altar", "pedestal", "summon", "chalice", "throne", "spawner" }
	local function activateNear(pos, tool)
		local _, hrp = alive()
		if not hrp then return end
		local root = workspace:FindFirstChild("Map") or workspace
		local hits = 0
		for _, d in ipairs(root:GetDescendants()) do
			if hits >= 8 then break end
			local part = d:IsA("BasePart") and d or ((d:IsA("ProximityPrompt") or d:IsA("ClickDetector")) and d.Parent)
			if part and part:IsA("BasePart") and (part.Position - pos).Magnitude < 150 then
				local nm = (part.Name .. " " .. (part.Parent and part.Parent.Name or "")):lower()
				for _, w in ipairs(ALTAR_WORDS) do
					if nm:find(w, 1, true) then
						hits = hits + 1
						if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, d)
						elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then pcall(fireclickdetector, d)
						elseif d:IsA("BasePart") and type(firetouchinterest) == "function" then pcall(firetouchinterest, hrp, d, 0); pcall(firetouchinterest, hrp, d, 1) end
						break
					end
				end
			end
		end
		if tool then pcall(function() tool:Activate() end) end
		return hits
	end

	local lastTry, fails, summonInfo, summonLock = {}, {}, {}, false
	local function summonInner(name, d)
		if d.sea ~= curSea then return end
		if bossPresent(d.enemy) or os.clock() - (lastTry[name] or -1e9) < 30 then return end
		if d.noItem then -- boss gọi thẳng bằng remote (Order / Law)
			lastTry[name] = os.clock()
			for _, c in ipairs(d.calls or {}) do inv(table.unpack(c)); task.wait(1) end
			if name == "Cake Prince" and not bossPresent(d.enemy) then
				-- Chỉ hỏi lại trạng thái sau lần gọi đầu; không gửi lệnh triệu hồi true lần hai khi server chưa phản hồi.
				local okStatus, status = inv("CakePrinceSpawner")
				if not okStatus then summonInfo[name] = "đã gửi yêu cầu triệu hồi nhưng không đọc được phản hồi trạng thái" end
			end
			local t0 = os.clock()
			while os.clock() - t0 < 6 and not bossPresent(d.enemy) do task.wait(0.5) end
			if bossPresent(d.enemy) then notify("Triệu hồi", "Đã gọi " .. name) end
			return
		end
		local tool = findTool(d.item)
		if not tool then
			if os.clock() - (lastTry[name .. "!"] or -1e9) > 60 then lastTry[name .. "!"] = os.clock(); notify("Triệu hồi", "Thiếu vật phẩm: " .. d.item) end
			return
		end
		lastTry[name] = os.clock()
		RT.bossSummoning = true
		pcall(function()
			if d.call then inv(table.unpack(d.call)) task.wait(3) end -- thử gọi thẳng remote trước
			if bossPresent(d.enemy) then return end
			local _, _, hum = alive()
			if not hum then return end
			hum:EquipTool(tool)
			if flyTo(d.spot, function() return bossPresent(d.enemy) ~= nil end, 45) then
				task.wait(0.5)
				local hits = activateNear(d.spot, findTool(d.item) or tool)
				local t0 = os.clock()
				while os.clock() - t0 < 8 and not bossPresent(d.enemy) do task.wait(0.5) end
				if not bossPresent(d.enemy) then summonInfo[name] = "đã tới điểm triệu hồi, tìm thấy " .. tostring(hits) .. " vật thể bàn thờ nhưng boss chưa ra" end
			else
				summonInfo[name] = "chưa bay tới được điểm triệu hồi (bị huỷ / hết giờ)"
			end
		end)
		RT.bossSummoning = false
		local _, _, hum = alive()
		if hum then pcall(function() hum:UnequipTools() end) end
		if bossPresent(d.enemy) then notify("Triệu hồi", "Đã gọi " .. name) end
	end
	-- Vỏ bọc: mỗi lần chỉ 1 boss được gọi (vòng tự động và nút bấm không chạy chồng); thất bại thì giãn cách 30 / 60 / 120 / 240 giây
	-- (boss gọi bằng remote như Cake Prince / Order giữ 30 giây); báo rõ lý do; luôn trả lại cờ bossSummoning dù lỗi.
	local function summon(name, d)
		if summonLock or d.sea ~= curSea then return end
		if bossPresent(d.enemy) then fails[name] = 0 return end
		local cool = d.noItem and 30 or 30 * 2 ^ math.min(fails[name] or 0, 3)
		if os.clock() - (lastTry[name] or -1e9) < cool then return end
		local before = lastTry[name]
		summonInfo[name] = nil
		summonLock = true
		local okS, errS = pcall(summonInner, name, d)
		summonLock = false
		RT.bossSummoning = false
		if lastTry[name] == before then return end -- chưa thật sự thử (thiếu vật phẩm...): không tính là thất bại
		if bossPresent(d.enemy) then
			fails[name] = 0
		else
			fails[name] = (fails[name] or 0) + 1
			local why = okS and (summonInfo[name] or "boss chưa ra (chưa đủ điều kiện hoặc server từ chối)") or ("lỗi: " .. tostring(errS))
			if name ~= "Cake Prince" then notify("Triệu hồi", name .. ": " .. why .. " - thử lại sau " .. math.floor(d.noItem and 30 or 30 * 2 ^ math.min(fails[name], 3)) .. " giây") end
		end
	end

	task.spawn(function()
		while gui.Parent do
			pcall(function()
				local b = sec("Boss")
				for name, d in pairs(BOSS) do
					if wantSummon(name, d, b) then summon(name, d) end
				end
			end)
			task.wait(2)
		end
	end)

	-- Đánh boss đã triệu hồi (dùng engine farm: thêm vào chuỗi RT.bossMode)
	local prev = RT.bossMode
	RT.bossMode = function()
		local r = prev and prev()
		if r then return r end
		local b = sec("Boss")
		for name, d in pairs(BOSS) do
			local want = wantAttack(name, d, b) or ((RT.manualBoss or {})[name] or 0) > os.clock()
			if want then
				local n = bossPresent(d.enemy)
				if n then return { mobs = { n } } end
			end
		end
	end

	-- NÚT "Triệu hồi boss": bấm 1 lần, thử gọi mọi boss gọi được ở sea hiện tại (có vật phẩm / gọi thẳng bằng remote), boss ra thì RT.bossMode tự đánh
	RT.manualBoss = RT.manualBoss or {}
	ENV.HalloweenSummonNow = function()
		if RT.summonNowBusy then return end
		RT.summonNowBusy = true
		pcall(function()
			local tried = 0
			for name, d in pairs(BOSS) do
				if d.sea == curSea and name ~= "Order" and (d.noItem or findTool(d.item)) then -- Order (Law) tốn ƒ nên không gọi bằng nút
					tried = tried + 1
					RT.manualBoss[name] = os.clock() + 900
					if bossPresent(d.enemy) then
						notify("Triệu hồi", name .. " đã có sẵn, đang đánh")
					else
						lastTry[name] = nil
						summon(name, d)
						if not bossPresent(d.enemy) then
							RT.manualBoss[name] = nil
							notify("Triệu hồi", "Chưa gọi được " .. name .. " (chưa đủ điều kiện hoặc sai sea)")
						end
					end
				end
			end
			if tried == 0 then notify("Triệu hồi", "Không có boss nào gọi được ở sea này (thiếu vật phẩm triệu hồi)") end
		end)
		RT.summonNowBusy = false
	end

	-- Tự qua Sea theo level bằng cổng Sea (TravelDressrosa / TravelZou)
	local lastTravel = -1e9
	task.spawn(function()
		while gui.Parent do
			pcall(function()
				local setting = cfg.Setting or {}
				if not setting["Auto Travel Sea by Level"] or not curSea or os.clock() - lastTravel < 60 then return end
				local d = player:FindFirstChild("Data")
				local lv = d and d:FindFirstChild("Level") and tonumber(d.Level.Value) or 1
				local want = (lv >= 1500 and 3) or (lv >= 700 and 2) or 1
				if want > curSea then
					lastTravel = os.clock()
					notify("Sea", "Đủ level, thử qua Sea " .. want)
					inv(want == 3 and "TravelZou" or "TravelDressrosa")
				end
			end)
			task.wait(5)
		end
	end)
end

-- ===== BẢN 22: Tyrant of the Skies - đủ 4 mắt tượng đại bàng đỏ thì tự bay tới đập bình để gọi boss ra =====
-- Cách gọi trong game: giết quái ở Tiki Outpost cho 4 mắt tượng đại bàng sáng đỏ, rồi đập các bình đất quanh khu tượng (khoảng 3 lượt) thì Tyrant xuất hiện.
-- Tên tượng / mắt / bình viết theo suy đoán (tìm theo tên chứa eye / vase / pot / urn / jar), CHƯA thử trong game; script báo số tìm được mỗi 30 giây để chỉnh lại.
do
	local RT = ENV.HalloweenRT
	local lastNote, lastScan, cache = -1e9, -1e9, { eyes = 0, red = 0, vases = {} }
	local tyrantAnnounced = false
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function notify(m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, "Tyrant", m, 5) end end
	-- Chỉ cho phép luồng triệu hồi hoạt động khi đúng Sea 3, đúng chế độ farm và người chơi còn sống.
	local function tyrantFarmRunning()
		local f = cfg.Farm or {}
		if not (f["Start Farm"] and f["Select Method Farm"] == "Farm Tyrant of the Skies") then return false end
		if f["Ignore Summon and Attack Tyrant of the sky"] then return false end
		if ENV.HalloweenPid and ENV.HalloweenPid() ~= 7449423635 then return false end
		return alive() ~= nil
	end
	local function tyrantOut()
		local en = workspace:FindFirstChild("Enemies")
		if not en then return false end
		for _, m in ipairs(en:GetChildren()) do
			local nm = m.Name:lower()
			local h = m:FindFirstChildOfClass("Humanoid")
			if nm:find("tyrant of the skies", 1, true) and not nm:find("eye", 1, true) and h and h.Health > 0 then return true end
		end
		return false
	end
	local function isVase(nm)
		nm = nm:lower()
		if nm:find("spot", 1, true) or nm:find("potion", 1, true) then return false end
		if nm:find("brokenurn", 1, true) then return true end -- dump thật: bình/urn quanh khu tượng tên brokenurns_Cylinder.*
		return nm:find("vase", 1, true) or nm:find("%f[%a]pot%f[%A]") or nm:find("%f[%a]urn%f[%A]") or nm:find("%f[%a]jar%f[%A]") or nm:find("pottery", 1, true)
	end
	local function scan()
		if os.clock() - lastScan < 6 then return cache end
		lastScan = os.clock()
		local map = workspace:FindFirstChild("Map")
		local root = map
		if map then for _, c in ipairs(map:GetChildren()) do if c.Name:lower():find("tiki", 1, true) then root = c break end end end
		local eyes, red, vases, seen = 0, 0, {}, {}
		local eyePos
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("BasePart") then
					local nm = d.Name:lower()
					local pn = d.Parent and d.Parent.Name:lower() or ""
					if nm:match("^eye%d+$") or (nm:find("eye", 1, true) and (pn:find("eagle", 1, true) or pn:find("falcon", 1, true) or pn:find("bird", 1, true) or pn:find("statue", 1, true) or pn:find("tyrant", 1, true) or nm:find("eagle", 1, true))) then -- dump thật: 4 mắt tên Eye1..Eye4 (Part), sáng = màu đỏ (1, 0.22, 0.22)
						eyes = eyes + 1
						eyePos = eyePos or d.Position
						local c = d.Color
						if c.R > 0.6 and c.G < 0.35 and c.B < 0.35 then red = red + 1 end
					elseif isVase(d.Name) or (d.Parent and d.Parent:IsA("Model") and isVase(d.Parent.Name)) then
						local k = math.floor(d.Position.X / 10) .. "," .. math.floor(d.Position.Z / 10) -- gộp các mảnh cùng 1 bình thành 1 mục tiêu
						if not seen[k] and d.Transparency < 1 then seen[k] = true; vases[#vases + 1] = d end
					end
				end
			end
		end
		-- chỉ lấy bình gần tượng (khu boss), không đập bình trang trí chỗ khác
		if eyePos then
			local near = {}
			for _, v in ipairs(vases) do if (v.Position - eyePos).Magnitude <= 350 then near[#near + 1] = v end end
			vases = near
		end
		cache = { eyes = eyes, red = red, vases = vases }
		return cache
	end
	local function flyTo(pos)
		local t0 = os.clock()
		local _, hrp = alive()
		if not hrp or not tyrantFarmRunning() then return false end
		local speed = math.min(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 200)
		local rot = hrp.CFrame - hrp.CFrame.Position
		local cruise = math.max(hrp.Position.Y, pos.Y) + 60
		local legs = { Vector3.new(hrp.Position.X, cruise, hrp.Position.Z), Vector3.new(pos.X, cruise, pos.Z), pos }
		for _, target in ipairs(legs) do
			while os.clock() - t0 < 60 and (RT.stopStamp or 0) <= (RT.tyrantRunStamp or t0) and tyrantFarmRunning() do -- nút Dừng / tắt Farm / đổi chế độ đều huỷ chuyến bay
				local _, h = alive()
				if not h then return false end
				hrp = h
				local delta = target - hrp.Position
				if delta.Magnitude <= 3 then break end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.05))) * rot
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			local _, hEnd = alive()
			if not tyrantFarmRunning() or not hEnd or (target - hEnd.Position).Magnitude > 8 then return false end -- chưa tới nơi / đã tắt Farm: không đập bình
		end
		return true
	end
	local okNet, Net = pcall(function() return game:GetService("ReplicatedStorage"):WaitForChild("Modules", 3):WaitForChild("Net", 3) end)
	local regAttack = okNet and Net and Net:FindFirstChild("RE/RegisterAttack")
	local regHit = okNet and Net and Net:FindFirstChild("RE/RegisterHit")
	local function swingAt(part)
		local ch, hrp, hum = alive()
		if not hrp or not part or not part.Parent or not tyrantFarmRunning() then return false end
		-- Không đánh nếu mục tiêu đã biến mất hoặc nhân vật chưa ở sát bình.
		if (part.Position - hrp.Position).Magnitude > 18 then return false end
		local tool = ch:FindFirstChildOfClass("Tool")
		-- v22.8: "Use Skull Guitar for Bottles" = cầm Skull Guitar và chỉ click M1 để phá bình, không spam chiêu
		if (cfg.Farm or {})["Use Skull Guitar for Bottles"] then
			local guitar
			if tool and tool.Name:lower():find("skull guitar", 1, true) then guitar = tool
			else
				for _, t in ipairs(player.Backpack:GetChildren()) do
					if t:IsA("Tool") and t.Name:lower():find("skull guitar", 1, true) then guitar = t break end
				end
			end
			if guitar then
				tool = guitar
				if guitar.Parent ~= ch then pcall(function() hum:EquipTool(guitar) end) task.wait(0.15) end
			elseif not RT.guitarMissingNotified then
				RT.guitarMissingNotified = true
				notify("Không có Skull Guitar trong hành trang, dùng Võ/Kiếm để phá bình")
			end
		end
		if not tool then
			for _, t in ipairs(player.Backpack:GetChildren()) do
				if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword") then tool = t break end
			end
			if tool then pcall(function() hum:EquipTool(tool) end) end
		end
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(part.Position.X, hrp.Position.Y, part.Position.Z))
		hrp.AssemblyLinearVelocity = Vector3.zero
		local t0 = os.clock()
		while os.clock() - t0 < 1.4 and part.Parent and part.Transparency < 1 and not tyrantOut() and tyrantFarmRunning() do
			local _, currentRoot = alive()
			if not currentRoot or (part.Position - currentRoot.Position).Magnitude > 22 then break end
			if tool then pcall(function() tool:Activate() end) end
			if regAttack then pcall(function() regAttack:FireServer(0) end) end
			if regHit then pcall(function() regHit:FireServer(part, { { part.Parent, part } }) end) end
			task.wait(0.12)
		end
	end
	-- BẢN 38: chẩn đoán. Tên tượng / mắt / bình trong code là đoán; nếu quét không thấy mắt hoặc bình thì ghi danh sách tên vật thể gần giống
	-- (mắt, bình, tượng, đại bàng, pháo...) ra file Halloween_TyrantDump.txt (và in ra console) để chỉnh lại cho đúng tên thật. Tối đa 3 lần / phiên, cách nhau 120 giây.
	local dumps, lastDump = 0, -1e9
	local function dumpNames()
		if dumps >= 3 or os.clock() - lastDump < 120 then return end
		dumps, lastDump = dumps + 1, os.clock()
		pcall(function()
			local map = workspace:FindFirstChild("Map")
			local root = map
			if map then for _, c in ipairs(map:GetChildren()) do if c.Name:lower():find("tiki", 1, true) then root = c break end end end
			local lines, n = { "Tyrant dump " .. os.date("%H:%M:%S") .. " | root=" .. (root and root:GetFullName() or "nil") }, 0
			local _, hrp = alive()
			if hrp then lines[#lines + 1] = "player pos = " .. tostring(hrp.Position) end
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					if n >= 150 then break end
					if d:IsA("BasePart") or d:IsA("Model") then
						local nm = d.Name:lower()
						if nm:find("eye", 1, true) or nm:find("vase", 1, true) or nm:find("pot", 1, true) or nm:find("urn", 1, true) or nm:find("jar", 1, true)
							or nm:find("statue", 1, true) or nm:find("eagle", 1, true) or nm:find("tyrant", 1, true) or nm:find("cannon", 1, true) then
							n = n + 1
							local extra = ""
							if d:IsA("BasePart") then extra = " pos=" .. tostring(d.Position) .. " color=" .. tostring(d.Color) .. " transp=" .. tostring(d.Transparency) end
							lines[#lines + 1] = d.ClassName .. " " .. d:GetFullName() .. extra
						end
					end
				end
			end
			lines[#lines + 1] = "found " .. n .. " candidates"
			local txt = table.concat(lines, "\n")
			print(txt)
			if type(writefile) == "function" then writefile("Halloween_TyrantDump.txt", txt) end
		end)
	end
	-- Tìm server Tyrant có ít mắt thiếu: chỉ đổi server khi tượng đã tải (>= 4 mắt), Tyrant chưa ra và số mắt chưa sáng vượt mức cho phép
	do
		local joinedAt, hopNoted = os.clock(), false
		task.spawn(function()
			while gui.Parent do
				task.wait(4)
				pcall(function()
					local hp, bs = cfg.Hop or {}, cfg.Boss or {}
					if hp["Hop Find Less Eyes for Tyrant"] ~= true or not tyrantFarmRunning() or tyrantOut() then return end
					if os.clock() - joinedAt < 20 or not RT.hopServer then return end
					local info = scan()
					if info.eyes < 4 then return end -- chưa tải tượng / chưa tới đảo: không đổi server bừa
					local missing = info.eyes - info.red
					if missing > (tonumber(bs["Max Missing Tyrant Eyes"]) or 0) then
						if not hopNoted then
							hopNoted = true
							notify(("Còn thiếu %d mắt (tối đa %d): đổi server"):format(missing, tonumber(bs["Max Missing Tyrant Eyes"]) or 0))
						end
						RT.hopServer()
					end
				end)
			end
		end)
	end
	local busy, busySince = false, 0
	-- Chống kẹt: đập bình quá 150 giây (lỗi / bay mãi) thì trả lại quyền điều khiển cho engine Farm
	task.spawn(function()
		while gui.Parent do
			task.wait(5)
			if busy and os.clock() - busySince > 150 then busy = false; RT.flyBusy = false; RT.resetSpot = true end
		end
	end)
	task.spawn(function()
		while gui.Parent do
			local okT = pcall(function()
				local f = cfg.Farm or {}
				-- Thông báo Tyrant: CHỈ hiện 1 lần mỗi khi bấm Start Farm (tắt farm rồi bật lại mới hiện lại)
				if not (f["Start Farm"] and f["Select Method Farm"] == "Farm Tyrant of the Skies") then
					tyrantAnnounced = false
				elseif not tyrantAnnounced and tyrantFarmRunning() then
					tyrantAnnounced = true
					local i0 = scan()
					notify(("Tượng: %d/%d mắt sáng | Bình tìm thấy: %d"):format(i0.red, i0.eyes, #i0.vases))
				end
				if os.clock() < (RT.tyrantCoolUntil or 0) then return end -- vừa đập bình xong mà Tyrant chưa ra: nghỉ, không gọi lặp
				if not (f["Start Farm"] and f["Select Method Farm"] == "Farm Tyrant of the Skies") or f["Ignore Summon and Attack Tyrant of the sky"] then return end
				if not tyrantFarmRunning() or tyrantOut() or busy or RT.flyBusy then return end
				-- V21 chưa có xác minh game-side cho điều kiện gọi Tyrant, tên bình/mắt và Remote đánh bình.
				-- Vì vậy không tự bay/đập vật thể theo phỏng đoán. Chỉ giữ dump chẩn đoán để thu thập tên thật.
				if ENV.HalloweenTyrantVerified == false then -- đặt = false để tắt đập bình tự động; mặc định chạy theo dữ liệu dump thật
					local info = scan()
					if info.eyes == 0 or #info.vases == 0 then dumpNames() end
					return
				end
				local info = scan()
				if info.eyes == 0 or #info.vases == 0 then dumpNames() end
				local ready = (info.eyes >= 4 and info.red >= 4) or f["Break the Bottle and Summon Boss"] == true
				if not ready or #info.vases == 0 then return end
				busy, RT.flyBusy, busySince = true, true, os.clock()
				RT.tyrantRunStamp = RT.stopStamp or 0
				local t0 = os.clock()
				local startVases = #info.vases
				for round = 1, 3 do -- bình phải đập khoảng 3 lượt
					if tyrantOut() or not tyrantFarmRunning() or os.clock() - t0 > 120 or (RT.stopStamp or 0) > (RT.tyrantRunStamp or 0) then break end
					local list = scan().vases
					table.sort(list, function(a, b)
						local _, h = alive()
						if not h then return false end
						return (a.Position - h.Position).Magnitude < (b.Position - h.Position).Magnitude
					end)
					for _, v in ipairs(list) do
						if tyrantOut() or not tyrantFarmRunning() then break end
						if v and v.Parent and v.Transparency < 1 then
							if flyTo(v.Position + Vector3.new(0, 5, 0)) then swingAt(v) end
						end
					end
					lastScan = -1e9
					task.wait(1)
				end
				RT.flyBusy, busy = false, false
				RT.resetSpot = true
				if not tyrantOut() then
					RT.tyrantCoolUntil = os.clock() + 60 -- chưa thấy boss: nghỉ 60 giây (farm quái tiếp) rồi mới thử lại
				end
			end)
			if not okT and busy then RT.flyBusy, busy = false, false; RT.resetSpot = true end -- lỗi giữa chừng: luôn trả lại quyền cho engine farm
			task.wait(3)
		end
	end)
end

-- ===== v19: cấu hình Boss / Fruit / Leviathan / Mirage + Auto Pirate Raid =====
-- Boss: Auto Awakened Bosses (Farm Repeatedly / Farm Once, hop), Kill Selected Boss.
-- Fruit: Auto Awake Fruit. Leviathan: Auto Find / Auto Attack / Gate / Frozen Dimension. Mirage: Blue Gear.
-- Raid: Auto Pirate Raid. Triệu hồi boss (Order / Law, chọn boss) nằm ở khối "Triệu hồi boss" phía trên.
-- Remote, tên object, toạ độ viết theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game (giống các khối trên).
-- Sai tên thì không có gì xảy ra. Bật ENV.HalloweenDebug = true để xem lỗi trong console.
do
	local VIM = game:GetService("VirtualInputManager")
	local VU = game:GetService("VirtualUser")
	local RT = ENV.HalloweenRT
	local startedAt = os.clock()
	local SEA = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 }
	local curSea = SEA[ENV.HalloweenPid()]

	local function sec(n) return cfg[n] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function inv(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function notify(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 5) end end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Halloween v19]", err) end
				task.wait(interval)
			end
		end)
	end
	local function hop() if RT.hopServer then RT.hopServer() end end

	-- Bay thẳng tới vị trí (xuyên vật cản). Trong lúc bay engine farm đứng yên (RT.flyBusy)
	local function fly(pos, stop, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		if RT.portalTravel then pcall(RT.portalTravel, pos) end
		RT.flyBusy = true
		local ok, res = pcall(function()
			while os.clock() - t0 < (timeout or 40) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
				local _, hrp = alive()
				if not hrp or (stop and stop()) then return false end
				local delta = pos - hrp.Position
				if delta.Magnitude <= 6 then return true end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			return false
		end)
		RT.flyBusy = false
		return ok and res or false
	end

	local function presentBoss(list)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") then
				for _, n in ipairs(list) do
					if bossNameIs(mb.Name, n) then return mb.Name end
				end
			end
		end
	end

	-- ---------- Boss: Auto Awakened Bosses + Kill Selected Boss ----------
	-- Danh sách boss "thức tỉnh" theo trí nhớ, sửa bằng ENV.HalloweenAwakenedBosses = { "Tên 1", "Tên 2" } trước khi chạy script.
	local AWAKENED = ENV.HalloweenAwakenedBosses or { "Awakened Ice Admiral", "Tide Keeper", "Order", "Darkbeard" }
	local ALIAS = { ["Rip Indra"] = "rip_indra" } -- tên hiển thị trong ô chọn -> tên thật trong workspace.Enemies
	local awDone, awSeen, awNone = false, false, nil
	local function awReset() awDone, awSeen, awNone = false, false, nil end
	Hooks["Auto Awakened Bosses"] = awReset
	Hooks["Awakened Boss Mode"] = awReset

	local prevBoss = RT.bossMode
	RT.bossMode = function()
		local m = prevBoss and prevBoss()
		if m then return m end
		local b = sec("Boss")
		if b["Auto Awakened Bosses"] and not awDone then
			local n = presentBoss(AWAKENED)
			if n then return { mobs = { n } } end
		end
		local fm = cfg.Farm or {}
		if b["Select Boss"] ~= "Off" then -- đã chọn boss: boss xuất hiện là chuyển sang đánh
			local sel = tostring(b["Select Boss"] or "")
			local n = presentBoss({ ALIAS[sel] or sel })
			if n then return { mobs = { n } } end
		end
	end

	every(2, function()
		local b = sec("Boss")
		if not b["Auto Awakened Bosses"] then awSeen, awNone = false, nil return end
		if presentBoss(AWAKENED) then awSeen, awNone = true, nil return end
		if awSeen then -- vừa đánh xong boss
			awSeen = false
			if b["Awakened Boss Mode"] == "Farm Once" then
				awDone = true
				notify("Boss", "Đã đánh xong boss thức tỉnh (Farm Once). Tắt rồi bật lại công tắc để chạy tiếp.")
			end
		end
		if not awDone then
			awNone = awNone or os.clock()
			if b["Awakened Boss Hop"] and os.clock() - startedAt > 15 and os.clock() - awNone > 12 then
				notify("Boss", "Chưa thấy boss thức tỉnh, đổi server...")
				hop()
			end
		end
	end)

	-- ---------- Fruit: Auto Awake Fruit (NPC thức tỉnh trái, server tự từ chối nếu chưa đủ điều kiện) ----------
	every(30, function()
		if sec("Fruit")["Auto Awake Fruit"] then
			inv("Awakener", "Check")
			inv("Awakener", "Awaken")
		end
	end)

	-- ---------- Tìm đối tượng trong map theo tên (tìm sâu, có nhớ kết quả) ----------
	local function norm(s) return (tostring(s):lower():gsub("[%s_%-%.]", "")) end
	local cacheObj = {}
	local function findDeep(label, needles)
		local c = cacheObj[label]
		if c and c.Parent then return c end
		local roots = { workspace:FindFirstChild("Map"), workspace:FindFirstChild("_WorldOrigin"), workspace:FindFirstChild("SeaEvents") }
		for _, root in ipairs(roots) do
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Model") then
						local n = norm(d.Name)
						for _, nd in ipairs(needles) do
							if n:find(nd, 1, true) then cacheObj[label] = d return d end
						end
					end
				end
			end
		end
	end
	local function posOf(o)
		if o:IsA("BasePart") then return o.Position end
		local ok, pv = pcall(function() return o:GetPivot().Position end)
		if ok then return pv end
	end

	-- Mirage (Blue Gear) + Leviathan (Frozen Dimension, Gate): công tắc bật thì bay tới đối tượng
	local GOTO = {
		{ sec = "Mirage", key = "Teleport To Blue Gear", needles = { "bluegear" }, fallback = { "gear" }, label = "Blue Gear" },
		{ sec = "Mirage", key = "Teleport Acient Clock", needles = { "ancientclock", "acientclock", "clock" }, label = "Ancient Clock" },
		{ sec = "Leviathan", key = "Teleport Frozen Dimension", needles = { "frozendimension", "frozen" }, label = "Frozen Dimension" },
		{ sec = "Leviathan", key = "Auto Find Leviathan Gate", needles = { "leviathangate", "levigate" }, label = "Leviathan Gate", hop = true },
		{ sec = "Leviathan", key = "Auto Open Leviathan Gate", needles = { "leviathangate", "levigate" }, label = "Leviathan Gate (mở)", activate = true },
	}
	local function activateAround(pos) -- bấm ProximityPrompt / ClickDetector trong 60 stud quanh cổng
		local map = workspace:FindFirstChild("Map")
		if not map then return end
		local n = 0
		for _, d in ipairs(map:GetDescendants()) do
			if n >= 6 then break end
			if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
				local part = d.Parent
				if part and part:IsA("BasePart") and (part.Position - pos).Magnitude < 60 then
					n = n + 1
					if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, d)
					elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then pcall(fireclickdetector, d) end
				end
			end
		end
	end
	local lastGo, lastMiss = {}, {}
	every(5, function()
		for _, g in ipairs(GOTO) do
			if sec(g.sec)[g.key] then
				local o = findDeep(g.label, g.needles) or (g.fallback and findDeep(g.label .. "2", g.fallback))
				local pos = o and posOf(o)
				if pos then
					if os.clock() - (lastGo[g.label] or -1e9) > 60 then
						lastGo[g.label] = os.clock()
						notify("Dịch chuyển", "Đang bay tới " .. g.label)
						local arrived = fly(pos + Vector3.new(0, 30, 0), function() return not sec(g.sec)[g.key] end, 60)
						if arrived and g.activate then
							task.wait(0.5)
							activateAround(pos)
						end
					end
				else
					if os.clock() - (lastMiss[g.label] or -1e9) > 40 then
						lastMiss[g.label] = os.clock()
						notify("Dịch chuyển", "Chưa thấy " .. g.label .. " ở server này")
					end
					if g.hop and os.clock() - startedAt > 15 then hop() end
				end
			end
		end
	end)

	-- Nhìn trăng: camera xoay về hướng mặt trăng khi bật "Look At Moon" (tab Sự kiện biển > Đảo > Mirage)
	track(RunService.RenderStepped:Connect(function()
		if not gui.Parent or not sec("Mirage")["Look At Moon"] then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local ok, dir = pcall(function() return game:GetService("Lighting"):GetMoonDirection() end)
		if ok and typeof(dir) == "Vector3" and dir.Magnitude > 0 then
			local pos = cam.CFrame.Position
			cam.CFrame = CFrame.lookAt(pos, pos + dir)
		end
	end))

	-- ---------- Leviathan: tìm, đánh ----------
	-- Leviathan nằm trong workspace.SeaBeasts (không nằm trong Enemies) nên không dùng engine farm,
	-- mà tự bay lên trên đầu nó, cầm vũ khí đang chọn ở "Select Weapon" rồi đánh thường (kỹ năng chỉ dùng khi bật "Use Skills + M1").
	local function leviathan()
		local sb = workspace:FindFirstChild("SeaBeasts")
		if not sb then return nil end
		for _, m in ipairs(sb:GetChildren()) do
			if m.Name:lower():find("leviathan", 1, true) then
				local h = m:FindFirstChildWhichIsA("Humanoid", true)
				if not h or h.Health > 0 then
					local part = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
					if part and sec("Leviathan")["Attack Multi Segments Leviathan"] then
						-- v22.8: đánh từng đốt thân còn sống (gần nhất) trước, hết đốt mới dồn vào đầu
						local ch0 = player.Character
						local me = ch0 and ch0:FindFirstChild("HumanoidRootPart")
						local best, bestD
						for _, d in ipairs(m:GetDescendants()) do
							if d:IsA("BasePart") and d.Name:lower():find("segment", 1, true) then
								local sh = d.Parent and d.Parent:FindFirstChildWhichIsA("Humanoid")
								if not sh or sh.Health > 0 then
									local dist = me and (d.Position - me.Position).Magnitude or 0
									if not bestD or dist < bestD then best, bestD = d, dist end
								end
							end
						end
						if best then part = best end
					end
					if part then return m, part end
				end
			end
		end
	end

	local noLevAt, levSeen, lastLevFly = nil, false, -1e9
	every(3, function()
		local lv = sec("Leviathan")
		local m, part = leviathan()
		if m and not levSeen and RT.webhook then RT.webhook("Find Leviathan", "Leviathan đã xuất hiện") end
		local justGone = levSeen and not m
		levSeen = m ~= nil
		if not lv["Auto Find Leviathan"] then noLevAt = nil return end
		if justGone and lv["Multi Find Leviathan"] then -- Multi: đánh xong thì sang server khác ngay, không chờ
			notify("Leviathan", "Xong 1 con, đổi server tìm tiếp...")
			hop()
			return
		end
		if m then
			noLevAt = nil
			if not lv["Auto Attack Leviathan"] and os.clock() - lastLevFly > 90 then
				lastLevFly = os.clock()
				notify("Leviathan", "Đã thấy Leviathan, đang bay tới")
				fly(part.Position + Vector3.new(0, math.clamp(tonumber(lv["Leviathan Fly Height"]) or 60, 20, 200), 0), function() return not sec("Leviathan")["Auto Find Leviathan"] end, 60)
			end
			return
		end
		noLevAt = noLevAt or os.clock()
		if os.clock() - startedAt > 15 and os.clock() - noLevAt > 12 then
			notify("Leviathan", "Chưa có Leviathan, đổi server...")
			hop()
		end
	end)

	-- BẢN 36: "Quay lại khi đi quá 10km": ghi điểm xuất phát của thuyền mình; đi xa hơn 10.000 stud thì đưa thuyền về điểm đó
	do
		local origin
		local function myBoat()
			local boats = workspace:FindFirstChild("Boats")
			if not boats then return nil end
			for _, b in ipairs(boats:GetChildren()) do
				local ow = b:FindFirstChild("Owner")
				if b:IsA("Model") and ow and (ow.Value == player or tostring(ow.Value) == player.Name) then return b end
			end
		end
		every(2, function()
			if not sec("Boat")["Will Back When over 10km"] then origin = nil return end
			local b = myBoat()
			if not b then origin = nil return end
			local pos = b:GetPivot().Position
			if not origin then origin = pos return end
			if (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(origin.X, 0, origin.Z)).Magnitude > 10000 then
				pcall(function() b:PivotTo(CFrame.new(origin + Vector3.new(0, 5, 0))) end)
				notify("Thuyền", "Đã đi quá 10km, đưa thuyền về điểm xuất phát")
			end
		end)
	end

	-- BẢN 36: né kỹ năng Sea Beast / Terror Shark: mất > 5% máu trong 0,2 giây khi có chúng trong 300 stud thì vọt lên 80 stud trong 1,2 giây
	do
		local lastHp, dodgeUntil = nil, 0
		local function threatNear(hrp, se)
			local lists = {}
			local sb, en = workspace:FindFirstChild("SeaBeasts"), workspace:FindFirstChild("Enemies")
			if sb then lists[#lists + 1] = sb:GetChildren() end
			if en then lists[#lists + 1] = en:GetChildren() end
			for _, list in ipairs(lists) do
				for _, m in ipairs(list) do
					local nm = m.Name:lower()
					local want = (se["Auto Dodge Skill Terrorshark"] and nm:find("terror", 1, true)) or (se["Auto Dodge Skill Seabeast"] and (nm:find("seabeast", 1, true) or nm:find("sea beast", 1, true)))
					if want then
						local part = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
						if part and (part.Position - hrp.Position).Magnitude < 300 then return true end
					end
				end
			end
			return false
		end
		every(0.2, function()
			local se = sec("SeaEvent")
			if se["Dodge Only Skill Kameha and Waterbeam"] or not (se["Auto Dodge Skill Seabeast"] or se["Auto Dodge Skill Terrorshark"]) then lastHp = nil return end
			local ch, hrp, hum = alive()
			if not (hrp and hum) then lastHp = nil return end
			local hp = hum.Health
			local dropped = lastHp and (lastHp - hp) > hum.MaxHealth * 0.05
			lastHp = hp
			if not dropped or os.clock() < dodgeUntil or not threatNear(hrp, se) then return end
			dodgeUntil = os.clock() + 2.5
			task.spawn(function()
				local base = hrp.CFrame
				RT.seaDodging = true
				for _ = 1, 12 do
					if not hrp.Parent then break end
					pcall(function()
						hrp.CFrame = base + Vector3.new(0, 80, 0)
						hrp.AssemblyLinearVelocity = Vector3.zero
					end)
					task.wait(0.1)
				end
				RT.seaDodging = false
			end)
		end)
	end

	local function pressKey(name)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc then return end
		pcall(function()
			VIM:SendKeyEvent(true, kc, false, game)
			task.wait(0.06)
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
	local SKILL_KEY = { Melee = "Select Skills Melee", ["Blox Fruit"] = "Select Skills Blox Fruit", Sword = "Select Skills Sword", Gun = "Select Skills Gun" }
	local function matchTool(t, want) -- want = "name:chữ" (tìm theo tên tool) hoặc loại vũ khí (ToolTip)
		if want:sub(1, 5) == "name:" then return t.Name:lower():find(want:sub(6), 1, true) ~= nil end
		return t.ToolTip == want
	end
	task.spawn(function()
		local active, equipped = false, nil
		local lastClick, lastSkill, si = 0, 0, 0
		while gui.Parent do
			local lv = sec("Leviathan")
			local m, part
			if lv["Auto Attack Leviathan"] then m, part = leviathan() end
			local ch, hrp, hum = alive()
			if m and part and hrp and hum then
				local sf = sec("Setting Farm")
				local want = (lv["Use DragonStorm Leviathan"] and "name:dragonstorm") or (lv["Use Click M1 Skull Guitar Leviathan"] and "name:skull guitar")
					or (lv["Use Click M1 Fruit Leviathan"] and "Blox Fruit") or (sf["Select Weapon"] or "Melee")
				local target = part.Position + Vector3.new(0, math.clamp(tonumber(lv["Leviathan Fly Height"]) or 60, 20, 200), 0)
				if (hrp.Position - target).Magnitude > 250 then
					fly(target, function() return not sec("Leviathan")["Auto Attack Leviathan"] end, 60)
				else
					active = true
					RT.flyBusy = true -- engine farm đứng yên, không kéo nhân vật đi chỗ khác
					pcall(function()
						hrp.CFrame = CFrame.lookAt(target, part.Position)
						hrp.AssemblyLinearVelocity = Vector3.zero
					end)
					local held = ch:FindFirstChildOfClass("Tool")
					if not (held and matchTool(held, want)) then
						local bp = player:FindFirstChildOfClass("Backpack")
						if bp then
							for _, t in ipairs(bp:GetChildren()) do
								if t:IsA("Tool") and matchTool(t, want) then
									pcall(function() hum:EquipTool(t) end)
									equipped = t
									break
								end
							end
						end
						held = ch:FindFirstChildOfClass("Tool")
					end
					if held and matchTool(held, want) then
						local now = os.clock()
						if now - lastClick > 0.03 then
							lastClick = now
							if (sf["M1 No Click"] ~= false) and RT.m1Hit then
								RT.m1Hit(held, 80) -- M1 không click chuột ảo
							else
								pcall(function() held:Activate() end)
							end
						end
						if sf["Use Skills + M1"] and now - lastSkill > 0.4 then
							local set = sec("Skills")[SKILL_KEY[want] or ""] or {}
							local keys = {}
							for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do if set[k] then keys[#keys + 1] = k end end
							if #keys > 0 then
								lastSkill = now
								si = si % #keys + 1
								task.spawn(pressKey, keys[si])
							end
						end
					end
				end
				RunService.Heartbeat:Wait()
			else
				if active then -- Leviathan hết / tắt công tắc: trả quyền cho engine farm, cất vũ khí do mình cầm
					active = false
					RT.flyBusy = false
					if equipped then
						local _, _, h2 = alive()
						if h2 then pcall(function() h2:UnequipTools() end) end
						equipped = nil
					end
				end
				task.wait(0.3)
			end
		end
	end)

	-- ---------- v22.8: Leviathan đầy đủ (Spy -> thuyền -> Frozen Dimension -> đánh đốt thân -> bắn tim -> giao tim) ----------
	-- CHƯA chạy thử trong game: tên remote / tên object theo trí nhớ về Blox Fruits. Sai thì chỉnh ở bảng LV bên dưới.
	-- Bật ENV.HalloweenDebug = true để xem lỗi.
	do
		local LV = {
			SpyRemote = { "InfoLeviathan", ENV.HalloweenSpyArg or "1" }, -- lệnh hỏi/hối lộ Spy (tốn Fragments)
			SpyCooldown = 25, -- giây giữa 2 lần hỏi Spy (tránh tốn Fragments liên tục)
			SpyMax = 6, -- tối đa số lần hỏi mỗi server
			SeatTries = 3,
			HeartNeedles = { "leviathanheart", "leviathan heart", "heart" },
			ZoneDistance = 2000, -- stud mỗi cấp biển, cấp 6 = ???? (Danger Level 6)
			DeliverRadius = 350, -- tới gần đích bao nhiêu stud thì coi như đã về
		}
		local function lvSec() return sec("Leviathan") end
		local function anyOn(...)
			local l, m, b = lvSec(), sec("Misc"), sec("Boat")
			for _, k in ipairs({ ... }) do
				if l[k] or m[k] or b[k] then return true end
			end
			return false
		end
		local function mapFind(...) -- tìm trong workspace.Map theo từ khoá
			local map = workspace:FindFirstChild("Map")
			if not map then return nil end
			for _, c in ipairs(map:GetChildren()) do
				local n = c.Name:lower()
				for _, w in ipairs({ ... }) do if n:find(w, 1, true) then return c end end
			end
		end
		local function posOfObj(o)
			if not o then return nil end
			if o:IsA("BasePart") then return o.Position end
			if o:IsA("Model") then return o:GetPivot().Position end
			local p = o:FindFirstChildWhichIsA("BasePart", true)
			return p and p.Position
		end
		local function myBoatLV()
			local boats = workspace:FindFirstChild("Boats")
			if not boats then return nil end
			for _, b in ipairs(boats:GetChildren()) do
				local o = b:FindFirstChild("Owner")
				if b:IsA("Model") and o and (o.Value == player or tostring(o.Value) == player.Name) then return b end
			end
		end
		local function seatOfLV(b) return b and (b:FindFirstChildWhichIsA("VehicleSeat", true) or b:FindFirstChildWhichIsA("Seat", true)) end
		local function levPresent() return leviathan() ~= nil end
		local function frozenPresent() return mapFind("frozen") ~= nil end
		RT.levSpyFound = false

		-- (1) Spy: bay lên Tiki Outpost, hỏi/hối lộ NPC Spy cho tới khi báo thấy Leviathan (hoặc Frozen Dimension đã mở)
		local spyCount, lastSpy, spyServer = 0, -1e9, game.JobId
		local function findSpyNPC()
			local roots = { workspace:FindFirstChild("NPCs"), workspace:FindFirstChild("Map") }
			for _, r in ipairs(roots) do
				if r then
					for _, d in ipairs(r:GetDescendants()) do
						if d:IsA("Model") and d.Name:lower():find("spy", 1, true) and not d.Name:lower():find("military", 1, true) then return d end
					end
				end
			end
		end
		every(2, function()
			if not (anyOn("Auto Buy Spy", "Auto Start Leviathan")) then return end
			if spyServer ~= game.JobId then spyServer, spyCount = game.JobId, 0 end
			if levPresent() or frozenPresent() then
				if not RT.levSpyFound then notify("Spy", "Đã thấy Leviathan / Frozen Dimension, dừng mua tin") end
				RT.levSpyFound = true
				return
			end
			RT.levSpyFound = false
			if spyCount >= LV.SpyMax or os.clock() - lastSpy < LV.SpyCooldown then return end
			local _, hrp = alive()
			if not hrp then return end
			local npc = findSpyNPC()
			local p = posOfObj(npc)
			if p and (hrp.Position - p).Magnitude > 60 then
				fly(p + Vector3.new(0, 6, 0), function() return not anyOn("Auto Buy Spy", "Auto Start Leviathan") end, 60)
			end
			lastSpy = os.clock()
			spyCount = spyCount + 1
			local ok, res = inv(LV.SpyRemote[1], LV.SpyRemote[2])
			notify("Spy", ("Đã hỏi Spy lần %d/%d"):format(spyCount, LV.SpyMax) .. (type(res) == "string" and (": " .. res:sub(1, 60)) or ""))
		end)

		-- (2)+(4b) Lái thuyền: tới Frozen Dimension (nếu mở) hoặc ra vùng biển cấp 6 để tìm đảo băng; sau khi lấy tim thì chở tim về đảo
		local origin
		local function seatMe(boat)
			local ch, hrp, hum = alive()
			local seat = seatOfLV(boat)
			if not (hrp and hum and seat) then return false end
			if hum.SeatPart ~= seat then pcall(function() hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0) end) task.wait(0.15) end
			return true
		end
		local function driveToward(boat, target, speed, targetY)
			local root = boat.PrimaryPart or seatOfLV(boat)
			if not root then return 1e9 end
			local pos = root.Position
			local flat = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
			local dt = RunService.Heartbeat:Wait()
			pcall(function()
				local cur = boat:GetPivot().Position
				local dy = targetY and (targetY - cur.Y) * math.min(1, dt * 3) or 0 -- nâng / hạ thuyền từ từ
				local near = flat.Magnitude < 5
				local step = near and Vector3.zero or flat.Unit * math.min(flat.Magnitude, speed * math.min(dt, 0.1))
				local np = cur + step + Vector3.new(0, dy, 0)
				boat:PivotTo(CFrame.lookAt(np, np + (near and boat:GetPivot().LookVector or flat.Unit)))
			end)
			return flat.Magnitude
		end
		-- quái biển (Sea Beast / Terror Shark ...) gần thuyền => cần bay cao hơn và nâng thuyền lên
		local function seaThreatNear(pos, range)
			for _, folder in ipairs({ workspace:FindFirstChild("SeaBeasts"), workspace:FindFirstChild("Enemies") }) do
				if folder then
					for _, m in ipairs(folder:GetChildren()) do
						local nm = m.Name:lower()
						if not nm:find("leviathan", 1, true) and (nm:find("seabeast", 1, true) or nm:find("sea beast", 1, true) or nm:find("terror", 1, true) or nm:find("shark", 1, true) or nm:find("piranha", 1, true)) then
							local h = m:FindFirstChildWhichIsA("Humanoid", true)
							local part = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
							if part and (not h or h.Health > 0) and (part.Position - pos).Magnitude < range then return true end
						end
					end
				end
			end
			return false
		end
		-- Chế độ lái: nhân vật NGỒI Ở GHẾ LÁI để lái thuyền; né đá / đảo / quái biển bằng cách nâng cả thuyền lên
		--  * Còn gần đảo xuất phát (chưa ra tới biển cấp 1): nâng thuyền lên để không vướng đảo
		--  * Ra tới biển cấp 1: hạ thuyền xuống mặt nước
		--  * Có quái biển: nâng thuyền cao hơn nữa; hết quái mới hạ thuyền xuống lại
		local waterY, hoverOrigin
		local function hoverMe(boat)
			local root = boat.PrimaryPart or seatOfLV(boat)
			if not root or not seatMe(boat) then return false end -- ngồi vào ghế lái (tự ngồi lại nếu bị văng ra)
			local bp = root.Position
			waterY = waterY or bp.Y
			hoverOrigin = hoverOrigin or bp
			local flatD = (Vector3.new(bp.X, 0, bp.Z) - Vector3.new(hoverOrigin.X, 0, hoverOrigin.Z)).Magnitude
			local beast = seaThreatNear(bp, 600)
			local inSea1 = flatD > LV.ZoneDistance
			local lift = beast and 160 or (not inSea1 and 90 or 0)
			RT.levBoatY = waterY + lift
			if beast and not RT.levBeastWarned then RT.levBeastWarned = true notify("Leviathan", "Có quái biển, nâng thuyền lên cao để né") end
			if not beast then RT.levBeastWarned = false end
			return true
		end
		local function deliverTarget()
			local dest = lvSec()["Leviathan Heart Destination"] or "Tiki"
			local o = dest:lower():find("hydra", 1, true) and mapFind("hydra") or mapFind("tiki")
			return posOfObj(o)
		end
		RT.levHeartTaken = false
		task.spawn(function()
			while gui.Parent do
				local lv, bt, se = lvSec(), sec("Boat"), sec("SeaEvent")
				local sailWanted = (lv["Auto Start Leviathan"] or bt["Tween Boat To Frozen Dimension"] or lv["Auto Find Leviathan Gate"])
					and not (se["Auto Sea Event"] or se["Auto Enter Sea Event"]) and not RT.seaFighting
				local deliverWanted = (lv["Auto Deliver Leviathan Heart"] or bt["Drive Boat To Hydra"]) and RT.levHeartTaken
				if sailWanted or deliverWanted then
					local boat = myBoatLV()
					if not boat then
						if (bt["Auto Buy Boat Beast Hunter"] or lv["Auto Start Leviathan"]) and bt["Auto Buy Boat Beast Hunter"] ~= false then
							inv("BuyBoat", "BeastHunter") -- giống khối mua thuyền có sẵn
						end
						task.wait(3)
					elseif RT.levAttacking then
						task.wait(0.5) -- đang đánh: đứng yên
					elseif hoverMe(boat) then
						local speed = math.clamp(tonumber(bt["Speed Boat Auto Drive"]) or 300, 50, 600)
						local target
						if deliverWanted then
							target = deliverTarget()
						else
							local fz = mapFind("frozen")
							target = posOfObj(fz)
						end
						if target then
							local d = driveToward(boat, target, speed, RT.levBoatY)
							if deliverWanted and d < LV.DeliverRadius then
								RT.levHeartTaken = false
								notify("Leviathan", "Đã chở tim về đảo")
							elseif (not deliverWanted) and d < 400 then
								-- tới đảo băng: hạ thuyền, đặt nhân vật lên ghế, tắt chức năng tự lái và thông báo
								lv["Auto Start Leviathan"] = false
								bt["Tween Boat To Frozen Dimension"] = false
								lv["Auto Find Leviathan Gate"] = false
								pcall(function() local c = boat:GetPivot().Position boat:PivotTo(CFrame.new(c.X, waterY or c.Y, c.Z)) end)
								waterY, hoverOrigin, origin = nil, nil, nil
								RT.levBoatY = nil
								seatMe(boat)
								notify("Leviathan", "Đã tới đảo băng (Frozen Dimension), đã tắt tự lái thuyền")
							end
						elseif sailWanted then
							-- chưa thấy đảo băng: lái thẳng ra vùng biển cấp 6 theo hướng đã chọn
							local root = boat.PrimaryPart or seatOfLV(boat)
							origin = origin or (root and root.Position)
							local dirName = tostring(lv["Levi Find Direction"] or "Left")
							local cf = root and root.CFrame
							local dir = cf and (dirName == "Right" and cf.RightVector or dirName == "Left" and -cf.RightVector or cf.LookVector)
							if dir then
								local far = Vector3.new(origin.X, 0, origin.Z) + Vector3.new(dir.X, 0, dir.Z).Unit * (6 * LV.ZoneDistance)
								local d = driveToward(boat, far, speed, RT.levBoatY)
								if d < 50 then origin = nil task.wait(1) end
							end
						else
							task.wait(0.5)
						end
					else
						task.wait(0.5)
					end
				else
					origin, waterY, hoverOrigin, RT.levBoatY = nil, nil, nil, nil
					task.wait(0.5)
				end
			end
		end)

		-- (3b) Theo dõi Leviathan: khi con boss biến mất sau khi đã đánh -> coi như lấy được tim để chở về
		do
			local seenAlive = false
			every(1, function()
				local lv = lvSec()
				if levPresent() then
					seenAlive = true
					RT.levAttacking = lv["Auto Attack Leviathan"] and true or false
				else
					RT.levAttacking = false
					if seenAlive then
						seenAlive = false
						if lv["Auto Fire Shoot Heart Leviathan"] or lv["Auto Deliver Leviathan Heart"] then
							RT.levHeartTaken = true
							RT.levKilledAt = os.clock()
							notify("Leviathan", "Boss đã chết, đang xử lý tim")
						end
					end
				end
			end)
		end

		-- (4a) Bắn lao vào tim Leviathan khi boss chết
		local function findHeart()
			for _, root in ipairs({ workspace:FindFirstChild("SeaBeasts"), workspace:FindFirstChild("Map"), workspace:FindFirstChild("Boats") }) do
				if root then
					for _, d in ipairs(root:GetDescendants()) do
						local n = d.Name:lower()
						if (d:IsA("BasePart") or d:IsA("Model")) and (n:find("leviathanheart", 1, true) or n:find("leviathan heart", 1, true) or (n == "heart")) then
							return d
						end
					end
				end
			end
		end
		every(0.4, function()
			if not (lvSec()["Auto Fire Shoot Heart Leviathan"] and RT.levHeartTaken) then return end
			if os.clock() - (RT.levKilledAt or 0) > 90 then RT.levHeartTaken = lvSec()["Auto Deliver Leviathan Heart"] and RT.levHeartTaken or false return end
			local heart = findHeart()
			local p = posOfObj(heart)
			local ch, hrp, hum = alive()
			local cam = workspace.CurrentCamera
			if not (p and hrp and hum and cam) then return end
			-- cầm cây lao (Harpoon) nếu có trong hành trang
			local held = ch:FindFirstChildOfClass("Tool")
			if not (held and held.Name:lower():find("harpoon", 1, true)) then
				local bp = player:FindFirstChildOfClass("Backpack")
				if bp then
					for _, t in ipairs(bp:GetChildren()) do
						if t:IsA("Tool") and t.Name:lower():find("harpoon", 1, true) then pcall(function() hum:EquipTool(t) end) break end
					end
				end
			end
			-- quay camera nhìn tim rồi bắn: dùng Activate của tool, không có tool thì click giữa màn hình
			pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, p) end)
			local tool = ch:FindFirstChildOfClass("Tool")
			if tool then pcall(function() tool:Activate() end)
			else
				local vp = cam.ViewportSize
				pcall(function()
					VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 0)
					task.wait(0.05)
					VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 0)
				end)
			end
		end)
	end

	-- ---------- Auto Pirate Raid ----------
	-- Nhận biết raid: (1) thông báo trên màn hình có chữ "pirate" + raid/attack/invade, (2) quái trong workspace.Enemies có tên khớp
	-- ENV.HalloweenPirateRaidMobs (mặc định rất ngắn, hãy sửa theo tên quái thật khi chạy thử). Khi raid đang diễn ra:
	-- bay tới Port Town (Sea 3; đổi điểm bằng ENV.HalloweenPirateRaidSpot = Vector3.new(x, y, z)) rồi đánh kiểu Aura (engine farm).
	local PORT_TOWN = ENV.HalloweenPirateRaidSpot or Vector3.new(-290, 6, 5343)
	local PIRATE_MOBS = ENV.HalloweenPirateRaidMobs or { "pirate raid", "raid pirate" }
	local pirateUntil, lastPirateSeen, scouted = 0, os.clock(), false
	local function pirateActive() return os.clock() < pirateUntil end
	local function pirateGui()
		local pg = player:FindFirstChild("PlayerGui")
		local nf = pg and pg:FindFirstChild("Notifications")
		if not nf then return false end
		for _, d in ipairs(nf:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
				local t = d.Text:lower()
				if t:find("pirate", 1, true) and (t:find("raid", 1, true) or t:find("attack", 1, true) or t:find("invad", 1, true)) then
					return true
				end
			end
		end
		return false
	end
	local function enemiesNear(pos, range, tokens) -- tokens = nil: bất kỳ quái nào còn sống
		local en = workspace:FindFirstChild("Enemies")
		if not en then return false end
		for _, mb in ipairs(en:GetChildren()) do
			local h, r = mb:FindFirstChildOfClass("Humanoid"), mb:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 and (r.Position - pos).Magnitude <= range then
				if not tokens then return true end
				local n = mb.Name:lower()
				for _, t in ipairs(tokens) do
					if n:find(t, 1, true) then return true end
				end
			end
		end
		return false
	end

	local prevRaid = RT.raidMode
	RT.raidMode = function()
		local r = prevRaid and prevRaid()
		if r then return r end
		if sec("Raid")["Auto Pirate Raid"] and pirateActive() then return { aura = true } end
	end

	every(2, function()
		local rd = sec("Raid")
		if not rd["Auto Pirate Raid"] then pirateUntil = 0 return end
		local _, hrp = alive()
		if not hrp then return end
		if pirateGui() or enemiesNear(hrp.Position, 600, PIRATE_MOBS) then
			if not pirateActive() then notify("Pirate Raid", "Phát hiện Pirate Raid, đang tới đánh") end
			pirateUntil = os.clock() + 180
			lastPirateSeen = os.clock()
		end
		if pirateActive() then
			local atSpot = (hrp.Position - PORT_TOWN).Magnitude
			if (curSea == 3 or ENV.HalloweenPirateRaidSpot) and atSpot > 400 then
				fly(PORT_TOWN + Vector3.new(0, 40, 0), function() return not sec("Raid")["Auto Pirate Raid"] end, 60)
			elseif not enemiesNear(hrp.Position, 600) and os.clock() - lastPirateSeen > 30 then
				pirateUntil = 0 -- hết quái 30 giây: coi như raid đã xong
				notify("Pirate Raid", "Pirate Raid đã kết thúc")
			end
		elseif rd["Hop Find Pirate Raid"] and os.clock() - startedAt > 20 then
			if curSea == 3 and not scouted then
				scouted = true -- vào server mới: ghé Port Town xem 1 lần rồi mới quyết định đổi server
				fly(PORT_TOWN + Vector3.new(0, 40, 0), function() return not sec("Raid")["Hop Find Pirate Raid"] end, 60)
				task.wait(8)
			else
				notify("Pirate Raid", "Chưa có Pirate Raid, đổi server...")
				hop()
			end
		end
	end)
end

-- ===== v20: Nhiệm vụ (Bartilo / Citizen / ăn trái) + Sea Event tự đánh + bổ sung Leviathan =====
-- Quest: dùng engine nhận nhiệm vụ của farm (cần bật "Auto Accept Quest Level"), tiến độ hỏi server bằng remote *QuestProgress.
-- Sea Event: tự mua thuyền + chạy ra biển (khối Sea Event phía trên) + khối này bay lên đánh Sea Beast / tàu hải tặc.
-- Remote, tên object, thứ tự bước theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game. Bật ENV.HalloweenDebug = true để xem lỗi.
do
	local VIM = game:GetService("VirtualInputManager")
	local VU = game:GetService("VirtualUser")
	local RT = ENV.HalloweenRT
	local startedAt = os.clock()
	local SEA = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 }
	local curSea = SEA[ENV.HalloweenPid()]

	local function sec(n) return cfg[n] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function inv(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function notify(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 5) end end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Halloween v20]", err) end
				task.wait(interval)
			end
		end)
	end
	local function presentBoss(list)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") then
				for _, n in ipairs(list) do
					if bossNameIs(mb.Name, n) then return mb.Name end
				end
			end
		end
	end
	local function fly(pos, stop, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		if RT.portalTravel then pcall(RT.portalTravel, pos) end
		RT.flyBusy = true
		local ok, res = pcall(function()
			while os.clock() - t0 < (timeout or 40) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
				local _, hrp = alive()
				if not hrp or (stop and stop()) then return false end
				local delta = pos - hrp.Position
				if delta.Magnitude <= 6 then return true end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			return false
		end)
		RT.flyBusy = false
		return ok and res or false
	end

	-- ---------- Nhiệm vụ nhiều bước ----------
	-- Bartilo (Sea 2): 0 = chưa làm -> nhận nhiệm vụ đánh Swan Pirate; 1 = đánh boss Jeremy; 2 = chạm các bệ (plate) ở Dressrosa.
	-- Citizen (Sea 2): 0 = nhiệm vụ Forest Pirate; 1 = đánh Captain Elephant.
	-- Số bước lấy từ remote BartiloQuestProgress / CitizenQuestProgress (giá trị trả về theo trí nhớ, sai thì chỉ không làm gì).
	local qs = { bart = nil, cit = nil }
	local lastWarn = -1e9
	every(5, function()
		local q = sec("Quest")
		qs.bart, qs.cit = nil, nil
		if curSea ~= 2 then return end
		local need = q["Auto Bartilo Quest"] or q["Auto Citizen Quest"]
		if need and not (cfg.Farm or {})["Auto Accept Quest Level"] and os.clock() - lastWarn > 60 then
			lastWarn = os.clock()
			notify("Nhiệm vụ", "Hãy bật \"Auto Accept Quest Level\" ở tab Farm để script nhận nhiệm vụ.")
		end
		if q["Auto Bartilo Quest"] then
			local ok, res = inv("BartiloQuestProgress", "Bartilo")
			if ok then qs.bart = tonumber(res) end
		end
		if q["Auto Citizen Quest"] then
			local ok, res = inv("CitizenQuestProgress", "Citizen")
			if ok then qs.cit = tonumber(res) end
		end
	end)

	-- Bartilo bước 2: chạm các bệ trên map
	every(3, function()
		if not (sec("Quest")["Auto Bartilo Quest"] and curSea == 2 and qs.bart == 2) then return end
		local map = workspace:FindFirstChild("Map")
		local _, hrp = alive()
		if not map or not hrp or type(firetouchinterest) ~= "function" then return end
		local n = 0
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("BasePart") and d.Name:lower():find("plate", 1, true) and n < 12 then
				n = n + 1
				pcall(firetouchinterest, hrp, d, 0)
				pcall(firetouchinterest, hrp, d, 1)
			end
		end
	end)

	local prevRaid = RT.raidMode
	RT.raidMode = function()
		local r = prevRaid and prevRaid()
		if r then return r end
		local q = sec("Quest")
		if curSea ~= 2 then return nil end
		if q["Auto Bartilo Quest"] and qs.bart then
			if qs.bart == 0 then
				return { quest = { 850, "BartiloQuest", 1, "Swan Pirate" }, mobs = { "Swan Pirate" } }
			elseif qs.bart == 1 then
				local n = presentBoss({ "Jeremy" })
				if n then return { mobs = { n } } end
			end
		end
		if q["Auto Citizen Quest"] and qs.cit then
			if qs.cit == 0 then
				return { quest = { 1800, "CitizenQuest", 1, "Forest Pirate" }, mobs = { "Forest Pirate" } }
			elseif qs.cit == 1 then
				local n = presentBoss({ "Captain Elephant" })
				if n then return { mobs = { n } } end
			end
		end
	end

	-- Ăn trái ("Auto Eat Fruit To Do Quest"): chỉ ăn trái có tên chứa "Eat Fruit Name" (để trống = không ăn, tránh ăn nhầm trái xịn)
	every(6, function()
		local q = sec("Quest")
		if not q["Auto Eat Fruit To Do Quest"] then return end
		local want = tostring(q["Eat Fruit Name"] or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
		if want == "" then return end
		local _, _, hum = alive()
		if not hum then return end
		for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.Name:find("Fruit") and t.Name:lower():find(want, 1, true) then
						local er = t:FindFirstChild("EatRemote")
						if er then
							pcall(function() hum:EquipTool(t) end)
							task.wait(0.4)
							pcall(function()
								if er:IsA("RemoteFunction") then er:InvokeServer() else er:FireServer() end
							end)
							notify("Nhiệm vụ", "Đã ăn " .. t.Name)
							return
						end
					end
				end
			end
		end
	end)

	-- ---------- Sea Event: bay lên đánh Sea Beast / tàu hải tặc ----------
	local function matchTool(t, want)
		if want:sub(1, 5) == "name:" then return t.Name:lower():find(want:sub(6), 1, true) ~= nil end
		return t.ToolTip == want
	end
	local function partOf(m)
		return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
	end
	local function nearestSeaTarget(hrp)
		local se = sec("SeaEvent")
		local best, bd
		local function consider(m, kind)
			local part = partOf(m)
			if not part then return end
			local d = hrp and (part.Position - hrp.Position).Magnitude or 0
			if not bd or d < bd then best, bd = { model = m, part = part, kind = kind }, d end
		end
		if not se["Only Farm Ship Brigade"] then
			local sb = workspace:FindFirstChild("SeaBeasts")
			if sb then
				for _, m in ipairs(sb:GetChildren()) do
					local h = m:FindFirstChildWhichIsA("Humanoid", true)
					if not h or h.Health > 0 then consider(m, "beast") end
				end
			end
		end
		local boats = workspace:FindFirstChild("Boats")
		if boats then
			for _, b in ipairs(boats:GetChildren()) do
				local o = b:FindFirstChild("Owner")
				local mine = o and (o.Value == player or o.Value == player.Name)
				if not mine and b.Name:lower():find("brigade", 1, true) then consider(b, "boat") end
			end
		end
		local en = workspace:FindFirstChild("Enemies")
		if en then
			for _, mb in ipairs(en:GetChildren()) do
				local h = mb:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 and mb.Name:lower():find("brigade", 1, true) then consider(mb, "boat") end
			end
		end
		return best
	end
	RT.seaEventPresent = function() return nearestSeaTarget(nil) ~= nil end

	local function seaWeapon(kind)
		local se = sec("SeaEvent")
		se["Only Farm Ship Brigade"] = se["Select Sea Events"] ~= "Ship Brigade + Sea Beast"
		if kind == "boat" and se["Auto Change Dragonstorm When Kill Boat"] then return "name:dragonstorm" end
		if se["Auto Change Dragonstorm With Skull Guitar"] then
			return (os.clock() % 10 < 5) and "name:dragonstorm" or "name:skull guitar"
		end
		if se["Use Dragonstorm For Sea Event"] then return "name:dragonstorm" end
		if se["Use Click M1 Skull Guitar For Sea Event"] then return "name:skull guitar" end
		if se["Use Click M1 Fruit For Sea Event"] then return "Blox Fruit" end
		local pick = se["Select Weapons Use Skill"]
		if pick and pick ~= "Farm Weapon" then return pick end
		return sec("Setting Farm")["Select Weapon"] or "Melee"
	end
	local SKILL_KEY = { Melee = "Select Skills Melee", ["Blox Fruit"] = "Select Skills Blox Fruit", Sword = "Select Skills Sword", Gun = "Select Skills Gun" }
	local function pressKey(name)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc then return end
		pcall(function()
			VIM:SendKeyEvent(true, kc, false, game)
			task.wait(0.06)
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
	task.spawn(function()
		local active, equipped = false, nil
		local lastClick, lastSkill, si = 0, 0, 0
		while gui.Parent do
			local se = sec("SeaEvent")
			local ch, hrp, hum = alive()
			local tg = (se["Auto Sea Event"] and hrp) and nearestSeaTarget(hrp) or nil
			if tg and hrp and hum then
				local sf = sec("Setting Farm")
				local want = seaWeapon(tg.kind)
				local target = tg.part.Position + Vector3.new(0, math.clamp(tonumber(se["Sea Event Fly Height"]) or 60, 20, 200), 0)
				if (hrp.Position - target).Magnitude > 250 then
					RT.seaFighting = true
					fly(target, function() return not sec("SeaEvent")["Auto Sea Event"] end, 60)
				else
					active = true
					RT.seaFighting, RT.flyBusy = true, true -- dừng engine farm và phần lái thuyền tự động
					if hum.SeatPart then hum.Sit = false; hum.Jump = true end
					if not RT.seaDodging then
						pcall(function()
							hrp.CFrame = CFrame.lookAt(target, tg.part.Position)
							hrp.AssemblyLinearVelocity = Vector3.zero
						end)
					end
					local held = ch:FindFirstChildOfClass("Tool")
					if not (held and matchTool(held, want)) then
						local bp = player:FindFirstChildOfClass("Backpack")
						if bp then
							for _, t in ipairs(bp:GetChildren()) do
								if t:IsA("Tool") and matchTool(t, want) then
									pcall(function() hum:EquipTool(t) end)
									equipped = t
									break
								end
							end
						end
						held = ch:FindFirstChildOfClass("Tool")
					end
					if held and matchTool(held, want) then
						local now = os.clock()
						if now - lastClick > 0.03 then
							lastClick = now
							if (sf["M1 No Click"] ~= false) and RT.m1Hit then
								RT.m1Hit(held, 80) -- M1 không click chuột ảo
							else
								pcall(function() held:Activate() end)
							end
						end
						if sf["Use Skills + M1"] and now - lastSkill > 0.4 then
							local set = sec("Skills")[SKILL_KEY[want] or ""] or {}
							local keys = {}
							for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do if set[k] then keys[#keys + 1] = k end end
							if #keys > 0 then
								lastSkill = now
								si = si % #keys + 1
								task.spawn(pressKey, keys[si])
							end
						end
					end
				end
				RunService.Heartbeat:Wait()
			else
				if active or RT.seaFighting then
					active = false
					RT.seaFighting, RT.flyBusy = false, false
					if equipped then
						local _, _, h2 = alive()
						if h2 then pcall(function() h2:UnequipTools() end) end
						equipped = nil
					end
				end
				task.wait(0.4)
			end
		end
	end)
end

-- ===== v17: Sea Event bổ sung =====
-- Reset nhân vật để mua thuyền / dịch chuyển thuyền khi biển động / sửa thuyền / đi cùng bạn / né chỉ Kameha + Water Beam.
-- Tên object và cờ "biển động" theo đoán từ game (chưa chạy thử): sai thì chỉnh ở bảng KEYS / hàm roughSea bên dưới.
do
	local RT = ENV.HalloweenRT
	local PlayersS = game:GetService("Players")
	local function sec(n) return cfg[n] or {} end
	local function notify(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 5) end end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Halloween v17 sea]", err) end
				task.wait(interval)
			end
		end)
	end
	local function ownerOf(b)
		local o = b:FindFirstChild("Owner")
		if not o then return nil end
		local v = o.Value
		if typeof(v) == "Instance" then return v end
		if type(v) == "string" then return PlayersS:FindFirstChild(v) end
	end
	local function myBoat()
		local f = workspace:FindFirstChild("Boats")
		if not f then return nil end
		for _, b in ipairs(f:GetChildren()) do
			if ownerOf(b) == player then return b end
		end
	end
	local function boatHealthPct(b)
		local h = b:FindFirstChildWhichIsA("Humanoid", true)
		if h and h.MaxHealth > 0 then return h.Health / h.MaxHealth * 100 end
		local hv, mv = b:FindFirstChild("Health"), b:FindFirstChild("MaxHealth")
		if hv and mv and tonumber(hv.Value) and tonumber(mv.Value) and tonumber(mv.Value) > 0 then
			return tonumber(hv.Value) / tonumber(mv.Value) * 100
		end
	end
	local function dealerPos() -- NPC bán thuyền (cần đứng gần mới mua được)
		local f = workspace:FindFirstChild("NPCs")
		if not f then return nil end
		for _, n in ipairs(f:GetChildren()) do
			local l = n.Name:lower()
			if l:find("boat", 1, true) and (l:find("dealer", 1, true) or l:find("luxury", 1, true)) then
				local ok, cf = pcall(function() return n:GetPivot() end)
				if ok then return cf.Position end
			end
		end
	end
	local BOAT_CAND = { ["Beast Hunter"] = { "BeastHunter", "Beast Hunter" }, ["Dinghy"] = { "Dinghy" }, ["Sloop"] = { "Sloop" }, ["Guardian"] = { "Guardian" } }
	local function buyBoatNow()
		local r = getRemote("CommF_") or getRemote("CommonF")
		if not r then return end
		local cands = BOAT_CAND[sec("SeaEvent")["Select Boat"]] or { "BeastHunter" }
		for _, id in ipairs(cands) do
			pcall(function() r:InvokeServer("BuyBoat", id) end)
			task.wait(1.2)
			if myBoat() then return true end
		end
	end

	-- 1) Reset nhân vật để mua thuyền: chưa có thuyền mà đang ở xa NPC bán thuyền -> reset để hồi sinh ở Tiki (gần NPC), rồi mua.
	--    Hồi sinh xong vẫn ở xa NPC thì tự dịch tới NPC. Mỗi chu kỳ mua chỉ reset 1 lần.
	do
		local didReset, lastReset = false, 0
		every(1, function()
			local se, bt = sec("SeaEvent"), sec("Boat")
			local need = (se["Auto Sea Event"] or se["Auto Buy Selected Boat"] or se["Auto Enter Sea Event"]) and not se["Auto Sea Event With Friend"]
			if not need or myBoat() then didReset = false return end
			if RT.seaFighting then return end
			local _, hrp, hum = alive()
			if not hrp then return end
			local dp = dealerPos()
			local far = dp and (hrp.Position - dp).Magnitude > 60
			if bt["Reset Character Buy Boat"] and not didReset and (not dp or far) and os.clock() - lastReset > 20 then
				didReset, lastReset = true, os.clock()
				notify("Thuyền", "Reset nhân vật để hồi sinh ở Tiki rồi mua thuyền")
				hum.Health = 0
				return
			end
			if far then
				hrp.CFrame = CFrame.new(dp + Vector3.new(0, 3, 8))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
		end)
	end

	-- 2) Biển động: thuyền bị nghiêng mạnh > 1,5 giây (hoặc game đặt cờ "rough") thì đưa thuyền sang vị trí khác
	do
		local function roughFlag()
			for _, o in ipairs({ workspace, game:GetService("ReplicatedStorage"), game:GetService("Lighting") }) do
				for k, v in pairs(o:GetAttributes()) do
					if tostring(k):lower():find("rough", 1, true) and v then return true end
				end
			end
			return false
		end
		local tiltSince, lastTp = nil, 0
		every(0.5, function()
			if not sec("Boat")["Teleport Boat Other CFrame if Rough Sea"] then tiltSince = nil return end
			local b = myBoat()
			if not b then tiltSince = nil return end
			local piv = b:GetPivot()
			local tilt = math.deg(math.acos(math.clamp(piv.UpVector.Y, -1, 1)))
			if tilt > 22 then tiltSince = tiltSince or os.clock() else tiltSince = nil end
			local rough = roughFlag() or (tiltSince and os.clock() - tiltSince > 1.5)
			if not rough or os.clock() - lastTp < 15 then return end
			lastTp = os.clock()
			local ang = math.random() * math.pi * 2
			local dest = piv.Position + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1500 + Vector3.new(0, 3, 0)
			local _, yaw = piv:ToEulerAnglesYXZ()
			b:PivotTo(CFrame.new(dest) * CFrame.Angles(0, yaw, 0))
			tiltSince = nil
			notify("Thuyền", "Biển động, đã dịch thuyền sang chỗ khác")
		end)
	end

	-- 3) Tự sửa thuyền: máu thuyền dưới ngưỡng (Boat Repair Health, %) thì mua thuyền mới thay (chưa tìm được remote sửa chữa thật).
	--    "Boat Repair No Sea Event" bật = chỉ sửa khi không có sự kiện biển.
	do
		local lastRepair = 0
		every(2, function()
			local bt = sec("Boat")
			if not bt["Auto Repair Ur Ship"] then return end
			local b = myBoat()
			if not b then return end
			local pct = boatHealthPct(b)
			if not pct or pct >= (tonumber(bt["Boat Repair Health"]) or 50) then return end
			if bt["Boat Repair No Sea Event"] and RT.seaEventPresent and RT.seaEventPresent() then return end
			if os.clock() - lastRepair < 25 then return end
			lastRepair = os.clock()
			local _, hrp = alive()
			local dp = dealerPos()
			if hrp and dp and (hrp.Position - dp).Magnitude > 60 then
				hrp.CFrame = CFrame.new(dp + Vector3.new(0, 3, 8))
				hrp.AssemblyLinearVelocity = Vector3.zero
				task.wait(0.5)
			end
			notify("Thuyền", ("Thuyền còn %d%% máu, mua thuyền mới thay"):format(pct))
			buyBoatNow()
		end)
	end

	-- 4) Sự kiện biển cùng bạn: không mua / không lái thuyền riêng; lên thuyền của bạn (ưu tiên bạn bè) rồi bay đi đánh như bình thường
	every(1, function()
		local se = sec("SeaEvent")
		if not (se["Auto Sea Event"] and se["Auto Sea Event With Friend"]) then return end
		if RT.seaFighting then return end
		local _, hrp, hum = alive()
		if not hrp or hum.SeatPart then return end
		local f = workspace:FindFirstChild("Boats")
		if not f then return end
		local best, bestScore
		for _, b in ipairs(f:GetChildren()) do
			local ow = ownerOf(b)
			if ow and ow ~= player and ow:IsA("Player") then
				local fr = false
				pcall(function() fr = player:IsFriendsWith(ow.UserId) end)
				local sc = fr and 0 or 1
				if not bestScore or sc < bestScore then best, bestScore = b, sc end
			end
		end
		if not best then return end
		local seat, vseat
		for _, d in ipairs(best:GetDescendants()) do
			if d:IsA("Seat") and not d.Occupant then seat = d break end
			if d:IsA("VehicleSeat") and not d.Occupant then vseat = vseat or d end
		end
		seat = seat or vseat
		if seat then
			hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	end)

	-- 5) Chỉ né chiêu Kamehameha / Water Beam: thấy object chiêu (tên chứa kameha / waterbeam) xuất hiện trong 450 stud thì vọt lên 80 stud 1,2 giây.
	--    Dự phòng: mất > 12% máu trong 0,1 giây khi đang đánh sự kiện biển cũng né.
	do
		local KEYS = { "kamehameha", "kameha", "waterbeam", "water beam", "water_beam" }
		local function hit(n)
			n = tostring(n):lower()
			for _, k in ipairs(KEYS) do if n:find(k, 1, true) then return true end end
			return false
		end
		local beams = {}
		workspace.DescendantAdded:Connect(function(d)
			if not sec("SeaEvent")["Dodge Only Skill Kameha and Waterbeam"] then return end
			if not (hit(d.Name) or (d.Parent and hit(d.Parent.Name))) then return end
			local ch = player.Character
			if ch and d:IsDescendantOf(ch) then return end
			local part = d:IsA("BasePart") and d or d:FindFirstAncestorWhichIsA("BasePart")
			if not part and d:IsA("Model") then part = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true) end
			if not part then return end
			beams[#beams + 1] = { part = part, t = os.clock() }
			if #beams > 30 then table.remove(beams, 1) end
		end)
		local dodgeUntil, lastHp = 0, nil
		every(0.1, function()
			local se = sec("SeaEvent")
			if not se["Dodge Only Skill Kameha and Waterbeam"] then lastHp = nil return end
			local _, hrp, hum = alive()
			if not hrp then lastHp = nil return end
			local now, danger = os.clock(), false
			for i = #beams, 1, -1 do
				local e = beams[i]
				if now - e.t > 3 or not e.part.Parent then
					table.remove(beams, i)
				elseif (e.part.Position - hrp.Position).Magnitude < 450 then
					danger = true
				end
			end
			local dropped = lastHp and (lastHp - hum.Health) > hum.MaxHealth * 0.12 and RT.seaFighting
			lastHp = hum.Health
			if not (danger or dropped) or now < dodgeUntil then return end
			dodgeUntil = now + 2.5
			task.spawn(function()
				local base = hrp.CFrame
				RT.seaDodging = true
				for _ = 1, 12 do
					if not hrp.Parent then break end
					pcall(function()
						hrp.CFrame = base + Vector3.new(0, 80, 0)
						hrp.AssemblyLinearVelocity = Vector3.zero
					end)
					task.wait(0.1)
				end
				RT.seaDodging = false
			end)
		end)
	end
end

-- ===== v23: Fruit Shop / Fruit Dealer, Dungeon (vào + đánh), Elite Hunter / Raid vá lỗi =====
-- Remote và tên object theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game. Bật ENV.HalloweenDebug = true để xem lỗi.
do
	local RT = ENV.HalloweenRT
	local function sec(n) return cfg[n] or {} end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function call(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function notify(t, m) if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, t, m, 5) end end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Halloween v23]", err) end
				task.wait(interval)
			end
		end)
	end
	local function beli()
		local d = player:FindFirstChild("Data")
		local b = d and d:FindFirstChild("Beli")
		return b and tonumber(b.Value) or 0
	end

	-- ---------- Fruit Shop (người bán thường) / Fruit Dealer (Mirage) ----------
	local lastTry = {}
	local function buyFromStock(dealer)
		local fr = sec("Fruit")
		local ok, list
		if dealer then ok, list = call("GetFruits", true) else ok, list = call("GetFruits") end
		if not ok or type(list) ~= "table" then return end
		local want = tostring(fr["Select Fruit Buy"] or "Any"):lower()
		local maxPrice = tonumber((tostring(fr["Fruit Price"] or ""):gsub("[^%d]", ""))) or math.huge
		for _, f in pairs(list) do
			if type(f) == "table" and f.OnSale and f.Name and tonumber(f.Price) then
				local price = tonumber(f.Price)
				local match = want == "any" or tostring(f.Name):lower():find(want, 1, true) ~= nil
				local keyName = (dealer and "D:" or "S:") .. f.Name
				if match and price <= maxPrice and price <= beli() and os.clock() - (lastTry[keyName] or -999) > 60 then
					lastTry[keyName] = os.clock()
					local ok2 = call("PurchaseRawFruit", f.Name, dealer and true or false)
					if ok2 then notify("Fruit", (dealer and "Dealer: thử mua " or "Shop: thử mua ") .. tostring(f.Name) .. " (" .. tostring(price) .. ")") end
				end
			end
		end
	end
	every(20, function() if sec("Fruit")["Fruit Shop"] then buyFromStock(false) end end)
	every(20, function() if sec("Fruit")["Fruit Dealer"] then buyFromStock(true) end end)

	-- ---------- Dungeon: Auto Join (+ Spam Join) và Auto Attack ----------
	-- Tìm ProximityPrompt / ClickDetector có tên (hoặc tổ tiên) chứa "dungeon" rồi bay tới và kích hoạt.
	-- Auto Attack: đánh quái trong 300 stud bằng engine Aura. Chưa có tên cổng thật của game nên cần thử và chỉnh.
	local joinTarget, lastScan = nil, -1e9
	local function scanJoin()
		if joinTarget and joinTarget.Parent then return joinTarget end
		if os.clock() - lastScan < 30 then return nil end
		lastScan = os.clock()
		local n = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			n = n + 1
			if n % 3000 == 0 then task.wait() end
			if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
				local a = d.Parent
				local hit = false
				for _ = 1, 4 do
					if not a or a == workspace then break end
					if a.Name:lower():find("dungeon", 1, true) then hit = true break end
					a = a.Parent
				end
				if hit then joinTarget = d return d end
			end
		end
	end
	local function flyNear(pos, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		RT.flyBusy = true
		pcall(function()
			while os.clock() - t0 < (timeout or 30) and (ENV.HalloweenRT.stopStamp or 0) < t0 do
				local _, hrp = alive()
				if not hrp then break end
				local delta = pos - hrp.Position
				if delta.Magnitude <= 8 then break end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
		end)
		RT.flyBusy = false
	end
	local function tryJoinDungeon()
		local d = scanJoin()
		if not d then return end
		local part = d.Parent
		local pos = part and ((part:IsA("BasePart") and part.Position) or (part:IsA("Model") and part:GetPivot().Position))
		if pos then
			local _, hrp = alive()
			if hrp and (hrp.Position - pos).Magnitude > 12 then flyNear(pos + Vector3.new(0, 3, 0), 40) end
		end
		if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, d)
		elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then pcall(fireclickdetector, d) end
	end
	task.spawn(function()
		while gui.Parent do
			local dg = sec("Dungeon")
			if dg["Auto Join Dungeon"] or dg["Spam Join"] then
				pcall(tryJoinDungeon)
				task.wait(dg["Spam Join"] and 1.5 or 8)
			else
				task.wait(1)
			end
		end
	end)
	local prevRaid = RT.raidMode
	RT.raidMode = function()
		local m = prevRaid and prevRaid()
		if m then return m end
		if sec("Dungeon")["Auto Attack Dungeon"] then
			local _, hrp = alive()
			local en = workspace:FindFirstChild("Enemies")
			if hrp and en then
				for _, mb in ipairs(en:GetChildren()) do
					local h, r = mb:FindFirstChildOfClass("Humanoid"), mb:FindFirstChild("HumanoidRootPart")
					if h and r and h.Health > 0 and (r.Position - hrp.Position).Magnitude <= 300 then return { aura = true } end
				end
			end
		end
	end
end

-- ===== Attack Enemies + Kill Aura (Setting Farm) =====
-- Dùng engine Aura của script: đứng nguyên, đánh quái trong "Distance Farm Aura".
--   Attack Enemies                       : tự đánh mọi quái trong tầm bằng vũ khí đang chọn.
--   Kill Aura With DragonStorm           : như trên nhưng cầm Dragonstorm (cần có tool tên Dragonstorm trong túi).
--   Kill Aura Only Raid And Volcano      : Kill Aura chỉ chạy khi đang Raid (engine Raid có sẵn) hoặc có đảo Tiền Sử / núi lửa.
--   Time Delay Kill                      : giây nghỉ sau khi hết quái trong tầm, rồi mới đánh đợt tiếp.
--   Fast Kill Aura Dragon Storm (RISK)   : Kill Aura Dragonstorm tầm xa gấp 1.5 lần, không nghỉ giữa các đợt.
do
	local RT = ENV.HalloweenRT
	local prev = RT.raidMode
	local idleSince
	local function volcanoPresent()
		local mp = workspace:FindFirstChild("Map")
		if not mp then return false end
		for _, c in ipairs(mp:GetChildren()) do
			if c.Name:lower():find("prehistoric", 1, true) then return true end
		end
		return false
	end
	RT.raidMode = function()
		local m = prev and prev()
		if m then return m end
		local sf = cfg["Setting Farm"] or {}
		local fast = sf["Fast Kill Aura Dragon Storm (RISK)"] == true
		local ka = fast or sf["Kill Aura With DragonStorm"] == true
		local ae = sf["Attack Enemies"] == true
		if not (ka or ae) then return end
		if ka and not ae and sf["Kill Aura Only Raid And Volcano"] and not volcanoPresent() then return end
		local ch = player.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local en = workspace:FindFirstChild("Enemies")
		if not (hrp and hum and hum.Health > 0 and en) then return end
		local range = math.clamp(tonumber(sf["Distance Farm Aura"]) or 300, 30, 1000) * ((fast and not ae) and 1.5 or 1)
		local found = false
		for _, mb in ipairs(en:GetChildren()) do
			local h, r = mb:FindFirstChildOfClass("Humanoid"), mb:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 and (r.Position - hrp.Position).Magnitude <= range then found = true break end
		end
		if not found then
			idleSince = idleSince or os.clock()
			return
		end
		local delay = (ka and not fast) and (tonumber(sf["Time Delay Kill"]) or 0) or 0
		if idleSince and os.clock() - idleSince < delay then return end
		idleSince = nil
		return { aura = true, weapon = ka and "name:dragonstorm" or nil }
	end
end

-- ===== Auto Saber: cho engine farm đánh Mob Leader / Saber Expert khi RT.saberTarget được đặt =====
do
	local RT = ENV.HalloweenRT
	local prevBoss = RT.bossMode
	RT.bossMode = function()
		local t = RT.saberTarget
		if t and (cfg.Sword or {})["Auto Saber"] then
			local en = workspace:FindFirstChild("Enemies")
			if en and en:FindFirstChild(t) then return { mobs = { t } } end
		end
		return prevBoss and prevBoss() or nil
	end
end

-- ===== Lấy vật phẩm đặc biệt: CDK / Yama / Soul Guitar + dò NPC & remote cho các mục còn lại =====
-- ĐÃ XÁC MINH (lệnh remote thấy trong nhiều script cộng đồng, tham số đúng dạng):
--   CommF_:InvokeServer("CDKQuest","Progress") -> bảng { Finished, Good, Evil }; ("CDKQuest","Progress","Good"/"Evil"); ("CDKQuest","StartTrial","Good"/"Evil"); ("CDKQuest","OpenDoor",true)
--   CommF_:InvokeServer("EliteHunter","Progress") -> số Elite Hunter đã hạ (Yama cần đủ 30), rồi bấm workspace.Map.Waterfall.SealedKatana.Handle.ClickDetector
--   CommF_:InvokeServer("GuitarPuzzleProgress","Check") -> bảng tiến độ Soul Guitar
--   Rainbow Haki: Horned Man (-11892, 930.6, -8760), CommF_("HornedMan","Bet"); TTK: CommF_("MysteriousMan","1"/"2"); Tushita: cổng (5152,142,912), workspace.Map.Turtle.QuestTorches
--   Shark Anchor: NPC "Shark Hunter" (Tiki Outpost, Sea 3) - KHÔNG tìm được remote chế tạo nên chỉ dẫn tới NPC
-- CHƯA XÁC MINH: Nhiệm vụ bí ẩn: chưa có lệnh remote / vị trí NPC.
--   Với các mục này script chỉ báo trạng thái và ghi danh sách mọi NPC + remote trong game vào file Halo_special_dump.txt để điền đúng.
do
	local RT = ENV.HalloweenRT
	local RS = game:GetService("ReplicatedStorage")
	local function notice(text, secs) if ENV.HalloweenNotify then ENV.HalloweenNotify("Vật phẩm đặc biệt", text, secs or 7) end end
	local lastMsg = {}
	local function say(key, text, gap)
		local m = lastMsg[key]
		if m and m.t == text and os.clock() - m.at < (gap or 90) then return end
		lastMsg[key] = { t = text, at = os.clock() }
		notice(text)
	end
	local function invoke(...)
		local r = getRemote("CommF_") or getRemote("CommonF")
		if not r then return nil end
		local a = table.pack(...)
		local ok, res = pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
		if ok then return res end
	end
	local function hrpNow()
		local ch = aliveCharacter()
		return ch and ch:FindFirstChild("HumanoidRootPart")
	end
	-- bay tới vị trí (xuyên vật cản), RT.flyBusy bật để engine farm đứng yên trong lúc bay
	local function flyTo(pos, stop)
		stop = stop or 6
		RT.flyBusy = true
		pcall(function()
			local hrp = hrpNow()
			if not hrp then return end
			if (pos - hrp.Position).Magnitude > 900 and RT.portalTravel then pcall(RT.portalTravel, pos); hrp = hrpNow(); if not hrp then return end end
			local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
			local t0, nc = os.clock(), 0
			while hrp.Parent and os.clock() - t0 < 40 and (ENV.HalloweenRT.stopStamp or 0) < t0 do
				local d = pos - hrp.Position
				if d.Magnitude <= stop then break end
				local dt = RunService.Heartbeat:Wait()
				if os.clock() - nc > 0.4 then
					nc = os.clock()
					for _, p in ipairs(hrp.Parent:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
				end
				hrp.CFrame = CFrame.new(hrp.Position + d.Unit * math.min(d.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp = hrpNow() or hrp
			end
		end)
		RT.flyBusy = false
		local hrp = hrpNow()
		return hrp ~= nil and (pos - hrp.Position).Magnitude <= stop + 8
	end

	-- Ghi mọi remote và NPC đang có trong game ra file (để điền đúng lệnh / vị trí cho các mục chưa xác minh)
	local dumped = false
	ENV.HalloweenSpecialDump = function()
		local lines = { "-- Halo special dump (gửi file này để điền đúng remote / NPC)", "PlaceId " .. tostring(game.PlaceId) }
		for _, o in ipairs(RS:GetDescendants()) do
			if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then lines[#lines + 1] = "REMOTE " .. o:GetFullName() end
		end
		for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs") }) do
			if folder then
				for _, n in ipairs(folder:GetChildren()) do
					local ok, p = pcall(function() return n:GetPivot().Position end)
					lines[#lines + 1] = string.format("NPC %s | %s | %s", folder:GetFullName(), n.Name, ok and string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z) or "?")
				end
			end
		end
		local text = table.concat(lines, "\n")
		local wrote = false
		if writefile then wrote = pcall(writefile, "Halo_special_dump.txt", text) end
		print(text)
		notice(wrote and ("Đã ghi " .. #lines .. " dòng NPC/remote vào Halo_special_dump.txt") or "Đã in danh sách NPC/remote ra console (executor không có writefile)", 9)
	end

	local function doCDK()
		local p = invoke("CDKQuest", "Progress")
		if type(p) ~= "table" then
			say("cdk", "CDK: server không trả tiến độ (cần Sea 3, đủ cấp, đã có Yama + Tushita)")
			return
		end
		say("cdk", string.format("CDK: hoàn tất=%s | Good=%s | Evil=%s", tostring(p.Finished), tostring(p.Good), tostring(p.Evil)), 120)
		if p.Finished == nil then
			invoke("CDKQuest", "StartTrial", "Good")
			say("cdk2", "CDK: đã gửi lệnh bắt đầu thử thách (Good)")
		elseif p.Finished == false then
			invoke("CDKQuest", "Progress", "Good")
			invoke("CDKQuest", "Progress", "Evil")
			invoke("CDKQuest", "OpenDoor", true)
		else
			say("cdk", "CDK: đã hoàn tất", 600)
		end
	end

	local function doYama()
		local n = tonumber(invoke("EliteHunter", "Progress"))
		if not n then say("yama", "Yama: chưa đọc được tiến độ Elite Hunter (cần Sea 3)"); return end
		if n < 30 then
			say("yama", string.format("Yama: đã hạ %d/30 Elite Hunter (cần tự săn Elite Hunter bằng tay để đủ 30)", n), 120)
			return
		end
		local wf = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Waterfall")
		local katana = wf and wf:FindFirstChild("SealedKatana")
		local handle = katana and katana:FindFirstChild("Handle")
		if not handle then say("yama", "Yama: đủ 30 Elite Hunter nhưng chưa thấy SealedKatana ở server này"); return end
		say("yama", "Yama: đủ 30 Elite Hunter, đang bay tới thanh kiếm phong ấn")
		flyTo(handle.Position + Vector3.new(0, 4, 0), 8)
		local cd = handle:FindFirstChildOfClass("ClickDetector") or katana:FindFirstChildWhichIsA("ClickDetector", true)
		if cd and fireclickdetector then
			pcall(fireclickdetector, cd)
			say("yama2", "Yama: đã bấm vào thanh kiếm phong ấn (nếu có Ghost hãy hạ nó trước)")
		else
			say("yama2", "Yama: tới nơi nhưng không bấm được (thiếu ClickDetector hoặc executor không có fireclickdetector)")
		end
	end

	local function doSoulGuitar()
		local p = invoke("GuitarPuzzleProgress", "Check")
		if type(p) == "table" then
			local parts = {}
			for k, v in pairs(p) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
			table.sort(parts)
			say("guitar", "Soul Guitar: " .. table.concat(parts, ", "), 180)
		else
			say("guitar", "Soul Guitar: chưa đọc được tiến độ (cần Sea 3, đã làm chuỗi nhiệm vụ Haunted Castle)")
		end
	end

	-- ---- dữ liệu tìm được trên web (xem ghi chú đầu khối) ----
	local function findNpcPos(aliases)
		local hrp = hrpNow()
		local best, bd
		for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs") }) do
			if folder then
				for _, n in ipairs(folder:GetChildren()) do
					local nm = n.Name:lower()
					for _, a in ipairs(aliases) do
						if nm:find(a:lower(), 1, true) then
							local ok, p = pcall(function() return n:GetPivot().Position end)
							if ok and p then
								local d = hrp and (p - hrp.Position).Magnitude or 0
								if not bd or d < bd then best, bd = p, d end
							end
							break
						end
					end
				end
			end
		end
		return best
	end
	local function questTitleText()
		local m = playerGui:FindFirstChild("Main")
		local q = m and m:FindFirstChild("Quest")
		if not q or not q.Visible then return nil end
		local ok, t = pcall(function() return q.Container.QuestTitle.Title.Text end)
		return ok and tostring(t) or ""
	end
	local function ownsItem(name) return ENV.HalloweenOwnsTool and ENV.HalloweenOwnsTool(name) end
	local function hasEnemy(name)
		local en = workspace:FindFirstChild("Enemies")
		return en and en:FindFirstChild(name) ~= nil
	end
	local visited = {} -- chỉ bay tới NPC 1 lần cho mỗi lần bật công tắc (tránh kéo nhân vật qua lại với farm)

	-- Rainbow Haki: Horned Man (Sea 3, nhà trên cây) ở (-11892, 930.6, -8760); lệnh CommF_("HornedMan","Bet") nhận / trả từng nhiệm vụ.
	-- Lần lượt hạ: Stone -> Hydra Leader -> Kilo Admiral -> Captain Elephant -> Beautiful Pirate (tên boss nằm trong tiêu đề nhiệm vụ).
	local RAINBOW_BOSS = { "Stone", "Hydra Leader", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }
	local HORNED_MAN = Vector3.new(-11892.07, 930.58, -8760.16)
	local function doRainbow()
		local title = questTitleText()
		if not title then
			RT.rainbowTarget = nil
			local hrp = hrpNow()
			if not hrp then return end
			if (hrp.Position - HORNED_MAN).Magnitude > 25 then
				say("rb0", "Rainbow Haki: bay tới Horned Man để nhận / trả nhiệm vụ")
				flyTo(HORNED_MAN, 6)
			end
			local res = invoke("HornedMan", "Bet")
			say("rb1", "Rainbow Haki: đã gửi lệnh nhận nhiệm vụ Horned Man (server trả: " .. tostring(res) .. ")", 45)
			return
		end
		for _, b in ipairs(RAINBOW_BOSS) do
			if title:find(b, 1, true) then
				RT.rainbowTarget = b
				if hasEnemy(b) then
					say("rb2" .. b, "Rainbow Haki: đang đánh " .. b)
				else
					local m = RS:FindFirstChild(b)
					local ok, p = pcall(function() return m and m:GetPivot().Position end)
					if ok and p then
						say("rb3" .. b, "Rainbow Haki: bay tới chỗ " .. b)
						flyTo(p + Vector3.new(0, 30, 0), 10)
					else
						say("rb4" .. b, "Rainbow Haki: chưa thấy " .. b .. " ở server này (chờ hồi sinh hoặc đổi server)")
					end
				end
				return
			end
		end
		RT.rainbowTarget = nil
		say("rb5", "Rainbow Haki: đang có nhiệm vụ khác, hoàn thành / bỏ nhiệm vụ đó rồi script sẽ tiếp tục")
	end

	-- TTK: NPC Mysterious Man (đỉnh cây đậu Green Zone, Sea 2). Lệnh CommF_("MysteriousMan","1") rồi ("MysteriousMan","2").
	-- Điều kiện: Saishi / Shizu / Oroshi (Saddi / Shisui / Wando) đủ 300 thông thạo và 2.000.000 Beli.
	local function doTTK()
		if ownsItem("True Triple Katana") then say("ttk", "TTK: đã có True Triple Katana", 600) return end
		local pos, hrp = findNpcPos({ "Mysterious Man" }), hrpNow()
		if pos and hrp and (hrp.Position - pos).Magnitude > 40 and not visited.ttk then
			visited.ttk = true
			say("ttk0", "TTK: bay tới Mysterious Man (Green Zone, Sea 2)")
			flyTo(pos + Vector3.new(0, 3, 0), 8)
		end
		local r1, r2 = invoke("MysteriousMan", "1"), invoke("MysteriousMan", "2")
		say("ttk", "TTK: server trả " .. tostring(r1) .. " / " .. tostring(r2) .. " (cần 3 kiếm huyền thoại đủ 300 thông thạo + 2.000.000 Beli)", 60)
	end

	-- Tushita (Sea 3, Floating Turtle): triệu hồi rip_indra (God's Chalice) -> vào cổng (5152,142,912) nhận Holy Torch
	-- -> thắp 5 ngọn đuốc workspace.Map.Turtle.QuestTorches theo thứ tự trong 5 phút -> hạ Longma.
	local function doTushita()
		if ownsItem("Tushita") then say("tush", "Tushita: đã có Tushita", 600) return end
		RT.specialBoss = hasEnemy("Longma") and "Longma" or nil
		local torch = ownsItem("Holy Torch")
		if torch then
			local map = workspace:FindFirstChild("Map")
			local qt = map and map:FindFirstChild("Turtle") and map.Turtle:FindFirstChild("QuestTorches")
			if not qt then say("tush1", "Tushita: có Holy Torch nhưng chưa thấy QuestTorches (hãy đứng ở Floating Turtle)") return end
			local list = qt:GetChildren()
			table.sort(list, function(a, b) return a.Name < b.Name end)
			say("tush2", "Tushita: đang thắp " .. #list .. " ngọn đuốc theo thứ tự (5 phút)")
			for _, t in ipairs(list) do
				local ch = aliveCharacter()
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local tool = (ch and ch:FindFirstChild("Holy Torch")) or player:FindFirstChildOfClass("Backpack") and player.Backpack:FindFirstChild("Holy Torch")
				if hum and tool and tool.Parent ~= ch then pcall(function() hum:EquipTool(tool) end) end
				local ok, p = pcall(function() return t:GetPivot().Position end)
				if ok and p then
					flyTo(p + Vector3.new(0, 3, 0), 4)
					local part = t:IsA("BasePart") and t or t:FindFirstChildWhichIsA("BasePart", true)
					local hrp = hrpNow()
					if part and hrp and firetouchinterest then pcall(function() firetouchinterest(hrp, part, 0); firetouchinterest(hrp, part, 1) end) end
					task.wait(0.8)
				end
			end
			return
		end
		if hasEnemy("Longma") then say("tush3", "Tushita: Longma đã ra, đang đánh để lấy Tushita") return end
		if hasEnemy("rip_indra True Form") or RS:FindFirstChild("rip_indra True Form") then
			say("tush4", "Tushita: rip_indra đã có, bay tới cổng Floating Turtle để nhận Holy Torch")
			flyTo(Vector3.new(5152, 142, 912), 8)
			return
		end
		say("tush5", "Tushita: chưa có rip_indra. Bật \"Summon\" rip_indra ở tab Boss (cần God's Chalice) rồi script sẽ làm tiếp", 120)
	end

	-- Shark Anchor: rơi từ Anchored Terrorshark (cần Monster Magnet chế ở NPC Shark Hunter, Tiki Outpost, Sea 3).
	-- Chưa tìm được lệnh remote chế tạo đã xác minh, nên script chỉ đưa tới NPC và báo vật liệu cần chuẩn bị.
	local function doAnchor()
		if ownsItem("Shark Anchor") then say("anch", "Shark Anchor: đã có Shark Anchor", 600) return end
		local pos, hrp = findNpcPos({ "Shark Hunter" }), hrpNow()
		if pos and hrp and (hrp.Position - pos).Magnitude > 40 and not visited.anchor then
			visited.anchor = true
			flyTo(pos + Vector3.new(0, 3, 0), 8)
		end
		say("anch", "Shark Anchor: chế Shark Tooth Necklace + Terror Jaw -> Monster Magnet ở Shark Hunter (Tiki Outpost), rồi ra biển Sea Danger 2-6 gọi Anchored Terrorshark. Bước chế tạo hãy làm tay (chưa có lệnh remote xác minh).", 180)
	end

	-- boss cần đánh cho Rainbow Haki / Tushita: dùng engine farm sẵn có
	local prevBoss = RT.bossMode
	RT.bossMode = function()
		local en = workspace:FindFirstChild("Enemies")
		local rt = RT.rainbowTarget
		if rt and (cfg.Haki or {})["Auto Get Rainbow Haki"] and en and en:FindFirstChild(rt) then return { mobs = { rt } } end
		local sb = RT.specialBoss
		if sb and (cfg.Sword or {})["Auto Tushita"] and en and en:FindFirstChild(sb) then return { mobs = { sb } } end
		return prevBoss and prevBoss() or nil
	end

	local PENDING = {
		{ "Quest", "Auto Secret Quest", "Nhiệm vụ bí ẩn" }, { "Quest", "Auto Secret Quest Boss", "Nhiệm vụ bí ẩn (boss)" },
		{ "Quest", "Auto Secret Quest Side", "Nhiệm vụ bí ẩn (lẻ)" },
	}
	task.spawn(function()
		while gui.Parent do
			task.wait(4)
			pcall(function()
				if RT.flyBusy or RT.bossSummoning then return end
				local sw = cfg.Sword or {}
				if sw["Auto CDK"] then doCDK() end
				if sw["Auto Yama"] then doYama() end
				if sw["Auto Soul Guitar"] then doSoulGuitar() end
				if (cfg.Haki or {})["Auto Get Rainbow Haki"] then doRainbow() else RT.rainbowTarget = nil end
				if sw["Auto TTK"] then doTTK() else visited.ttk = nil end
				if sw["Auto Tushita"] then doTushita() else RT.specialBoss = nil end
				if (cfg.Items or {})["Auto Craft Item Shark Anchor"] then doAnchor() else visited.anchor = nil end
				for _, e in ipairs(PENDING) do
					if (cfg[e[1]] or {})[e[2]] then
						say("pend" .. e[2], e[3] .. ": chưa có lệnh remote / vị trí NPC xác minh. Đã ghi danh sách NPC + remote vào Halo_special_dump.txt, gửi file đó để điền đúng.", 300)
						if not dumped then dumped = true; ENV.HalloweenSpecialDump() end
					end
				end
			end)
		end
	end)
end

-- ===== Săn boss từ xa + thông báo hạ boss (bản 7b) =====
-- Bật "Kill Boss" / "Kill All Boss" / "Kill Selected Boss": nếu boss chưa tải ra gần (không có trong workspace.Enemies) thì tự tìm vị trí boss
-- ở BẤT KỲ ĐÂU trong server / sea hiện tại (model chờ trong ReplicatedStorage, hoặc điểm hồi sinh trong _WorldOrigin.EnemySpawns) rồi bay tới.
-- Tới gần boss được tải ra thì engine farm (RT.bossMode) tự bám đánh. Dừng bay (tab Nhân vật) huỷ chuyến bay ngay.
-- Thông báo "đã hạ boss" CHỈ hiện khi công tắc đánh boss đang bật.
do
	local RT = ENV.HalloweenRT
	local RepStorage = game:GetService("ReplicatedStorage")
	local function sec(n) return cfg[n] or {} end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return ch, hrp, hum end
	end
	local function say(vi, en)
		if ENV.HalloweenNotify then pcall(ENV.HalloweenNotify, "Boss", isVI() and vi or en, 6) end
	end
	local ALL = {
		"Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral",
		"Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Saber Expert", "Greybeard", "Diamond", "Jeremy", "Fajita",
		"Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper",
		"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma",
		"Dough King", "Cake Prince", "rip_indra", "Soul Reaper", "Deandre", "Diablo", "Urban", "Tyrant of the Skies",
	}
	local ALIAS = { ["Rip Indra"] = "rip_indra" }

	-- Danh sách boss cần đánh theo công tắc đang bật (nil = không công tắc nào bật)
	local function wanted()
		local b = sec("Boss")
		local list = {}
		local fm = sec("Farm")
		if b["Select Boss"] ~= "Off" then -- đã chọn boss: tự bay tới boss
			local sel = tostring(b["Select Boss"] or "")
			if sel ~= "" then list[#list + 1] = ALIAS[sel] or sel end
		end
				if b["Kill Boss"] or b["Kill All Boss"] then
			for _, n in ipairs(ALL) do list[#list + 1] = n end
		end
		local ATK = { ["Attack Dough King"] = "Dough King", ["Attack Darkbeard"] = "Darkbeard", ["Attack Soul Reaper"] = "Soul Reaper",
			["Attack Rip Indra"] = "rip_indra", ["Farm Elite Indra"] = "rip_indra" }
		for k, n in pairs(ATK) do if b[k] then list[#list + 1] = n end end
		if b["Auto Elite Hunter"] then for _, n in ipairs({ "Deandre", "Diablo", "Urban" }) do list[#list + 1] = n end end
		return #list > 0 and list or nil
	end
	local function matches(name, list)
		for _, n in ipairs(list) do if bossNameIs(name, n) then return true end end
		return false
	end
	-- boss đang sống và đã tải ra workspace.Enemies
	local function loadedBoss(list)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return nil end
		for _, mb in ipairs(en:GetChildren()) do
			local h = mb:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and mb:FindFirstChild("HumanoidRootPart") and matches(mb.Name, list) then return mb end
		end
	end
	-- Vị trí boss ở bất kỳ đâu: (1) model đang chờ trong ReplicatedStorage, (2) điểm hồi sinh trong EnemySpawns. Trả { name, pos }
	local function locate(list, from, skip)
		local best, bd
		local function offer(name, pos)
			if skip[name] and skip[name] > os.clock() then return end
			if pos.Magnitude < 50 then return end -- model mẫu nằm ở gốc toạ độ: không phải vị trí thật
			local d = (pos - from).Magnitude
			if not bd or d < bd then best, bd = { name = name, pos = pos }, d end
		end
		for _, m in ipairs(RepStorage:GetChildren()) do
			if m:IsA("Model") and matches(m.Name, list) then
				local h = m:FindFirstChildOfClass("Humanoid")
				if not h or h.Health > 0 then
					local ok, pv = pcall(function() return m:GetPivot().Position end)
					if ok and pv then offer(m.Name, pv) end
				end
			end
		end
		local wo = workspace:FindFirstChild("_WorldOrigin")
		local sp = wo and wo:FindFirstChild("EnemySpawns")
		if sp then
			for _, o in ipairs(sp:GetChildren()) do
				if matches(o.Name, list) then
					local part = o:IsA("BasePart") and o or (o:IsA("Model") and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)))
					if part then offer(o.Name, part.Position) end
				end
			end
		end
		return best
	end

	local skip = {}
	local announced
	local function huntFly(target, list)
		local t0 = os.clock()
		local speed = math.clamp(tonumber((cfg.Movement or {})["FastTween Speed"]) or 200, 100, 200)
		local _, hrp = alive()
		if not hrp then return end
		local goal = target.pos + Vector3.new(0, 40, 0)
		RT.flyBusy = true
		pcall(function()
			if RT.portalTravel and (goal - hrp.Position).Magnitude > 900 then pcall(RT.portalTravel, goal) end
			local _, h0 = alive()
			if not h0 then return end
			local timeout = math.clamp((goal - h0.Position).Magnitude / speed + 15, 20, 300)
			local nc = 0
			local arrivedAt
			while os.clock() - t0 < timeout and (RT.stopStamp or 0) < t0 do
				local ch, h = alive()
				if not h then break end
				if not wanted() or loadedBoss(list) then break end -- đã tắt công tắc, hoặc boss đã tải ra: engine farm tiếp quản
				local delta = goal - h.Position
				if delta.Magnitude <= 8 then
					arrivedAt = arrivedAt or os.clock()
					if os.clock() - arrivedAt > 10 then break end -- tới nơi chờ 10 giây mà boss chưa ra
					h.AssemblyLinearVelocity = Vector3.zero
					task.wait(0.2)
				else
					local dt = RunService.Heartbeat:Wait()
					if os.clock() - nc > 0.4 then
						nc = os.clock()
						for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
					end
					h.CFrame = CFrame.new(h.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
					h.AssemblyLinearVelocity = Vector3.zero
				end
			end
			if not loadedBoss(list) and (RT.stopStamp or 0) < t0 and wanted() then
				skip[target.name] = os.clock() + 60 -- không thấy boss ở đây: thử boss / điểm khác
			end
		end)
		RT.flyBusy = false
	end

	task.spawn(function()
		while gui.Parent do
			task.wait(1)
			pcall(function()
				local list = wanted()
				if not list then announced = nil return end
				if RT.flyBusy or RT.bossSummoning then return end
				local _, hrp = alive()
				if not hrp then return end
				if loadedBoss(list) then announced = nil return end -- đã có boss gần: engine farm tự bay tới và đánh
				local target = locate(list, hrp.Position, skip)
				if not target then return end
				if announced ~= target.name then
					announced = target.name
					say("Đang bay tới boss " .. target.name .. " (" .. math.floor((target.pos - hrp.Position).Magnitude) .. " stud)",
						"Flying to boss " .. target.name .. " (" .. math.floor((target.pos - hrp.Position).Magnitude) .. " studs)")
				end
				huntFly(target, list)
			end)
		end
	end)

	-- Thông báo hạ boss: bất kỳ khi nào engine đang đánh một boss (bật đánh boss, hop tìm boss, Elite, Dough King...).
	-- Gắn vào chuỗi RT.bossMode (file chạy tới đây là cuối nên đây là lớp ngoài cùng); boss chết (Humanoid.Died) thì báo 1 lần.
	local watched = setmetatable({}, { __mode = "k" })
	local lastBossSay = {}
	local prevBoss = RT.bossMode
	RT.bossMode = function()
		local m = prevBoss and prevBoss() or nil
		local nm = m and m.mobs and m.mobs[1]
		if nm then
			local en = workspace:FindFirstChild("Enemies")
			local mb = en and en:FindFirstChild(nm)
			if mb and not watched[mb] then
				watched[mb] = true
				local h = mb:FindFirstChildOfClass("Humanoid")
				if h then
					-- theo dõi Humanoid: chết (Died) hoặc máu về 0 đều chỉ báo 1 lần, và chỉ báo khi chế độ đánh boss còn bật
					local done = false
					local function finish()
						if done then return end
						done = true
						if not (wanted() ~= nil or (prevBoss and prevBoss() ~= nil)) then return end -- đã tắt đánh boss: không báo
						local t = os.clock()
						if lastBossSay[nm] and t - lastBossSay[nm] < 5 then return end -- chống báo lặp
						lastBossSay[nm] = t
						say("Đã hạ boss: " .. nm, "Boss defeated: " .. nm)
					end
					h.Died:Connect(finish)
					h.HealthChanged:Connect(function(hp) if hp <= 0 then finish() end end)
				end
			end
		end
		return m
	end


end

-- ===== STACK FARMING (v12) =====
-- Tab mới "Stack Farming" (nằm dưới tab Farm): bật chồng nhiều việc cùng lúc.
-- Gồm: qua Thế giới mới / thứ ba, Pirate Raid, Nhà máy (boss Core), Nhặt rương, sửa bật V3/V4, Raid làm lại.
-- Remote / tên object viết theo trí nhớ về Blox Fruits, CHƯA chạy thử trong game. Bật ENV.HalloweenDebug = true để xem lỗi.
do
	local RT = ENV.HalloweenRT
	local VIM = game:GetService("VirtualInputManager")
	local UIS = game:GetService("UserInputService")
	if Hooks["Select Sea Events"] then pcall(Hooks["Select Sea Events"]) end -- đồng bộ "Only Farm Ship Brigade" với ô chọn sự kiện biển đã lưu
	local function sf() return cfg["Stack Farming"] or {} end
	local function sec(name) return cfg[name] or {} end
	local function curSea() return (ENV.HalloweenSea and ENV.HalloweenSea()) or 1 end
	local function remote() return getRemote("CommF_") or getRemote("CommonF") end
	local function inv(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		return pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
	end
	local function invRes(...)
		local r = remote()
		if not r then return false end
		local a = table.pack(...)
		local ok, res = pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
		return ok, res
	end
	local function alive()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and hrp then return ch, hrp end
	end
	local function notify(m) if ENV.HalloweenNotify then ENV.HalloweenNotify("Stack Farming", m, 5) end end
	local function every(interval, fn)
		task.spawn(function()
			while gui.Parent do
				local ok, err = pcall(fn)
				if not ok and ENV.HalloweenDebug then warn("[Stack Farming]", err) end
				task.wait(interval)
			end
		end)
	end
	local function playerLevel()
		local d = player:FindFirstChild("Data")
		local l = d and d:FindFirstChild("Level")
		return l and tonumber(l.Value) or 1
	end
	local function beli()
		local d = player:FindFirstChild("Data")
		local b = d and d:FindFirstChild("Beli")
		return b and tonumber(b.Value) or 0
	end
	local function flyTo(pos, timeout)
		local t0 = os.clock()
		local speed = math.clamp(tonumber(sec("Movement")["FastTween Speed"]) or 200, 100, 200)
		RT.flyBusy = true
		local ok, res = pcall(function()
			while os.clock() - t0 < (timeout or 40) and (RT.stopStamp or 0) < t0 do
				local _, hrp = alive()
				if not hrp then return false end
				local delta = pos - hrp.Position
				if delta.Magnitude <= 6 then return true end
				local dt = RunService.Heartbeat:Wait()
				hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * math.min(delta.Magnitude, speed * math.min(dt, 0.1)))
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			return false
		end)
		RT.flyBusy = false
		return ok and res or false
	end
	local function enemiesNear(pos, range)
		local en = workspace:FindFirstChild("Enemies")
		if not en then return false end
		for _, mb in ipairs(en:GetChildren()) do
			local h, r = mb:FindFirstChildOfClass("Humanoid"), mb:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 and (r.Position - pos).Magnitude <= range then return true end
		end
		return false
	end

	local questBoss -- boss nhiệm vụ qua Sea đang có mặt (dùng trong RT.raidMode ở cuối khối)
	-- ---------- Thế giới mới (Sea 2, cấp 700) / Thế giới thứ ba (Sea 3, cấp 1500) ----------
	-- Chỉ gọi cổng qua Sea; server tự từ chối nếu chưa xong nhiệm vụ (Ice Admiral / Don Swan...). Thử lại mỗi 45 giây.
	-- Nhiệm vụ qua Sea (viết theo trí nhớ, CHƯA xác minh trong game):
	--   Sea 1 -> 2: nhận nhiệm vụ Thám tử (DressrosaQuestProgress / Detective), đánh Ice Admiral khi xuất hiện, rồi TravelDressrosa.
	--   Sea 2 -> 3: kiểm tra / bắt đầu nhiệm vụ Zou (ZQuestProgress), đánh Don Swan khi xuất hiện, rồi TravelZou.
	-- Boss nào đang có mặt thì engine farm bay tới đánh (qua RT.raidMode); boss chưa tải thì chờ.
	local lastTravel = { [2] = -1e9, [3] = -1e9 }
	local lastQuest = { [2] = -1e9, [3] = -1e9 }
	local function bossPresent(name)
		local en = workspace:FindFirstChild("Enemies")
		local b = en and en:FindFirstChild(name)
		local h = b and b:FindFirstChildOfClass("Humanoid")
		return h and h.Health > 0
	end
	every(5, function()
		local s = sf()
		local sea, lv = curSea(), playerLevel()
		questBoss = nil
		if s["Auto New World"] and sea == 1 and lv >= 700 then
			if os.clock() - lastQuest[2] > 30 then
				lastQuest[2] = os.clock()
				inv("DressrosaQuestProgress", "Detective")
			end
			if bossPresent("Ice Admiral") then questBoss = "Ice Admiral" end
			if os.clock() - lastTravel[2] > 45 then
				lastTravel[2] = os.clock()
				notify("Đủ cấp 700, thử qua Thế giới mới (Sea 2)")
				inv("TravelDressrosa")
			end
		end
		if s["Auto Third World"] and sea == 2 and lv >= 1500 then
			if os.clock() - lastQuest[3] > 30 then
				lastQuest[3] = os.clock()
				inv("ZQuestProgress", "Check")
				inv("ZQuestProgress", "Begin")
			end
			if bossPresent("Don Swan") then questBoss = "Don Swan" end
			if os.clock() - lastTravel[3] > 45 then
				lastTravel[3] = os.clock()
				notify("Đủ cấp 1500, thử qua Thế giới thứ ba (Sea 3)")
				inv("TravelZou")
			end
		end
	end)

	-- ---------- Nhà máy (Sea 2): boss Core ----------
	local FACTORY_POS = Vector3.new(448, 199, -441)
	local factoryActive, lastScout = false, os.clock()
	local function coreBoss()
		local en = workspace:FindFirstChild("Enemies")
		local c = en and en:FindFirstChild("Core")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 then return c, r end
	end
	every(1.5, function()
		if not sf()["Auto Factory"] or curSea() ~= 2 then
			if factoryActive then factoryActive = false; if ENV.HalloweenHaltFarm then pcall(ENV.HalloweenHaltFarm) end end
			return
		end
		local _, hrp = alive()
		if not hrp then return end
		local c, r = coreBoss()
		if c then
			if not factoryActive then notify("Core xuất hiện ở Nhà máy, đang tới đánh") end
			factoryActive = true
			if (hrp.Position - r.Position).Magnitude > 120 then flyTo(r.Position + Vector3.new(0, 35, 0), 40) end
		else
			factoryActive = false
			-- Core chưa tải / chưa xuất hiện: cứ 2 phút ghé Nhà máy xem 1 lần (khi không đang bay / không trong Raid)
			if os.clock() - lastScout > 120 and not RT.flyBusy and (hrp.Position - FACTORY_POS).Magnitude > 500 then
				lastScout = os.clock()
				flyTo(FACTORY_POS + Vector3.new(0, 60, 0), 60)
				task.wait(6)
			end
		end
	end)

	-- ---------- Sửa bật V3 / V4 ----------
	-- Dùng lại hàm bấm nút / phím của khối Race (ENV.HalloweenRaceFns). Khi bật "Fix", vòng cũ nghỉ và vòng này lo:
	-- đủ nộ thì thử CẢ HAI (V4 = Y, V3 = T) trong cùng 1 lượt, nhớ cái nào đã chạy được để lần sau thử cái đó trước.
	local lastGood, lastRaceTry = nil, 0
	local function raceOn(ch)
		local rt = ch:FindFirstChild("RaceTransformed")
		if not rt then return false end
		if rt:IsA("BoolValue") then return rt.Value == true end
		return true
	end
	local function fireAbility()
		pcall(function()
			local rs = game:GetService("ReplicatedStorage")
			local rem = rs:FindFirstChild("Remotes") and rs.Remotes:FindFirstChild("CommE")
			if rem then rem:FireServer("ActivateAbility") end
		end)
	end
	local function sendKey(name)
		if UIS:GetFocusedTextBox() then return end
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc then return end
		pcall(function()
			VIM:SendKeyEvent(true, kc, false, game)
			task.wait(0.15)
			VIM:SendKeyEvent(false, kc, false, game)
		end)
	end
	local function tryRace(which, ch, e)
		local key = which == "V3" and "T" or "Y"
		local RF = ENV.HalloweenRaceFns
		local pressed = false
		if RF and RF.pressRace then pressed = select(2, pcall(RF.pressRace, which, key)) == true end
		if not pressed then sendKey(key) end
		if which == "V3" then task.wait(0.3); fireAbility() end
		task.wait(1.2)
		local v = tonumber(e.Value)
		if (not e.Parent) or (v and v < 0.9) or raceOn(ch) then return true end
		if which == "V4" then -- phím Y chưa ăn: thử thêm remote như V3 (1 lần)
			fireAbility()
			task.wait(1.0)
			v = tonumber(e.Value)
			return (not e.Parent) or (v and v < 0.9) or raceOn(ch)
		end
		return false
	end
	-- v22.8: bật CẢ V3 lẫn V4 trong cùng 1 lượt (trước đây xong 1 cái là dừng, hoặc thấy đã biến hình là bỏ qua cái còn lại).
	--  * V3 (T): khi thanh năng lượng tộc đầy.
	--  * V4 (Y): bấm ngay sau V3 (không đòi lại năng lượng đã tiêu cho V3), thử lại mỗi 6 giây cho tới khi bật được.
	--    Nếu chỉ bật V4 mà không bật V3 thì vẫn chờ thanh năng lượng đầy như cũ.
	local lastV3At, lastV4Try = -1e9, -1e9
	local function tryV4(ch)
		local RF = ENV.HalloweenRaceFns
		local pressed = false
		if RF and RF.pressRace then pressed = select(2, pcall(RF.pressRace, "V4", "Y")) == true end
		if not pressed then sendKey("Y") end
		task.wait(0.8)
		fireAbility() -- phím chưa ăn thì thử thêm remote 1 lần
		task.wait(0.6)
	end
	every(1, function()
		local rc = sec("Race")
		local wantV3, wantV4, forced = rc["Auto Turn On V3"], rc["Auto Turn On V4"], sec("Mirage")["Turn On Race"]
		if forced then wantV3, wantV4 = true, true end
		if not (wantV3 or wantV4) then return end
		local ch = alive()
		if not ch then return end
		local e = ch:FindFirstChild("RaceEnergy")
		local ev = e and tonumber(e.Value)
		-- V3
		if wantV3 and e and ev and ev >= 0.95 and os.clock() - lastRaceTry >= 3 and (forced or not raceOn(ch)) then
			lastRaceTry = os.clock()
			lastV3At = os.clock() -- tính mốc ngay lúc thử V3 (kể cả khi V3 chưa xác nhận được) để V4 vẫn được bấm kèm
			if tryRace("V3", ch, e) then lastGood = "V3" end
		end
		-- V4 kèm V3
		if wantV4 and os.clock() - lastV4Try >= 6 then
			local afterV3 = wantV3 and (os.clock() - lastV3At < 10)
			-- V4 bấm khi: vừa thử V3 / V3 đang bật / thanh năng lượng đầy / bật cưỡng bức / hoặc cứ 15 giây thử 1 lần (phím Y bấm thừa cũng không hại)
			local ready = afterV3 or raceOn(ch) or (ev and ev >= 0.95) or forced or (os.clock() - lastV4Try >= 15)
			if ready then
				lastV4Try = os.clock()
				tryV4(ch)
			end
		end
	end)

	-- ---------- Raid làm lại: mua trái raid, bắt đầu raid + đánh, kill aura đảo 4-5 ----------
	local RAID_FRUITS = { "flame", "ice", "quake", "light", "dark", "string", "rumble", "magma", "buddha", "sand", "phoenix", "dough" }
	local function raidOn() return sf()["Auto Start Raid And Attack"] == true or sec("Raid")["Auto Start Raid"] == true end
	local function raidActive()
		local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
		local t = main and main:FindFirstChild("Timer")
		if t and t.Visible then return true end
		local w = workspace:FindFirstChild("_WorldOrigin")
		local loc = w and w:FindFirstChild("Locations")
		return loc ~= nil and loc:FindFirstChild("Island 1") ~= nil
	end
	local function hasChip()
		for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if holder and holder:FindFirstChild("Special Microchip") then return true end
		end
		return false
	end
	local function raidIsland(i)
		local w = workspace:FindFirstChild("_WorldOrigin")
		local loc = w and w:FindFirstChild("Locations")
		local p = loc and loc:FindFirstChild("Island " .. i)
		return p and p:IsA("BasePart") and p.Position or nil
	end
	local summonCD
	local function findSummonButton()
		if summonCD and summonCD.Parent then return summonCD end
		local map = workspace:FindFirstChild("Map")
		if not map then return nil end
		for _, d in ipairs(map:GetDescendants()) do
			if d:IsA("ClickDetector") and (d:FindFirstAncestor("RaidSummon") or d:FindFirstAncestor("RaidSummon2")) then
				summonCD = d
				return d
			end
		end
	end
	local function ownsFruit(token)
		for _, holder in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if holder then
				for _, t in ipairs(holder:GetChildren()) do
					if t:IsA("Tool") and t.Name:lower():find(token, 1, true) then return true end
				end
			end
		end
		local ok, list = invRes("getInventoryFruits")
		if ok and type(list) == "table" then
			for _, f in pairs(list) do
				local name = type(f) == "table" and (f.Name or f.name) or (type(f) == "string" and f)
				if name and tostring(name):lower():find(token, 1, true) then return true end
			end
		end
		return false
	end

	-- Mua trái raid: ưu tiên trái đang chọn ở "Raid Chip"; chưa có và shop đang bán, đủ tiền thì mua
	local lastFruitBuy = {}
	every(25, function()
		if not sf()["Auto Buy Raid Fruit"] then return end
		local want = tostring(sec("Raid")["Raid Chip"] or "Flame"):lower()
		if ownsFruit(want) then return end
		local ok, list = invRes("GetFruits")
		if not ok or type(list) ~= "table" then return end
		local maxPrice = tonumber((tostring(sec("Fruit")["Fruit Price"] or ""):gsub("[^%d]", ""))) or math.huge
		local function tryBuy(token)
			for _, f in pairs(list) do
				if type(f) == "table" and f.OnSale and f.Name and tonumber(f.Price) and tostring(f.Name):lower():find(token, 1, true) then
					local price = tonumber(f.Price)
					if price <= maxPrice and price <= beli() and os.clock() - (lastFruitBuy[f.Name] or -999) > 60 then
						lastFruitBuy[f.Name] = os.clock()
						inv("PurchaseRawFruit", f.Name, false)
						notify("Mua trái raid: " .. tostring(f.Name) .. " (" .. tostring(price) .. ")")
						return true
					end
				end
			end
		end
		if tryBuy(want) then return end
		for _, token in ipairs(RAID_FRUITS) do -- shop không bán trái đang chọn: mua 1 trái raid khác đang bán
			if token ~= want and not ownsFruit(token) and tryBuy(token) then return end
		end
	end)

	-- Kill Aura Raid / đảo Tiền Sử: tầm 1000, không nghỉ (đưa "Distance Farm Aura" lên 1000, trả lại giá trị cũ khi hết)
	local auraBackup
	local function setWideAura(on)
		local s = cfg["Setting Farm"]
		if not s then return end
		if on and not auraBackup then
			auraBackup = s["Distance Farm Aura"]
			s["Distance Farm Aura"] = 1000
		elseif not on and auraBackup then
			s["Distance Farm Aura"] = auraBackup
			auraBackup = nil
		end
	end

	local function volcanoPresent()
		local mp = workspace:FindFirstChild("Map")
		if not mp then return false end
		for _, c in ipairs(mp:GetChildren()) do
			if c.Name:lower():find("prehistoric", 1, true) then return true end
		end
		return false
	end
	local KA = "Kill Aura Raid And Prehistoric"
	local idx, lastEnemySeen, inRaid = 1, os.clock(), false
	local function kaActive()
		if sf()[KA] ~= true then return false end
		return (raidOn() and inRaid) or volcanoPresent()
	end
	every(1, function() setWideAura(kaActive()) end)
	local lastBuy, lastStart, warnedSea = -999, -999, false
	every(1, function()
		if not raidOn() then
			inRaid = false
			return
		end
		if curSea() == 1 then
			if not warnedSea then warnedSea = true; notify("Raid chỉ có ở Sea 2 và Sea 3") end
			return
		end
		local _, hrp = alive()
		if not hrp then return end
		if not raidActive() then
			inRaid, idx = false, 1
			if not hasChip() and os.clock() - lastBuy > 15 then
				lastBuy = os.clock()
				local chip = tostring(sec("Raid")["Raid Chip"] or "Flame")
				if chip ~= "Chưa có trái Raid" then
					inv("RaidsNpc", "Select", chip)
					notify("Mua chip Raid: " .. chip)
					task.wait(1.5)
				end
			end
			if hasChip() and os.clock() - lastStart > 20 then
				local cd = findSummonButton()
				local part = cd and cd.Parent
				if part and part:IsA("BasePart") then
					lastStart = os.clock()
					flyTo(part.Position + Vector3.new(0, 4, 0), 40)
					if type(fireclickdetector) == "function" then pcall(fireclickdetector, cd) end
					notify("Đã bấm nút khởi động Raid")
					task.wait(3)
				else
					lastStart = os.clock() - 10
					notify("Không thấy nút khởi động Raid (đứng quá xa nên map chưa tải?)")
				end
			end
		else
			inRaid = true
			local pos = raidIsland(idx)
			if pos then
				if enemiesNear(hrp.Position, 350) then
					lastEnemySeen = os.clock()
				elseif os.clock() - lastEnemySeen > 4 then
					if (hrp.Position - pos).Magnitude > 200 then
						RT.resetSpot = true
						flyTo(pos + Vector3.new(0, 40, 0), 40)
						lastEnemySeen = os.clock()
					elseif idx < 5 then
						idx = idx + 1
						RT.resetSpot = true
						lastEnemySeen = os.clock()
					end
				end
			end
		end
	end)

	-- Gắn vào chuỗi RT.raidMode (khối này chạy sau cùng nên là lớp ngoài): đang trong Raid / có boss Core thì engine đánh kiểu Aura
	local prevRaid = RT.raidMode
	RT.raidMode = function()
		if raidOn() and inRaid then return { aura = true } end
		if sf()["Auto Factory"] and factoryActive then return { aura = true } end
		if sf()[KA] == true and volcanoPresent() then
			local _, hrp = alive()
			if hrp and enemiesNear(hrp.Position, 1000) then return { aura = true } end
		end
		if questBoss then return { mobs = { questBoss } } end
		return prevRaid and prevRaid() or nil
	end
end

-- ===== Module QuestMobVN (nhận nhiệm vụ + gom quái thật + boss Katakuri / Tyrant) + Bật nhanh + Kiểm tra remote / NPC =====
-- Hiện build này KHÔNG có BossVNQuestLoop / BossVNEngine cũ để thay. Module chạy ĐỘC LẬP và mặc định KHÔNG tự lặp,
-- vì nó dùng tên Remote đoán và sẽ giằng co với engine farm chính. Muốn chạy vòng của module: ENV.HalloweenVN.UseQuestMobLoop = true
do
local ENVH = { Quest = {}, Boss = {}, Farm = {} }
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local function Enabled(section, key)
    local sec = ENVH[section]
    return type(sec) == "table" and sec[key] == true
end
local QuestMobVN = {}

QuestMobVN.State = {
    LastLevelQuest = 0,
    LastBossQuest = 0,
    LastSummon = 0,
    LastBossAttack = 0,
    LastMobAttack = 0,
    CurrentBoss = nil,
    CurrentMob = nil,
    AcceptedLevel = false,
    AcceptedKatakuri = false,
    AcceptedTyrant = false
}

QuestMobVN.BossProfiles = {
    Katakuri = {
        Id = "Katakuri",
        Aliases = {
            "Katakuri",
            "Katakuri Boss",
            "Cake Prince"
        },
        NPC = {
            "Quest Giver",
            "Questgiver",
            "Quest Giver NPC",
            "Bartilo",
            "Citizen",
            "Remy"
        }
    },
    Tyrant = {
        Id = "Tyrant",
        Aliases = {
            "Tyrant of the Skies",
            "Tyrant of Blackfyre",
            "Blackfyre Tyrant",
            "Tyrant"
        },
        NPC = {
            "Quest Giver",
            "Questgiver",
            "Quest Giver NPC",
            "Bartilo",
            "Citizen"
        }
    }
}

QuestMobVN.IgnoreMobNames = {
    "fake",
    "illusion",
    "phantom",
    "clone",
    "visual",
    "decoy",
    "dummy",
    "mirror",
    "invisible",
    "fake boss",
    "boss fake"
}

QuestMobVN.NPCNames = {
    "quest giver",
    "questgiver",
    "quest giver npc",
    "quest master",
    "bartilo",
    "remy",
    "grey",
    "da seller of deities",
    "seller of deities",
    "da monkey pirate",
    "monkey pirate",
    "haki master",
    "haki trainer",
    "dojo trainer",
    "sharkman master",
    "fruit dealer",
    "flower shop",
    "crazy tracker",
    "kibitzer",
    "blackbeard"
}

QuestMobVN.RemoteNames = {
    AcceptQuest = {
        "AcceptQuest",
        "QuestAccept",
        "StartQuest",
        "AcceptChallenge",
        "ChallengeAccept"
    },
    SummonBoss = {
        "SummonBoss",
        "SpawnBoss",
        "BossSummon",
        "StartBossFight",
        "ChallengeBoss",
        "FightBoss"
    },
    Attack = {
        "AttackTarget",
        "MeleeAttack",
        "CombatAttack",
        "DamageTarget",
        "Attack"
    }
}

if ENVH.Quest == nil then
    ENVH.Quest = {}
end

if ENVH.Boss == nil then
    ENVH.Boss = {}
end

if ENVH.Farm == nil then
    ENVH.Farm = {}
end

local defaults = {
    ["Auto Accept Quest Level"] = false,
    ["Auto Accept Boss Quest"] = false,
    ["Auto Farm Katakuri"] = false,
    ["Auto Farm Tyrant"] = false,
    ["Auto Attack Summoned Boss"] = false,
    ["Auto Farm Real Mob"] = false,
    ["Teleport To Boss"] = false,
    ["Teleport To Mob"] = false,
    ["Prioritize Boss"] = false
}

for key, value in pairs(defaults) do
    if key == "Auto Accept Quest Level"
        or key == "Auto Accept Boss Quest"
    then
        if ENVH.Quest[key] == nil then
            ENVH.Quest[key] = value
        end
    elseif key == "Auto Farm Katakuri"
        or key == "Auto Farm Tyrant"
        or key == "Auto Attack Summoned Boss"
    then
        if ENVH.Boss[key] == nil then
            ENVH.Boss[key] = value
        end
    else
        if ENVH.Farm[key] == nil then
            ENVH.Farm[key] = value
        end
    end
end

VN_TEXT["Auto Accept Quest Level"] = "Tự nhận nhiệm vụ cấp độ"
VN_TEXT["Auto Accept Boss Quest"] = "Tự nhận nhiệm vụ boss"
VN_TEXT["Auto Farm Katakuri"] = "Tự farm Katakuri"
VN_TEXT["Auto Farm Tyrant"] = "Tự farm Tyrant"
VN_TEXT["Auto Attack Summoned Boss"] = "Tự đánh boss đã triệu hồi"
VN_TEXT["Auto Farm Real Mob"] = "Tự farm quái thật"
VN_TEXT["Teleport To Boss"] = "Teleport tới boss"
VN_TEXT["Teleport To Mob"] = "Teleport tới quái"
VN_TEXT["Prioritize Boss"] = "Ưu tiên boss"

local function QuestMobContains(text, keyword)
    if not text or not keyword then
        return false
    end

    return string.find(
        string.lower(text),
        string.lower(keyword),
        1,
        true
    ) ~= nil
end

local function QuestMobGetRoot(instance)
    if not instance then
        return nil
    end

    if instance:IsA("BasePart") then
        return instance
    end

    return instance:FindFirstChild("HumanoidRootPart")
        or instance:FindFirstChild("Head")
        or instance:FindFirstChildOfClass("BasePart")
end

local function QuestMobGetPlayerRoot()
    local character = Player.Character

    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
end

local function QuestMobGetDistance(instance)
    local playerRoot = QuestMobGetPlayerRoot()
    local targetRoot = QuestMobGetRoot(instance)

    if not playerRoot or not targetRoot then
        return math.huge
    end

    return (playerRoot.Position - targetRoot.Position).Magnitude
end

local function QuestMobIsPlayerCharacter(model)
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer.Character == model then
            return true
        end
    end

    return false
end

local function QuestMobGetHumanoid(model)
    if not model or not model:IsA("Model") then
        return nil
    end

    return model:FindFirstChildOfClass("Humanoid")
end

local function QuestMobIsAlive(model)
    local humanoid = QuestMobGetHumanoid(model)
    return humanoid ~= nil and humanoid.Health > 0
end

local function QuestMobGetRoleText(model)
    local pieces = {
        model.Name or ""
    }

    local attributes = {
        "NPC",
        "Npc",
        "Role",
        "Type",
        "Category",
        "EnemyType",
        "Team"
    }

    for _, attribute in ipairs(attributes) do
        local value = model:GetAttribute(attribute)

        if value ~= nil then
            table.insert(pieces, tostring(value))
        end
    end

    return table.concat(pieces, " ")
end

local function QuestMobIsFake(model)
    local role = QuestMobGetRoleText(model)

    for _, keyword in ipairs(QuestMobVN.IgnoreMobNames) do
        if QuestMobContains(role, keyword) then
            return true
        end
    end

    local fakeAttributes = {
        "IsFake",
        "Fake",
        "IsIllusion",
        "Illusion",
        "IsPhantom",
        "Phantom",
        "IsVisual",
        "Visual",
        "IsDecoy",
        "Decoy"
    }

    for _, attribute in ipairs(fakeAttributes) do
        if model:GetAttribute(attribute) == true then
            return true
        end
    end

    return false
end

local function QuestMobIsNPC(model)
    local role = QuestMobGetRoleText(model)

    if model:GetAttribute("NPC") == true
        or model:GetAttribute("IsNPC") == true
        or model:GetAttribute("Npc") == true
    then
        return true
    end

    for _, keyword in ipairs(QuestMobVN.NPCNames) do
        if QuestMobContains(role, keyword) then
            return true
        end
    end

    return false
end

local function QuestMobIsBossName(name)
    local lower = string.lower(name or "")

    return QuestMobContains(lower, "katakuri")
        or QuestMobContains(lower, "tyrant")
        or QuestMobContains(lower, "dough king")
        or QuestMobContains(lower, "darkbeard")
        or QuestMobContains(lower, "rip indra")
        or QuestMobContains(lower, "soul reaper")
        or QuestMobContains(lower, "soul ember")
        or QuestMobContains(lower, "awakened boss")
end

local function QuestMobGetButtons()
    if type(GetButtons) == "function" then
        local ok, result = pcall(GetButtons)

        if ok and type(result) == "table" then
            return result
        end
    end

    local result = {}
    local playerGui = Player:FindFirstChild("PlayerGui")

    if not playerGui then
        return result
    end

    for _, item in ipairs(playerGui:GetDescendants()) do
        if item:IsA("TextButton")
            or item:IsA("ImageButton")
            or item:IsA("GuiButton")
        then
            table.insert(result, item)
        end
    end

    return result
end

local function QuestMobGetButtonContext(button)
    local pieces = {}

    if button.Text and button.Text ~= "" then
        table.insert(pieces, button.Text)
    end

    if button.Name and button.Name ~= "" then
        table.insert(pieces, button.Name)
    end

    local current = button.Parent

    for _ = 1, 6 do
        if not current then
            break
        end

        for _, item in ipairs(current:GetDescendants()) do
            if item:IsA("TextLabel") or item:IsA("TextButton") then
                if item.Text and item.Text ~= "" then
                    table.insert(pieces, item.Text)
                end
            end
        end

        current = current.Parent
    end

    return table.concat(pieces, " ")
end

local function QuestMobClickButton(button)
    if not button then
        return false
    end

    local ok = pcall(function()
        button.Visible = true
        button.Active = true
        button:Activate()
    end)

    return ok
end

local function QuestMobClickMatching(callback)
    for _, button in ipairs(QuestMobGetButtons()) do
        local context = QuestMobGetButtonContext(button)

        if callback(context, button) then
            if QuestMobClickButton(button) then
                return true, button
            end
        end
    end

    return false, nil
end

local function QuestMobFindRemote(names)
    for _, name in ipairs(names or {}) do
        local remotesFolder = ReplicatedStorage:FindFirstChild("RemotesFolder")

        if remotesFolder then
            local exact = remotesFolder:FindFirstChild(name)

            if exact and (
                exact:IsA("RemoteEvent")
                or exact:IsA("RemoteFunction")
            ) then
                return exact
            end
        end

        local direct = ReplicatedStorage:FindFirstChild(name)

        if direct and (
            direct:IsA("RemoteEvent")
            or direct:IsA("RemoteFunction")
        ) then
            return direct
        end
    end

    for _, item in ipairs(ReplicatedStorage:GetDescendants()) do
        if item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then
            for _, name in ipairs(names or {}) do
                if string.lower(item.Name or "") == string.lower(name) then
                    return item
                end
            end
        end
    end

    return nil
end

local function QuestMobFireRemote(names, ...)
    local remote = QuestMobFindRemote(names)

    if not remote then
        return false
    end

    local arguments = {
        ...
    }

    local ok = false

    if remote:IsA("RemoteEvent") then
        ok = pcall(function()
            remote:FireServer(table.unpack(arguments, 1, #arguments))
        end)
    else
        ok = pcall(function()
            remote:InvokeServer(table.unpack(arguments, 1, #arguments))
        end)
    end

    return ok
end

local function QuestMobTeleportNear(model, distance)
    if not model then
        return false
    end

    local playerRoot = QuestMobGetPlayerRoot()
    local targetRoot = QuestMobGetRoot(model)

    if not playerRoot or not targetRoot then
        return false
    end

    local offset = distance or 10
    local direction = Vector3.new(1, 0, 0)

    ok = pcall(function()
        playerRoot.CFrame = CFrame.new(
            targetRoot.Position + direction * offset + Vector3.new(0, 3, 0)
        )
    end)

    return ok
end

local function QuestMobVisitNPC(model)
    if not model then
        return false
    end

    QuestMobTeleportNear(model, 7)

    local bestPrompt

    for _, item in ipairs(model:GetDescendants()) do
        if item:IsA("ProximityPrompt") then
            if not bestPrompt then
                bestPrompt = item
            end

            local text = item.ActionText
                or item.ObjectText
                or item.Name
                or ""

            if QuestMobContains(text, "quest")
                or QuestMobContains(text, "nhiệm vụ")
            then
                bestPrompt = item
                break
            end
        end
    end

    if bestPrompt then
        pcall(function()
            fireproximityprompt(bestPrompt)
        end)
    end

    return true
end

local function QuestMobFindQuestNPC(aliases)
    local best
    local bestDistance = math.huge

    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("Model")
            and item ~= Player.Character
            and not QuestMobIsPlayerCharacter(item)
        then
            local role = QuestMobGetRoleText(item)
            local matched = false

            for _, alias in ipairs(aliases or {}) do
                if QuestMobContains(role, alias) then
                    matched = true
                    break
                end
            end

            if not matched and aliases == nil then
                for _, prompt in ipairs(item:GetDescendants()) do
                    if prompt:IsA("ProximityPrompt") then
                        local text = prompt.ActionText
                            or prompt.ObjectText
                            or ""

                        if QuestMobContains(text, "quest")
                            or QuestMobContains(text, "nhiệm vụ")
                        then
                            matched = true
                            break
                        end
                    end
                end
            end

            if matched then
                local distance = QuestMobGetDistance(item)

                if distance < bestDistance then
                    bestDistance = distance
                    best = item
                end
            end
        end
    end

    return best, bestDistance
end

local function QuestMobAddActivity(text)
    if type(AddActivity) == "function" then
        pcall(AddActivity, text)
    end
end

local function QuestMobAddError(title, text)
    if type(AddError) == "function" then
        pcall(AddError, title, text)
    end
end

local function QuestMobAcceptLevelQuest()
    local now = os.clock()

    if now - QuestMobVN.State.LastLevelQuest < 1.2 then
        return false
    end

    QuestMobVN.State.LastLevelQuest = now

    local clicked = QuestMobClickMatching(function(context)
        local lower = string.lower(context)

        if not QuestMobContains(lower, "accept") then
            return false
        end

        if QuestMobContains(lower, "katakuri")
            or QuestMobContains(lower, "tyrant")
            or QuestMobContains(lower, "boss")
        then
            return false
        end

        return QuestMobContains(lower, "quest")
            or QuestMobContains(lower, "nhiệm vụ")
            or QuestMobContains(lower, "accept")
    end)

    if clicked then
        QuestMobVN.State.AcceptedLevel = true
        QuestMobAddActivity("Đã nhận nhiệm vụ cấp độ")
        return true
    end

    local npc = QuestMobFindQuestNPC({
        "Quest Giver",
        "Questgiver",
        "Quest Giver NPC",
        "Quest Master",
        "Bartilo",
        "Citizen",
        "Remy",
        "Captain",
        "Military"
    })

    if npc then
        QuestMobVisitNPC(npc)
        task.wait(0.12)

        clicked = QuestMobClickMatching(function(context)
            return QuestMobContains(context, "Accept Quest")
                or QuestMobContains(context, "Accept Challenge")
                or QuestMobContains(context, "Start Quest")
                or QuestMobContains(context, "Nhận nhiệm vụ")
        end)

        if clicked then
            QuestMobVN.State.AcceptedLevel = true
            QuestMobAddActivity("Đã nhận nhiệm vụ cấp độ")
            return true
        end
    end

    local remoteSent = QuestMobFireRemote(
        QuestMobVN.RemoteNames.AcceptQuest,
        "Level"
    )

    if remoteSent then
        QuestMobVN.State.AcceptedLevel = true
        QuestMobAddActivity("Đã gửi lệnh nhận nhiệm vụ cấp độ")
        return true
    end

    return false
end

local function QuestMobAcceptBossQuest(profile)
    if not profile then
        return false
    end

    local now = os.clock()

    if now - QuestMobVN.State.LastBossQuest < 1.5 then
        return false
    end

    QuestMobVN.State.LastBossQuest = now

    local clicked = QuestMobClickMatching(function(context)
        local hasAccept = QuestMobContains(context, "accept")
            or QuestMobContains(context, "nhận")
            or QuestMobContains(context, "tiếp nhận")

        local hasBoss = false

        for _, alias in ipairs(profile.Aliases) do
            if QuestMobContains(context, alias) then
                hasBoss = true
                break
            end
        end

        return hasAccept and hasBoss
    end)

    if clicked then
        QuestMobAddActivity("Đã nhận nhiệm vụ " .. profile.Id)
        return true
    end

    local npc = QuestMobFindQuestNPC(profile.NPC)

    if npc then
        QuestMobVisitNPC(npc)
        task.wait(0.12)

        clicked = QuestMobClickMatching(function(context)
            local hasAccept = QuestMobContains(context, "accept")
                or QuestMobContains(context, "nhận")
                or QuestMobContains(context, "tiếp nhận")

            local hasQuest = QuestMobContains(context, "quest")
                or QuestMobContains(context, "nhiệm vụ")
                or QuestMobContains(context, "challenge")

            local hasBoss = false

            for _, alias in ipairs(profile.Aliases) do
                if QuestMobContains(context, alias) then
                    hasBoss = true
                    break
                end
            end

            return hasAccept and (hasQuest or hasBoss)
        end)

        if clicked then
            QuestMobAddActivity("Đã nhận nhiệm vụ " .. profile.Id)
            return true
        end
    end

    local remoteSent = QuestMobFireRemote(
        QuestMobVN.RemoteNames.AcceptQuest,
        profile.Id
    )

    if remoteSent then
        QuestMobAddActivity("Đã gửi lệnh nhận nhiệm vụ " .. profile.Id)
        return true
    end

    return false
end

local function QuestMobFindBoss(profile)
    if not profile then
        return nil
    end

    local best
    local bestDistance = math.huge

    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("Model")
            and item ~= Player.Character
            and not QuestMobIsPlayerCharacter(item)
            and QuestMobIsAlive(item)
            and not QuestMobIsFake(item)
        then
            local matched = false

            for _, alias in ipairs(profile.Aliases) do
                if QuestMobContains(item.Name, alias) then
                    matched = true
                    break
                end
            end

            if matched then
                local distance = QuestMobGetDistance(item)

                if distance < bestDistance then
                    bestDistance = distance
                    best = item
                end
            end
        end
    end

    return best
end

local function QuestMobSummonBoss(profile)
    if not profile then
        return false
    end

    local now = os.clock()

    if now - QuestMobVN.State.LastSummon < 2 then
        return false
    end

    QuestMobVN.State.LastSummon = now

    local clicked = QuestMobClickMatching(function(context)
        local hasAction = QuestMobContains(context, "summon")
            or QuestMobContains(context, "challenge")
            or QuestMobContains(context, "fight")
            or QuestMobContains(context, "triệu hồi")

        local hasBoss = false

        for _, alias in ipairs(profile.Aliases) do
            if QuestMobContains(context, alias) then
                hasBoss = true
                break
            end
        end

        return hasAction and hasBoss
    end)

    if clicked then
        QuestMobAddActivity("Đang triệu hồi " .. profile.Id)
        return true
    end

    local npc = QuestMobFindQuestNPC(profile.NPC)

    if npc then
        QuestMobVisitNPC(npc)
        task.wait(0.15)

        clicked = QuestMobClickMatching(function(context)
            local hasAction = QuestMobContains(context, "summon")
                or QuestMobContains(context, "challenge")
                or QuestMobContains(context, "fight")
                or QuestMobContains(context, "triệu hồi")

            local hasBoss = false

            for _, alias in ipairs(profile.Aliases) do
                if QuestMobContains(context, alias) then
                    hasBoss = true
                    break
                end
            end

            return hasAction and hasBoss
        end)

        if clicked then
            QuestMobAddActivity("Đang triệu hồi " .. profile.Id)
            return true
        end
    end

    local remoteSent = QuestMobFireRemote(
        QuestMobVN.RemoteNames.SummonBoss,
        profile.Id
    )

    if remoteSent then
        QuestMobAddActivity("Đã gửi lệnh triệu hồi " .. profile.Id)
        return true
    end

    return false
end

local function QuestMobAttackTarget(target)
    if not target then
        return false
    end

    if type(AttackTarget) == "function" then
        local ok = pcall(AttackTarget, target)

        if ok then
            return true
        end
    end

    local remoteSent = QuestMobFireRemote(
        QuestMobVN.RemoteNames.Attack,
        target
    )

    return remoteSent
end

local function QuestMobAttackBoss(profile)
    if not profile then
        return false
    end

    local boss = QuestMobFindBoss(profile)

    if not boss then
        QuestMobVN.State.CurrentBoss = nil
        return false
    end

    QuestMobVN.State.CurrentBoss = boss

    if Enabled("Farm", "Teleport To Boss") then
        QuestMobTeleportNear(boss, 12)
    end

    if type(State) == "table" then
        State.CurrentTarget = boss
        State.LastTarget = boss
    end

    QuestMobAttackTarget(boss)

    return true
end

local function QuestMobIsRealMob(model)
    if not model
        or not model:IsA("Model")
        or model == Player.Character
        or QuestMobIsPlayerCharacter(model)
    then
        return false
    end

    if not QuestMobIsAlive(model) then
        return false
    end

    if QuestMobIsFake(model)
        or QuestMobIsNPC(model)
        or QuestMobIsBossName(model.Name)
    then
        return false
    end

    if not QuestMobGetRoot(model) then
        return false
    end

    local isMob = model:GetAttribute("IsMob") == true
        or model:GetAttribute("Mob") == true
        or model:GetAttribute("Enemy") == true
        or model:GetAttribute("IsEnemy") == true

    if isMob then
        return true
    end

    local name = string.lower(model.Name or "")

    local mobWords = {
        "bandit",
        "marine",
        "rebel",
        "pirate",
        "brute",
        "duelist",
        "swordsman",
        "gunman",
        "assassin",
        "slinger",
        "sentry",
        "enemy",
        "mob",
        "guard",
        "prisoner",
        "laborer",
        "monster"
    }

    for _, word in ipairs(mobWords) do
        if QuestMobContains(name, word) then
            return true
        end
    end

    return true
end

local function QuestMobFindRealMob()
    local best
    local bestDistance = math.huge

    for _, item in ipairs(Workspace:GetDescendants()) do
        if QuestMobIsRealMob(item) then
            local distance = QuestMobGetDistance(item)

            if distance < bestDistance then
                bestDistance = distance
                best = item
            end
        end
    end

    return best
end

local function QuestMobFarmRealMob()
    local now = os.clock()

    if now - QuestMobVN.State.LastMobAttack < 0.2 then
        return false
    end

    QuestMobVN.State.LastMobAttack = now

    local mob = QuestMobFindRealMob()

    if not mob then
        QuestMobVN.State.CurrentMob = nil
        return false
    end

    QuestMobVN.State.CurrentMob = mob

    if Enabled("Farm", "Teleport To Mob") then
        QuestMobTeleportNear(mob, 9)
    end

    if type(State) == "table" then
        State.CurrentTarget = mob
        State.LastTarget = mob
    end

    QuestMobAttackTarget(mob)

    return true
end

local function QuestMobRun()
    if Enabled("Quest", "Auto Accept Quest Level") then
        QuestMobAcceptLevelQuest()
    end

    if Enabled("Quest", "Auto Accept Boss Quest") then
        if Enabled("Boss", "Auto Farm Katakuri") then
            QuestMobAcceptBossQuest(QuestMobVN.BossProfiles.Katakuri)
        end

        if Enabled("Boss", "Auto Farm Tyrant") then
            QuestMobAcceptBossQuest(QuestMobVN.BossProfiles.Tyrant)
        end
    end

    local bossAttacked = false

    if Enabled("Boss", "Auto Farm Katakuri") then
        if Enabled("Boss", "Auto Attack Summoned Boss") then
            QuestMobSummonBoss(QuestMobVN.BossProfiles.Katakuri)
        end

        bossAttacked = QuestMobAttackBoss(
            QuestMobVN.BossProfiles.Katakuri
        )
    end

    if not bossAttacked and Enabled("Boss", "Auto Farm Tyrant") then
        if Enabled("Boss", "Auto Attack Summoned Boss") then
            QuestMobSummonBoss(QuestMobVN.BossProfiles.Tyrant)
        end

        bossAttacked = QuestMobAttackBoss(
            QuestMobVN.BossProfiles.Tyrant
        )
    end

    local prioritizeBoss = Enabled("Farm", "Prioritize Boss")

    if Enabled("Farm", "Auto Farm Real Mob") then
        if not prioritizeBoss or not bossAttacked then
            QuestMobFarmRealMob()
        end
    end
end


local function QuestMobDiagnostics()
    -- Kiểm tra remote + vị trí NPC trong build hiện tại; ghi ra Halloween_Diag.txt (nếu executor có writefile)
    local lines = { "Diagnostics " .. os.date("%H:%M:%S") .. " | PlaceId=" .. tostring(game.PlaceId) }
    local remotes = {}
    for _, item in ipairs(ReplicatedStorage:GetDescendants()) do
        if item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then table.insert(remotes, item:GetFullName()) end
    end
    table.sort(remotes)
    lines[#lines + 1] = "== REMOTES (" .. #remotes .. ")"
    for _, r in ipairs(remotes) do lines[#lines + 1] = r end
    lines[#lines + 1] = "== NPC trong workspace.NPCs (tên | vị trí)"
    local npcFolder = Workspace:FindFirstChild("NPCs")
    local found = 0
    if npcFolder then
        for _, n in ipairs(npcFolder:GetChildren()) do
            local root = QuestMobGetRoot(n)
            local nm = n.Name:lower()
            local tag = (nm:find("quest", 1, true) or nm:find("tiki", 1, true) or nm:find("cake", 1, true) or nm:find("haunted", 1, true)) and "  <-- nhiệm vụ?" or ""
            lines[#lines + 1] = n.Name .. " | " .. (root and tostring(root.Position) or "không có vị trí") .. tag
            found = found + 1
        end
    end
    if found == 0 then lines[#lines + 1] = "(không thấy workspace.NPCs hoặc trống)" end
    local npcs = {
        Level = QuestMobFindQuestNPC({ "Quest Giver", "Questgiver", "Bartilo", "Citizen", "Remy" }),
        Katakuri = QuestMobFindQuestNPC(QuestMobVN.BossProfiles.Katakuri.NPC),
        Tyrant = QuestMobFindQuestNPC(QuestMobVN.BossProfiles.Tyrant.NPC),
    }
    for key, npc in pairs(npcs) do lines[#lines + 1] = "Module tìm " .. key .. ": " .. (npc and npc:GetFullName() or "KHÔNG THẤY") end
    local txt = table.concat(lines, "\n")
    print(txt)
    if type(writefile) == "function" then pcall(writefile, "Halloween_Diag.txt", txt) end
    return { Remotes = remotes, NPCs = npcs, Text = txt }
end

local function QuickEnable()
    -- Công tắc của module (file bật nhanh)
    for _, k in ipairs({ "Auto Accept Quest Level", "Auto Accept Boss Quest" }) do ENVH.Quest[k] = true end
    for _, k in ipairs({ "Auto Farm Katakuri", "Auto Farm Tyrant", "Auto Attack Summoned Boss" }) do ENVH.Boss[k] = true end
    for _, k in ipairs({ "Auto Farm Real Mob", "Teleport To Boss", "Teleport To Mob", "Prioritize Boss" }) do ENVH.Farm[k] = true end
    -- Công tắc tương ứng của engine farm chính (nhận nhiệm vụ Level / Bones / Katakuri / Tyrant, gom quái thật, tự triệu hồi + đánh boss)
    local f = cfg.Farm or {}
    for _, k in ipairs({ "Auto Quest", "Accept Quest Once", "Auto Accept Quest Level", "Bring Mob", "Pull To Open Spot", "Pull Only Free Mobs",
        "Kill Gathered Before Quest", "Farm Multi Spots", "Rotate Quest NPCs" }) do f[k] = true end
    f["Ignore Summon and Attack Katakuri"] = false
    f["Ignore Summon and Attack Tyrant of the sky"] = false
end

QuestMobVN.Run = QuestMobRun
QuestMobVN.Diagnostics = QuestMobDiagnostics
QuestMobVN.QuickEnable = QuickEnable
ENV.HalloweenVN = ENV.HalloweenVN or {}
ENV.HalloweenVN.QuestMob = QuestMobVN
ENV.HalloweenVN.QuestMobDiagnostics = QuestMobDiagnostics
ENV.HalloweenVN.QuickEnable = QuickEnable
ENV.HalloweenVN.Config = ENVH

Hooks["Quick Enable"] = function()
    if (cfg.Farm or {})["Quick Enable"] == true then pcall(QuickEnable) end
end
Hooks["Run Diagnostics"] = function()
    if (cfg.Farm or {})["Run Diagnostics"] == true then task.spawn(function() pcall(QuestMobDiagnostics) end) end
end

-- vòng chạy của module: chỉ chạy khi bật UseQuestMobLoop (mặc định tắt để không giằng co với engine farm chính)
-- ===== QuestFarmVN (gom quái về 1 điểm cố định + chuyển nhiệm vụ + kiểm tra hồi sinh / đổi đảo) — đặt sau QuestMobVN, trước vòng chạy =====
local QuestFarmVN = {}
QuestFarmVN.F = {} -- toàn bộ hàm của module nằm trong bảng này (tránh vượt giới hạn 200 biến local của Lua)

QuestFarmVN.Config = {
    MobRange = 500,
    BringMobCount = 6,
    GatherRadius = 12,
    GatherTimeout = 6,
    AttackRange = 30,
    QuestAcceptCooldown = 2,
    QuestSwitchCooldown = 3,
    QuestUIDelay = 0.25,
    RespawnCheckInterval = 1.5
}

QuestFarmVN.State = {
    ActiveQuestName = nil,
    ActiveQuestKey = nil,
    ActiveMobName = nil,
    GatherPoint = nil,
    GatherStartTime = 0,
    GatherLocked = false,
    GatheredModels = {},
    LastAcceptTime = 0,
    LastSwitchTime = 0,
    LastRespawnCheck = 0,
    LastIslandCheck = 0,
    LastIslandPos = nil,
    LastHealth = 0,
    IsDead = false,
    LastQuestUIRefresh = 0,
    QuestCompleted = false,
    AttackBlockedUntil = 0
}

QuestFarmVN.IgnoreNameWords = {
    "fake",
    "illusion",
    "phantom",
    "clone",
    "visual",
    "decoy",
    "dummy",
    "mirror",
    "invisible",
    "summoned",
    "spirit",
    "ghost"
}

function QuestFarmVN.F.Contains(text, keyword)
    if not text or not keyword then
        return false
    end

    return string.find(
        string.lower(text),
        string.lower(keyword),
        1,
        true
    ) ~= nil
end

-- Blox Fruits: quái nằm trong workspace.Enemies; quét cả Workspace mỗi 0.2 giây sẽ rất nặng nên chỉ quét Enemies (không có thì quét cả Workspace)
function QuestFarmVN.F.MobItems()
    local en = Workspace:FindFirstChild("Enemies")

    if en then
        return en:GetChildren()
    end

    return Workspace:GetDescendants()
end

function QuestFarmVN.F.GetPlayerRoot()
    local character = Player.Character

    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
end

function QuestFarmVN.F.GetPlayerHumanoid()
    local character = Player.Character

    if not character then
        return nil
    end

    return character:FindFirstChildOfClass("Humanoid")
end

function QuestFarmVN.F.GetRoot(model)
    if not model then
        return nil
    end

    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Head")
        or model:FindFirstChildOfClass("BasePart")
end

function QuestFarmVN.F.GetHumanoid(model)
    if not model or not model:IsA("Model") then
        return nil
    end

    return model:FindFirstChildOfClass("Humanoid")
end

function QuestFarmVN.F.IsAlive(model)
    local humanoid = QuestFarmVN.F.GetHumanoid(model)
    return humanoid ~= nil and humanoid.Health > 0
end

function QuestFarmVN.F.IsPlayerCharacter(model)
    for _, other in ipairs(Players:GetPlayers()) do
        if other.Character == model then
            return true
        end
    end

    return false
end

function QuestFarmVN.F.IsFake(model)
    local role = (model.Name or "")

    for _, attribute in ipairs({
        "NPC",
        "Npc",
        "Role",
        "Type",
        "Category",
        "EnemyType"
    }) do
        local value = model:GetAttribute(attribute)

        if value ~= nil then
            role = role .. " " .. tostring(value)
        end
    end

    for _, word in ipairs(QuestFarmVN.IgnoreNameWords) do
        if QuestFarmVN.F.Contains(role, word) then
            return true
        end
    end

    for _, attribute in ipairs({
        "IsFake",
        "Fake",
        "IsIllusion",
        "IsPhantom",
        "IsVisual",
        "IsDecoy"
    }) do
        if model:GetAttribute(attribute) == true then
            return true
        end
    end

    return false
end

function QuestFarmVN.F.GetButtons()
    if type(GetButtons) == "function" then
        local ok, result = pcall(GetButtons)

        if ok and type(result) == "table" then
            return result
        end
    end

    local result = {}
    local playerGui = Player:FindFirstChild("PlayerGui")

    if not playerGui then
        return result
    end

    for _, item in ipairs(playerGui:GetDescendants()) do
        if (item:IsA("TextButton")
            or item:IsA("ImageButton")
            or item:IsA("GuiButton"))
            and not item:IsDescendantOf(gui)
        then
            table.insert(result, item)
        end
    end

    return result
end

function QuestFarmVN.F.GetLabels()
    local result = {}
    local playerGui = Player:FindFirstChild("PlayerGui")

    if not playerGui then
        return result
    end

    for _, item in ipairs(playerGui:GetDescendants()) do
        if (item:IsA("TextLabel")
            or item:IsA("TextButton")
            or item:IsA("TextBox"))
            and not item:IsDescendantOf(gui) -- bỏ qua menu của chính script (có chữ "Quest", "Complete"... gây đọc nhầm)
        then
            table.insert(result, item)
        end
    end

    return result
end

function QuestFarmVN.F.GetButtonContext(button)
    local pieces = {}

    if button.Text and button.Text ~= "" then
        table.insert(pieces, button.Text)
    end

    if button.Name and button.Name ~= "" then
        table.insert(pieces, button.Name)
    end

    local current = button.Parent

    for _ = 1, 6 do
        if not current then
            break
        end

        for _, item in ipairs(current:GetDescendants()) do
            if item:IsA("TextLabel") or item:IsA("TextButton") then
                if item.Text and item.Text ~= "" then
                    table.insert(pieces, item.Text)
                end
            end
        end

        current = current.Parent
    end

    return table.concat(pieces, " ")
end

function QuestFarmVN.F.ClickButton(button)
    if not button then
        return false
    end

    local ok = pcall(function()
        button.Visible = true
        button.Active = true
        button:Activate()
    end)

    return ok
end

function QuestFarmVN.F.ClickMatching(callback)
    for _, button in ipairs(QuestFarmVN.F.GetButtons()) do
        local context = QuestFarmVN.F.GetButtonContext(button)

        if callback(context, button) then
            if QuestFarmVN.F.ClickButton(button) then
                return true, button
            end
        end
    end

    return false, nil
end

function QuestFarmVN.F.ReadQuestUI()
    local questTitle = nil
    local questMob = nil
    local questProgress = nil
    local questCompleted = false
    local questVisible = false

    for _, label in ipairs(QuestFarmVN.F.GetLabels()) do
        if label.Visible then
            local text = label.Text or ""
            local lower = string.lower(text)

            if QuestFarmVN.F.Contains(lower, "quest")
                or QuestFarmVN.F.Contains(lower, "nhiệm vụ")
            then
                questVisible = true
            end

            if QuestFarmVN.F.Contains(lower, "defeat")
                or QuestFarmVN.F.Contains(lower, "kill")
                or QuestFarmVN.F.Contains(lower, "hạ")
                or QuestFarmVN.F.Contains(lower, "tiêu diệt")
            then
                local cleaned = text

                cleaned = cleaned:gsub("Defeat%s+", "")
                cleaned = cleaned:gsub("defeat%s+", "")
                cleaned = cleaned:gsub("Kill%s+", "")
                cleaned = cleaned:gsub("kill%s+", "")
                cleaned = cleaned:gsub("Hạ%s+", "")
                cleaned = cleaned:gsub("hạ%s+", "")
                cleaned = cleaned:gsub("Tiêu diệt%s+", "")
                cleaned = cleaned:gsub("tiêu diệt%s+", "")

                local before, count, after = cleaned:find("(%d+)%s*/%s*(%d+)")

                if before then
                    questMob = cleaned:sub(1, before - 1)
                    questProgress = {
                        Current = tonumber(count),
                        Total = tonumber(after)
                    }
                else
                    local firstWord = cleaned:match("^%s*(%S+)")

                    if firstWord and #firstWord > 2 then
                        questMob = cleaned
                    end
                end

                if QuestFarmVN.F.Contains(lower, "complete")
                    or QuestFarmVN.F.Contains(lower, "hoàn thành")
                    or QuestFarmVN.F.Contains(lower, "done")
                then
                    questCompleted = true
                end
            end

            if QuestFarmVN.F.Contains(lower, "complete")
                and (QuestFarmVN.F.Contains(lower, "quest")
                    or QuestFarmVN.F.Contains(lower, "nhiệm vụ"))
            then
                questCompleted = true
            end

            if QuestFarmVN.F.Contains(lower, "hoàn thành") then
                questCompleted = true
            end

            if questTitle == nil
                and QuestFarmVN.F.Contains(lower, "quest")
                and not QuestFarmVN.F.Contains(lower, "accept")
                and not QuestFarmVN.F.Contains(lower, "complete")
            then
                questTitle = text
            end
        end
    end

    if questMob then
        questMob = questMob:gsub("%s+$", "")
        questMob = questMob:gsub("^%s+", "")
        questMob = questMob:gsub("^%d+%s*$", "")
    end

    if questProgress then
        if questProgress.Current and questProgress.Total then
            if questProgress.Current >= questProgress.Total then
                questCompleted = true
            end
        end
    end

    return {
        Visible = questVisible,
        Title = questTitle,
        MobName = questMob,
        Progress = questProgress,
        Completed = questCompleted
    }
end

function QuestFarmVN.F.NormalizeKey(text)
    if not text then
        return nil
    end

    local lower = string.lower(text)
    lower = lower:gsub("%s+", "_")
    lower = lower:gsub("[^%w_]", "")

    return lower
end

function QuestFarmVN.F.QuestStillActive()
    local info = QuestFarmVN.F.ReadQuestUI()
    return info.Visible and not info.Completed
end

function QuestFarmVN.F.QuestDone()
    local info = QuestFarmVN.F.ReadQuestUI()
    return info.Completed
end

function QuestFarmVN.F.ResetStateForNewQuest(newKey, newMob)
    QuestFarmVN.State.ActiveQuestKey = newKey
    QuestFarmVN.State.ActiveMobName = newMob
    QuestFarmVN.State.GatherPoint = nil
    QuestFarmVN.State.GatherLocked = false
    QuestFarmVN.State.GatherStartTime = 0
    QuestFarmVN.State.GatheredModels = {}
    QuestFarmVN.State.AttackBlockedUntil = os.clock() + 1.5
    QuestFarmVN.State.QuestCompleted = false

    if type(State) == "table" then
        State.CurrentTarget = nil
        State.LastTarget = nil
    end
end

function QuestFarmVN.F.FindMobByName(mobName)
    if not mobName or mobName == "" then
        return nil
    end

    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if not playerRoot then
        return nil
    end

    local lowerNeedle = string.lower(mobName)
    local best
    local bestDistance = math.huge

    for _, item in ipairs(QuestFarmVN.F.MobItems()) do
        if item:IsA("Model")
            and item ~= Player.Character
            and not QuestFarmVN.F.IsPlayerCharacter(item)
            and QuestFarmVN.F.IsAlive(item)
            and not QuestFarmVN.F.IsFake(item)
        then
            local nameLower = string.lower(item.Name or "")

            if string.find(nameLower, lowerNeedle, 1, true) then
                local root = QuestFarmVN.F.GetRoot(item)

                if root then
                    local distance = (root.Position - playerRoot.Position).Magnitude

                    if distance <= QuestFarmVN.Config.MobRange
                        and distance < bestDistance
                    then
                        bestDistance = distance
                        best = item
                    end
                end
            end
        end
    end

    return best
end

function QuestFarmVN.F.GetAllMobsInRange(mobName)
    local result = {}
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if not playerRoot or not mobName then
        return result
    end

    local lowerNeedle = string.lower(mobName)

    for _, item in ipairs(QuestFarmVN.F.MobItems()) do
        if item:IsA("Model")
            and item ~= Player.Character
            and not QuestFarmVN.F.IsPlayerCharacter(item)
            and QuestFarmVN.F.IsAlive(item)
            and not QuestFarmVN.F.IsFake(item)
        then
            local nameLower = string.lower(item.Name or "")

            if string.find(nameLower, lowerNeedle, 1, true) then
                local root = QuestFarmVN.F.GetRoot(item)

                if root then
                    local distance = (root.Position - playerRoot.Position).Magnitude

                    if distance <= QuestFarmVN.Config.MobRange then
                        table.insert(result, item)
                    end
                end
            end
        end
    end

    return result
end

function QuestFarmVN.F.ChooseGatherPoint(mobName)
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if not playerRoot then
        return nil
    end

    local mobs = QuestFarmVN.F.GetAllMobsInRange(mobName)

    if #mobs == 0 then
        return nil
    end

    local sum = Vector3.new(0, 0, 0)
    local count = 0

    for _, mob in ipairs(mobs) do
        local root = QuestFarmVN.F.GetRoot(mob)

        if root then
            sum = sum + root.Position
            count = count + 1
        end
    end

    if count == 0 then
        return nil
    end

    local center = sum / count

    return CFrame.new(
        center.X,
        center.Y,
        center.Z
    )
end

function QuestFarmVN.F.GetOrCreateGatherPoint(mobName)
    if QuestFarmVN.State.GatherLocked
        and QuestFarmVN.State.GatherPoint
    then
        return QuestFarmVN.State.GatherPoint
    end

    local point = QuestFarmVN.F.ChooseGatherPoint(mobName)

    if not point then
        return nil
    end

    QuestFarmVN.State.GatherPoint = point
    QuestFarmVN.State.GatherLocked = true
    QuestFarmVN.State.GatherStartTime = os.clock()

    return point
end

function QuestFarmVN.F.IsPlayerAtGatherPoint()
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()
    local point = QuestFarmVN.State.GatherPoint

    if not playerRoot or not point then
        return false
    end

    local distance = (playerRoot.Position - point.Position).Magnitude

    return distance <= QuestFarmVN.Config.GatherRadius
end

function QuestFarmVN.F.MovePlayerToGatherPoint()
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()
    local point = QuestFarmVN.State.GatherPoint

    if not playerRoot or not point then
        return false
    end

    local ok = pcall(function()
        playerRoot.CFrame = point
    end)

    return ok
end

function QuestFarmVN.F.BringMobToPoint(mob)
    local point = QuestFarmVN.State.GatherPoint

    if not mob or not point then
        return false
    end

    local root = QuestFarmVN.F.GetRoot(mob)
    local humanoid = QuestFarmVN.F.GetHumanoid(mob)

    if not root then
        return false
    end

    -- chỉ kéo khi máy mình thật sự có quyền vật lý với quái (tránh kéo ảo)
    local rtOwn = ENV.HalloweenRT

    if rtOwn and rtOwn.ownsPhys and not rtOwn.ownsPhys(root) then
        return false
    end

    local offset = Vector3.new(
        math.random(-5, 5),
        0,
        math.random(-5, 5)
    )

    pcall(function()
        root.CFrame = CFrame.new(point.Position + offset)
    end)

    if humanoid then
        pcall(function()
            humanoid.WalkSpeed = 0
        end)
    end

    pcall(function()
        root.CanCollide = false
    end)

    QuestFarmVN.State.GatheredModels[mob] = true

    return true
end

function QuestFarmVN.F.IsGathered(mob)
    local point = QuestFarmVN.State.GatherPoint

    if not mob or not point then
        return false
    end

    local root = QuestFarmVN.F.GetRoot(mob)

    if not root then
        return false
    end

    local distance = (root.Position - point.Position).Magnitude

    return distance <= QuestFarmVN.Config.GatherRadius
end

function QuestFarmVN.F.GatherMobs(mobName)
    local point = QuestFarmVN.F.GetOrCreateGatherPoint(mobName)

    if not point then
        return false, 0
    end

    if not QuestFarmVN.F.IsPlayerAtGatherPoint() then
        QuestFarmVN.F.MovePlayerToGatherPoint()
    end

    local mobs = QuestFarmVN.F.GetAllMobsInRange(mobName)
    local brought = 0

    for _, mob in ipairs(mobs) do
        if brought >= QuestFarmVN.Config.BringMobCount then
            break
        end

        if not QuestFarmVN.F.IsGathered(mob) then
            if QuestFarmVN.F.BringMobToPoint(mob) then
                brought = brought + 1
            end
        end
    end

    return true, #mobs
end

function QuestFarmVN.F.IsGatherTimedOut()
    if not QuestFarmVN.State.GatherLocked then
        return false
    end

    return os.clock() - QuestFarmVN.State.GatherStartTime
        >= QuestFarmVN.Config.GatherTimeout
end

function QuestFarmVN.F.IsPlayerDead()
    local humanoid = QuestFarmVN.F.GetPlayerHumanoid()

    if not humanoid then
        return true
    end

    return humanoid.Health <= 0
end

function QuestFarmVN.F.ResetGather()
    QuestFarmVN.State.GatherPoint = nil
    QuestFarmVN.State.GatherLocked = false
    QuestFarmVN.State.GatherStartTime = 0
    QuestFarmVN.State.GatheredModels = {}
    QuestFarmVN.State.AttackBlockedUntil = os.clock() + 1.5
end

function QuestFarmVN.F.CheckRespawnOrIsland()
    local now = os.clock()

    if now - QuestFarmVN.State.LastRespawnCheck
        >= QuestFarmVN.Config.RespawnCheckInterval
    then
        QuestFarmVN.State.LastRespawnCheck = now

        local dead = QuestFarmVN.F.IsPlayerDead()

        if dead and not QuestFarmVN.State.IsDead then
            QuestFarmVN.State.IsDead = true
            QuestFarmVN.F.ResetGather()
            QuestFarmVN.State.ActiveQuestKey = nil
            QuestFarmVN.State.ActiveMobName = nil
        elseif not dead and QuestFarmVN.State.IsDead then
            QuestFarmVN.State.IsDead = false
            QuestFarmVN.F.ResetGather()
            QuestFarmVN.State.ActiveQuestKey = nil
            QuestFarmVN.State.ActiveMobName = nil
        end
    end

    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if playerRoot then
        if QuestFarmVN.State.LastIslandPos == nil then
            QuestFarmVN.State.LastIslandPos = playerRoot.Position
        else
            local distance = (
                playerRoot.Position - QuestFarmVN.State.LastIslandPos
            ).Magnitude

            if distance > 800 then
                QuestFarmVN.State.LastIslandPos = playerRoot.Position
                QuestFarmVN.F.ResetGather()
                QuestFarmVN.State.ActiveQuestKey = nil
                QuestFarmVN.State.ActiveMobName = nil
            end
        end
    end
end

function QuestFarmVN.F.QuestNPC()
    local best
    local bestDistance = math.huge
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if not playerRoot then
        return nil
    end

    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("Model")
            and item ~= Player.Character
            and not QuestFarmVN.F.IsPlayerCharacter(item)
        then
            local name = string.lower(item.Name or "")
            local matched = false

            for _, keyword in ipairs({
                "quest giver",
                "questgiver",
                "quest giver npc",
                "quest master",
                "bartilo",
                "remy",
                "citizen",
                "haki master",
                "dojo trainer"
            }) do
                if QuestFarmVN.F.Contains(name, keyword) then
                    matched = true
                    break
                end
            end

            if matched then
                local root = QuestFarmVN.F.GetRoot(item)

                if root then
                    local distance = (root.Position - playerRoot.Position).Magnitude

                    if distance < bestDistance then
                        bestDistance = distance
                        best = item
                    end
                end
            end
        end
    end

    return best
end

function QuestFarmVN.F.AcceptQuestFromNPC()
    local npc = QuestFarmVN.F.QuestNPC()

    if not npc then
        return false
    end

    local npcRoot = QuestFarmVN.F.GetRoot(npc)
    local playerRoot = QuestFarmVN.F.GetPlayerRoot()

    if npcRoot and playerRoot then
        pcall(function()
            playerRoot.CFrame = CFrame.new(
                npcRoot.Position + Vector3.new(6, 2, 0)
            )
        end)
    end

    for _, item in ipairs(npc:GetDescendants()) do
        if item:IsA("ProximityPrompt") then
            pcall(function()
                fireproximityprompt(item)
            end)
        end
    end

    task.wait(0.15)

    local clicked = QuestFarmVN.F.ClickMatching(function(context)
        local lower = string.lower(context)

        if not QuestFarmVN.F.Contains(lower, "accept")
            and not QuestFarmVN.F.Contains(lower, "nhận")
            and not QuestFarmVN.F.Contains(lower, "tiếp nhận")
        then
            return false
        end

        if QuestFarmVN.F.Contains(lower, "party")
            or QuestFarmVN.F.Contains(lower, "trade")
            or QuestFarmVN.F.Contains(lower, "friend")
        then
            return false
        end

        return QuestFarmVN.F.Contains(lower, "quest")
            or QuestFarmVN.F.Contains(lower, "nhiệm vụ")
            or QuestFarmVN.F.Contains(lower, "challenge")
            or QuestFarmVN.F.Contains(lower, "boss")
    end)

    return clicked
end

function QuestFarmVN.F.QuestAbandon()
    local clicked = QuestFarmVN.F.ClickMatching(function(context)
        local lower = string.lower(context)

        return QuestFarmVN.F.Contains(lower, "abandon")
            or QuestFarmVN.F.Contains(lower, "cancel quest")
            or QuestFarmVN.F.Contains(lower, "hủy nhiệm vụ")
            or QuestFarmVN.F.Contains(lower, "bỏ nhiệm vụ")
    end)

    return clicked
end

function QuestFarmVN.F.HandleQuestTransition()
    local now = os.clock()
    local info = QuestFarmVN.F.ReadQuestUI()

    if not info.Visible then
        if now - QuestFarmVN.State.LastAcceptTime
            >= QuestFarmVN.Config.QuestAcceptCooldown
        then
            QuestFarmVN.State.LastAcceptTime = now

            local accepted = QuestFarmVN.F.AcceptQuestFromNPC()

            if accepted then
                task.wait(QuestFarmVN.Config.QuestUIDelay)
                info = QuestFarmVN.F.ReadQuestUI()
            end
        end
    end

    if info.Visible and info.Completed then
        if now - QuestFarmVN.State.LastSwitchTime
            >= QuestFarmVN.Config.QuestSwitchCooldown
        then
            QuestFarmVN.State.LastSwitchTime = now

            QuestFarmVN.F.QuestAbandon()
            task.wait(0.2)

            QuestFarmVN.F.AcceptQuestFromNPC()
            task.wait(QuestFarmVN.Config.QuestUIDelay)

            QuestFarmVN.F.ResetStateForNewQuest(nil, nil)

            info = QuestFarmVN.F.ReadQuestUI()
        end
    end

    local newKey = QuestFarmVN.F.NormalizeKey(info.MobName or info.Title or "")

    if newKey and newKey ~= QuestFarmVN.State.ActiveQuestKey then
        if QuestFarmVN.State.ActiveQuestKey ~= nil then
            QuestFarmVN.F.ResetStateForNewQuest(newKey, info.MobName)
        else
            QuestFarmVN.State.ActiveQuestKey = newKey
            QuestFarmVN.State.ActiveMobName = info.MobName
        end
    end

    return info
end

function QuestFarmVN.F.ShouldBlockAttack()
    if QuestFarmVN.State.GatherLocked
        and not QuestFarmVN.F.IsGatherTimedOut()
    then
        return true
    end

    if os.clock() < QuestFarmVN.State.AttackBlockedUntil then
        return true
    end

    return false
end

function QuestFarmVN.F.AttackMob(mob)
    if not mob then
        return false
    end

    if type(AttackTarget) == "function" then
        local ok = pcall(AttackTarget, mob)

        if ok then
            if type(State) == "table" then
                State.CurrentTarget = mob
                State.LastTarget = mob
            end

            return true
        end
    end

    return false
end

function QuestFarmVN.F.FindMobInGather()
    local point = QuestFarmVN.State.GatherPoint

    if not point then
        return nil
    end

    local best
    local bestDistance = math.huge

    for _, mob in ipairs(QuestFarmVN.F.GetAllMobsInRange(
        QuestFarmVN.State.ActiveMobName
    )) do
        local root = QuestFarmVN.F.GetRoot(mob)

        if root then
            local distance = (root.Position - point.Position).Magnitude

            if distance <= QuestFarmVN.Config.GatherRadius
                and distance < bestDistance
            then
                bestDistance = distance
                best = mob
            end
        end
    end

    return best
end

function QuestFarmVN.F.IsTargetOutOfRange()
    local point = QuestFarmVN.State.GatherPoint

    if not point then
        return true
    end

    local mobs = QuestFarmVN.F.GetAllMobsInRange(QuestFarmVN.State.ActiveMobName)

    for _, mob in ipairs(mobs) do
        local root = QuestFarmVN.F.GetRoot(mob)

        if root then
            local distance = (root.Position - point.Position).Magnitude

            if distance <= QuestFarmVN.Config.AttackRange then
                return false
            end
        end
    end

    return true
end

function QuestFarmVN.F.Tick()
    QuestFarmVN.F.CheckRespawnOrIsland()

    if QuestFarmVN.State.IsDead then
        return
    end

    local info = QuestFarmVN.F.HandleQuestTransition()

    if not info.Visible then
        return
    end

    if info.Completed then
        return
    end

    if not QuestFarmVN.State.ActiveMobName then
        local fallback = info.Title or info.MobName

        if fallback and fallback ~= "" then
            QuestFarmVN.State.ActiveMobName = fallback
            QuestFarmVN.State.ActiveQuestKey = QuestFarmVN.F.NormalizeKey(fallback)
        end
    end

    if not QuestFarmVN.State.ActiveMobName then
        return
    end

    if QuestFarmVN.F.IsGatherTimedOut() then
        QuestFarmVN.State.GatherLocked = false
        QuestFarmVN.State.GatherPoint = nil
    end

    if not QuestFarmVN.State.GatherLocked then
        local point = QuestFarmVN.F.ChooseGatherPoint(QuestFarmVN.State.ActiveMobName)

        if point then
            QuestFarmVN.State.GatherPoint = point
            QuestFarmVN.State.GatherLocked = true
            QuestFarmVN.State.GatherStartTime = os.clock()
        end
    end

    if QuestFarmVN.State.GatherLocked then
        QuestFarmVN.F.GatherMobs(QuestFarmVN.State.ActiveMobName)
    end

    if QuestFarmVN.F.ShouldBlockAttack() then
        return
    end

    local target = QuestFarmVN.F.FindMobInGather()

    if not target then
        if QuestFarmVN.F.IsTargetOutOfRange() then
            QuestFarmVN.F.ResetGather()
        end

        return
    end

    QuestFarmVN.F.AttackMob(target)
end

function QuestFarmVN.F.Diagnostics()
    local info = QuestFarmVN.F.ReadQuestUI()

    print("QUEST FARM INFO")
    print("Visible", tostring(info.Visible))
    print("Title", tostring(info.Title))
    print("MobName", tostring(info.MobName))
    print("Completed", tostring(info.Completed))

    if info.Progress then
        print(
            "Progress",
            tostring(info.Progress.Current),
            tostring(info.Progress.Total)
        )
    end

    print("ActiveQuestKey", tostring(QuestFarmVN.State.ActiveQuestKey))
    print("ActiveMobName", tostring(QuestFarmVN.State.ActiveMobName))
    print("GatherLocked", tostring(QuestFarmVN.State.GatherLocked))

    if QuestFarmVN.State.GatherPoint then
        print("GatherPoint", tostring(QuestFarmVN.State.GatherPoint.Position))
    end

    local npc = QuestFarmVN.F.QuestNPC()

    if npc then
        print("QuestNPC", npc:GetFullName())
    else
        print("QuestNPC", "NOT FOUND")
    end

    return {
        Info = info,
        State = QuestFarmVN.State
    }
end

QuestFarmVN.Tick = QuestFarmVN.F.Tick
QuestFarmVN.Diagnostics = QuestFarmVN.F.Diagnostics
QuestFarmVN.ReadQuestUI = QuestFarmVN.F.ReadQuestUI
QuestFarmVN.ResetGather = QuestFarmVN.F.ResetGather
QuestFarmVN.ResetStateForNewQuest = QuestFarmVN.F.ResetStateForNewQuest

ENV.HalloweenVN = ENV.HalloweenVN or {}
ENV.HalloweenVN.QuestFarm = QuestFarmVN
ENV.HalloweenVN.QuestFarmDiagnostics = QuestFarmVN.F.Diagnostics

-- Cấu hình nhanh
QuestFarmVN.Config.MobRange = 500
QuestFarmVN.Config.BringMobCount = 6
QuestFarmVN.Config.GatherRadius = 12
QuestFarmVN.Config.GatherTimeout = 6
QuestFarmVN.Config.AttackRange = 30
QuestFarmVN.Config.QuestAcceptCooldown = 2
QuestFarmVN.Config.QuestSwitchCooldown = 3

function QuestFarmVN.Safe(name, fn)
    local ok, err = pcall(fn)

    if not ok then
        local key = tostring(err)

        if QuestFarmVN.State.LastErr ~= key or os.clock() - (QuestFarmVN.State.LastErrAt or 0) > 5 then
            QuestFarmVN.State.LastErr, QuestFarmVN.State.LastErrAt = key, os.clock()
            warn("[Halloween] " .. name .. ": " .. key)
        end
    end
end

-- vòng chạy (thay dòng QuestMobVN.Run cũ): gom quái về điểm cố định + nhận / chuyển nhiệm vụ.
-- Tắt: ENV.HalloweenVN.UseQuestFarmLoop = false
task.spawn(function()
    local State = QuestFarmVN.State -- trạng thái riêng của QuestFarmVN (State.LastQuest = lần chạy gần nhất)
    State.LastQuest = 0

    while gui.Parent do
        task.wait(0.1)

        if ENV.HalloweenVN.UseQuestFarmLoop ~= false then
            local now = os.clock()

            if now - State.LastQuest >= 0.2 then
                State.LastQuest = now
                QuestFarmVN.Safe("Nhiệm vụ gom quái", QuestFarmVN.Tick)
            end
        end
    end
end)
end

]==]

-- Start Maru first so it owns the visible interface.
local Library = safeRun("Maru UI", MARU_SOURCE)
if type(Library) ~= "table" or type(Library.Handlers) ~= "table" then
    error("[WOKONG] Maru UI did not return its Library/Handlers table.")
end

-- Start Halowin gameplay logic with its legacy menu disabled.
local haloOk, haloErr = pcall(function()
    safeRun("Halowin logic", HALOWIN_SOURCE)
end)
if not haloOk then
    warn("[WOKONG] Halowin logic failed to start: " .. tostring(haloErr))
end

local function setHalo(section, key, value)
    local config = ENV.Halloween
    if type(config) ~= "table" or type(config[section]) ~= "table" then
        warn("[WOKONG] Missing Halowin config section: " .. tostring(section))
        return false
    end
    if type(ENV.HalloweenSetToggle) == "function" then
        ENV.HalloweenSetToggle(section, key, value)
    else
        config[section][key] = value
    end
    return true
end

local function setFarmMode(mode, enabled)
    local cfg = ENV.Halloween and ENV.Halloween.Farm
    if type(cfg) ~= "table" then return end
    if enabled then
        setHalo("Farm", "Select Method Farm", mode)
        setHalo("Farm", "Start Farm", true)
    else
        if cfg["Select Method Farm"] == mode then
            setHalo("Farm", "Start Farm", false)
        end
    end
end

-- Explicit bridges: only features whose corresponding Halowin config/runtime keys exist.
local H = Library.Handlers
H.AutoFarmLevel = function(v)
    setHalo("Farm", "Auto Farm Level", v)
    if v then
        setHalo("Farm", "Select Method Farm", "Level Farm")
        setHalo("Farm", "Start Farm", true)
    elseif ENV.Halloween and ENV.Halloween.Farm and ENV.Halloween.Farm["Select Method Farm"] == "Level Farm" then
        setHalo("Farm", "Start Farm", false)
    end
end
H.AutoFarmBone = function(v) setFarmMode("Farm Bones", v) end
H.AutoFarmCakePrince = function(v) setFarmMode("Farm Katakuri", v) end
H.AutoFarmTyrant = function(v) setFarmMode("Farm Tyrant of the Skies", v) end
H.AutoFarmBoss = function(v) setHalo("Boss", "Kill Boss", v) end
H.AutoFarmLawBoss = function(v) setHalo("Boss", "Auto Farm Law Boss", v) end
H.AutoFarmMaterials = function(v) setHalo("Farm", "Start Farm Material", v) end
H.AutoFarmMasteryFruit = function(v)
    setHalo("Farm", "Select Mastery Weapon", "Blox Fruit")
    setHalo("Farm", "Start Farm Mastery", v)
end
H.AutoFarmMasteryGun = function(v)
    setHalo("Farm", "Select Mastery Weapon", "Gun")
    setHalo("Farm", "Start Farm Mastery", v)
end
H.AutoFarm600MasteryMelee = function(v) setHalo("Farm", "Auto Farm 600 Mastery Melee", v) end
H.AutoFarmInventoryMastery = function(v) setHalo("Farm", "Auto Farm 600 Mastery Sword", v) end
H.AutoFarmFactory = function(v) setHalo("Stack Farming", "Auto Factory", v) end
H.AutoStartRaid = function(v) setHalo("Raid", "Auto Start Raid", v) end
H.AutoFarmSeaEvent = function(v) setHalo("SeaEvent", "Auto Sea Event", v) end
H.AutoKillLeviathan = function(v) setHalo("Leviathan", "Auto Attack Leviathan", v) end
H.AutoFindLeviathanGate = function(v) setHalo("Leviathan", "Auto Find Leviathan Gate", v) end
H.AutoStartLeviathan = function(v) setHalo("Leviathan", "Auto Start Leviathan", v) end
H.AutoShootLeviathanHeart = function(v) setHalo("Leviathan", "Auto Fire Shoot Heart Leviathan", v) end
H.AutoUseBuso = function(v) setHalo("Haki", "Auto Use Buso", v) end
H.AutoUseKen = function(v) setHalo("Observation", "Auto Use Ken", v) end
H.AutoTurnOnRaceV3 = function(v) setHalo("Race", "Auto Turn On V3", v) end
H.AutoTurnOnRaceV4 = function(v) setHalo("Race", "Auto Turn On V4", v) end
H.FPSBoost = function(v) setHalo("Setting", "Boost Fps", v) end
H.FixLag = function(v) setHalo("Setting", "Fix Lag", v) end
H.HideRain = function(v) setHalo("Setting", "Hide Rain", v) end
H.FullBright = function(v) setHalo("Setting", "Full Bright", v) end
H.NoFog = function(v) setHalo("Setting", "No Fog", v) end
H.AntiAFK = function(v) setHalo("Setting", "Anti AFK", v) end
H.AutoRepairBoat = function(v) setHalo("Boat", "Auto Repair Ur Ship", v) end
H.BringMob = function(v) setHalo("Farm", "Bring Mob", v) end

-- Keep the bridge available for additional verified controls and diagnostics.
Library.Halowin = ENV.Halloween
Library.SetHalowin = setHalo
Library.IntegrationStatus = {
    MaruUI = true,
    HalowinRuntime = haloOk,
    HalowinMenuHidden = true,
    BridgeCount = 28,
}

-- ============================================================
-- CHARACTER FEEDBACK + MOVEMENT/COMBAT DIAGNOSTICS
-- Visual-only feedback: does not alter server combat or game remotes.
-- Active farm/combat state => cyan Highlight + white check marker.
-- ============================================================
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local localPlayer = Players.LocalPlayer
    local activeFlagHints = {
        "AutoFarm", "Auto Farm", "Start Farm", "FarmLevel",
        "FarmBoss", "FarmMaterial", "FarmMastery", "AutoSeaEvent",
        "Auto Sea Event", "AutoAttack", "Auto Attack"
    }

    local characterHighlight
    local statusBillboard
    local lastDiagnostic = 0

    local function isWorkActive()
        local flags = Library.Flags or {}
        for key, value in pairs(flags) do
            if value == true and type(key) == "string" then
                local normalized = key:gsub("[%s_%-]", ""):lower()
                for _, hint in ipairs(activeFlagHints) do
                    local h = hint:gsub("[%s_%-]", ""):lower()
                    if normalized:find(h, 1, true) then
                        return true
                    end
                end
            end
        end

        local farm = ENV.Halloween and ENV.Halloween.Farm
        if type(farm) == "table" then
            if farm["Start Farm"] == true
                or farm["Start Farm Material"] == true
                or farm["Start Farm Mastery"] == true then
                return true
            end
        end
        return false
    end

    local function clearCharacterFeedback()
        if characterHighlight then
            characterHighlight:Destroy()
            characterHighlight = nil
        end
        if statusBillboard then
            statusBillboard:Destroy()
            statusBillboard = nil
        end
    end

    local function applyCharacterFeedback(character, enabled)
        if not character or not character.Parent then
            clearCharacterFeedback()
            return
        end

        if not enabled then
            clearCharacterFeedback()
            return
        end

        if not characterHighlight or characterHighlight.Parent ~= character then
            clearCharacterFeedback()
            characterHighlight = Instance.new("Highlight")
            characterHighlight.Name = "MaruActiveWorkHighlight"
            characterHighlight.Adornee = character
            characterHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            characterHighlight.FillColor = Color3.fromRGB(0, 190, 255)
            characterHighlight.OutlineColor = Color3.fromRGB(245, 255, 255)
            characterHighlight.FillTransparency = 0.72
            characterHighlight.OutlineTransparency = 0.08
            characterHighlight.Parent = character
        end

        local head = character:FindFirstChild("Head")
        if head and (not statusBillboard or statusBillboard.Parent ~= head) then
            if statusBillboard then statusBillboard:Destroy() end
            statusBillboard = Instance.new("BillboardGui")
            statusBillboard.Name = "MaruActiveWorkMarker"
            statusBillboard.Adornee = head
            statusBillboard.Size = UDim2.fromOffset(34, 34)
            statusBillboard.StudsOffset = Vector3.new(0, 2.1, 0)
            statusBillboard.AlwaysOnTop = true
            statusBillboard.Parent = head

            local mark = Instance.new("TextLabel")
            mark.Name = "Check"
            mark.BackgroundTransparency = 1
            mark.Size = UDim2.fromScale(1, 1)
            mark.Font = Enum.Font.GothamBold
            mark.Text = "✓"
            mark.TextScaled = true
            mark.TextColor3 = Color3.fromRGB(245, 255, 255)
            mark.TextStrokeColor3 = Color3.fromRGB(0, 170, 235)
            mark.TextStrokeTransparency = 0.05
            mark.Parent = statusBillboard
        end
    end

    local function inspectCharacter()
        local character = localPlayer and localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if not character or not humanoid or not root then
            return {
                Ready = false,
                Reason = "Character/Humanoid/RootPart missing"
            }
        end

        return {
            Ready = humanoid.Health > 0,
            Health = math.floor(humanoid.Health),
            MaxHealth = math.floor(humanoid.MaxHealth),
            WalkSpeed = humanoid.WalkSpeed,
            JumpPower = humanoid.JumpPower,
            MoveDirection = humanoid.MoveDirection.Magnitude,
            RootAnchored = root.Anchored,
            PlatformStand = humanoid.PlatformStand,
            Seated = humanoid.Sit,
            EquippedTool = (function()
                local tool = character:FindFirstChildOfClass("Tool")
                return tool and tool.Name or "None"
            end)()
        }
    end

    Library.GetCharacterDiagnostics = inspectCharacter

    local function bindCharacter(character)
        clearCharacterFeedback()
        task.defer(function()
            if character and character.Parent then
                applyCharacterFeedback(character, isWorkActive())
            end
        end)
    end

    if localPlayer then
        localPlayer.CharacterAdded:Connect(bindCharacter)
        if localPlayer.Character then
            bindCharacter(localPlayer.Character)
        end
    end

    task.spawn(function()
        while Library and Library.Flags do
            task.wait(0.25)
            local character = localPlayer and localPlayer.Character
            if character then
                applyCharacterFeedback(character, isWorkActive())
            else
                clearCharacterFeedback()
            end

            -- Rate-limited diagnostics; intentionally reports a stuck state
            -- instead of force-teleporting or overriding game-controlled physics.
            if os.clock() - lastDiagnostic >= 5 then
                lastDiagnostic = os.clock()
                local d = inspectCharacter()
                if d.Ready and (d.RootAnchored or d.PlatformStand) then
                    warn("[MARU DIAGNOSTIC] Character movement may be blocked: "
                        .. "RootAnchored=" .. tostring(d.RootAnchored)
                        .. ", PlatformStand=" .. tostring(d.PlatformStand))
                end
            end
        end
        clearCharacterFeedback()
    end)
end

print("[WOKONG] Maru UI loaded. Halowin runtime: " .. tostring(haloOk))
return Library
