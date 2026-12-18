-- ═══════════════════════════════════════════════
--  MARU MENU · 1 FILE (đã gộp + sửa lỗi)
-- ═══════════════════════════════════════════════

-- ═══ BLOCK 1: INIT ═══
print("[Maru] BUILD gui-fix-v3 · đang chạy bản mới")
pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",{Title="Maru",Text="Script đã chạy (v3)",Duration=5}) end)
local ENV=(type(getgenv)=="function" and getgenv()) or _G
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("RunService")
local HS=game:GetService("HttpService")
local Rep=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local VU=game:GetService("VirtualUser")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local LOGO="rbxassetid://83497919925204"
local CFG_FILE="Maru_Config.json"

if type(ENV.MaruMenuCleanup)=="function" then pcall(ENV.MaruMenuCleanup) end
ENV.MaruDead=false

local conns={}
local function track(c) conns[#conns+1]=c return c end

local function new(c,p,par)
  local o=Instance.new(c)
  for k,v in pairs(p) do o[k]=v end
  o.Parent=par return o
end
local function corner(o,r) return new("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function stroke(o,c,t) return new("UIStroke",{Color=c,Thickness=t},o) end
local function label(par,txt,sz,pos,size,col,bold,align)
  return new("TextLabel",{
    BackgroundTransparency=1,Text=txt,TextSize=sz,
    Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
    TextColor3=col or Color3.new(1,1,1),
    TextXAlignment=align or Enum.TextXAlignment.Left,
    TextTruncate=Enum.TextTruncate.AtEnd,
    Position=pos,Size=size,Parent=par,
  })
end

-- ═══ BLOCK 2: CONFIG ═══
local DEFAULTS={
  SelectWeapon="Melee",EnabledFastAttack=true,FastAttackDelay=0.03,
  AttackSpeed="Max",AttackWithoutAnim=true,
  BringMob=true,BringMobCount=12,BringMobDistance=300,
  BringMobSpread=14,BringMobMinGap=5,PullToOpenSpot=true,PullOnlyFreeMobs=true,
  AutoUseBuso=true,AutoUseKen=true,AutoTurnOnBuso=true,AutoTurnOnObservation=true,
  AutoTurnOnRaceV3=false,AutoTurnOnRaceV4=true,AutoActiveRaceWithHost=false,
  AutoRaceV2=false,AutoRaceV3=false,
  TweenSpeed=300,AutoTweenSpeed=true,
  WhiteScreen=false,BlackScreen=false,FixLag=false,BoostFps=true,
  HideRain=true,ClearMap=false,FullBright=false,NoFog=false,
  AntiAFK=true,AutoLoad=false,AutoRejoinDisconnect=false,AutoResetCharacter=false,
  AutoTranslate=true,Language="Tiếng Việt",MaruLanguage="Tiếng Việt",
  InterfaceTheme="Maru Blue",MenuKeybind="LeftControl",MenuScale=100,
  MobAura=false,DamageAura=false,DoubleAttack=true,KillAura=false,
  AutoAimbot=false,AutoAimbotGun=false,AimbotSkill=false,AimbotGun=false,
  AllowAttackPlayers=true,AllowFastTeleport=true,
  AutoKillPlayerV4=false,AutoTurnOnPvP=false,
  AttackByDragonStorm=false,AttackBySoulGuitar=false,AttackM1Fruits=true,
  AutoKillAura=false,AutoKillMonster=false,
  -- Farm
  AutoFarmLevel=false,AutoQuest=true,AcceptQuestOnce=true,ReacceptQuestAfterDone=false,
  FarmLevelQuestFly=true,KillAllMobs=true,KillGatheredBeforeQuest=true,
  FarmMultiSpots=true,FarmAtOneSpot=true,RotateQuestNPCs=true,
  AutoFarmBone=false,AutoFarmCakePrince=false,AutoFarmDarkbeard=false,
  AutoFarmSoulReaper=false,AutoFarmTyrant=true,FarmQuestBone=false,FarmQuestCake=false,
  AutoFarmMasteryFruit=false,AutoFarmMasteryGun=false,
  AutoFarmInventoryMastery=false,AutoFarmKen=false,
  MasteryHealthPercent=40,SelectMasteryWeapon="Blox Fruit",
  AutoFarmMaterials=false,SelectMaterial="Magma Ore",
  AutoFarmEctoplasm=false,AutoFarmFactory=false,AutoFarmUpgradeMaterials=false,
  AutoFarmBerry=false,AutoCollectBerry=false,
  AutoFarmBoss=false,AutoAcceptBossQuest=false,
  AutoAcceptAnglerQuest=false,AutoCompleteAnglerQuest=false,
  AutoAwakenedBosses=false,AwakenedBossHop=false,AwakenedBossMode="Farm Repeatedly",
  FarmEliteIndra=false,
  AutoFarmChest=false,AutoFarmDungeon=false,
  HopServerWhenNoMob=false,
  AutoSecretQuests=false,AutoSecretQuest=false,AutoSecretQuestSide=false,AutoSecretQuestBoss=false,
  AutoAttackSecretBoss=false,
  AutoBartiloQuest=false,AutoCitizenQuest=false,AutoDressrosaQuest=false,
  AutoZouQuest=false,AutoDojoQuest=false,AutoDragonHunter=false,AutoKenV2Quest=false,
  QuestUIDelay=0.2,QuestSwitchCooldown=1.5,
  -- Items
  AutoSaber=false,AutoYama=false,AutoTushita=false,AutoCDK=false,AutoTTK=false,
  AutoSoulGuitar=false,AutoRengoku=false,AutoSGT=false,
  AutoDarkBladeV2=false,AutoDarkBladeV3=false,AutoMidnightBlade=false,
  AutoYoruMini=false,AutoYoruMiniHopServer=false,AutoBuyLegendarySwrod=false,
  AutoPole=false,AutoBuddySword=false,
  AutoUpgradeRaceV2V3=false,AutoChooseGear=false,AutoChooseGears=false,
  AutoBuyGear=false,SelectGearV4="Omega",
  AutoSeaEvent=false,OnlyFarmShipBrigade=true,SelectSeaEvents="Ship Brigade",
  SelectZone="1",SelectBoat="Beast Hunter",AutoBuySelectedBoat=false,
  AutoEnterSeaEvent=false,SeaLevelDistance=2000,AutoSeaEventWithFriend=false,
  SeaEventFlyHeight=60,AutoDodgeSkillSeabeast=false,AutoDodgeSkillTerrorshark=false,
  TweenUntilHaveSeaEvent=false,UseDragonstormForSeaEvent=false,
  AutoFindLeviathan=false,MultiFindLeviathan=false,AutoStartLeviathan=false,
  AutoAttackLeviathan=false,AttackMultiSegmentsLeviathan=false,
  ValueDamageMultiSegments=30000,AutoFireShootHeartLeviathan=false,
  UseDragonStormLeviathan=false,AutoDeliverLeviathanHeart=false,
  AutoFindLeviathanGate=false,AutoOpenLeviathanGate=false,
  LeviathanHeartDestination="Tiki",LeviFindDirection="Left",
  LeviathanFlyHeight=60,TeleportFrozenDimension=false,
  AutoFindKitsuneIsland=false,AutoKitsuneStatue=false,
  AutoFindMirageIsland=false,TeleportToMirage=false,TeleportToBlueGear=false,LookAtMoon=false,
  AutoFindPrehistoricEventIsland=false,AutoEventPrehistoricIsland=false,
  FullyEventPrehistoricIsland=false,DestroyRocks=false,
  AutoCraftVolcanicMagnet=false,AutoCraftSharkAnchor=false,
  AutoFruitShop=false,FruitShop=false,FruitDealer=false,
  AutoFindFruit=false,AutoFindFruitWebhook=false,TeleportToFruit=false,
  TeleportToFruitNaturalOnly=false,TeleportToFruitHopServer=false,
  InstantCollectFruit=false,DropFruitWhenInvFull=false,AutoStoreFruit=false,
  AutoUnstoreFruit=false,AutoRandomFruit=false,AutoRandomFruitWebhook=false,
  AutoSnipeFruit=false,AutoAwakeFruit=false,RandomDevilFruit=false,
  BuyBloxFruitSniperShop=false,GetFruitInInventoryLowBeli=false,
  FruitWebhookURL="",FruitPrice="",
  -- Combat
  SelectPlayer="",SpectatePlayer=false,
  AutoKillPlayer=false,AutoDodgeSkillMobs=false,DodgeNoCD=false,
  DodgeCooldown=1.2,DodgeRange=60,DodgeDistance=25,
  SafeMode=false,SafeHP=30,
  NoStun=false,WalkOnWater=true,InfGeppo=false,InfSoru=false,
  Fly=false,Noclip=false,
  AutoSummonRipIndra=false,AutoRipIndra=false,AttackRipIndra=false,
  AutoSummonSoulEmber=false,SummonDoughKing=false,AttackDoughKing=false,
  SummonDarkbeard=false,AttackDarkbeard=false,
  SummonSoulReaper=false,AttackSoulReaper=false,
  SelectBoss="Off",KillSelectedBoss=false,SummonSelectedBoss=false,
  SummonLaw=false,AttackLaw=false,AutoFarmLawBoss=false,BuyChipLawBoss=false,
  -- Sub tabs
  AutoStats=true,StatMelee=false,StatDefense=true,StatSword=false,StatGun=false,StatFruit=false,
  UsePortal=true,UseHomePoint=true,ResetCharacter=true,UseMethodTeleport=false,
  TeleportPlayer=false,TeleportY=false,DistanceTeleportY=800,
  TweenSafeifhaveItems=true,FastTween=false,FastTweenSpeed=200,
  ProtectHeight=200,ProtectBoat=false,HomeTeleportAutoSetSpawn=true,
  AutoTeleportToDoor=false,AutoTPDungeonHub=false,
  AutoJoinDungeon=false,AutoAttackDungeon=false,AutoPickCardDungeon=false,
  AccountStartDungeon=false,MinPlayerJoinDungeon=2,SpamJoin=false,
  InstantKillBossDungeon=false,AutoReconnectDungeon=false,
  InstantTeleportToHubAfterResult=false,
  PartyDungeonEnabled=false,PartyDungeonHost="",PartyDungeonMembers="",
  PartyDungeonRole="",MaxPlayersDungeon=2,
  AutoStartRaid=false,AutoMultiRaid=false,AutoPirateRaid=false,AutoCastleRaid=false,
  AccountBuyChip=false,AccountPickSlotRaid=false,AutoBuyChipandAttackLaw=false,
  InstantKillIsland45Raid=false,IgnoreShipRaidSea2=true,
  HopFindPirateRaid=false,RaidChip="Flame",
  AutoSuperhuman=false,AutoDeathStep=false,AutoSharkmanKarate=false,
  AutoElectricClaw=false,AutoDragonTalon=false,AutoGodhuman=false,
  AutoBuyHakiColor=false,AutoBuyBoatBeastHunter=false,AutoBuySpy=false,
  AutoBuyBait=false,AutoBuyChip=false,
  ESPFruit=true,ESPBoss=false,ESPIsland=false,ESPBoat=false,ESPNPC=false,
  ESPBerry=false,ESPGear=false,ESPPlayer=false,ESPMonster=false,
  ESPChest=false,ESPSea=false,
  ESP_DevilFruit=true,ESP_Berry=false,ESP_CursedSeed=false,
  ESP_Gear=false,ESP_Island=false,ESP_Players=false,
  -- Hop
  TimeHopServer=10,HopServerRegion="Any",HopServerEliteHunter=false,
  RandomHopNoWeb=false,HopSeverRaid=false,HopServerFindBoss=false,
  HopServerGetGhoul=false,HopServerTrialOrPullLever=false,
  HopServerHakicolororLegendarySword=false,HopFindDarkbeard=false,
  HopFindDoughKing=false,HopFindKatakuri=false,HopFindBerry=false,
  HopFindLessEyesforTyrant=false,HopFarmEliteIndra=false,HopFarmSoulReaper=false,JobId="",
  -- Misc
  AutoSlapBattle=false,AutoDestroyIDK=false,AutoRelicEvent=false,
  AutoSelectBuff=false,InstantKillRelicGolem=false,AutoIgniteHydraTorches=false,
  UseCannontoBreakVases=true,NoFrog=true,
  AutoHalloweenBosses=false,AutoHalloweenGacha=false,AutoHalloweenPumpkins=false,
  AutoHalloweenSummon=false,AutoHalloweenTreat=false,AutoSpookyGachaWebhook=false,
  HalloweenBossCombatMode="Farm Settings",HalloweenBossNormalAttack=true,
  HalloweenBossUseSkills=false,HalloweenBossWeaponMode="Rotate Weapons",
  HalloweenFightSpawns=true,HalloweenPumpkinCandyTarget=5000,
  HalloweenPumpkinPriority="Cursed Seed First",HalloweenStopPumpkinsAtCandy=false,
  HalloweenWeapon="Melee",
  AutoTrainDracoQuest=false,AutoTrainDracoV2V3=false,DracoTrainMode="",
  DracoV3TerrorSkill="C,X,Z",DracoV3TerrorWeapon="Melee",
  AutoFinishDracoTrial=false,AutoFinishTrain=false,AutoFinishTrial=false,
  AutoChooseGearDraco=false,AutoBuyGearDraco=false,AutoUpgradeRaceV2V3Draco=false,
  AutoCyborgRace=false,AutoGhoulRace=false,AutoGhoulRaceHOP=false,
  AutoFishing=false,AutoFishSlapMinigame=false,AutoSellFish=false,AutoUseRodSkill=false,
  AutoCraftRod=false,SelectFishingRodtoCraft="Gold Rod",
  NoFishingAnimations=false,ChangeSizeReel=false,
  AutoTweenToEventFishingSpot=false,
  -- numeric
  Hold_C=0,Hold_V=0,Hold_X=0,Hold_Z=0,
  Kill_At=25,Distance_X=-100,Distance_Y=15,Distance_Z=0,
  BoatRepairHealth=50,BoatRepairNoSeaEvent=true,DojoContinuousSailing=true,
  AutoRepairBoat=true,AutoRepairUrShip=false,ChangeSpeedBoat=false,
  ValueSpeedBoat=200,SpeedBoatAutoDrive=300,FlyBoat=false,ValueSpeedFlyBoat=250,
  FlyHeight=100,DriveBoatToHydra=false,TweenBoatToFrozenDimension=false,
  TeleportBoatOtherCFrameifRoughSea=false,WillBackWhenover10km=false,
  Game="BloxFruits",Version=1,
  HakiColorInterval=120,AutoChangeHakiColor=false,StartCraftHakiSkin=false,CraftAllHakiSkins=false,
  AutoGetRainbowHaki=false,AutoRainbowHaki=false,AutoTouchPadHaki=false,
  AutoUsePotions=false,AutoTradeBone=false,AutoTradeAzureEmber=false,AutoTradeSpy=false,
  AutoRandomBone=false,AutoRandomRings=false,AutoCraftPotions=false,AutoCraftRings=false,
  AutoUpgradeGunInventory=false,AutoUpgradeSwordInventory=false,
  EscapeDungeonSkills=true,EscapeRoughSea=true,EscapeSeaBeast=true,
  EscapeTerrorShark=false,EscapeTyrantSkills=true,MasteryFlyUp=true,
  AutoFarmSeaEvent=false,
}

ENV.Maru=ENV.Maru or {}
for k,v in pairs(DEFAULTS) do
  if ENV.Maru[k]==nil then ENV.Maru[k]=v end
end
local cfg=ENV.Maru

if type(readfile)=="function" and type(isfile)=="function" then
  pcall(function()
    if not isfile(CFG_FILE) then return end
    local raw=readfile(CFG_FILE)
    if not raw or raw=="" then return end
    local d=HS:JSONDecode(raw)
    if type(d)~="table" then return end
    for k,v in pairs(d) do
      if DEFAULTS[k]~=nil and type(v)==type(DEFAULTS[k]) then cfg[k]=v end
    end
  end)
end

function ENV.MaruSaveConfig()
  if type(writefile)~="function" then return false end
  return (pcall(function() writefile(CFG_FILE,HS:JSONEncode(cfg)) end))
end

-- ═══ BLOCK 3: QUEST DATA ═══
local QuestData={
  Sea1={
    {1,"BanditQuest1",1,"Bandit","Bandit"},
    {10,"JungleQuest",1,"Monkey","Jungle"},
    {15,"JungleQuest",2,"Gorilla","Jungle"},
    {20,"JungleQuest",3,"Pirate","Jungle"},
    {30,"DesertQuest",1,"Desert Bandit","Desert"},
    {40,"DesertQuest",2,"Desert Officer","Desert"},
    {50,"SnowQuest",1,"Snow Bandit","Snow"},
    {60,"SnowQuest",2,"Snowman","Snow"},
    {75,"MarineQuest2",1,"Chief Petty Officer","Marine"},
    {90,"SkyQuest",1,"Sky Bandit","Sky"},
    {100,"SkyQuest",2,"Dark Master","Sky"},
    {120,"PrisonerQuest",1,"Prisoner","Prisoner"},
    {130,"PrisonerQuest",2,"Dangerous Prisoner","Prisoner"},
    {150,"ColosseumQuest",1,"Toga Warrior","Colosseum"},
    {175,"ColosseumQuest",2,"Gladiator","Colosseum"},
    {200,"MagmaQuest",1,"Military Soldier","Magma"},
    {225,"MagmaQuest",2,"Military Spy","Magma"},
    {250,"FishmanQuest",1,"Fishman Warrior","Fishman"},
    {275,"FishmanQuest",2,"Fishman Commando","Fishman"},
    {300,"SkyExpQuest",1,"God's Guard","SkyExp"},
    {325,"SkyExpQuest",2,"Shanda","SkyExp"},
    {350,"FountainQuest",1,"Royal Squad","Fountain"},
    {375,"FountainQuest",2,"Royal Soldier","Fountain"},
    {400,"FountainQuest",3,"Galley Pirate","Fountain"},
    {425,"FountainQuest",4,"Galley Captain","Fountain"},
  },
  Sea2={
    {700,"Area1Quest",1,"Raider","Area1"},
    {725,"Area1Quest",2,"Mercenary","Area1"},
    {750,"Area1Quest",3,"Swan Pirate","Area1"},
    {775,"Area2Quest",1,"Factory Staff","Area2"},
    {800,"Area2Quest",2,"Marine Lieutenant","Area2"},
    {825,"Area2Quest",3,"Marine Captain","Area2"},
    {850,"Area3Quest",1,"Zombie","Area3"},
    {875,"Area3Quest",2,"Vampire","Area3"},
    {900,"Area3Quest",3,"Snow Trooper","Area3"},
    {925,"Area3Quest",4,"Winter Warrior","Area3"},
    {950,"Area4Quest",1,"Lab Subordinate","Area4"},
    {975,"Area4Quest",2,"Horned Warrior","Area4"},
    {1000,"Area4Quest",3,"Magma Ninja","Area4"},
    {1025,"Area4Quest",4,"Lava Pirate","Area4"},
    {1050,"Area5Quest",1,"Ship Deckhand","Area5"},
    {1075,"Area5Quest",2,"Ship Engineer","Area5"},
    {1100,"Area5Quest",3,"Ship Steward","Area5"},
    {1125,"Area5Quest",4,"Ship Officer","Area5"},
    {1150,"Area6Quest",1,"Arctic Warrior","Area6"},
    {1175,"Area6Quest",2,"Snow Lurker","Area6"},
    {1200,"Area6Quest",3,"Sea Soldier","Area6"},
    {1225,"Area6Quest",4,"Water Fighter","Area6"},
    {1250,"Area6Quest",5,"Raider","Area6"},
    {1275,"Area6Quest",6,"Mercenary","Area6"},
    {1300,"Area6Quest",7,"Swan Pirate","Area6"},
    {1325,"Area6Quest",8,"Factory Staff","Area6"},
    {1350,"Area6Quest",9,"Marine Lieutenant","Area6"},
    {1375,"Area6Quest",10,"Marine Captain","Area6"},
    {1400,"Area6Quest",11,"Zombie","Area6"},
    {1425,"Area6Quest",12,"Vampire","Area6"},
    {1450,"Area6Quest",13,"Snow Trooper","Area6"},
    {1475,"Area6Quest",14,"Winter Warrior","Area6"},
  },
  Sea3={
    {1500,"CitizenQuest",1,"Pirate Millionaire","Citizen"},
    {1525,"CitizenQuest",2,"Pistol Billionaire","Citizen"},
    {1550,"DragonQuest",1,"Dragon Crew Warrior","Dragon"},
    {1575,"DragonQuest",2,"Dragon Crew Archer","Dragon"},
    {1600,"IslandQuest",1,"Female Islander","Island"},
    {1625,"IslandQuest",2,"Giant Islander","Island"},
    {1650,"MarineQuest",1,"Marine Commodore","Marine"},
    {1675,"MarineQuest",2,"Marine Rear Admiral","Marine"},
    {1700,"FishmanQuest",1,"Fishman Raider","Fishman"},
    {1725,"FishmanQuest",2,"Fishman Captain","Fishman"},
    {1750,"ForestQuest",1,"Forest Pirate","Forest"},
    {1775,"ForestQuest",2,"Mythological Pirate","Forest"},
    {1800,"JungleQuest",1,"Jungle Pirate","Jungle"},
    {1825,"JungleQuest",2,"Musketeer Pirate","Jungle"},
    {1850,"HauntedQuest",1,"Reborn Skeleton","Haunted"},
    {1875,"HauntedQuest",2,"Living Zombie","Haunted"},
    {1900,"HauntedQuest",3,"Demonic Soul","Haunted"},
    {1925,"HauntedQuest",4,"Posessed Mummy","Haunted"},
    {1950,"PeanutQuest",1,"Peanut Scout","Peanut"},
    {1975,"PeanutQuest",2,"Peanut President","Peanut"},
    {2000,"IceCreamQuest",1,"Ice Cream Chef","IceCream"},
    {2025,"IceCreamQuest",2,"Ice Cream Commander","IceCream"},
    {2050,"CookieQuest",1,"Cookie Crafter","Cookie"},
    {2075,"CookieQuest",2,"Cake Guard","Cookie"},
    {2100,"CookieQuest",3,"Baking Staff","Cookie"},
    {2125,"CookieQuest",4,"Head Baker","Cookie"},
    {2150,"CocoaQuest",1,"Cocoa Warrior","Cocoa"},
    {2175,"CocoaQuest",2,"Chocolate Bar Battler","Cocoa"},
    {2200,"CandyQuest",1,"Sweet Thief","Candy"},
    {2225,"CandyQuest",2,"Candy Rebel","Candy"},
    {2250,"CandyQuest",3,"Candy Pirate","Candy"},
    {2275,"SnowQuest",1,"Snow Demon","Snow"},
    {2300,"IsleQuest",1,"Isle Outlaw","Isle"},
    {2325,"IsleQuest",2,"Island Boy","Isle"},
    {2350,"IsleQuest",3,"Sun-kissed Warrior","Isle"},
    {2375,"IsleQuest",4,"Isle Champion","Isle"},
    {2400,"SerpentQuest",1,"Serpent Hunter","Serpent"},
    {2425,"SerpentQuest",2,"Skull Slayer","Serpent"},
  },
}

local function getRows()
  local p=game.PlaceId
  if p==2753915549 then return QuestData.Sea1 end
  if p==4442272183 then return QuestData.Sea2 end
  if p==7449423635 then return QuestData.Sea3 end
  -- fallback theo level nếu PlaceId khác (private server / place mới)
  local d=player:FindFirstChild("Data")
  local l=d and d:FindFirstChild("Level")
  local lv=l and tonumber(l.Value) or 1
  return lv>=1500 and QuestData.Sea3 or (lv>=700 and QuestData.Sea2 or QuestData.Sea1)
end

-- FIX: mob nằm ở workspace.Enemies (EnemySpawns chỉ chứa điểm spawn, không có mob)
local function getEnemiesFolder()
  return workspace:FindFirstChild("Enemies") or workspace
end

-- ═══ BLOCK 4: QUEST + BRINGMOB ═══
local QF={State={GatheredModels={},CurrentNPCIndex=1,LastSwitchTime=0}}
ENV.QuestFarmVN=QF

local function getPlayerRoot()
  local c=player.Character
  return c and c:FindFirstChild("HumanoidRootPart")
end
local function getRoot(m)
  if not m then return nil end
  return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
end
local function getHum(m)
  if not m then return nil end
  return m:FindFirstChildOfClass("Humanoid")
end
local function isPlayerChar(m)
  for _,pl in ipairs(Players:GetPlayers()) do
    if pl.Character==m then return true end
  end
  return false
end

-- FIX: đọc UI quest chuẩn: "Defeat 8 Bandit (0/8)" hoặc "[0/8]"
local function parseQuestText(txt)
  if not txt or txt=="" then return nil end
  local n,mob,c,t=txt:match("Defeat%s+(%d+)%s+(.-)%s*[%(%[](%d+)%s*/%s*(%d+)[%)%]]")
  if mob then return mob,tonumber(c),tonumber(t) end
  mob,c,t=txt:match("Defeat%s+(.-)%s*[%(%[](%d+)%s*/%s*(%d+)[%)%]]")
  if mob then return mob,tonumber(c),tonumber(t) end
  return nil
end

function QF.ReadQuestUI()
  local res={Visible=false,Completed=false,QuestName="",MobName="",Progress=0,Target=0}
  local scope=playerGui
  local main=playerGui:FindFirstChild("Main")
  local qf=main and main:FindFirstChild("Quest")
  if qf then
    if qf:IsA("GuiObject") and not qf.Visible then return res end
    scope=qf
  end
  for _,d in ipairs(scope:GetDescendants()) do
    if d:IsA("TextLabel") and d.Text~="" then
      local mob,c,t=parseQuestText(d.Text)
      if mob then
        res.Visible=true
        res.MobName=mob
        res.Progress=c res.Target=t
        res.Completed=(t>0 and c>=t)
        res.QuestName=QF.State.ActiveQuestName or ""
        return res
      end
    end
  end
  return res
end

function QF.FarmLevel()
  local d=player:FindFirstChild("Data")
  local lv=d and d:FindFirstChild("Level")
  local level=lv and tonumber(lv.Value)
  if not level then return false end
  local rows=getRows()
  local sel
  for _,r in ipairs(rows) do
    if level>=r[1] and (not sel or r[1]>sel[1]) then sel=r end
  end
  if not sel then return false end
  QF.State.Level=level
  QF.State.LevelQuest={MinLevel=sel[1],QuestName=sel[2],QuestIndex=sel[3],MobName=sel[4],QuestGiverName=sel[5]}
  return true,QF.State.LevelQuest
end

function QF.ResetStateForNewQuest()
  QF.State.GatheredModels={}
  QF.State.ActiveMobName=nil
end

function QF.AcceptQuestFromNPC()
  local cur=QF.ReadQuestUI()
  if cur.Visible and not cur.Completed then return true end
  if cur.Visible and cur.Completed then
    if cfg.ReacceptQuestAfterDone then return QF.RotateQuest() end
    return false
  end
  local ok,q=QF.FarmLevel()
  if not ok or not q then return false end
  if QF.State.LastCompletedName==q.QuestName and QF.State.LastCompletedIndex==q.QuestIndex then
    for _,r in ipairs(getRows()) do
      if r[2]==q.QuestName and r[3]>q.QuestIndex then
        q={MinLevel=r[1],QuestName=r[2],QuestIndex=r[3],MobName=r[4],QuestGiverName=r[5]}
        break
      end
    end
  end
  local rem=Rep:FindFirstChild("Remotes")
  local comm=rem and rem:FindFirstChild("CommF_")
  if not (comm and comm:IsA("RemoteFunction")) then return false end
  if not pcall(function() comm:InvokeServer("StartQuest",q.QuestName,q.QuestIndex) end) then
    return false
  end
  task.wait(cfg.QuestUIDelay or 0.2)
  QF.State.ActiveQuestName=q.QuestName
  QF.State.ActiveQuestIndex=q.QuestIndex
  local v=QF.ReadQuestUI()
  if v.Visible and not v.Completed then
    QF.State.ActiveMobName=v.MobName~="" and v.MobName or q.MobName
    return true
  end
  QF.State.ActiveMobName=q.MobName
  return false
end

function QF.RotateQuest()
  local info=QF.ReadQuestUI()
  if not info.Completed then return false end
  local now=os.clock()
  if now-(QF.State.LastSwitchTime or 0)<(cfg.QuestSwitchCooldown or 1.5) then return false end
  QF.State.LastCompletedName=QF.State.ActiveQuestName
  QF.State.LastCompletedIndex=QF.State.ActiveQuestIndex
  QF.State.LastSwitchTime=now
  QF.ResetStateForNewQuest()
  task.wait(cfg.QuestUIDelay or 0.2)
  if QF.AcceptQuestFromNPC() then
    local ni=QF.ReadQuestUI()
    return ni.Visible and not ni.Completed
  end
  return false
end

local function isBeingPulledBack(mob)
  local rt=getRoot(mob)
  if not rt then return false end
  local v=rt.AssemblyLinearVelocity
  if v and v.Magnitude>(cfg.BringMobMaxSpeed or 40) then
    local sp=rt:GetAttribute("SpawnPos") or rt:GetAttribute("HomePos")
    if sp then
      local to=sp-rt.Position
      if to.Magnitude>1 and v:Dot(to.Unit)>0.7 then return true end
    end
  end
  return rt:GetAttribute("IsPulledBack")==true
end

local function findSpreadSlot(point,gathered)
  local sp=cfg.BringMobSpread or 14
  local mg=cfg.BringMobMinGap or 5
  for _=1,8 do
    local a=math.random()*math.pi*2
    local r=mg+math.random()*(sp-mg)
    local cand=point.Position+Vector3.new(math.cos(a)*r,0,math.sin(a)*r)
    local ok=true
    for om in pairs(gathered) do
      local orr=getRoot(om)
      if orr and (orr.Position-cand).Magnitude<mg then ok=false break end
    end
    if ok then return cand end
  end
  return point.Position+Vector3.new(math.random(-4,4),0,math.random(-4,4))
end

-- so khớp tên mob (quest có thể ghi số nhiều: "Bandits")
local function mobMatches(name,target)
  if not target or target=="" then return true end
  local t=target:lower():gsub("s$","")
  return name:lower():find(t,1,true)~=nil
end

local mobCache,mobCacheTime={},0
local function getValidMobs()
  local now=os.clock()
  if now-mobCacheTime<2 and #mobCache>0 then return mobCache end
  mobCache={} mobCacheTime=now
  local target=QF.State.ActiveMobName
  for _,item in ipairs(getEnemiesFolder():GetChildren()) do
    if item:IsA("Model") and item~=player.Character and not isPlayerChar(item) then
      local h,r=getHum(item),getRoot(item)
      if h and r and h.Health>0 and mobMatches(item.Name,target) then
        mobCache[#mobCache+1]=item
      end
    end
  end
  return mobCache
end

function QF.BringMobToPoint(mob)
  local p=QF.State.GatherPoint
  if not mob or not p then return false end
  if QF.State.GatheredModels[mob] then return true end
  local cnt=0
  for _ in pairs(QF.State.GatheredModels) do cnt=cnt+1 end
  if cnt>=(cfg.BringMobCount or 12) then return false end
  local rt,h=getRoot(mob),getHum(mob)
  if not rt or not h or h.Health<=0 then return false end
  if cfg.PullOnlyFreeMobs~=false and isBeingPulledBack(mob) then return false end
  local tgt=findSpreadSlot(p,QF.State.GatheredModels)
  if not pcall(function() rt.CFrame=CFrame.new(tgt) end) then return false end
  pcall(function() rt.CanCollide=false end)
  QF.State.GatheredModels[mob]=true
  return true
end

function QF.BringMob()
  local pr=getPlayerRoot()
  if not pr then return 0 end
  local p=QF.State.GatherPoint
  if not p then p={Position=pr.Position} QF.State.GatherPoint=p
  else p.Position=pr.Position end
  for m in pairs(QF.State.GatheredModels) do
    local h=getHum(m)
    if not h or h.Health<=0 then QF.State.GatheredModels[m]=nil end
  end
  local rad=cfg.BringMobDistance or 300
  local br=0
  for _,item in ipairs(getValidMobs()) do
    local r=getRoot(item)
    if r then
      local d=(r.Position-p.Position).Magnitude
      if d<=rad and d>2 and QF.BringMobToPoint(item) then br=br+1 end
    end
  end
  return br
end

-- ═══ BLOCK 5: MENU BASE ═══
local C={
  bg=Color3.fromRGB(20,20,24),
  panel=Color3.fromRGB(30,30,35),
  row=Color3.fromRGB(42,42,48),
  rowHover=Color3.fromRGB(52,52,58),
  tabBar=Color3.fromRGB(46,46,52),
  tabActive=Color3.fromRGB(215,215,220),
  tabActiveText=Color3.fromRGB(25,25,30),
  tabText=Color3.fromRGB(200,200,205),
  text=Color3.fromRGB(235,235,240),
  sub=Color3.fromRGB(160,160,170),
  cyan=Color3.fromRGB(0,200,230),
  offDot=Color3.fromRGB(95,95,100),
  border=Color3.fromRGB(55,55,62),
}

-- FIX: chọn nơi gắn menu an toàn (gethui > CoreGui > PlayerGui), tránh bị game xoá
local function getGuiParent()
  local okH,h=pcall(function() return type(gethui)=="function" and gethui() end)
  if okH and h then return h end
  local okC,cg=pcall(function() return game:GetService("CoreGui") end)
  if okC and cg then
    local t=Instance.new("Folder")
    local okT=pcall(function() t.Parent=cg end)
    pcall(function() t:Destroy() end)
    if okT then return cg end
  end
  return playerGui
end
local guiParent=getGuiParent()

for _,c in ipairs({playerGui,guiParent}) do
  pcall(function()
    local o=c:FindFirstChild("MaruMenu")
    if o then o:Destroy() end
  end)
end
pcall(function()
  local cg=game:GetService("CoreGui")
  local o=cg:FindFirstChild("MaruMenu")
  if o then o:Destroy() end
end)

local gui=new("ScreenGui",{
  Name="MaruMenu",ResetOnSpawn=false,IgnoreGuiInset=true,
  DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
  Enabled=true,
})
pcall(function()
  if syn and syn.protect_gui then syn.protect_gui(gui) end
end)
local okParent=pcall(function() gui.Parent=guiParent end)
if not okParent or gui.Parent==nil then
  guiParent=playerGui
  gui.Parent=playerGui
end
-- báo trực tiếp lên màn hình để biết menu đã được tạo và gắn ở đâu
pcall(function()
  game:GetService("StarterGui"):SetCore("SendNotification",{
    Title="Maru",Text="Menu đã tạo · gắn vào: "..tostring(guiParent.Name),Duration=8,
  })
end)

local W,H=760,500
local main=new("Frame",{
  AnchorPoint=Vector2.new(0.5,0.5),
  Position=UDim2.fromScale(0.5,0.5),
  Size=UDim2.fromOffset(W,H),
  BackgroundColor3=C.bg,Active=true,Visible=true,Parent=gui,
})
corner(main,10) stroke(main,C.border,1)

local menuScale=new("UIScale",{Scale=1},main)
local function fitMenu()
  local cam=workspace.CurrentCamera
  if not cam then return end
  local vp=cam.ViewportSize
  local us=(tonumber(cfg.MenuScale) or 100)/100
  menuScale.Scale=math.clamp(math.min((vp.X-16)/W,(vp.Y-16)/H),0.4,1.4)*us
end
fitMenu()
if workspace.CurrentCamera then
  track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMenu))
end

local header=new("Frame",{
  Position=UDim2.fromOffset(8,8),Size=UDim2.new(1,-16,0,36),
  BackgroundColor3=C.tabBar,Parent=main,
})
corner(header,8)

local logo=new("ImageLabel",{
  Position=UDim2.fromOffset(6,4),Size=UDim2.fromOffset(28,28),
  BackgroundTransparency=1,Image=LOGO,ScaleType=Enum.ScaleType.Crop,Parent=header,
})
corner(logo,6)

local tabRow=new("Frame",{
  Position=UDim2.fromOffset(44,4),Size=UDim2.new(1,-90,1,-8),
  BackgroundTransparency=1,Parent=header,
})
new("UIListLayout",{
  FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),
  VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Parent=tabRow,
})

