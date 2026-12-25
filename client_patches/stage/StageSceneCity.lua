require "scripts/stage/StageScene"

--[[
城市类，继承场景类（离线私服增强：新增 18 位自主逛街与聊天气泡的 JOJO 大厅活人人机）
]]

StageSceneCity = class("StageSceneCity",StageSceneSlide )--StageSceneSlide

local CITY_BOT_ROSTER = {
    -- 左区（杜王町站台 & 列车旁，一进游戏立即可见）
    { id = 91001, name = "世界·Dio本尊",     lv = 62, picId = 140550, titleId = 160007, haloId = 501, x = 420,  y = 210, minX = 160,  maxX = 860  },
    { id = 91002, name = "绿宝石水花",        lv = 48, picId = 140170, titleId = 160010, haloId = 301, x = 660,  y = 165, minX = 240,  maxX = 1050 },
    { id = 91003, name = "银色战车波波",      lv = 45, picId = 140010, titleId = 160008, haloId = 201, x = 830,  y = 245, minX = 350,  maxX = 1200 },
    { id = 91004, name = "杜王町上班族",      lv = 55, picId = 140410, titleId = 160011, haloId = 401, x = 520,  y = 140, minX = 200,  maxX = 950  },
    { id = 91005, name = "波纹战士西撒",      lv = 41, picId = 140350, titleId = 160009, haloId = 201, x = 970,  y = 185, minX = 480,  maxX = 1350 },
    { id = 91006, name = "黑发恋爱少女",      lv = 36, picId = 140140, titleId = 160002, haloId = 101, x = 310,  y = 155, minX = 120,  maxX = 760  },
    -- 中区（咖啡吧台 & 商店 & 招募老人旁）
    { id = 91007, name = "下一句话是",        lv = 58, picId = 140440, titleId = 160010, haloId = 401, x = 1140, y = 225, minX = 700,  maxX = 1650 },
    { id = 91008, name = "究极生物卡兹",      lv = 68, picId = 140190, titleId = 160006, haloId = 701, x = 1310, y = 170, minX = 850,  maxX = 1800 },
    { id = 91009, name = "吸血鬼迪奥sama",    lv = 52, picId = 140050, titleId = 160005, haloId = 301, x = 1480, y = 240, minX = 960,  maxX = 1920 },
    { id = 91010, name = "魔术师之红",        lv = 44, picId = 140110, titleId = 160008, haloId = 201, x = 1220, y = 145, minX = 760,  maxX = 1700 },
    { id = 91011, name = "巴斯特女神",        lv = 39, picId = 140040, titleId = 160002, haloId = 101, x = 1590, y = 195, minX = 1050, maxX = 2000 },
    { id = 91012, name = "神砂岚瓦姆乌",      lv = 60, picId = 140430, titleId = 160005, haloId = 501, x = 1720, y = 155, minX = 1150, maxX = 2250 },
    -- 右区（飙马野郎金马雕像 & 格斗场大厅）
    { id = 91013, name = "黄金绅士大乔",      lv = 64, picId = 140490, titleId = 160010, haloId = 501, x = 1900, y = 225, minX = 1400, maxX = 2450 },
    { id = 91014, name = "老当益壮二乔",      lv = 57, picId = 140510, titleId = 160009, haloId = 401, x = 2080, y = 175, minX = 1550, maxX = 2580 },
    { id = 91015, name = "波纹导师丽莎",      lv = 53, picId = 140200, titleId = 160009, haloId = 301, x = 2240, y = 235, minX = 1700, maxX = 2680 },
    { id = 91016, name = "炎之柱男艾西",      lv = 49, picId = 140480, titleId = 160008, haloId = 301, x = 2380, y = 160, minX = 1800, maxX = 2780 },
    { id = 91017, name = "爱吃咖啡口香糖",    lv = 35, picId = 140300, titleId = 160001, haloId = 101, x = 1060, y = 150, minX = 620,  maxX = 1520 },
    { id = 91018, name = "宁做第二荷尔",      lv = 42, picId = 140260, titleId = 160002, haloId = 201, x = 1810, y = 190, minX = 1300, maxX = 2350 },
}

