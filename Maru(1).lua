-- ═══ BLOCK 1: INIT + HELPERS ═══
local ENV=(type(getgenv)=="function" and getgenv()) or _G
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local RS=game:GetService("RunService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local LOGO="rbxassetid://83497919925204"
local CFG_FILE="Maru_Config.json"

if type(ENV.MaruMenuCleanup)=="function" then pcall(ENV.MaruMenuCleanup) end
ENV.MaruDead=false

local function new(c,p,par)
  local o=Instance.new(c)
  for k,v in pairs(p) do o[k]=v end
  o.Parent=par return o
end
local function corner(o,r) return new("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function stroke(o,c,t) return new("UIStroke",{Color=c,Thickness=t},o) end
local function label(par,txt,sz,pos,size,col,bold,align)
  return new("TextLabel",{BackgroundTransparency=1,Text=txt,TextSize=sz,
    Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
    TextColor3=col or Color3.new(1,1,1),
    TextXAlignment=align or Enum.TextXAlignment.Left,
    TextTruncate=Enum.TextTruncate.AtEnd,Position=pos,Size=size},par)
end

-- ═══ BLOCK 2: CONFIG ═══
local HS=game:GetService("HttpService")

ENV.Maru={
  General={
    EnabledRiskyMode=false, EnabledHOP=false,
    MobAura=false, SelectColors="N/A",
    SelectCombatWeapon="Melee", EnabledFastAttack=true,
    EnabledBypassTP=false, DisabledDamageText=false,
    AntiAFK=true, HideRain=true, BoostFps=false, FixLag=false,
    NoFog=false, FullBright=false, Fly=false, Noclip=false,
    InfGeppo=false, InfSoru=false, WalkOnWater=true,
    AutoStats=true, MenuKeybind="LeftControl",
  },
  Farm={
    AutoFarmCakePrince=false, EnabledAcceptQuests=true, EnabledSpawnCakePrince=false,
    AutoHallowScytheBoss=false,
    AutoRainbowHaki=false,
    AutoFarmOrderBoss=false, EnabledBuyOrderChip=false,
    AutoFarmLevel=false, AutoQuest=true, AcceptQuestOnce=true,
    BringMob=true, BringMobCount=12, BringMobDistance=300,
    BringMobSpread=14, BringMobMinGap=5, PullToOpenSpot=true,
    PullOnlyFreeMobs=true, KillAllMobs=true, FarmMultiSpots=true,
    FarmAtOneSpot=true, FarmLevelQuestFly=true,
    AutoFarmTyrant=true, AutoFarmBoss=false, AutoFarmChest=false,
    AutoFarmBerry=false, AutoFarmMaterials=false,
    QuestUIDelay=0.2, QuestSwitchCooldown=1.5,
    CakeKilled=0,
  },
  Items={
    AutoFindFruit=false, TeleportToFruit=false, AutoStoreFruit=false,
    AutoUnstoreFruit=false, AutoAwakeFruit=false,
    AutoSaber=false, AutoYama=false, AutoTushita=false,
    AutoCDK=false, AutoTTK=false, AutoSoulGuitar=false,
    AutoBuyHakiColor=false, AutoGetRainbowHaki=false,
    ESPFruit=true, ESPBoss=false, ESPPlayer=false, ESPMonster=false,
    HopFindKatakuri=false, HopFindDarkbeard=false, HopFindDoughKing=false,
    AutoRepairUrShip=false, FlyBoat=false,
  },
  Combat={
    AutoAimbot=false, AutoAimbotGun=false, AimbotSkill=false,
    AllowAttackPlayers=true, AllowFastTeleport=true,
    AutoKillPlayerV4=false, AutoTurnOnPvP=false,
    AttackByDragonStorm=false, AttackBySoulGuitar=false, AttackM1Fruits=true,
    AutoKillAura=false, AutoUseBuso=true, AutoUseKen=true,
    AutoSummonRipIndra=false, AttackRipIndra=false, AutoFarmLawBoss=false,
    AutoTurnOnV3=true, AutoTurnOnV4=true,
  },
}

if type(readfile)=="function" and type(isfile)=="function" then
  pcall(function()
    if not isfile(CFG_FILE) then return end
    local raw=readfile(CFG_FILE)
    if not raw or raw=="" then return end
    local d=HS:JSONDecode(raw)
    if type(d)~="table" then return end
    for s,v in pairs(d) do
      if type(v)=="table" and type(ENV.Maru[s])=="table" then
        for k,x in pairs(v) do
          local def=ENV.Maru[s][k]
          if def~=nil and type(x)==type(def) then ENV.Maru[s][k]=x end
        end
      end
    end
  end)
end

function ENV.MaruSaveConfig()
  if type(writefile)~="function" then return false end
  return pcall(function() writefile(CFG_FILE,HS:JSONEncode(ENV.Maru)) end)
end

-- ═══ BLOCK 3: MENU BASE ═══
local cfg=ENV.Maru
local C={
  bg=Color3.fromRGB(20,20,24), panel=Color3.fromRGB(30,30,35),
  row=Color3.fromRGB(42,42,48), rowHover=Color3.fromRGB(52,52,58),
  tabBar=Color3.fromRGB(46,46,52), tabActive=Color3.fromRGB(215,215,220),
  tabActiveText=Color3.fromRGB(25,25,30), tabText=Color3.fromRGB(200,200,205),
  text=Color3.fromRGB(235,235,240), sub=Color3.fromRGB(160,160,170),
  cyan=Color3.fromRGB(0,200,230), offDot=Color3.fromRGB(95,95,100),
  border=Color3.fromRGB(55,55,62), green=Color3.fromRGB(60,220,150),
}

local oldM=playerGui:FindFirstChild("MaruMenu")
if oldM then oldM:Destroy() end
local gui=new("ScreenGui",{
  Name="MaruMenu",ResetOnSpawn=false,IgnoreGuiInset=true,
  DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
  Enabled=true,Parent=playerGui,
})
local W,H=760,470
local main=new("Frame",{
  AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
  Size=UDim2.fromOffset(W,H),BackgroundColor3=C.bg,Active=true,Parent=gui,
})
corner(main,10)
stroke(main,C.border,1)
local menuScale=new("UIScale",{Scale=1},main)
local function fitMenu()
  local cam=workspace.CurrentCamera
  if not cam then return end
  local vp=cam.ViewportSize
  menuScale.Scale=math.clamp(math.min((vp.X-16)/W,(vp.Y-16)/H),0.5,1.4)
end
fitMenu()
local cameraConnection
if workspace.CurrentCamera then
  cameraConnection=workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitMenu)
end

-- HEADER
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
  Position=UDim2.fromOffset(44,4),Size=UDim2.new(1,-52,1,-8),
  BackgroundTransparency=1,Parent=header,
})
new("UIListLayout",{
  FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),
  VerticalAlignment=Enum.VerticalAlignment.Center,
  SortOrder=Enum.SortOrder.LayoutOrder,Parent=tabRow,
})
local tabButtons={}
local tabPages={}
local activeTab=nil
local function setTab(n)
  for nm,b in pairs(tabButtons) do
    local on=(nm==n)
    b.BackgroundColor3=on and C.tabActive or C.panel
    b.TextColor3=on and C.tabActiveText or C.tabText
  end
  for nm,p in pairs(tabPages) do p.Visible=(nm==n) end
  activeTab=n