local subTabRow=new("Frame",{
  Position=UDim2.fromOffset(8,48),Size=UDim2.new(1,-16,0,28),
  BackgroundColor3=C.panel,Parent=main,
})
corner(subTabRow,6)
local subTabInner=new("Frame",{
  Position=UDim2.fromOffset(4,2),Size=UDim2.new(1,-8,1,-4),
  BackgroundTransparency=1,Parent=subTabRow,
})
new("UIListLayout",{
  FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),
  VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Parent=subTabInner,
})

local body=new("Frame",{
  Position=UDim2.fromOffset(8,82),Size=UDim2.new(1,-16,1,-90),
  BackgroundTransparency=1,ClipsDescendants=true,Parent=main,
})

local saveBtn=new("TextButton",{
  AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-4,0.5,0),
  Size=UDim2.fromOffset(28,28),BackgroundColor3=C.panel,
  Text="S",TextColor3=C.cyan,Font=Enum.Font.GothamBold,TextSize=13,
  AutoButtonColor=false,ZIndex=50,Parent=header,
})
corner(saveBtn,6)
saveBtn.MouseButton1Click:Connect(function()
  local ok=ENV.MaruSaveConfig()
  saveBtn.Text=ok and "✓" or "✗"
  task.delay(1,function() if saveBtn and saveBtn.Parent then saveBtn.Text="S" end end)
end)