local CITY_BOT_CHAT_LINES = {
    "欧拉欧拉欧拉欧拉！",
    "木大木大木大木大！",
    "刚十连抽出了世界·Dio！",
    "有人一起去杜王町采果子吗？",
    "飙马野郎卡在第80层了哈哈",
    "替身使者之间会相互吸引~",
    "这卡兹觉醒建模也太帅了！",
    "绿宝石水花无人能挡！",
    "格斗场冲前十，求轻虐！",
    "史比特瓦根财团长期招人~",
    "人类的赞歌就是勇气的赞歌！",
    "今天签到又白嫖了好多钻石！",
    "去招募那边试试十连手气~",
    "乔斯达家的黄金精神永不熄灭！",
    "我的白金之星已经满星了！",
}

function StageSceneCity:OnLoading( percent )
    StageScene.OnLoading(self, percent)
    if percent == 5 then   
        if Device.isSpineCached then
            local function callback()
                print(" Loaded  spine successfully")
                StageSceneManager:setAsynLoading(false)
            end
            StageSceneManager:setAsynLoading(true)
            resdb.AsynLoadRoleSpine(callback)
        end      
    elseif percent == 51 then
        cclog("percent.."..percent.."start")
        self:InitRes()
        cclog("percent.."..percent.."end")
    elseif percent == 56 then
    elseif percent == 61 then
    elseif percent == 66 then
    elseif percent == 71 then
        uicache.Add("Common_Annouce", nil, true)
    elseif percent == 76 then
        self:adjustFirstPos()
    elseif percent == 81 then
        cclog("percent.."..percent.."start") 
        self.mainCityUI = PushUI(StringConfig_Common.mainCityUIName)        
        cclog("percent.."..percent.."end")
    elseif percent == 86 then
        cclog("percent.."..percent.."start")
        cclog("percent.."..percent.."end")
    elseif percent == 91 then
    elseif percent == 96 then
        cclog("percent.."..percent.."start")    
        if not Player.isAlreadyLogged then
            Player.isAlreadyLogged = true -- 已登录
            self.mainCityUI:OnLoadingCompleted()    
        end

        if Device.isReviewSwitch then
            self.mainCityUI.NodeGrowUp:setVisible(false)
        end
        cclog("percent.."..percent.."end")

        self.mainCityUI:SceneLoadComplete()
    end
end

function StageSceneCity:InitRes()   
    CLuaBridge:SetMultiTouchEnable(false) -- 城市中关闭多点触控
    Gmgr.preLayerId = Gmgr.layerId
    Gmgr:setLayerId(TableEnumLayerId.LAYER_CITY)
    Gmgr.bInSceneFight = false
    Player:ClearBattleInfo()    

	self:InitScene()
    self:LoadMap(Map.MainCity)

    self:initLeader()
    self:initCityBots()
end

function StageSceneCity:release()   
    CC_SAFE_DELETE(self.playerLeader)
    self.playerLeader = nil

    if self.tableMembers ~= nil then
        for k, v in pairs(self.tableMembers) do
            CC_SAFE_DELETE(v)
        end
    end
    self.tableMembers = nil

    if self.tableAnimals ~= nil then
        for k, v in pairs(self.tableAnimals) do
            CC_SAFE_DELETE(v)
        end
    end
    self.tableAnimals = nil
    self.tablePlayers = nil
    self.botState = nil
end

function StageSceneCity:Ctor( ... ) 
    StageSceneSlide.Ctor( self, ... )

    -- 教学
    if Player.bFirstLogin == true then
        Teach.nOperateTeachPart = -1
        Teach.bFirstTeachUpdata = true
    else
        Teach.nOperateTeachPart = -1
    end
    Player.bFirstLogin = false
    self.nodeUp = self:addChildEx(cc.Layer:create(), LeaugeRenderLayerOrder.UpEffect_Order)
    self.nodeRole = self:addChildEx(cc.Layer:create(), LeaugeRenderLayerOrder.Role_Order)
    self.screenMoveDistanceX = 0
    self.floor = 100
    self.playersNum = 0

    self.playerLeader = nil
    self.tableMembers = {}
    self.tableAnimals = {}
    self.tablePlayers = {}
    self.botState = {}
    self.botChatTimer = 2.0

    self.orderCnt = 1
end

function StageSceneCity:addChildEx( node, order )
    self.nodeRoot:addChild( node, order or 0 )
    return node
end

function StageSceneCity:Init( ... )  
    self:Move(-100, 0)
    gmsound.playbgmByID ( 100001 )