end

-- BODY
local body=new("Frame",{
  Position=UDim2.fromOffset(8,52),Size=UDim2.new(1,-16,1,-60),
  BackgroundTransparency=1,Parent=main,
})
local function newPage(name)
  local p=new("Frame",{
    Name=name,Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,
    Visible=false,Parent=body,
  })
  local left=new("ScrollingFrame",{
    Position=UDim2.fromOffset(0,0),Size=UDim2.new(0.5,-4,1,0),
    BackgroundTransparency=1,ScrollBarThickness=2,CanvasSize=UDim2.new(),
    AutomaticCanvasSize=Enum.AutomaticSize.Y,
    ScrollingDirection=Enum.ScrollingDirection.Y,BorderSizePixel=0,Parent=p,
  })
  new("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=left})
  local right=new("ScrollingFrame",{
    Position=UDim2.new(0.5,4,0,0),Size=UDim2.new(0.5,-4,1,0),
    BackgroundTransparency=1,ScrollBarThickness=2,CanvasSize=UDim2.new(),
    AutomaticCanvasSize=Enum.AutomaticSize.Y,
    ScrollingDirection=Enum.ScrollingDirection.Y,BorderSizePixel=0,Parent=p,
  })
  new("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=right})
  tabPages[name]=p
  return left,right
end

-- ═══ BLOCK 4: FACTORIES ═══
local function makeSection(col,title,subtitle)
  local f=new("Frame",{
    Size=UDim2.new(1,0,0,subtitle and 44 or 28),
    BackgroundTransparency=1,Parent=col,
  })
  label(f,title,13,UDim2.fromOffset(0,2),UDim2.new(1,0,0,16),
    C.sub,true,Enum.TextXAlignment.Center)
  local sub
  if subtitle then
    sub=label(f,subtitle,11,UDim2.fromOffset(0,20),UDim2.new(1,0,0,14),
      C.sub,false,Enum.TextXAlignment.Center)
  end
  return f,sub
end

local function makeToggle(col,sec,key,displayName)
  local s=cfg[sec]
  if not s then return end
  local cur=s[key]
  if type(cur)~="boolean" then return end
  local row=new("Frame",{
    Size=UDim2.new(1,0,0,32),BackgroundColor3=C.row,Parent=col,
  })
  corner(row,8)
  label(row,displayName or key,13,UDim2.fromOffset(12,0),
    UDim2.new(1,-50,1,0),C.text)
  local box=new("TextButton",{
    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),
    Size=UDim2.fromOffset(22,22),BackgroundColor3=cur and C.cyan or C.offDot,
    Text="",AutoButtonColor=false,Parent=row,
  })
  corner(box,11)
  local check=label(box,"✓",15,UDim2.fromScale(0,0),UDim2.fromScale(1,1),
    Color3.new(1,1,1),true,Enum.TextXAlignment.Center)
  check.TextYAlignment=Enum.TextYAlignment.Center
  check.Visible=cur
  box.MouseEnter:Connect(function()
    if not s[key] then box.BackgroundColor3=Color3.fromRGB(120,120,125) end
  end)
  box.MouseLeave:Connect(function()
    if not s[key] then box.BackgroundColor3=C.offDot end
  end)
  box.MouseButton1Click:Connect(function()
    s[key]=not s[key]
    local on=s[key]
    box.BackgroundColor3=on and C.cyan or C.offDot
    check.Visible=on
  end)
  return row
end

local function makeDropdown(col,sec,key,displayName,options)
  local s=cfg[sec]
  if not s then return end
  local cur=s[key]
  if cur==nil then s[key]=options[1]; cur=options[1] end
  local row=new("Frame",{
    Size=UDim2.new(1,0,0,32),BackgroundColor3=C.row,Parent=col,
  })
  corner(row,8)
  label(row,displayName or key,13,UDim2.fromOffset(12,0),
    UDim2.new(0.5,0,1,0),C.text)
  local val=label(row,tostring(cur),12,UDim2.new(1,-40,0,0),
    UDim2.new(0,80,1,0),C.sub,false,Enum.TextXAlignment.Right)
  local arrow=label(row,"▾",13,UDim2.new(1,-16,0,0),
    UDim2.fromOffset(14,32),C.sub,false,Enum.TextXAlignment.Center)
  arrow.TextYAlignment=Enum.TextYAlignment.Center
  local hit=new("TextButton",{
    Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",Parent=row,
  })
  local currentPopup
  hit.MouseButton1Click:Connect(function()
    if currentPopup and currentPopup.Parent then
      currentPopup:Destroy()
      currentPopup=nil
      return
    end
    local pos=hit.AbsolutePosition
    local sz=hit.AbsoluteSize
    local pop=new("Frame",{
      Position=UDim2.fromOffset(pos.X,pos.Y+sz.Y+2),
      Size=UDim2.fromOffset(sz.X,math.min(#options*28+8,180)),
      BackgroundColor3=C.panel,ZIndex=999,Parent=gui,
    })
    currentPopup=pop
    corner(pop,6)
    stroke(pop,C.border,1)
    local list=new("ScrollingFrame",{
      Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,
      ScrollBarThickness=2,CanvasSize=UDim2.new(),
      AutomaticCanvasSize=Enum.AutomaticSize.Y,BorderSizePixel=0,Parent=pop,
    })
    new("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=list})
    new("UIPadding",{
      PaddingTop=UDim.new(0,4),PaddingLeft=UDim.new(0,4),
      PaddingRight=UDim.new(0,4),Parent=list,
    })
    for i,opt in ipairs(options) do
      local item=new("TextButton",{
        Size=UDim2.new(1,0,0,26),BackgroundColor3=C.row,
        Text=tostring(opt),TextColor3=C.text,Font=Enum.Font.Gotham,
        TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,
        LayoutOrder=i,Parent=list,
      })
      corner(item,4)
      new("UIPadding",{PaddingLeft=UDim.new(0,8),Parent=item})
      item.MouseButton1Click:Connect(function()
        s[key]=opt
        val.Text=tostring(opt)
        pop:Destroy()
        currentPopup=nil
      end)
    end
    task.delay(0.05,function()
      local cn
      cn=UIS.InputBegan:Connect(function(inp)
        if not pop.Parent then
          cn:Disconnect()
          return
        end
        if inp.UserInputType==Enum.UserInputType.MouseButton1
          or inp.UserInputType==Enum.UserInputType.Touch then
          local p2=inp.Position
          local ap=pop.AbsolutePosition
          local as=pop.AbsoluteSize
          local inside=p2.X>=ap.X and p2.X<=ap.X+as.X
            and p2.Y>=ap.Y and p2.Y<=ap.Y+as.Y
          if not inside then
            pop:Destroy()
            currentPopup=nil
            cn:Disconnect()
          end
        end
      end)
      pop.Destroying:Connect(function()
        if cn then cn:Disconnect() end
      end)
    end)
  end)
  return row
end

local function makeButton(col,text,onClick)
  local btn=new("TextButton",{
    Size=UDim2.new(1,0,0,30),BackgroundColor3=C.row,Text=text,
    TextColor3=C.text,Font=Enum.Font.GothamBold,TextSize=12,
    AutoButtonColor=false,Parent=col,
  })
  corner(btn,8)
  btn.MouseEnter:Connect(function() btn.BackgroundColor3=C.rowHover end)
  btn.MouseLeave:Connect(function() btn.BackgroundColor3=C.row end)
  btn.MouseButton1Click:Connect(function()
    if type(onClick)=="function" then pcall(onClick) end
  end)
  return btn
end

-- ═══ BLOCK 5: TAB GENERAL ═══
local function addTabHeader(name,display)
  local btn=new("TextButton",{
    Size=UDim2.fromOffset(108,28),BackgroundColor3=C.panel,
    Text=display,TextColor3=C.tabText,Font=Enum.Font.GothamBold,
    TextSize=12,AutoButtonColor=false,Parent=tabRow,
  })
  corner(btn,6)
  btn.MouseButton1Click:Connect(function() setTab(name) end)
  tabButtons[name]=btn
end
addTabHeader("General","General")
addTabHeader("Farm","Farm")
addTabHeader("Items","Items")
addTabHeader("Combat","Combat")
local gL,gR=newPage("General")
makeToggle(gL,"General","EnabledRiskyMode","Enabled Risky Mode")
makeToggle(gL,"General","EnabledHOP","Enabled HOP")
makeSection(gL,"Aura Functions")
makeToggle(gL,"General","MobAura","Mob Aura")
makeSection(gL,"Enhancement Colors")
makeDropdown(gL,"General","SelectColors","Select Colors",
  {"N/A","Pure Red","Bright Yellow","Yellow Sunshine","Cyan","Green","Purple"})
local settingsSec,settingsSub=makeSection(gR,"⚙ Settings ⚙","2 Minute(s), 33 Second(s)")
makeDropdown(gR,"General","SelectCombatWeapon","Select Combat / Weapon",
  {"Melee","Sword","Gun","Blox Fruit"})
makeToggle(gR,"General","EnabledFastAttack","Enabled Fast Attack")
makeToggle(gR,"General","EnabledBypassTP","Enabled Bypass TP")
makeToggle(gR,"General","DisabledDamageText","Disabled Damage Text")

-- ═══ BLOCK 6: TAB FARM ═══
local fL,fR=newPage("Farm")
local cakeSec,cakeSub=makeSection(fL,"🎃 Cake Prince 🎃","Killed: 0")
makeToggle(fL,"Farm","AutoFarmCakePrince","Auto Farm Cake Prince")
makeToggle(fL,"Farm","EnabledAcceptQuests","Enabled Accept Quests")
makeToggle(fL,"Farm","EnabledSpawnCakePrince","Enabled Spawn Cake Prince")
makeSection(fL,"🎃 Hallow Events 🎃")
makeToggle(fL,"Farm","AutoHallowScytheBoss","Auto Hallow Scythe Boss")
makeSection(fR,"Rainbow Haki")
makeToggle(fR,"Farm","AutoRainbowHaki","Auto Rainbow Haki")
makeSection(fR,"Order - Law")
makeToggle(fR,"Farm","AutoFarmOrderBoss","Auto Farm Order Boss")
makeToggle(fR,"Farm","EnabledBuyOrderChip","Enabled Buy Order Chip")
makeButton(fR,"Teleport To Lab Order",function()
  local lp=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if lp then lp.CFrame=CFrame.new(0,50,0) end
end)
makeSection(fR,"Places")
makeButton(fR,"Place Indra Spawner",function()
  print("[Maru] Place Indra Spawner")
end)
makeButton(fR,"Place Holy Torchs",function()
  print("[Maru] Place Holy Torchs")
end)

-- ═══ BLOCK 7: TAB ITEMS ═══
local iL,iR=newPage("Items")
makeSection(iL,"Fruit")
makeToggle(iL,"Items","AutoFindFruit","Auto Find Fruit")
makeToggle(iL,"Items","TeleportToFruit","Teleport To Fruit")
makeToggle(iL,"Items","AutoStoreFruit","Auto Store Fruit")
makeToggle(iL,"Items","AutoUnstoreFruit","Auto Unstore Fruit")
makeToggle(iL,"Items","AutoAwakeFruit","Auto Awake Fruit")
makeSection(iL,"Sword")
makeToggle(iL,"Items","AutoSaber","Auto Saber")
makeToggle(iL,"Items","AutoYama","Auto Yama")
makeToggle(iL,"Items","AutoTushita","Auto Tushita")
makeToggle(iL,"Items","AutoCDK","Auto CDK")
makeToggle(iL,"Items","AutoTTK","Auto TTK")
makeToggle(iL,"Items","AutoSoulGuitar","Auto Soul Guitar")
makeSection(iR,"Haki")
makeToggle(iR,"Items","AutoBuyHakiColor","Auto Buy Haki Color")
makeToggle(iR,"Items","AutoGetRainbowHaki","Auto Get Rainbow Haki")
makeSection(iR,"ESP")
makeToggle(iR,"Items","ESPFruit","ESP Fruit")
makeToggle(iR,"Items","ESPBoss","ESP Boss")
makeToggle(iR,"Items","ESPPlayer","ESP Player")
makeToggle(iR,"Items","ESPMonster","ESP Monster")
makeSection(iR,"Boat & Hop")
makeToggle(iR,"Items","AutoRepairUrShip","Auto Repair Ur Ship")
makeToggle(iR,"Items","FlyBoat","Fly Boat")
makeToggle(iR,"Items","HopFindKatakuri","Hop Find Katakuri")
makeToggle(iR,"Items","HopFindDarkbeard","Hop Find Darkbeard")
makeToggle(iR,"Items","HopFindDoughKing","Hop Find Dough King")

-- ═══ BLOCK 8: TAB COMBAT ═══
local cL,cR=newPage("Combat")
makeSection(cL,"Aimbot")
makeToggle(cL,"Combat","AutoAimbot","Auto Aimbot")
makeToggle(cL,"Combat","AutoAimbotGun","Auto Aimbot Gun")
makeToggle(cL,"Combat","AimbotSkill","Aimbot Skill")
makeSection(cL,"PvP")
makeToggle(cL,"Combat","AllowAttackPlayers","Allow Attack Players")
makeToggle(cL,"Combat","AllowFastTeleport","Allow Fast Teleport")
makeToggle(cL,"Combat","AutoKillPlayerV4","Auto Kill Player V4")
makeToggle(cL,"Combat","AutoTurnOnPvP","Auto Turn On PvP")
makeSection(cL,"Attack Style")
makeToggle(cL,"Combat","AttackByDragonStorm","Attack By DragonStorm")
makeToggle(cL,"Combat","AttackBySoulGuitar","Attack By Soul Guitar")
makeToggle(cL,"Combat","AttackM1Fruits","Attack M1 Fruits")
makeSection(cR,"Aura & Haki")
makeToggle(cR,"Combat","AutoKillAura","Auto Kill Aura")
makeToggle(cR,"Combat","AutoUseBuso","Auto Use Buso")
makeToggle(cR,"Combat","AutoUseKen","Auto Use Ken")
makeSection(cR,"Boss Summon")
makeToggle(cR,"Combat","AutoSummonRipIndra","Auto Summon Rip Indra")
makeToggle(cR,"Combat","AttackRipIndra","Attack Rip Indra")
makeToggle(cR,"Combat","AutoFarmLawBoss","Auto Farm Law Boss")
makeSection(cR,"Race")
makeToggle(cR,"Combat","AutoTurnOnV3","Auto Turn On V3")
makeToggle(cR,"Combat","AutoTurnOnV4","Auto Turn On V4")

-- DEFAULT TAB
setTab("General")

-- ═══ BLOCK 9: FLOAT LOGO + CONTROLS ═══
local floatLogo=new("ImageButton",{
  AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,42,0.5,0),
  Size=UDim2.fromOffset(44,44),BackgroundColor3=C.panel,
  Image=LOGO,ScaleType=Enum.ScaleType.Crop,AutoButtonColor=true,
  ZIndex=400,Parent=gui,
})
corner(floatLogo,22)
stroke(floatLogo,C.border,2)
floatLogo.MouseButton1Click:Connect(function()
  main.Visible=not main.Visible
end)

local saveBtn=new("TextButton",{
  AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-6,0.5,0),
  Size=UDim2.fromOffset(28,28),BackgroundColor3=C.panel,
  Text="S",TextColor3=C.cyan,Font=Enum.Font.GothamBold,
  TextSize=13,AutoButtonColor=false,ZIndex=50,Parent=header,
})
corner(saveBtn,6)
saveBtn.MouseButton1Click:Connect(function()
  local ok=ENV.MaruSaveConfig()
  saveBtn.Text=ok and "✓" or "✗"
  task.delay(1,function()
    if saveBtn and saveBtn.Parent then saveBtn.Text="S" end
  end)
end)

local closeBtn=new("TextButton",{
  AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-38,0.5,0),
  Size=UDim2.fromOffset(28,28),BackgroundColor3=C.panel,
  Text="X",TextColor3=C.text,Font=Enum.Font.GothamBold,
  TextSize=13,AutoButtonColor=false,ZIndex=50,Parent=header,
})
corner(closeBtn,6)

local conns={}
local function destroyMenu()
  pcall(ENV.MaruSaveConfig)
  for i,c in ipairs(conns) do
    pcall(function() c:Disconnect() end)
    conns[i]=nil
  end
  table.clear(conns)
  if cameraConnection then
    pcall(function() cameraConnection:Disconnect() end)
    cameraConnection=nil
  end
  ENV.MaruDead=true
  ENV.MaruMenuCleanup=nil
  if gui and gui.Parent then gui:Destroy() end
end
ENV.MaruMenuCleanup=destroyMenu
closeBtn.MouseButton1Click:Connect(destroyMenu)

local KEY_MAP={
  LeftControl=Enum.KeyCode.LeftControl,
  RightControl=Enum.KeyCode.RightControl,
  Tab=Enum.KeyCode.Tab,Insert=Enum.KeyCode.Insert,
  Delete=Enum.KeyCode.Delete,Home=Enum.KeyCode.Home,
}
conns[#conns+1]=UIS.InputBegan:Connect(function(i,gp)
  if not gp and i.KeyCode==(KEY_MAP[cfg.General.MenuKeybind] or Enum.KeyCode.LeftControl) then
    main.Visible=not main.Visible
  end
end)

-- DRAG HEADER
do
  local drag,sp,sm
  header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1
      or i.UserInputType==Enum.UserInputType.Touch then
      drag,sp,sm=true,main.Position,i.Position
    end
  end)
  conns[#conns+1]=UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType==Enum.UserInputType.MouseMovement
      or i.UserInputType==Enum.UserInputType.Touch) then
      local d=i.Position-sm
      main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,
        sp.Y.Scale,sp.Y.Offset+d.Y)
    end
  end)
  conns[#conns+1]=UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1
      or i.UserInputType==Enum.UserInputType.Touch then
      drag=false
    end
  end)
end

-- TIMER
task.spawn(function()
  local start=os.clock()
  while not ENV.MaruDead and settingsSub and settingsSub.Parent do
    local el=math.floor(os.clock()-start)
    local m=math.floor(el/60)
    local s=el%60
    settingsSub.Text=m.." Minute(s), "..s.." Second(s)"
    task.wait(1)
  end
end)

-- CAKE KILLED COUNTER
task.spawn(function()
  while not ENV.MaruDead and cakeSub and cakeSub.Parent do
    cakeSub.Text="Killed: "..tostring(cfg.Farm.CakeKilled or 0)
    task.wait(1)
  end
end)

print("[Maru] loaded · style match · logo: "..LOGO)