local closeBtn=new("TextButton",{
  AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-36,0.5,0),
  Size=UDim2.fromOffset(28,28),BackgroundColor3=C.panel,
  Text="X",TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=13,
  AutoButtonColor=false,ZIndex=50,Parent=header,
})
corner(closeBtn,6)

-- ═══ BLOCK 6: FACTORIES ═══
local function makeSection(col,title)
  local f=new("Frame",{Size=UDim2.new(1,0,0,24),BackgroundTransparency=1,Parent=col})
  local lb=label(f,title,12,UDim2.fromOffset(0,0),UDim2.new(1,0,1,0),C.text,true,Enum.TextXAlignment.Center)
  lb.TextYAlignment=Enum.TextYAlignment.Center
  return f
end

local function makeToggle(col,key,displayName)
  if type(cfg[key])~="boolean" then return end
  local on=cfg[key]
  local row=new("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.row,Parent=col})
  corner(row,6)
  label(row,displayName or key,12,UDim2.fromOffset(10,0),UDim2.new(1,-46,1,0),C.text)
  local box=new("TextButton",{
    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),
    Size=UDim2.fromOffset(22,22),BackgroundColor3=on and C.cyan or C.offDot,
    Text="",AutoButtonColor=false,Parent=row,
  })
  corner(box,11)
  local ck=label(box,"✓",14,UDim2.fromScale(0,0),UDim2.fromScale(1,1),
    Color3.new(1,1,1),true,Enum.TextXAlignment.Center)
  ck.TextYAlignment=Enum.TextYAlignment.Center
  ck.Visible=on
  box.MouseButton1Click:Connect(function()
    cfg[key]=not cfg[key]
    box.BackgroundColor3=cfg[key] and C.cyan or C.offDot
    ck.Visible=cfg[key]
  end)
  return row