end

function StageSceneCity:initCityBots()
    local maxW = (self.mapWidth or 2900) - 100
    local minY = self.mapMinCritY or 110
    local maxY = self.mapMaxCritY or 260
    if maxY < minY + 30 then
        maxY = minY + 120
    end

    for idx, cfg in ipairs(CITY_BOT_ROSTER) do
        local ok, err = pcall(function()
            local bot = StageScenePersonTarget.new(self.nodeRole, LeaugeRenderLayerOrder.Role_Order)
            bot:setPlayerState(EnumPlayerState.PLAYER_STATE_OTHER)
            bot.getNameColor = function()
                return cc.c3b(235, 248, 255)
            end
            bot.getTargetPos = function(this)
                return this.targetPos.x, this.targetPos.y
            end
            local info = {
                id = cfg.id,
                name = cfg.name,
                level = cfg.lv,
                picId = cfg.picId,
                fashionId = 0,
                titleId = cfg.titleId,
                haloId = cfg.haloId,
                vipLevel = 5,
            }
            local sx = math.min(maxW, math.max(90, cfg.x))
            local sy = math.min(maxY, math.max(minY, cfg.y))
            local dir = (idx % 2 == 0) and TableEnumDir.Dir_Left or TableEnumDir.Dir_Right
            bot:setPlayerInfo(info)
            bot:commonCreate(self.floor, sx, sy, dir, sx, sy)
            -- 给非主角人机使用柔和淡青/白色区分主角
            if bot.ttfName ~= nil then
                bot.ttfName:setColor(cc.c3b(235, 248, 255))
            end
            if bot.designation ~= nil then
                bot.designation:setScale(0.78)
            end

            self.tableMembers[cfg.id] = bot
            table.insert(self.tablePlayers, bot)
            self.botState[cfg.id] = {
                wait = 0.6 + (idx % 5) * 0.9,
                minX = math.min(maxW - 120, math.max(80, cfg.minX)),
                maxX = math.min(maxW, cfg.maxX),
                minY = minY,
                maxY = maxY,
            }
            self.orderCnt = self.orderCnt + 1
        end)
        if not ok then
            cclog("[XCDS_BOT] init bot " .. tostring(cfg.name) .. " failed: " .. tostring(err))
        end
    end
end

function StageSceneCity:updateCityBots(tick)
    if self.tableMembers == nil then return end
    local camX = self.screenMoveDistanceX or 0
    for id, bot in pairs(self.tableMembers) do
        bot:Update(tick)
        local st = self.botState and self.botState[id]
        if st ~= nil and bot:isRunTarget() == false then
            st.wait = st.wait - tick
            if st.wait <= 0 then
                st.wait = getRandom2(22, 65) / 10.0
                -- 选一个大厅地板世界坐标，再转成当前屏幕相对坐标
                local worldX = getRandom2(math.floor(st.minX), math.floor(st.maxX))
                local targetY = getRandom2(math.floor(st.minY), math.floor(st.maxY))
                local screenX = worldX - camX
                if math.abs(screenX - bot.x) > 35 or math.abs(targetY - bot.y) > 20 then
                    bot:startTarget(screenX, targetY)
                end
            end
        end
    end
end

function StageSceneCity:sortCityPlayersOrder()
    if self.tablePlayers == nil then return end
    for _, p in ipairs(self.tablePlayers) do
        if p ~= nil and p.nodeRoot ~= nil and p.y ~= nil then
            p.nodeRoot:setLocalZOrder(math.floor(3000 - p.y))
        end
    end
end

function StageSceneCity:updateMapBots(moveX, base_y)
    if self.tableMembers == nil then return end
    for _, bot in pairs(self.tableMembers) do
        local x, y = bot:getPos()
        bot:setPos(x - moveX, y - base_y)
        if bot.targetPos ~= nil then
            bot.targetPos.x = bot.targetPos.x - moveX
            bot.targetPos.y = bot.targetPos.y - base_y
        end
    end
end

