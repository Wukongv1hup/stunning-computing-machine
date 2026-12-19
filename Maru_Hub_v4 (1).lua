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
    return pcall(writefile, (name or "Maru_Hub") .. ".cfg", table.concat(lines, "\n"))
end

function Library:LoadConfig(name)
    if not (readfile and isfile) then return false end
    local file = (name or "Maru_Hub") .. ".cfg"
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

--------------------------------------------------------------------- window
function Library:CreateWindow(title)
	local gui = new("ScreenGui", {
		Name = "MaruStyleUI", ResetOnSpawn = false, IgnoreGuiInset = true,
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
		Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(10, 11),
		BackgroundTransparency = 1, Image = LOGO, AutoButtonColor = false,
	}, top)

	local tabBar = new("Frame", {
		Size = UDim2.new(1, -58, 0, 26), Position = UDim2.fromOffset(48, 9), BackgroundTransparency = 1,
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
		Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 14, 0.3, 0),
		BackgroundColor3 = THEME.Bg, Image = LOGO, AutoButtonColor = false,
	}, gui)
	corner(floatBtn, 9); stroke(floatBtn, THEME.Stroke)
	makeDraggable(floatBtn, floatBtn)
	Library._logos = { logoBtn, floatBtn }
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
				local r = row(28); rowLabel(r, text)
				local knob = new("TextButton", {
					Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -27, 0.5, -9),
					BackgroundColor3 = THEME.Off, Text = "", Font = Enum.Font.GothamBold,
					TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				}, r)
				corner(knob, 9)
				local function set(v)
					Library.Flags[flag] = v
					knob.Text = v and "✓" or ""
					tween(knob, 0.15, { BackgroundColor3 = v and THEME.Accent or THEME.Off })
					if callback then task.spawn(callback, v) end
				end
				knob.MouseButton1Click:Connect(function() set(not Library.Flags[flag]) end)
				r.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
						-- bấm cả dòng cũng bật/tắt (trừ khi bấm đúng nút tròn đã xử lý ở trên)
						local p = i.Position
						local ap, as = knob.AbsolutePosition, knob.AbsoluteSize
						if not (p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y) then
							set(not Library.Flags[flag])
						end
					end
				end)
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

local Window = Library:CreateWindow("Maru Hub")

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
CS:AddButton("Lưu Config",  function() Library:SaveConfig("Maru_Hub") end)
CS:AddButton("Tải Config",  function() Library:LoadConfig("Maru_Hub") end)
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

---------------------------------------------------------------- Thanh máu xanh khi Farm / Bay
-- Chỉ là hiển thị: khi một công tắc farm/bay đang bật, hiện thanh máu xanh trên đầu nhân vật.
do
	local FARM_FLAGS = { "AutoFarmLevel", "AutoFarmBone", "AutoFarmBoss", "AutoFarmCakePrince", "AutoFarmDarkbeard",
		"AutoFarmSoulReaper", "AutoFarmMaterials", "AutoFarmSeaEvent", "AutoFarmChest", "AutoFarmBerry",
		"AutoFarmKen", "Fly", "FlyBoat" }
	local gui, fill
	local function active()
		for _, k in ipairs(FARM_FLAGS) do if Library.Flags[k] == true then return true end end
		return false
	end
	local function destroy()
		if gui then gui:Destroy() end
		gui, fill = nil, nil
	end
	task.spawn(function()
		while true do
			local ok = pcall(function()
				local char = Players.LocalPlayer and Players.LocalPlayer.Character
				local head = char and char:FindFirstChild("Head")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if active() and head and hum then
					if not gui or gui.Parent ~= head then
						destroy()
						gui = new("BillboardGui", {
							Name = "MaruHealthBar", Size = UDim2.fromOffset(130, 12), StudsOffset = Vector3.new(0, 3, 0),
							AlwaysOnTop = true, Adornee = head,
						}, head)
						local back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 20, 24), BorderSizePixel = 0 }, gui)
						corner(back, 6); stroke(back, THEME.Accent)
						fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, back)
						corner(fill, 6)
					end
					fill.Size = UDim2.fromScale(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1), 1)
				else
					destroy()
				end
			end)
			task.wait(0.25)
		end
	end)
end

---------------------------------------------------------------- Người phát sáng xanh khi bật chức năng
-- Chỉ là hiển thị (như video mẫu): bật bất kỳ công tắc nào (ngoài mặc định lúc mở menu) thì
--  • nhân vật phủ màu xanh ngọc trong suốt + viền trắng sáng (Highlight)
--  • cánh / phụ kiện "wing" chuyển sang cyan Neon phát sáng; tắt công tắc thì trả lại như cũ.
do
	local GLOW_FILL    = Color3.fromRGB(0, 190, 200)
	local GLOW_OUTLINE = Color3.fromRGB(255, 255, 255)
	local WING_COLOR   = Color3.fromRGB(0, 200, 255)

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
						tween(glow, 0.3, { FillTransparency = 0.45, OutlineTransparency = 0 })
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