end

local function makeInput(col,key,displayName)
  if type(cfg[key])~="number" then return end
  local row=new("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.row,Parent=col})
  corner(row,6)
  label(row,displayName or key,12,UDim2.fromOffset(10,0),UDim2.new(0.6,0,1,0),C.text)
  local box=new("TextBox",{
    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),
    Size=UDim2.fromOffset(70,22),BackgroundColor3=C.bg,
    Text=tostring(cfg[key]),TextColor3=C.cyan,Font=Enum.Font.GothamBold,TextSize=12,
    ClearTextOnFocus=false,Parent=row,
  })
  corner(box,4) stroke(box,C.border,1)
  box.FocusLost:Connect(function()
    local n=tonumber(box.Text)
    if not n then box.Text=tostring(cfg[key]) return end
    cfg[key]=n box.Text=tostring(n)
    if key=="MenuScale" then fitMenu() end
  end)
  return row
end

-- MỚI: ô nhập chữ (SelectPlayer, PartyDungeonHost, FruitWebhookURL...)
local function makeText(col,key,displayName)
  if type(cfg[key])~="string" then return end
  local row=new("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.row,Parent=col})
  corner(row,6)
  label(row,displayName or key,12,UDim2.fromOffset(10,0),UDim2.new(0.5,0,1,0),C.text)
  local box=new("TextBox",{
    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),
    Size=UDim2.new(0.45,0,0,22),BackgroundColor3=C.bg,
    Text=cfg[key],PlaceholderText="...",TextColor3=C.cyan,
    Font=Enum.Font.GothamBold,TextSize=11,ClearTextOnFocus=false,
    TextTruncate=Enum.TextTruncate.AtEnd,Parent=row,
  })
  corner(box,4) stroke(box,C.border,1)
  box.FocusLost:Connect(function() cfg[key]=box.Text end)
  return row