function StageSceneCity:Update(tick)
    if self.playerLeader ~= nil then
        self.playerLeader:Update(tick)
    end
    self:updateCityBots(tick)
    self:sortCityPlayersOrder()
    StageSceneSlide.Update(self, tick)
    self:updateBuildingTag(tick)
    self:updateBuilding(tick)

    local mm = GetUIByName(StringConfig_Common.mainCityUIName)
    if mm ~= nil then
        mm:OnTimer()
        --教学
        self:procTeach(tick,Gmgr.nCurNodeID)
        self:proOperateTeach(tick)
    end
    -- 各种提示
    TipsMgr:CheckTips()
end

function StageSceneCity:OnTouchDown(touchs, event)
    if self:OnBuildingTouchDown(touchs, event) == true then
    end
    if self.playerLeader ~= nil then
        if self.playerLeader:isRunTarget() == false and self:OnLeagueBuildingTouchDown(touchs, event) == true then
            return true
        end
        self.playerLeader:OnTouchDown(touchs, event)
    end
end

function StageSceneCity:OnTouchMove(touchs, event)
    if self:OnBuildingTouchMove(touchs, event) == true then
        self.bPress = false
        self.touchId = -1
        return true
    end 
    if self.playerLeader ~= nil then
        if self.playerLeader:isRunTarget() == false and self:OnLeagueBuildingTouchMove(touchs, event) == true then
            return true
        end 
        self.playerLeader:OnTouchMove(touchs, event)
    end
end

function StageSceneCity:OnTouchUp(touchs, event)
   if self:OnBuildingTouchUp(touchs, event) == true then
        self.bPress = false
        self.touchId = -1
        return true
    end 
    if self.playerLeader ~= nil then
        if self.playerLeader:isRunTarget() == false and self:OnLeagueBuildingTouchUp(touchs, event) == true then
            return true
        end 
        self.playerLeader:OnTouchUp(touchs, event)
    end
end

function StageSceneCity:initLeader(args)
    local order = LeaugeRenderLayerOrder.Role_Order + self.orderCnt  
    local leader = StageSceneLeader.new(self.nodeRole, LeaugeRenderLayerOrder.Role_Order)    
    local x = 200
    local y = 200  
    leader:setPlayerInfo( Player.baseInfo )
    leader:commonCreate( self.floor, x, y, TableEnumDir.Dir_Right,x, y )    
    self.playerLeader = leader    

    table.insert(self.tablePlayers, self.playerLeader)
    self.orderCnt = self.orderCnt + 1
end

function StageSceneCity:changeLeaderBody(mapRoleId)
    self.playerLeader:resetBody(mapRoleId)
end

function StageSceneCity:adjustFirstPos(args)
end

function StageSceneCity:addAnimal( animalInfo, x, y )
    local function _menuBack( safeInfo )
        self:PushAnimalUi( safeInfo )
    end

    local order = LeaugeRenderLayerOrder.Role_Order + self.orderCnt
    local animal = StageScenePlayerAnimal.new(self.nodeRole, LeaugeRenderLayerOrder.Role_Order)
    local _x = self:getRandX()
    if x ~= nil then
        _x = x
    end
    local _y = self:getRandY()
    if y ~= nil then
        _y = y
    end

    animal:createAnimal(animalInfo, self.floor, _x, _y, TableEnumDir.Dir_Right, _x) 
    animal:setMenuCB(_menuBack)
    animal:addCheckButton(self.nodeCheckButton)

    local id = animalInfo.animalId
    self.tableAnimals[id] = animal
    table.insert(self.tablePlayers, animal)
    self.orderCnt = self.orderCnt + 1
end

function StageSceneCity:UpdateMap(base_x, base_y)
    local maxMove = self.mapWidth - Device.screenWidth
    local minMove = 0
    local moveX = 0
    if self.screenMoveDistanceX + base_x > maxMove then
        moveX = maxMove - self.screenMoveDistanceX
    elseif self.screenMoveDistanceX + base_x < minMove then
        moveX = minMove - self.screenMoveDistanceX
    else
        moveX = base_x
    end

    moveX = math.floor(moveX*100)/100

    self.screenMoveDistanceX = self.screenMoveDistanceX + moveX
    StageScene.UpdateMap(self, moveX, base_y)
    self:updateMapBots(moveX, base_y)
end

function StageSceneCity:getRandX(args)
    return getRandom2(40, self.mapWidth - 80)
end 

function StageSceneCity:getRandY(args)  
    return getRandom2(self.mapMinCritY, self.mapMaxCritY) 
end

function StageSceneCity:getLeader()
    return self.playerLeader
end 