end

local activePop
local function closePop()
  if activePop then pcall(function() activePop:Destroy() end) activePop=nil end
end

local function makeDropdown(col,key,options,displayName)
  if cfg[key]==nil then cfg[key]=options[1] end
  local row=new("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.row,Parent=col})
  corner(row,6)
  label(row,displayName or key,12,UDim2.fromOffset(10,0),UDim2.new(0.5,0,1,0),C.text)
  -- FIX: thêm AnchorPoint để chữ không bị tràn ra ngoài hàng
  local val=label(row,tostring(cfg[key]),11,UDim2.new(1,-24,0,0),UDim2.new(0.42,0,1,0),
    C.cyan,true,Enum.TextXAlignment.Right)
  val.AnchorPoint=Vector2.new(1,0)
  val.TextYAlignment=Enum.TextYAlignment.Center
  local arr=label(row,"▾",12,UDim2.new(1,-6,0,0),UDim2.fromOffset(14,30),C.sub,false,Enum.TextXAlignment.Center)
  arr.AnchorPoint=Vector2.new(1,0)
  arr.TextYAlignment=Enum.TextYAlignment.Center
  local hit=new("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",Parent=row})

  hit.MouseButton1Click:Connect(function()
    closePop()
    local ap,asz=hit.AbsolutePosition,hit.AbsoluteSize
    local pop=new("Frame",{
      Position=UDim2.fromOffset(ap.X,ap.Y+asz.Y+2),
      Size=UDim2.fromOffset(math.max(asz.X,130),math.min(#options*26+8,180)),
      BackgroundColor3=C.panel,ZIndex=999,Parent=gui,
    })
    activePop=pop
    corner(pop,4) stroke(pop,C.border,1)
    local list=new("ScrollingFrame",{
      Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=2,
      CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
      BorderSizePixel=0,ZIndex=999,Parent=pop,
    })
    new("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=list})
    new("UIPadding",{PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),Parent=list})
    for i,opt in ipairs(options) do
      local it=new("TextButton",{
        Size=UDim2.new(1,0,0,24),BackgroundColor3=C.row,Text=tostring(opt),
        TextColor3=C.text,Font=Enum.Font.Gotham,TextSize=11,
        TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,ZIndex=1000,Parent=list,
      })
      corner(it,4)
      new("UIPadding",{PaddingLeft=UDim.new(0,6),Parent=it})
      it.MouseButton1Click:Connect(function()
        cfg[key]=opt val.Text=tostring(opt) closePop()
      end)
    end
    task.delay(0.05,function()
      local cn
      cn=UIS.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
          if activePop~=pop or not pop.Parent then cn:Disconnect() return end
          local p2,ap2,as2=inp.Position,pop.AbsolutePosition,pop.AbsoluteSize
          local inside=p2.X>=ap2.X and p2.X<=ap2.X+as2.X and p2.Y>=ap2.Y and p2.Y<=ap2.Y+as2.Y
          if not inside then closePop() cn:Disconnect() end
        end
      end)
    end)
  end)
  return row
end

local F={section=makeSection,toggle=makeToggle,input=makeInput,text=makeText,dropdown=makeDropdown}

-- ═══ BLOCK 7: RENDER ENGINE + TAB DEFS ═══
local OPT={
  SelectWeapon={"Melee","Sword","Gun","Blox Fruit"},
  SelectMasteryWeapon={"Blox Fruit","Gun"},
  AttackSpeed={"Custom","Slow 0.15s","Normal 0.08s","Fast 0.03s","Max","Turbo"},
  SelectMaterial={"Magma Ore","Fish Tail","Scrap Metal","Leather","Angel Wings",
    "Mystic Droplet","Radioactive Material","Vampire Fangs","Demonic Wisp",
    "Conjured Cocoa","Dragon Scale","Gunpowder","Mini Tusk"},
  SelectBoss={"Off","Dough King","Darkbeard","Soul Reaper","Rip Indra","Order"},
  SelectGearV4={"Omega","Alpha","Beta","Gamma"},
  SelectZone={"1","2","3","4","5","6"},
  SelectBoat={"Beast Hunter","Pirate Sloop","Marine Brigade"},
  SelectSeaEvents={"Ship Brigade","Ship Brigade + Sea Beast"},
  LeviathanHeartDestination={"Tiki","Frozen Dimension"},
  LeviFindDirection={"Left","Right"},
  MenuKeybind={"LeftControl","RightControl","Tab","Insert","Delete","Home"},
  InterfaceTheme={"Maru Blue","Dark","Halloween","Light"},
  Language={"Tiếng Việt","English"},
  MaruLanguage={"Tiếng Việt","English"},
  SelectFishingRodtoCraft={"Gold Rod","Fishing Rod"},
  AwakenedBossMode={"Farm Repeatedly","Once"},
  HalloweenWeapon={"Melee","Sword","Gun","Blox Fruit"},
  HalloweenBossCombatMode={"Farm Settings","Manual"},
  HalloweenBossWeaponMode={"Rotate Weapons","Melee","Sword","Gun"},
  HalloweenPumpkinPriority={"Cursed Seed First","Closest","Furthest"},
  DracoV3TerrorWeapon={"Melee","Sword","Gun","Blox Fruit"},
  RaidChip={"Flame","Ice","Quake","Light","Dark","String","Rumble","Magma","Buddha","Sand","Phoenix","Dough"},
  HopServerRegion={"Any","Singapore","US","Europe","Japan"},
}

local TABS={
  General={
    {title="Weapon",keys={"SelectWeapon","EnabledFastAttack","FastAttackDelay","AttackSpeed","AttackWithoutAnim"}},
    {title="Bring Mob",keys={"BringMob","BringMobCount","BringMobDistance","PullToOpenSpot","PullOnlyFreeMobs"}},
    {title="Support",keys={"AutoUseBuso","AutoUseKen","AutoTurnOnBuso","AutoTurnOnObservation"}},
    {title="Race",keys={"AutoTurnOnRaceV3","AutoTurnOnRaceV4","AutoActiveRaceWithHost"}},
    {title="Tween",keys={"TweenSpeed","AutoTweenSpeed"}},
    {title="Graphics",keys={"WhiteScreen","BlackScreen","FixLag","BoostFps","HideRain","ClearMap","FullBright","NoFog"}},
    {title="Misc",keys={"AntiAFK","AutoLoad","AutoRejoinDisconnect","AutoResetCharacter",
      "AutoTranslate","Language","InterfaceTheme","MenuKeybind","MenuScale"}},
  },
  Farm={
    {title="Farm Level",keys={"AutoFarmLevel","AutoQuest","AcceptQuestOnce","ReacceptQuestAfterDone",
      "FarmLevelQuestFly","KillAllMobs","KillGatheredBeforeQuest","FarmMultiSpots","FarmAtOneSpot","RotateQuestNPCs"}},
    {title="Bone & Katakuri",keys={"AutoFarmBone","FarmQuestBone","AutoFarmCakePrince","FarmQuestCake",
      "AutoFarmDarkbeard","AutoFarmSoulReaper","AutoFarmTyrant"}},
    {title="Mastery",keys={"AutoFarmMasteryFruit","AutoFarmMasteryGun","SelectMasteryWeapon",
      "MasteryHealthPercent","AutoFarmInventoryMastery","AutoFarmKen"}},
    {title="Material",keys={"AutoFarmMaterials","SelectMaterial","AutoFarmEctoplasm",
      "AutoFarmFactory","AutoFarmUpgradeMaterials","AutoFarmBerry","AutoCollectBerry"}},
    {title="Boss & Hop",keys={"AutoFarmBoss","AutoAcceptBossQuest","AutoAwakenedBosses",
      "AwakenedBossHop","AwakenedBossMode","FarmEliteIndra","HopServerWhenNoMob"}},
    {title="Chest",keys={"AutoFarmChest","AutoFarmDungeon"}},
    {title="Quests",keys={"AutoSecretQuest","AutoSecretQuestSide","AutoSecretQuestBoss","AutoAttackSecretBoss",
      "AutoBartiloQuest","AutoCitizenQuest","AutoDressrosaQuest","AutoZouQuest",
      "AutoDojoQuest","AutoDragonHunter","AutoKenV2Quest"}},
  },
  Items={
    {title="Swords",keys={"AutoSaber","AutoYama","AutoTushita","AutoCDK","AutoTTK",
      "AutoSoulGuitar","AutoRengoku","AutoSGT","AutoDarkBladeV2","AutoDarkBladeV3",
      "AutoMidnightBlade","AutoYoruMini","AutoYoruMiniHopServer","AutoBuyLegendarySwrod",
      "AutoPole","AutoBuddySword"}},
    {title="Race V2/V3/V4",keys={"AutoRaceV2","AutoRaceV3","AutoUpgradeRaceV2V3",
      "AutoChooseGear","AutoChooseGears","AutoBuyGear","SelectGearV4"}},
    {title="Sea Event",keys={"AutoSeaEvent","OnlyFarmShipBrigade","SelectSeaEvents",
      "SelectZone","SelectBoat","AutoBuySelectedBoat","AutoEnterSeaEvent",
      "SeaLevelDistance","AutoSeaEventWithFriend","TweenUntilHaveSeaEvent",
      "UseDragonstormForSeaEvent","AutoDodgeSkillSeabeast","AutoDodgeSkillTerrorshark"}},
    {title="Leviathan",keys={"AutoFindLeviathan","MultiFindLeviathan","AutoStartLeviathan",
      "AutoAttackLeviathan","AttackMultiSegmentsLeviathan","ValueDamageMultiSegments",
      "AutoFireShootHeartLeviathan","UseDragonStormLeviathan","AutoDeliverLeviathanHeart",
      "LeviathanHeartDestination","AutoFindLeviathanGate","AutoOpenLeviathanGate",
      "LeviFindDirection","TeleportFrozenDimension"}},
    {title="Islands",keys={"AutoFindKitsuneIsland","AutoKitsuneStatue",
      "AutoFindMirageIsland","TeleportToMirage","TeleportToBlueGear","LookAtMoon",
      "AutoFindPrehistoricEventIsland","AutoEventPrehistoricIsland",
      "FullyEventPrehistoricIsland","DestroyRocks","AutoCraftVolcanicMagnet","AutoCraftSharkAnchor"}},
  },
  Combat={
    {title="Select Player",keys={"SelectPlayer","SpectatePlayer"}},
    {title="Aimbot",keys={"AutoAimbot","AutoAimbotGun","AimbotSkill","AimbotGun"}},
    {title="Auto Kill",keys={"AutoKillPlayer","AutoKillPlayerV4","AutoKillAura","AutoKillMonster",
      "AutoTurnOnPvP","AllowAttackPlayers","KillAura"}},
    {title="Safe",keys={"SafeMode","SafeHP","DodgeNoCD","DodgeCooldown","DodgeRange","DodgeDistance",
      "InfGeppo","InfSoru","AllowFastTeleport"}},
    {title="Attack Style",keys={"AttackByDragonStorm","AttackBySoulGuitar","AttackM1Fruits",
      "DoubleAttack","MobAura","DamageAura"}},
    {title="Movement",keys={"NoStun","WalkOnWater","Fly","Noclip"}},
  },
  Stats={
    {title="Stats",keys={"AutoStats","StatMelee","StatDefense","StatSword","StatGun","StatFruit"}},
  },
  Teleport={
    {title="Teleport",keys={"UsePortal","UseHomePoint","ResetCharacter","UseMethodTeleport",
      "TeleportPlayer","TeleportY","DistanceTeleportY",
      "TweenSafeifhaveItems","FastTween","FastTweenSpeed","ProtectHeight","ProtectBoat",
      "HomeTeleportAutoSetSpawn","AutoTeleportToDoor","AutoTPDungeonHub"}},
  },
  Dungeon={
    {title="Dungeon",keys={"AutoJoinDungeon","AutoAttackDungeon","AutoPickCardDungeon",
      "AccountStartDungeon","MinPlayerJoinDungeon","SpamJoin","InstantKillBossDungeon",
      "AutoReconnectDungeon","InstantTeleportToHubAfterResult",
      "PartyDungeonEnabled","PartyDungeonHost","PartyDungeonMembers","MaxPlayersDungeon"}},
    {title="Raid",keys={"AutoStartRaid","AutoMultiRaid","AutoPirateRaid","AutoCastleRaid",
      "AccountBuyChip","AccountPickSlotRaid","AutoBuyChipandAttackLaw",
      "InstantKillIsland45Raid","IgnoreShipRaidSea2","HopFindPirateRaid","RaidChip"}},
  },
  Fruit={
    {title="Fruit Shop",keys={"FruitShop","FruitDealer","BuyBloxFruitSniperShop","GetFruitInInventoryLowBeli"}},
    {title="Fruit",keys={"AutoFindFruit","TeleportToFruit","TeleportToFruitNaturalOnly",
      "TeleportToFruitHopServer","InstantCollectFruit","DropFruitWhenInvFull",
      "AutoStoreFruit","AutoUnstoreFruit","AutoRandomFruit","AutoSnipeFruit","AutoAwakeFruit"}},
  },
  Shop={
    {title="Fighting Styles",keys={"AutoSuperhuman","AutoDeathStep","AutoSharkmanKarate",
      "AutoElectricClaw","AutoDragonTalon","AutoGodhuman"}},
    {title="Others",keys={"AutoBuyHakiColor","AutoBuyBoatBeastHunter","AutoBuySelectedBoat",
      "AutoBuySpy","AutoBuyBait","AutoBuyChip"}},
  },
  Visual={
    {title="ESP",keys={"ESPFruit","ESPBoss","ESPIsland","ESPBoat","ESPNPC",
      "ESPBerry","ESPGear","ESPPlayer","ESPMonster","ESPChest","ESPSea"}},
  },
}

local tabButtons={}
local mainTabs={"General","Farm","Items","Combat"}
local subTabs={"Stats","Teleport","Dungeon","Fruit","Shop","Visual"}

local function clearBody()
  closePop()
  for _,c in ipairs(body:GetChildren()) do
    if c:IsA("GuiObject") then c:Destroy() end
  end
end

local function renderSection(col,title,keys)
  if title then F.section(col,title) end
  for _,k in ipairs(keys) do
    if OPT[k] then F.dropdown(col,k,OPT[k])
    else
      local t=type(cfg[k])
      if t=="boolean" then F.toggle(col,k)
      elseif t=="number" then F.input(col,k)
      elseif t=="string" then F.text(col,k) end
    end
  end
end

local function highlight(active)
  for n,btn in pairs(tabButtons) do
    if n==active then
      btn.BackgroundColor3=C.tabActive btn.TextColor3=C.tabActiveText
    else
      btn.BackgroundColor3=table.find(mainTabs,n) and C.panel or C.tabBar
      btn.TextColor3=C.tabText
    end
  end
end

local function makeColumn(pos)
  local f=new("ScrollingFrame",{
    Position=pos,Size=UDim2.new(0.5,-4,1,0),BackgroundTransparency=1,
    ScrollBarThickness=2,CanvasSize=UDim2.new(),
    AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,
    BorderSizePixel=0,Parent=body,
  })
  new("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=f})
  return f
end

local function renderTab(name)
  clearBody()
  local sections=TABS[name]
  if not sections then return end
  local left=makeColumn(UDim2.fromOffset(0,0))
  local right=makeColumn(UDim2.new(0.5,4,0,0))
  local total=0
  for _,s in ipairs(sections) do total=total+#s.keys+1 end
  local count,col=0,left
  for _,s in ipairs(sections) do
    if count>=total/2 and col==left then col=right end
    renderSection(col,s.title,s.keys)
    count=count+#s.keys+1
  end
end

local function addTabBtn(name,parent)
  local btn=new("TextButton",{
    Size=UDim2.fromOffset(100,26),BackgroundColor3=C.panel,
    Text=name,TextColor3=C.tabText,Font=Enum.Font.GothamBold,TextSize=12,
    AutoButtonColor=false,Parent=parent,
  })
  corner(btn,5)
  btn.MouseButton1Click:Connect(function() renderTab(name) highlight(name) end)
  tabButtons[name]=btn
end

for _,n in ipairs(mainTabs) do addTabBtn(n,tabRow) end
for _,n in ipairs(subTabs) do addTabBtn(n,subTabInner) end
renderTab("General")
highlight("General")

-- ═══ BLOCK 8: ACTIONS + RUNTIME ═══
ENV.MaruAction={
  teleportTo=function(pos)
    local r=getPlayerRoot()
    if r then r.CFrame=CFrame.new(pos) end
  end,
  hop=function()
    pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,player) end)
  end,
  resetChar=function()
    local c=player.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if h then h.Health=0 end
  end,
}

local function getComm()
  local rem=Rep:FindFirstChild("Remotes")
  return rem and rem:FindFirstChild("CommF_")
end

local STAT_LIST={
  {"Melee","StatMelee"},{"Defense","StatDefense"},{"Sword","StatSword"},
  {"Gun","StatGun"},{"Demon Fruit","StatFruit"},
}

-- vòng lặp chung: stats, safe mode, anti afk, ánh sáng
task.spawn(function()
  while not ENV.MaruDead do
    pcall(function()
      if cfg.AutoStats then
        local d=player:FindFirstChild("Data")
        local pts=d and d:FindFirstChild("Points")
        local comm=getComm()
        if pts and comm and (tonumber(pts.Value) or 0)>0 then
          for _,s in ipairs(STAT_LIST) do
            if cfg[s[2]] then pcall(function() comm:InvokeServer("AddPoint",s[1],1) end) end
          end
        end
      end
      if cfg.SafeMode then
        local c=player.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if h and r and h.MaxHealth>0 and h.Health>0 then
          if h.Health/h.MaxHealth*100<cfg.SafeHP then
            r.CFrame=r.CFrame+Vector3.new(0,50,0)
          end
        end
      end
      if cfg.FullBright then
        Lighting.Brightness=2 Lighting.ClockTime=14 Lighting.GlobalShadows=false
      end
      if cfg.NoFog then Lighting.FogEnd=1e9 end
    end)
    task.wait(0.5)
  end
end)

-- vòng lặp quest + bring mob (FIX: chỉ kéo quái khi đang AutoFarmLevel)
task.spawn(function()
  while not ENV.MaruDead do
    if cfg.AutoFarmLevel then
      pcall(function()
        local info=QF.ReadQuestUI()
        if not info.Visible then
          if cfg.AutoQuest then QF.AcceptQuestFromNPC() end
        else
          if not QF.State.ActiveMobName then QF.State.ActiveMobName=info.MobName end
          if info.Completed and cfg.ReacceptQuestAfterDone then QF.RotateQuest() end
        end
      end)
      if cfg.BringMob then pcall(QF.BringMob) end
    end
    task.wait(0.3)
  end
end)

-- Anti AFK
track(player.Idled:Connect(function()
  if cfg.AntiAFK then
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
  end
end))

-- Noclip
track(RS.Stepped:Connect(function()
  if cfg.Noclip and player.Character then
    for _,p in ipairs(player.Character:GetDescendants()) do
      if p:IsA("BasePart") then p.CanCollide=false end
    end
  end
end))

-- ═══ BLOCK 9: CONTROLS ═══
local floatLogo=new("ImageButton",{
  AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,42,0.5,0),
  Size=UDim2.fromOffset(44,44),BackgroundColor3=C.panel,Image=LOGO,
  ScaleType=Enum.ScaleType.Crop,AutoButtonColor=true,ZIndex=400,Parent=gui,
})
corner(floatLogo,22) stroke(floatLogo,C.border,2)
floatLogo.MouseButton1Click:Connect(function() main.Visible=not main.Visible end)

local function destroyMenu()
  pcall(ENV.MaruSaveConfig)
  ENV.MaruDead=true
  ENV.MaruMenuCleanup=nil
  for i,c in ipairs(conns) do pcall(function() c:Disconnect() end) conns[i]=nil end
  if gui and gui.Parent then gui:Destroy() end
end
ENV.MaruMenuCleanup=destroyMenu
closeBtn.MouseButton1Click:Connect(destroyMenu)

local KM={
  LeftControl=Enum.KeyCode.LeftControl,RightControl=Enum.KeyCode.RightControl,
  Tab=Enum.KeyCode.Tab,Insert=Enum.KeyCode.Insert,
  Delete=Enum.KeyCode.Delete,Home=Enum.KeyCode.Home,
}
track(UIS.InputBegan:Connect(function(i,gp)
  if not gp and i.KeyCode==(KM[cfg.MenuKeybind] or Enum.KeyCode.LeftControl) then
    main.Visible=not main.Visible
  end
end))

do -- kéo menu (FIX: chia cho UIScale để kéo đúng trên mobile)
  local drag,sp,sm
  track(header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
      drag,sp,sm=true,main.Position,i.Position
    end
  end))
  track(UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
      local d=(i.Position-sm)/menuScale.Scale
      main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
    end
  end))
  track(UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
      drag=false
    end
  end))
end

-- FIX: nếu game gỡ/tắt menu thì gắn lại ngay
track(RS.Heartbeat:Connect(function()
  if ENV.MaruDead then return end
  if gui.Parent==nil then pcall(function() gui.Parent=guiParent end) end
  if gui.Parent==nil then pcall(function() gui.Parent=playerGui end) end
  if not gui.Enabled then gui.Enabled=true end
end))

track(RS.Heartbeat:Connect(function(dt)
  if not ENV.MaruDead and floatLogo then
    floatLogo.Rotation=(floatLogo.Rotation+dt*60)%360
  end
end))

-- ═══ BLOCK 10: FINALIZE ═══
ENV.MaruUI={gui=gui,main=main,header=header,tabRow=tabRow,subTabInner=subTabInner,
  body=body,C=C,saveBtn=saveBtn,closeBtn=closeBtn}
ENV.MaruMenuRender=renderTab
ENV.MaruMenuHighlight=highlight

main.Visible=true
gui.Enabled=true

local count=0
for _ in pairs(cfg) do count=count+1 end
print("[Maru] Menu loaded · Visible: "..tostring(main.Visible).." · Flags: "..count)
