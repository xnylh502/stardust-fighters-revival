local _UPDATE_TIME = 1.9

local _SUFFIX = {"Random",  "Xuyuan", "Race", "Vip", "LowVip", "Novice","VipPush", "Jewel", "Biography", "First", "Novice1", "Novice2", "Novice3", "Novice4", "WeekMission","StoryInstance"}  --, , "ZorkBoss" "Match" "Home","Novice

local _SPACE = {"Match",  "ZorkBoss", "ActivityBoss","RedBag"}

function HXH_MainCity:Ctor( node )
    -- body
    cclog("HXH_MainCity constructor called")
    self.tagMainMenu = "MainMenu" --标记为主菜单UI
    self.scene = StageSceneManager:GetCurScene()
    self.scene.mm = self
end

function HXH_MainCity:OnCover()

    sceneGame.layerBG:setVisible(true)
    sceneGame.layerStage:setVisible(false)
    self.rootNode:setVisible(false)
end

function HXH_MainCity:OnDisCover()
    -- 针对副本界面特殊处理
    local node_stack = GetNodeStack()
    local size_stack = #node_stack
    if size_stack > 2
    then
        return
    end

    self.rootNode:setVisible(true)
    sceneGame.layerStage:setVisible(true)
    sceneGame.layerBG:setVisible(false)
end

function HXH_MainCity:Init()

    self.NodeFirstNoPay = cc.Node:create()
    self.NodeFirstPay = cc.Node:create()
    self.NodeFirst:addChild(self.NodeFirstNoPay)
    self.NodeFirst:addChild(self.NodeFirstPay)
    -- var
    self._exp_size      = self.SpriteExpBur:getContentSize()
    self._gift_list = {}
    self._teach_star = false
     
    --TipMgr:ShowResourcesInfo( self.NodeCurrency, self, {3,2,1})

    -- init pos
    self._PosLayerBtnMid = self:getSuffixs()
    self._PosLayerBtnLeft = self:getSpace()

    self._ReCheckRaceTips = false
     -- 活动Boss
    self.BossTips = 1
    -- zork boss
    self.LayerZorkBoss:setVisible(false)

    -- 是否有完成可领取的任务
    self.bMissionCanGet = false
    -- 小任务界面是否展开
    self.missionMiniOpen = true

    -- activity boss
    self.LayerActivityBoss:setVisible(false)

    self:SetInfoUpdate()
    self:SetInfoRefresh()
    self:SetInfoResource()
    self:LoadChatCache()
    self:LoadListChat()
    self:LoadListMission()
    self:SetTimmer(self.SetInfoUpdate, _UPDATE_TIME)
    self:SetTimmer(self.SetInfoRefresh)
    -- gift push
    self.in_city_teach = false

    ExecutePro:RegNoticeListener(self,self.SetInfoRefresh, RoleInfoNotice)
    ExecutePro:RegNoticeListener(self,  self.ChatMessageNotice_Visit,ChatMessageNotice)
    ExecutePro:RegNoticeListener(self,  self.SendChat_Visit,         SendChatRespBody)
   

    --self:AddChatMini()


    set.HideForReview(self["ButtonGift"])
    set.HideForReview(self["ButtonDaily"])
    set.HideForReview(self["ButtonLisence"])
    set.HideForReview(self["ButtonPet"])
    set.HideForReview(self["ButtonCard"])
    --set.HideForReview(self["ButtonHeroPokedex"])
    set.HideForReview(self["BoardTitle"])

    set.HideForReview(self["SpriteGift"])
    set.HideForReview(self["SpriteTask"])
    set.HideForReview(self["SpriteLisence"])
    set.HideForReview(self["SpritePet"])
    set.HideForReview(self["SpriteCard"]) 
    --set.HideForReview(self["SpriteHeroPokedex"]) 
    set.HideForReview(self["SpriteTitle"])

    set.HideForReview(self["ButtonMain"])
    set.HideForReview(self["ButtonHelp"])

    set.HideForReview(self["ButtonFriend"])
    set.HideForReview(self["SpriteFriend"])
    set.HideForReview(self["SpriteTip29"])

    set.HideForReview(self["ButtonHome"])

    set.HideForReview(self["ButtonNovice"])
    set.HideForReview(self["SpriteNovice"])
    set.HideForReview(self["ButtonTaskClose"])


    if Player.vipInfo.licenceLevel==0 then 
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
        self.BoardTitle:setTexture(UIConfig_Task.board[2])
    elseif Player.vipInfo.licenceLevel > common.licence_max_level then
        self.BoardTitle:setTexture(UIConfig_Task.board[3])
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
    else
        self.BoardTitle:setTexture(UIConfig_Task.board[1])
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
    end
       
    -- battle node
    if self.NodeBattle ~= nil then
        --self.NodeBattle:addChild(resdb.UI(800600)) 
    end  

    -- 福利
    --self.NodeBoon:addChild(resdb.UI(801100)) 

    -- 新手狂欢
    --self.NodeNovice:addChild(resdb.UI(801102)) 

    -- 娃娃机
    --self.NodeRandom:addChild(resdb.UI(801101)) 

    -- 许愿屋
    --self.NodeXuyuan:addChild(resdb.UI(803500)) 

    -- 主线任务 
    self.NodeSwitch:addChild(resdb.UI(801600)) 

    --Boss
    self:SetBossTip()

    -- 首冲
    local info = Player.progressMap[EProcessType.PROCESS_TYPE_FIRST_REWARD]
    self.NodeFirstNoPay:addChild(resdb.UI(801103)) 
    self.NodeFirstPay:addChild(resdb.UI(801104)) 
    self.NodeFirstNoPay:setVisible(info.info == 0)
    self.NodeFirstPay:setVisible(info.info == 1)
    set.HideForReview(self["LayerFirst"])

    self._talker = createTalker(self, self.NodeOpen, self.LabelMission,true)
--    -- 主线任务完成气泡动作
    local _offset1 = cc.p(0, 3)
    local _offset2 = cc.p(0, -3)
    local _delay = 0.5
    local mainMissionAction = cc.Sequence:create(
                        cc.MoveBy:create(_delay, _offset1),
                        cc.MoveBy:create(_delay, _offset2),
                        cc.MoveBy:create(_delay, _offset2),
                        cc.MoveBy:create(_delay, _offset1))
    self.NodeDone:runAction(cc.RepeatForever:create(mainMissionAction))

    local SearchAni = cc.Sequence:create(
                        cc.MoveBy:create(_delay, _offset1),
                        cc.MoveBy:create(_delay, _offset2),
                        cc.MoveBy:create(_delay, _offset2),
                        cc.MoveBy:create(_delay, _offset1))

    self.SpriteEndPop:runAction(cc.RepeatForever:create(SearchAni))


    self:SetTimmer(self.update, 0.99)
    self:CheckSpringBattle()
    if Device.isDebug then 
        self.LabelTime:setVisible(true)
        self:SetServerTime()
        self:SetTimmer(self.SetServerTime)
    else
        self.LabelTime:setVisible(false)
    end

    self:InitRadarEntryButton()
end

function HXH_MainCity:InitRadarEntryButton()
    if self._radarEntryNode and not tolua.isnull(self._radarEntryNode) then
        return
    end
    local winSize = cc.Director:getInstance():getWinSize()
    local holder = cc.Node:create()
    local scale = Device.scaleFactor or 1.0
    holder:setScale(scale)
    -- Top-center open HUD slot between Help (?) button and Gold counter: zero overlap!
    holder:setPosition(cc.p(winSize.width * 0.435, winSize.height - 52 * scale))
    self.rootNode:addChild(holder, 120)
    self._radarEntryNode = holder

    -- Clean minimalist AI-generated frosted-glass radar HUD button (use Sprite + scale so Scale9 never clips the inner radar!)
    local iconSp = cc.Sprite:create("ccbResources/custom_radar/radar_btn.png")
    if iconSp then
        local sz = iconSp:getContentSize()
        if sz.width > 1 then
            iconSp:setScale(68 / sz.width)
        end
        iconSp:setPosition(cc.p(0, 0))
        holder:addChild(iconSp, 1)
    end

    local btn = cc.ControlButton:create()
    btn:setPreferredSize(cc.size(72, 72))
    btn:setPosition(cc.p(0, 0))
    btn:setZoomOnTouchDown(false)
    btn:registerControlEventHandler(function()
        if iconSp then
            iconSp:runAction(cc.Sequence:create(cc.ScaleTo:create(0.06, 0.44), cc.ScaleTo:create(0.08, 68 / 144)))
        end
        local ok, mod = pcall(require, "scripts/ui/Radar_Dashboard")
        if ok and mod and mod.Open then
            mod.Open()
        end
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    holder:addChild(btn, 2)

    local fontName = (StringConfig_Common and StringConfig_Common.defaultFontName) or "ssof.ttf"
    local lbl = cc.Label:createWithTTF("数据雷达图", fontName, 15)
    lbl:setColor(cc.c3b(255, 240, 170))
    lbl:enableOutline(cc.c4b(8, 10, 22, 240), 2)
    lbl:setPosition(cc.p(0, -41))
    holder:addChild(lbl, 3)
end

function HXH_MainCity:SetServerTime( ... )
    local _time = Player.curServerTime
    _time = _time -1
    local timedate = os.date("*t", _time+8*3600)
    local month = timedate.month
    local day = timedate.day
    local hour = timedate.hour
    local min = timedate.min
    self.LabelTime:setString("Server Time(UTC+8): \n"..os.date("!%Y-%m-%d, %H:%M", _time+8*3600))
    self.LabelTime:setColor(cc.c3b(255,0,0))
end

function HXH_MainCity:CheckSpringBattle()

    local bInBattle = Device:GetSaveBoolInfo(Player.baseInfo.id .. "" .. StringConfig_Save.bInSpringBattle, false)
    local function cb1()
        Device:SetSaveBoolInfo(Player.baseInfo.id .. "" .. StringConfig_Save.bInSpringBattle, false)
    end
    if bInBattle then
        TipMgr:ShowConfirm(TextsConfig_SpringBattle.bInBattleQuick, self, cb1)
    end
end

function HXH_MainCity:SceneLoadComplete()

    if not Device.isReviewSwitch then
        self:SetTimmer(self.SetInfoUpdateGift, 0.8)
    end
end

function HXH_MainCity:update(dt)
--    if self.LayerMatch:isVisible() then
--        self.LabelTimeMatch:setString(UnionBattleDB.MainCityTimeShow())
--    end
end

function HXH_MainCity:getSuffixs()
    local suffixs = _SUFFIX
    local a = self.LayerStoryInstance
    local posTbl  = {}
    for i = 1, #suffixs do
        local suffix = suffixs[i]
        local transOut = self["Layer"..suffix]:convertToWorldSpace(cc.p(0, 0))
        local item = {
            x   = transOut.x,
            y   = transOut.y,
            key = suffix,
        }
        table.insert(posTbl, item)
    end
    table.sort(posTbl, function (a,b) 
        if a.y == b.y then
            return a.x > b.x
        else
            return a.y > b.y 
        end
    end)

    local ret = {}
    for i = 1, #posTbl do
        local suffix = posTbl[i].key
        local transOut = self["Layer"..suffix]:convertToWorldSpace(cc.p(0, 0))
        local transIn  = self.NodeTop:convertToNodeSpace(transOut)
        table.insert(ret, transIn)
    end

    return ret
end

function HXH_MainCity:SetBtnMid()

    local visibleTbl = {}
    for i = 1, #_SUFFIX do
        if self["Layer".._SUFFIX[i]]:isVisible() then
            table.insert(visibleTbl, self["Layer".._SUFFIX[i]])
        end
    end
    for i = 1, #visibleTbl do
        visibleTbl[i]:setPosition(self._PosLayerBtnMid[i])
    end
end


function HXH_MainCity:getSpace()
    local space = _SPACE
    local posTbl  = {}
    for i = 1, #space do
        local speaceNum = space[i]
        local transOut = self["Layer"..speaceNum]:convertToWorldSpace(cc.p(0, 0))
        local item = {
            x   = transOut.x,
            y   = transOut.y,
            key = speaceNum,
        }
        table.insert(posTbl, item)
    end
    table.sort(posTbl, function (a,b) 
        if a.x == b.x then
            return a.y > b.y
        else
            return a.x > b.x 
        end
    end)


    return posTbl
end

function HXH_MainCity:SetBtnLeft()

    local visibleTbl = {}
    for i = 1, #_SPACE do
        if self["Layer".._SPACE[i]]:isVisible() then
            table.insert(visibleTbl, self["Layer".._SPACE[i]])
        end
    end
    for i = 1, #visibleTbl do
        visibleTbl[i]:setPosition(self._PosLayerBtnLeft[i])
    end
end


function HXH_MainCity:SetInfoUpdate()
    self:SetInfoUser()
    self:SetInfoTips()
    self:CheckZorkBoss()
    self:CheckActivityBoss()
    self:SetButtonMatch()
    if not Device.isReviewSwitch then
        self:SetInfoGiftList()
    else    
        self.SpriteBoardGift:setVisible(false)
    end
    self:SetInfoActivity()

    -- reset pos
    self:SetBtnMid()
    self:SetBtnLeft()
    -- reset pos

    -- 念兽，卡片开启
    self:SetInfoButton()
    self:SetInfoResource()
    self:SetTips()
    -- 任务
    self:SetMiniMission()
end

function HXH_MainCity:SetInfoResource()
    local str = itemdb.Str_Resoure(Enum.ResourcesUse[1])
    self.LabelGoldNum:setString(str)

    local str = itemdb.Str_Resoure(Enum.ResourcesUse[2])

    self.LabelGestoneNum:setString(str)

    local str = itemdb.Str_Resoure(Enum.ResourcesUse[3])
    str = string.format("%s/%d", str, vipdb.LowItem().power_add + lvdb.Item().role_power)
    self.LabelStrengthNum:setString(str)

    self.ButtonAddGestone:setVisible(false)
end

function HXH_MainCity:SetInfoButton()
    -- 念兽
   
    if self.NodePet ~= nil then
        local open = lvdb.FunOpenTo(lvdb.FUNC.ADVISER, false) or adviserdb.Open()
        self.NodePet:setVisible(false)
    end
    -- 卡片
    if self.NodeCard ~= nil then
        local open = lvdb.FunOpenTo(lvdb.FUNC.POTATO, false)
        self.NodeCard:setVisible(open)
    end
end

function HXH_MainCity:SetInfoActivity()
    -- seven
    local bSeven = (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0) and (not Device.isReviewSwitch)
    -- 至尊礼包
    self.LayerNovice:setVisible(false)--#Player.payInfo.lowVipWeal<#CSV:GetTable(StringConfig_Table.LowVipWeal)+1
    self.LayerLowVip:setVisible(false)
    -- 娃娃机
    self.LayerRandom:setVisible(false)--(Player.progressMap[EProcessType.PROCESS_TYPE_INTEGRAL_EGG].info ~= 0) and (not Device.isReviewSwitch)

    -- 许愿屋
    self.LayerXuyuan:setVisible(false)
--    self.LayerXuyuan:setVisible((Player.progressMap[EProcessType.PROCESS_TYPE_XUYUAN].info ~= 0) and
--     (not Device.isReviewSwitch) and 
--     (Player.progressMap[EProcessType.PROCESS_TYPE_XUYUAN].leftTime ~= 0) and
--     (lvdb.FunOpenTo(lvdb.FUNC.EQUIP, false)))

    -- 活动

    set.HideForReview(self["NodeActivity"])
    -- 精彩活动
    -- 保留签到

    -- 玩家社区
    --set.HideForReview(self["LayerHome"])

    -- 与时间赛跑
    local openIndex = racedb.GetActivityIndex()
    self.LayerRace:setVisible(false)--openIndex ~= nil and not Device.isReviewSwitch
    -- 时间赛跑重新刷新tips
    if (openIndex ~= nil) and (self.SpriteTip54:isVisible() == false) and (not self._ReCheckRaceTips) then
        self._ReCheckRaceTips = true
        Tips.SetTipsOfId(Tips.TAG.RACE,  Tips.TAG.RACEDAY)
    end

    -- 积分商城
    local jewelOpenIndex = jeweldb.GetActivityIndex()
    self.LayerJewel:setVisible(false)--jewelOpenIndex ~= nil and not Device.isReviewSwitch

    --大V系統
    self.LayerVip:setVisible(Player.payInfo.chargeToken>=vipdb.WealItem(0).charge)
    set.HideForReview(self["LayerVip"])

    --专属客服
    local bVipPushName = Player.customerInfo.customerName ~= "" and not (Player.payInfo.chargeToken>=vipdb.WealItem(0).charge)
    local bVipPushWeb = Player.customerInfo.customerName == "" and Player.customerInfo.customerWeb ~= "" and not (Player.payInfo.chargeToken>=vipdb.WealItem(0).charge)
    self.LayerVipPush:setVisible(false)--bVipPushName or bVipPushWeb
    set.HideForReview(self["LayerVipPush"])

    --首冲
    local bFirst = #Player.payInfo.newFirstChargeReward ~= otherdb.firstChargeNum()
    local noCharge = Player.mixUnitInfo.old_chargeToken == 0
    local info = Player.progressMap[EProcessType.PROCESS_TYPE_FIRST_REWARD]
    local haveTime = info.info == 0 or info.leftTime > 0
    self.LayerFirst:setVisible(bFirst and noCharge and haveTime)
    local show = false
    if Device.isDebug then
        show = info.leftTime <= 3600*24*5 and info.leftTime > 0
    else
        show = info.leftTime <= 3600*24 and info.leftTime > 0
    end
    self.NodeTimeFirst:setVisible(show)
    if  noCharge and info.leftTime > 0 and self._firstTime == nil then
        self:SetFirstTimmer()
    end
    self.NodeFirstNoPay:setVisible(info.info == 0)
    self.NodeFirstPay:setVisible(info.info == 1)

    --猎人传记
    local bSeven = Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0
    local _data = gnrdb.Activity_Hero()
    local count = table.count(_data, function(k, v)
        return  table.findk(Player.generalHistoryIds, _data[k].general_id) ~= -1 and 1 or 0
    end)
    local bTipsUp = count ~= #Player.mixUnitInfo.spgeneralReward
    -- set.AddNodeAni(self.NodeOpenUp, _ANI_UP, bTipsUp and bSeven)
    self.LayerBiography:setVisible(bSeven)
    if bSeven and self._biographyTime == nil then
        self:SetBiographyTimmer()
    end
    set.HideForReview(self["LayerBiography"])
    
    set.HideForReview(self["LayerFirst"])

    --至尊vip
   -- self.LayerLowVip:setVisible(false)
    set.HideForReview(self["LayerLowVip"])


    -- seven
    local bReward = table.findk( Player.missionInfo.finishIds, Enum.TableNoviceMissionType[Enum.TableEnumNoviceIndex.NOVICE_ONE] ) ~= -1
    local bNovice = ((Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0)
    or (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_ONE].leftTime > 0)) and (not Device.isReviewSwitch) and (not bReward)
    self.LayerNovice1:setVisible(false)--bNovice

    -- 任务系列功能红点，在主城界面实时刷新
    Tips.SetTipsOfId(Tips.TAG.NOVICE,1)  
--    Tips.SetTipsOfId(Tips.TAG.NOVICE1,1)  
--    Tips.SetTipsOfId(Tips.TAG.NOVICE2,1) 
--    Tips.SetTipsOfId(Tips.TAG.NOVICEMAQI,1) 
--    Tips.SetTipsOfId(Tips.TAG.NOVICEKUBI,1)
    -- seven2
--    local bRewards = table.findk( Player.missionInfo.finishIds, Enum.TableNoviceMissionType[Enum.TableEnumNoviceIndex.NOVICE_TWO] ) ~= -1
--    local bNovice1 = (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_TWO].leftTime > 0) and (not Device.isReviewSwitch) and (not bRewards)
    self.LayerNovice2:setVisible(false)--bNovice1

    -- seven(玛琪)  玩家达到 32 级 且完成高手进阶 或者 玩家达到32级 或者高手进阶活动结束
--    local bRewardMAQI  = table.findk( Player.missionInfo.finishIds, Enum.TableNoviceMissionType[Enum.TableEnumNoviceIndex.NOVICE_MAQI] ) ~= -1
--    local bNovice2 = (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_MAQI].leftTime > 0) and (not Device.isReviewSwitch) and (not bRewardMAQI)
    self.LayerNovice3:setVisible(false)--bNovice2

    --seven(库哔)  玩家达到 42 级 且完成(玛琪)高手进阶 或者 玩家达到42级 或者(玛琪)高手进阶活动结束
--    local bRewardKUBI  = table.findk( Player.missionInfo.finishIds, Enum.TableNoviceMissionType[Enum.TableEnumNoviceIndex.NOVICE_KUBI] ) ~= -1
--    local bNovice3 = (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_KUBI].leftTime > 0) and (not Device.isReviewSwitch) and (not bRewardKUBI)
    self.LayerNovice4:setVisible(false)--bNovice3

    --Tips.SetTipsOfId(Tips.TAG.WEEKMISSION,1)
    self.LayerWeekMission:setVisible(false)
--    if Player.missionInfo.weekIndex ~= 0 and lvdb.FunOpenTo(lvdb.FUNC.MISSIONWEEK,false) and Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_WEEK].leftTime == 0 then
--        local leftTime = Player.missionInfo.weekStart + missiondb.itemMissionWeek( Player.missionInfo.weekIndex ).duration * 3600 * 24 - Player.curServerTime
--        local weekType = missiondb.itemMissionWeek( Player.missionInfo.weekIndex ).week_mission_type
--        if leftTime > 0 then
--            self.LayerWeekMission:setVisible(false)--true
--            local btnPath = UIConfig_Activity.WeekMainButton[weekType]
--            set.ButtonBackground(self.ButtonWeekMission,btnPath[1], btnPath[2], btnPath[3])
--            self.TTFButtonWeekMission:setString(TextsConfig_MainCity.WeekMain[weekType])
--        end
--    end
    local status = otherdb.checkOpenTransformAndActivityStatus()
--    if status == 1 or status == 2 then
--        self.LayerStoryInstance:setVisible(lvdb.FunOpenTo(lvdb.FUNC.TRANSFORM))
--    else
--        self.LayerStoryInstance:setVisible(false)
--    end
    self.LayerStoryInstance:setVisible(false)
--    self.LayerStoryInstance:setVisible(next(otherdb.getActivityBattle()) ~= nil)

   -- 通行证
    self.NodeBattlePass:setVisible(false)
    self.SpriteTip68:setVisible(false)
    --self.NodeBattlePass:setVisible(Player.baseInfo.level>= 2)
    --抢红包
   
end

function HXH_MainCity:SetInfoRefresh()
    local activityInfo = table.findr(Player.activities, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_RED_PACKET
    end)
    Tips.tips_ActivityBoss_set(1)
    self.LayerRedBag:setVisible(Player.baseInfo.level>= 20 and Player.progressMap[EProcessType.PROCESS_TYPE_ACTIVITY_REDPACKET].info ~= 0 and activityInfo~= nil and Player.curServerTime < activityInfo.closeTime )
end

function HXH_MainCity:ChatMessageNotice_Visit(msg, result)
    if Player.bAddChats == true then
        self:LoadListChat()
    end
    self:SetTips()
    for i = 1, #msg.chatinfos do
        local chatInfo = msg.chatinfos[i]
        if chatInfo.type == EChatType.CHAT_CHANNEL_TYPE_ANNOUNCEMENT then
            local content = langdb.ChatContent(chatInfo)
            content = decodeJson(content)
            AnnouceMgr:AddAnnouce(content)
        end
    end
end

function HXH_MainCity:SendChat_Visit(msg, result)
    self:LoadListChat()
    self:SetTips()
end
function HXH_MainCity:ButtonChat_CallBack()
    self:PushUi("Chat_Main", self.ButtonChat)
end
function HXH_MainCity:LoadChatCache()
    self.ListSpeak:setDragValid(false)
    self.ListSpeak:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ListSpeak:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.chatCache = {}
    for i = 1, 5 do
        local text = self["TextChatMini"..i]
        text:setVisible(false)
        nodeRemoveTo(text, self.ListSpeak)

        table.insert(self.chatCache, text)
    end
end
function HXH_MainCity:LoadListChat()
    if table.getn(Player.chatInfosMini) == 0 then
        cclog("table.getn(Player.chatInfosMini) == 0")
    end
    -- add real
    for i = 1, 5 do
        local text = self.chatCache[i]

        if Player.chatInfosMini[i] ~= nil then
            text:setVisible(true)
            local str,color = self:GetChatContent(i)
            if color ~= nil then
                text:setColor(color)
            end
            text:setString(str)
        else
            text:setVisible(false)
        end
    end
    -- height correct
    local h_total      = 0
    for i = 1, 5 do
        if Player.chatInfosMini[i] ~= nil then
            local text = self.chatCache[i]
            local size = text:getContentSize()
            h_total    = h_total + size.height
        end
    end
    local size_total   = self.ListSpeak:getContentSize()
    local posY = size_total.height + 20
    for i = 1, 5 do
        local text = self.chatCache[i]
        if Player.chatInfosMini[i] ~= nil then
            posY = posY - self.chatCache[i]:getContentSize().height - 1
            local deY = self:GetChatItemY(i, h_total - size_total.height)
            text:setPositionY(deY)--self:GetChatItemY(i, h_total - size_total.height)
        end
    end
end

-- 任务小界面移动
function HXH_MainCity:CloseOrOpenMiniMissionList()
    -- node动作
    local toNode = self.missionMiniOpen and self.NodeMissionOpen or self.NodeMissionClose
    local fromNode = self.missionMiniOpen and self.NodeMissionClose or self.NodeMissionOpen
    local action = cc.Sequence:create(
        cc.EaseBackOut:create(cc.MoveTo:create(0.25, cc.p(toNode:getPosition())))
    )
    self.NodeMIniMission:setPosition(cc.p(fromNode:getPosition()))
    self.NodeMIniMission:runAction(action)
    self:SetMiniMission()
end

-- 小箭头关闭
function HXH_MainCity:ButtonTaskClose_CallBack(...)
    self.missionMiniOpen = false
    self:CloseOrOpenMiniMissionList()
end

-- 小箭头打开
function HXH_MainCity:ButtonTaskOpen_CallBack(...)
    self.missionMiniOpen = true
    self:CloseOrOpenMiniMissionList()
end


-- 加载任务小界面
function HXH_MainCity:LoadListMission()
    self.bMissionCanGet = false
    -- 主线任务、日常任务、成就任务
    local _list = {}
    -- 获取主线任务
    table.insert(_list,missiondb.listForTask())
    local _,_,bfinish = missiondb.itemComplete(missiondb.listForTask())
    if bfinish then self.bMissionCanGet = true end
    -- 处理日常与成就任务，只在完成可领取时加入
    for k,v in pairs(missiondb.listForLive()) do
        local satate = missiondb.itemComplete(v)
        if satate == EnumDailyLive.finished then
            self.bMissionCanGet = true
            table.insert(_list,v)
            break
        end
    end
    for k,v in pairs(Player.missionTypeMap[MissionType.MISSION_TYPE_ACHIEVE]) do
        local _,_,_,bFinish,_,bCanGet = missiondb.itemComplete(v)
        if not bFinish and bCanGet then
            table.insert(_list,v)
            self.bMissionCanGet = bCanGet
            break
        end
    end
    self.ListMission:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ListMission:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ListMission:setCellContentSize(cc.size(70, 85))
    -- 添加到ListMission内
    self.ListMission:addList("HXH_MainCityTaskItem", #_list, function(id)
        return _list[id], id, self
    end)
end

function HXH_MainCity:SetTips( )
    self.SpriteIconChatRed:setVisible(Tips.GetTipsOfId(Tips.TAG.CHAT))
end

function HXH_MainCity:SetMiniMission()
    -- 主城界面小任务
    self.NodeTaskFinish:setVisible(self.bMissionCanGet and (not self.missionMiniOpen))
    self.ButtonTaskOpen:setVisible(not self.missionMiniOpen)
    self.TTFButtonTaskOpen:setVisible(not self.missionMiniOpen)
end

function HXH_MainCity:GetChatContent(index)
    
    local curMsgInfo = Player.chatInfosMini[index]
    local content = langdb.GetChatInfo(curMsgInfo)
    local color = ConstantConfig_Chat.contentColor[curMsgInfo.type]

    if curMsgInfo.type == EChatType.CHAT_CHANNEL_TYPE_WORLD and curMsgInfo.show_type == ChatShowType.CHAT_SHOW_TYPE_RECRUIT then
        color = cc.c3b(79, 191, 89)
    end

    return content, color
end
function HXH_MainCity:GetChatItemY(index, first_dt)
    -- tableview的裁剪问题，不下移会导致文本被剪切
    local ret = self.ListSpeak:getContentSize().height
    if first_dt > 0 then
        ret = ret + first_dt
    end

    if index ~= 1 then
        for i = 1, index - 1 do
            local text = self.chatCache[i]
            local size = text:getContentSize()
            ret = ret  - size.height
        end
    end

    return ret
end

function HXH_MainCity:SetFirstTimmer()

    local call = function()
        if Player.progressMap[EProcessType.PROCESS_TYPE_FIRST_REWARD].leftTime <= 0 then
            self:EndTimmer(self._firstTime)
            return
        end
        self.LabelTimeFirst:setString(giftdb.upToTime3(Player.progressMap[EProcessType.PROCESS_TYPE_FIRST_REWARD].leftTime))
        if Device.isDebug then
            --cclog(formatMsTimeChs(Player.progressMap[EProcessType.PROCESS_TYPE_FIRST_REWARD].leftTime))
        end
    end
    call()
    self._firstTime = self:SetTimmer(call, 1)
end

function HXH_MainCity:SetBiographyTimmer()

    local call = function()
        local show = Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime <= 3600*24 
          and Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0
        self.NodeTimeBiography:setVisible(show)

        if Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime <= 0 then
            self:EndTimmer(self._biographyTime)
            return
        end
        self.LabelTimeBiography:setString(giftdb.upToTime3(Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime))
    end
    call()
    self._biographyTime = self:SetTimmer(call, 1)
end

function HXH_MainCity:CheckZorkBoss()
    if Device.isReviewSwitch then 
        -- 评审模式
        self.LayerZorkBoss:setVisible(false)
        return
    end

    local bossDied = false
    if Player.zorkBoss.bossInfo.hp_pre ~= nil then
        bossDied = Player.zorkBoss.bossInfo.hp_pre == 0
    end
    local progress = Player.progressMap[EProcessType.PROCESS_TYPE_LOCAL_BOSS]
    if progress ~= nil and Player.baseInfo.level >= lvdb.FunOpenLevel(lvdb.FUNC.BOSS).condition then
        local visible = self.LayerZorkBoss:isVisible()
        if progress.info > 0 then
            if not bossDied then
                if visible == false then
                    self.LayerZorkBoss:setVisible(true)
                end
            else
                if visible then
                    self.LayerZorkBoss:setVisible(false)
                end    
            end
            local str_time = set.TimeMinAndSec( progress.leftTime )
            local str_start = TextConfig_League.war_city_end_tip:format( str_time )
            self.LabelZorkTip:setColor(ConstantConfig_Common.Color.red)
            self.LabelZorkTip:setString(str_start)
        else
            if visible == true then
                self.LayerZorkBoss:setVisible(false)
            end
        end
    end
end
function HXH_MainCity:CheckActivityBoss()
    local IsStart,IsOver,startTime,overTime = darkdb.ActivityBossIsFive()
    local progress = Player.progressMap[EProcessType.PROCESS_TYPE_ACTIVITY_BOSS]
    local Open,time  = darkdb.ActivityBossOpenTime()
    if progress ~= nil and Player.baseInfo.level >= lvdb.FunOpenLevel(lvdb.FUNC.ACTIVITYBOSS).condition and darkdb.GetBossActivityOpen() then
        if (not Open and time <=  300)or Open or progress.info >0  or IsOver then
            self.LayerActivityBoss:setVisible(true) 
               self:SetBossTip()
        else
           self.LayerActivityBoss:setVisible(false)        
        end
    else
       self.LayerActivityBoss:setVisible(false)
   end
end

function HXH_MainCity:SetBossTip()
    local Open,time  = darkdb.ActivityBossOpenTime()
    local bossInfo = table.findr(Player.activities, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_BOSS_BATTLE
    end) 

    local bossId = 1
    local build =1
    if bossInfo~=  nil then 
        bossId = bossInfo.buffValue
        build = darkdb.nianInstance( bossId).build_id
        if Open then 
             self.NodeHongbao:removeAllChildren()
            if build ==1 then 
               self.NodeHongbao:addChild(resdb.UI(804300)) 
            else
               self.NodeHongbao:addChild(resdb.UI(804600)) 
            end
        else
            self.NodeHongbao:removeAllChildren()
            if build ==1 then 
                self.NodeHongbao:addChild(resdb.UI(804301)) 
            else
                self.NodeHongbao:addChild(resdb.UI(804600))
            end
        end
    end
end


function HXH_MainCity:SetInfoGiftList()
    
    local form5 = {}
    local secretMalls = otherdb.getSecretMallInfo()
    local gifts = giftdb.showInCity()
    local pushingGifts = giftdb.showInCityByPushing()
    local otherGifts = giftdb.showInCityOther()
    local auctionHouse = giftdb.showInCityAuction()
    --[[  屏蔽
--    if next(auctionHouse) ~= nil then
--        local curInfo = auctionHouse
--        curInfo.name = "auctionHouse"
--        table.insert(form5, curInfo)    
--    end

--    if next(secretMalls) ~= nil then
--        local curInfo = secretMalls
--        curInfo.name = "secretMall"
--        table.insert(form5, curInfo)    
--    end

--    -- pushing gift
--    for k,v in ipairs(pushingGifts) do
--        local curInfo = table.deepcopy(v)
--        curInfo.name = "pushingGift"
--        table.insert(form5, curInfo)
--    end]]
    -- pushing gift

    -- seven

    --local bSeven = (Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0) and (not Device.isReviewSwitch)
    local bSeven =false
    local curtime = math.floor((Player.curServerTime-Player.baseInfo.createTime)/86400)
    if curtime+1<=7  and (not Device.isReviewSwitch) then 
        bSeven=true
    else
        bSeven=false
    end


    if bSeven then
        local curInfo = {name = "seven"}
        table.insert(form5, curInfo)
    end  

    -- seven

    -- first
--    local first_tbl = CSV:GetTable(StringConfig_Table.firstcharge)
--    local bFirst = #Player.payInfo.firstChargeReward ~= #first_tbl
--    local bFirstLB = table.vIn(Player.payInfo.firstChargeReward, #first_tbl)
--    if bFirst and not bFirstLB then
--        table.insert(form5,"first")
--    end
    -- first

    -- self selection
--    local exist = giftdb.ExistSelfSelection()
--    if exist then
--        table.insert(form5, "self_selection")
--    end
    -- self selection
    --[[
    -- gifts
    for k,v in ipairs(gifts) do
        local curInfo = table.deepcopy(v)
        curInfo.name = "doubleGift"
        table.insert(form5, curInfo)
    end
    -- gifts

    -- other gifts
    for k,v in ipairs(otherGifts) do
        local curInfo = table.deepcopy(v)
        curInfo.name = "otherGift"
        table.insert(form5, curInfo)
    end
    -- gifts

    -- new gift
    local new_gift = giftdb.curNewGift()
    for k,v in ipairs(new_gift) do
        local curInfo = table.deepcopy(v)
        curInfo.name = "monthGift"
        table.insert(form5, curInfo)
    end
    -- new gift
    ]]--

    self.SpriteBoardGift:setVisible(#form5 > 0)
    if #self._gift_list == #form5 then
        for k,v in ipairs(self._gift_list) do
            if v._info.name == "doubleGift" and form5[k].name == "doubleGift" and (v._info.index ~= form5[k].index) then
                v:SetInfo(k, form5[k], self)
                v:Update()
            else
                v:Update()
            end
        end
        return 
    end

    self._gift_list = {}
    self.ListGift:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ListGift:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ListGift:setCellContentSize(cc.size(135, 120))

    self.ListGift:addList("HXH_MainCityGiftItem", #form5, function(id)
        return id, form5[id], self
    end,nil
--    function ( view )
--        local off = self.ListGift:getContentOffset()
--        self.ArrowLeft:setVisible(off.x<-20)
--        self.ArrowRight:setVisible(off.x>-listNum*130+size.width+20)
--    end
    )
    self._gift_list = self.ListGift:getList()
end

-- 现作为主城界面弹出
function HXH_MainCity:SetInfoUpdateGift()
    local ui = GetTopUI()  
    local activityInfo = table.findr(Player.activities, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_RED_PACKET
    end) 

    local function PushingGifts()
        -- 服务器推送礼包
        if TipMgr:PushingGift() then
        -- 神秘商店
        elseif giftdb.SecretMall() then 
        -- 首冲
        elseif giftdb.PushingFirst() then        
        -- 通用礼包
        elseif TipMgr:GiftBag() then       
        -- 月度礼包
        elseif TipMgr:NewGiftBag() then        
--        -- 自选礼包
--        elseif giftdb.PushingSelfSelection() then
        -- 昨日双色球推送
        elseif TipMgr:LastDoubleInfoPush() then 
        -- 检测vip系统
        elseif Player.VipLevel and Player.VipUIName~= "HXH_VipMain" then
            PushUI("HXH_VipMain", "commonEffect")
            Player.VipLevel = false 
        -- vip 客服咨询  
        elseif Player.customerInfo.customerName ~= "" and Device.customerName == "" and not (Player.payInfo.chargeToken>=vipdb.WealItem(0).charge) then
            Device:SetCustomerName(Player.customerInfo.customerName)
            Device.customerName = Player.customerInfo.customerName
            PushUI("HXH_VipPush"):AutoPush()
        elseif Player.customerInfo.customerName == "" and Player.customerInfo.customerWeb ~= "" and Device.customerWeb == "" and not (Player.payInfo.chargeToken>=vipdb.WealItem(0).charge) then
            Device:SetCustomerWeb(Player.customerInfo.customerWeb)
            Device.customerWeb = Player.customerInfo.customerWeb
            PushUI("HXH_VipPush"):AutoPush()
        elseif Player.baseInfo.level>= 20 and Player.progressMap[EProcessType.PROCESS_TYPE_ACTIVITY_REDPACKET].info == 1 and  activityInfo~= nil and 
        math.ceil((Player.curServerTime-activityInfo.openTime)/(24*3600))==1 and
        Tips.tips_ActivityBoss_get(1) then
            PushUI("HXH_RedBag"):AutoPush()
        end
    end
                              
    if Device.isPushGift and ui ~= nil and ui.ui_name == "HXH_MainCity" and not self.in_city_teach and not cnn:DisableGift() then
        if Device.isTeachOpen then
            if Teach:BeInTeaching() then
                self.in_city_teach = true
            else
                PushingGifts() 
            end 
        else
            PushingGifts()
        end     

    elseif ui ~= nil and ui.ui_name ~= "HXH_MainCity" then
        self.in_city_teach = false
    end  
end

function HXH_MainCity:SetInfoTips(args)
    -- main tip
    for id = Tips.TAG.MIN, Tips.TAG.MAX-1 do
        if self["SpriteTip"..id] ~= nil then  
            if not Device.isReviewSwitch  then  
                self["SpriteTip"..id]:setVisible(Tips.GetTipsOfId(id))
            else
                if id == 53 or id == 50 or id == 22 or id == 49 or id == 28 or id == 47 or id == 68 then
                    self["SpriteTip"..id]:setVisible(false)
                else
                    self["SpriteTip"..id]:setVisible(Tips.GetTipsOfId(id))        
                end
            end
        end
    end

    -- build tip
    for v, k in pairs(BuildType) do
        repeat
            if k == 0 then
                break
            end
            local build = self.scene:getBuildingTag(k)
            if build == nil then
                break
            end
            if build.is_open == false then
                build:setTipVisible(false)
            else
                build:setTipVisible(Tips.GetTipsOfId(k))
            end
        until true
    end

    self.SpriteEndPop:setVisible(Tips.GetTipsOfId(Tips.TAG.INSTANCE, Tips.TAG.INST_SEARCH))
end

function HXH_MainCity:SetInfoUser()
    local level      = lvdb.Item(Player.baseInfo.level)
    local path_user  = itemdb.Path(Player.baseInfo.picId)
    local path_frame = itemdb.Path(Player.baseInfo.picFrameId)
    local path_vip   = UIConfig_User.vip[Player.vipInfo.licenceLevel]
    local str_title  = itemdb.Title(Player.baseInfo.titleId)
    local str_name   = Player.mixUnitInfo.modifyName == 0
        and TextsConfig_Common.nameDefault
        or Player.baseInfo.name
    local str_level  = string.format("%s", Player.baseInfo.level)
    local energy = Player.OwnResource[EGoodsId.RESOURCE_POWER] -- Player.goodsMap[EGoodsId.RESOURCE_POWER].count == nil and Player.OwnResource[EGoodsId.RESOURCE_POWER] or Player.goodsMap[EGoodsId.RESOURCE_POWER].count
    if energy ~= nil then 
        local str_energy = string.format("%d/%d", energy, lvdb.Item().role_power)
    end
    
    local str_money  = itemdb.Str_Resoure(EGoodsId.RESOURCE_MONEY)
    local str_token  = itemdb.Str_Resoure(EGoodsId.RESOURCE_TOKEN)
    local rect_exp   = getPercentSize(self._exp_size, Player.baseInfo.cur_exp / level.role_exp)
    --local str_value  = Tips.Battle  --全部战力
    local str_value = Player.baseInfo.battleValue
    local path_frame    = itemdb.Path(Player.baseInfo.picFrameId)

    self.SpritePlayerIcon:setTexture(path_user)
    self.LabelPlayerName:setString(str_name)
    self.TTFLevel:setString(str_level)
    self.SpriteExpBur:setTextureRect(rect_exp)
    self.SpriteFrame:setTexture(path_frame)

    local str_value = Player.baseInfo.battleValue
    self.TTFFightNum:setString(set.numberUnit3(str_value))
    --self.LabelPlayerPower:setVisible(false)
  --  self.LabelPlayerPower:setString(set.numberUnit3(str_value))
 --   self.LabelGoldNum:setString(str_money)
--    self.LabelGestoneNum:setString(str_token)
--    self.LabelStrengthNum:setString(str_energy)
end

---------------------- Up1 Button ---------------------------
function HXH_MainCity:ButtonAddStrength_CallBack( ... )
    PushUI("HXH_HunterUserStrength")    
end

function HXH_MainCity:ButtonAddEnergy_CallBack( ... )
    PushUI("HXH_HunterUserStrength")    
end
function HXH_MainCity:ButtonAddGold_CallBack( ... )
    Player:BuyMoney()  
end
function HXH_MainCity:ButtonAddGestone_CallBack( ... )
    --self:PushUi("Vip_Main", self.ButtonAddGestone)
end
---------------------- Up1 Button ---------------------------

---------------------- Up2 Button ---------------------------
function HXH_MainCity:ButtonActivity_CallBack( ... )
    self:ReqActivityList()
end

function HXH_MainCity:ButtonPass_CallBack( ... )
    PushUI("HXH_BattlePass")
end

function HXH_MainCity:ButtonBoon_CallBack( ... )
    getNodeScaleByClick(self.NodeBoon, false, self._buttonScale)
    PushUI("Activity_SpecialMain", "commonEffect")
end

function HXH_MainCity:ButtonNovice_CallBack( ... )
    Tips.tips_LowVip_set(Player.lowVipLevelNum)
    Tips.SetTipsOfId(Tips.TAG.NEWLOWGift,Tips.TAG.low_gift)
    getNodeScaleByClick(self.NodeNovice, false, self._buttonScale)
    PushUI("HXH_VipLowGift" )
    Tips.GetTipsOfId(Tips.TAG.NEWLOWGift, 1)
end
function HXH_MainCity:ButtonFirst_CallBack( ... )
    self:PushUi("HXH_FirstChargeMainNew", self.ButtonFirst)
end
function HXH_MainCity:ButtonOpen_CallBack( ... )
    self._press_open = not self._press_open
    self:PushSubUi(self._press_open, self.ButtonOpen, self.LayerOpend)
end
function HXH_MainCity:ButtonBiography_CallBack( ... )
    self:PushUi("HXH_HunterBiography", self.ButtonBiography)
end
function HXH_MainCity:ButtonTrain_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.TRAIN, true) then
        self:PushUi("Train_Main", self.ButtonTrain)
    end
end
function HXH_MainCity:ButtonGift_CallBack( ... )
    PushUI("HXH_PayMall","commonEffect"):LoadFrom(self,Enum.HXHChargeType.First)  
end
function HXH_MainCity:ButtonFund_CallBack( ... )
    self:PushUi("Award_Main", self.ButtonFund):LoadFromCity()
end
function HXH_MainCity:ButtonTree_CallBack( ... )
    self:ReqWishTree()
end
function HXH_MainCity:ButtonBenefit_CallBack( ... )
    self:PushUi("Activity_TimeGift", self.ButtonBenefit)
end
function HXH_MainCity:ButtonLeagueWar_CallBack( ... )
    self:GoLeagueWar()
end
function HXH_MainCity:ButtonZorkBoss_CallBack( ... )
    local winConfirm = TipMgr:ShowConfirmCancle(TextsConfig_WonderlandBoss.boss_tips_city, self, function()
        self:GoZorkBoss()
    end)
    Tips.tips_onetime_set(Tips.SAVE.WONDERLAND_BOSS_TIPS, true)
--    local spine = resdb.Spine(96, 1.5)
--    spine:setAnimation(0, "animation", true)
--    winConfirm.SpriteNodeAdd:removeAllChildren()
--    winConfirm.SpriteNodeAdd:addChild(spine)
--    winConfirm.SpriteNode:setVisible(false)
end

function HXH_MainCity:GoZorkBoss()
    if lvdb.FunOpenTo( lvdb.FUNC.BOSS, true ) then
        local function BossInfoRespBody_Visit( host,msg,result )
            if result == EC.SUCCESS then    
                local function visit_func(host, msg, result)
                    if result == EC.SUCCESS then
                        Tips.tips_45_1_setread(true)
                        Tips.SetTipsOfId(Tips.TAG.ZORK, 2)    
                        StageSceneManager:ChangeScene(StageSceneZorkBoss)   
                    elseif result == EC.XG_SCENE_BOSS_DEAD then
                        PushUI("Zork_BossMainPop")           
                    else
                        GameCommon:ShowMessage(getErrorString(result))
                    end
                end
                Player:willGoRpg()     
                local req = ExecutePro:CreateMessage(BossEntryReqBody)
                ExecutePro:RegListener(self, visit_func, BossEntryRespBody)
                ExecutePro:ExecuteReq(req, BossEntryReqBody)        
            else
                GameCommon:ShowMessage(getErrorString(result))       
            end
        end

        local req = ExecutePro:CreateMessage(BossInfoReqBody)
        ExecutePro:RegListener(self, BossInfoRespBody_Visit, BossInfoRespBody)
        ExecutePro:ExecuteReq(req, BossInfoReqBody)          
    end
    
end

function HXH_MainCity:ButtonActivityBoss_CallBack( ... )
    
     self:GoActivityBoss()
end

function HXH_MainCity:GoActivityBoss()
     if lvdb.FunOpenTo( lvdb.FUNC.ACTIVITYBOSS, true ) then
        local function ActivityBossInfoRespBody_Visit( host,msg,result )
            if result == EC.SUCCESS then  
                Player.ActivityBoss.myRank = msg.self_rank
                Player.ActivityBoss.rankItems = msg.ranks
                PushUI("Activity_BossMainPop")        
            else
                GameCommon:ShowMessage(getErrorString(result))       
            end
        end

        local req = ExecutePro:CreateMessage(DarklandBossScoreRankReqBody)
        ExecutePro:RegListener(self, ActivityBossInfoRespBody_Visit, DarklandBossScoreRankRespBody)
        ExecutePro:ExecuteReq(req, DarklandBossScoreRankReqBody)       
    end
    
end

function HXH_MainCity:ButtonRedBag_CallBack( ... )
       PushUI("HXH_RedBag")     
end
---------------------- Up2 Button ---------------------------

---------------------- Up3 Button ---------------------------
function HXH_MainCity:ButtonSeven_CallBack( ... )
    self:PushUi("Activity_HappySeven", self.ButtonSeven)
end
function HXH_MainCity:ButtonGeneral_CallBack( ... )
    self:PushUi("Activity_General", self.ButtonGeneral)
end
function HXH_MainCity:ButtonHand_CallBack( ... )
    self:PushUi("Activity_Novice", self.ButtonHand)
end
function HXH_MainCity:ButtonRace_CallBack( ... )
    PushUI("Activity_TimeRaceMain", "commonEffect")
end
function HXH_MainCity:ButtonVip_CallBack( ... )
    PushUI("HXH_VipMain", "commonEffect")  
end

function HXH_MainCity:ButtonLowVip_CallBack( ... )
    PushUI("HXH_VipLow", "commonEffect")    
end
function HXH_MainCity:ButtonVipPush_CallBack( ... )
    self:PushUi("HXH_VipPush", self.ButtonVipPush)  
end
function HXH_MainCity:ButtonJewel_CallBack( ... )
    PushUI("Activity_JewelCollection", "commonEffect")
end
---------------------- Up3 Button ---------------------------

---------------------- Left Button ---------------------------
function HXH_MainCity:ButtonUser_CallBack( ... )
    self:PushUi("User_Main", self.ButtonUser)
end
function HXH_MainCity:ButtonStronger_CallBack( ... )
    self:PushUi("Stronger_Main", self.ButtonStronger)
end
function HXH_MainCity:ButtonAward_CallBack( ... )
    self:PushUi("Award_Main", self.ButtonAward):LoadFromAward()
end
function HXH_MainCity:ButtonTreasure_CallBack( ... )
    if lvdb.FunOpenTo(lvdb.FUNC.TREASURE, true) then
        self:PushUi("Treasure_Main", self.ButtonTreasure)
    end
end
function HXH_MainCity:ButtonDaily_CallBack( ... )
    self:PushUi("Daily_Main",self.ButtonDaily)
end

function HXH_MainCity:ButtonLisence_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.LICENSE, true) then
        if Player.vipInfo.licenceLevel>= common.licence_max_level then 
            PushUI("HXH_LicenseMain"):Load(2)
        else         
            PushUI("HXH_LicenseMain"):Load(1)
        end
        --self:PushUi("HXH_LicenseMain", self.ButtonLisence)          
    end  

end

function HXH_MainCity:ButtonHome_CallBack( ... )
   -- self:PushUi("HXH_LicenseHighHand", self.ButtonHome):SetInfo(Enum.Comment.TOTAL,CommentType.COMMENT_TYPE_TOTAL,0)
    PushUI("HXH_LicenseHighHand"):SetInfo(Enum.Comment.TOTAL,CommentType.COMMENT_TYPE_TOTAL,0)
end

function HXH_MainCity:ButtonLevel_CallBack( ... )
    self:PushUi("LevelTarget_Main", self.ButtonLevel)
end
--function HXH_MainCity:ButtonChat_CallBack( ... )
    --self:PushUi("Chat_Main", self.ButtonChat)
--end
function HXH_MainCity:ButtonChatBG_CallBack( ... )
    self:PushUi("Chat_Main", self.ButtonChat)
end
---------------------- Left Button ---------------------------

---------------------- Right Button ----------------------
function HXH_MainCity:ButtonCharge_CallBack( ... )
    self:PushUi("Vip_Main", self.ButtonCharge)
end
function HXH_MainCity:ButtonRandom_CallBack( ... )
    getNodeScaleByClick(self.NodeRandom, false, self._buttonScale)

    if Player.progressMap[EProcessType.PROCESS_TYPE_INTEGRAL_EGG].info == 0 then
        GameCommon:ShowMessage(TextsConfig_Activity.Rank_Charge.over)
        return
    end

    self:ReqEggInfo()
end

function HXH_MainCity:ButtonXuyuan_CallBack( ... )
    getNodeScaleByClick(self.NodeXuyuan, false, self._buttonScale)
    self:ReqXuyuanInfo()
end
function HXH_MainCity:ButtonMail_CallBack( ... )
    self:PushUi("Mail_Main", self.ButtonMail)
end

function HXH_MainCity:ButtonHelp_CallBack( ... )
    self:PushUi("HXH_Help", self.ButtonHelp)
end
function HXH_MainCity:ButtonShopingMall_CallBack( ... )
    PushUI("MallAll_Main",self.ButtonShopingMall):Load(Enum.Mall.NORMAL)
end
function HXH_MainCity:ButtonGoldCharge_CallBack( ... )   
    if Player.baseInfo.level >= 4 then
        self:ReqChargeAct()
    end
end
function HXH_MainCity:ButtonMore_CallBack( ... )
    self._press_more = not self._press_more
    self:PushSubUi(self._press_more, self.ButtonMore, self.LayerMore)
end
function HXH_MainCity:ButtonPretrentail_CallBack( ... )
    PushUI("Activity_HappySeven", "commonEffect")
end
function HXH_MainCity:ButtonRank_CallBack( ... )
    if lvdb.FunOpenTo(lvdb.FUNC.RANK, true) then
        self:PushUi("Rank_Main", self.ButtonRank)
    end
end
function HXH_MainCity:ButtonRecovery_CallBack( ... )

    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.RECOVERY, true) then
        self:PushUi("Recovery_Main", self.ButtonRecovery)
    end
end

function HXH_MainCity:ButtonFriend_CallBack( ... )
    self:RelationInfo_Req()
  
end
function HXH_MainCity:ButtonPackage_CallBack( ... )
    self:PushUi("Package_Main", self.ButtonPackage)
end
function HXH_MainCity:ButtonBattle_CallBack( ... )
    local teach_box = {
        teachBattle.teachPartID_BOX_100002,
        teachBattle.teachPartID_BOX_100005,
        teachBattle.teachPartID_BOX_100008,
        teachBattle.teachPartID_BOX_100010,
        teachBattle.teachPartID_BOX_100021,
    }
    
    --PushUI("HXH_InstanceMain"):CheckTeach():SetInstanceInfo(true)
    PushUI("JJ_InstanceMain")--:CheckTeach():SetInstanceInfo(true)
    Teach:addTeaching()
    -- Teach:addTeaching()
    -- if Teach.nOperateTeachPart ~= -1
    -- and table.vIn(teach_box, Teach.nOperateTeachPart)
    -- then
    --     Player.curInstanceType = EInstanceType.NORMAL
    --     if Teach.nOperateTeachPart == teachBattle.teachPartID_BOX_100021 then
    --         Player.curInstances[Player.curInstanceType].curChapterID = teachBattle.teachPartID_BOX_CHAPTER_2
    --     else
    --         Player.curInstances[Player.curInstanceType].curChapterID = teachBattle.teachPartID_BOX_CHAPTER_1
    --     end
    --     PushUI("Instance_ChooseNormal", "chapterChoose"):Load()
    -- else
    --     PushUI("Instance_ChooseNormal", "chapterChoose"):Load(true)
    -- end
end
function HXH_MainCity:ButtonHero_CallBack( ... )
    Teach:addTeaching()
    PushUI("HXH_HunterMain")
    --self:PushUi("HXH_HunterMain", self.ButtonHero)
end
function HXH_MainCity:ButtonEquip_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.STRENGTH, true) then
        self:PushUi("HeroEquip_Pop", self.ButtonEquip)
    end
end
function HXH_MainCity:ButtonArtifact_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.ARTIFACT, true) then
        self:PushUi("Artifact_Main", self.ButtonArtifact)
    end
end
function HXH_MainCity:ButtonAdviser_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.ADVISER, true) then
        self:PushUi("AdviserMain_Main", self.ButtonAdviser, nil, nil, true)
    end
end
function HXH_MainCity:ButtonPotato_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.POTATO, true) then
        self:PushUi("Potato_Main", self.ButtonPotato)
    end
end

function HXH_MainCity:ButtonCard_CallBack( ... )
    Teach:addTeaching()
    if lvdb.FunOpenTo(lvdb.FUNC.POTATO, true) then
        PushUI("HXH_CardMain")
        --self:PushUi("HXH_CardMain", self.ButtonCard)
    end
end

function HXH_MainCity:ButtonHeroPokedex_CallBack( ... )
    PushUI("HXH_HunterHeroesPokedex")
end

function HXH_MainCity:ButtonPet_CallBack( ... )
    Teach:addTeaching()
    --满足念兽开启条件或已经有念兽或有可召唤的念兽，念兽功能开启
    if lvdb.FunOpenTo(lvdb.FUNC.ADVISER, false) or adviserdb.Open() then
        self:PushUi("HXH_PetMain", self.ButtonPet)
    end
   
end

function HXH_MainCity:RelationInfo_Req()
    local req = ExecutePro:CreateMessage(RelationInfoReqBody)
    ExecutePro:RegListener(self, self.Relation_Visit, RelationInfoRespBody)
    ExecutePro:ExecuteReq(req, RelationInfoReqBody, true)
end
function HXH_MainCity:Relation_Visit(msg, result)
    if result == EC.SUCCESS then
        self:PushUi("Friend_MainFriend", self.ButtonFriend)
    else
        GameCommon:ShowMessage(getErrorString(result))
    end
end

function HXH_MainCity:ReqActivityList()

    local req = ExecutePro:CreateMessage(QueryActivitysReqBody)
    req.type = ActivityType.ACT_TYPE_NONO
    ExecutePro:RegListener(self, self.ReqActivityList_Visit, QueryActivitysRespBody)
    ExecutePro:ExecuteReq(req, QueryActivitysReqBody, true)
end
function HXH_MainCity:ReqActivityList_Visit( msg, result )

    if result == EC.SUCCESS then

        do
            Player.activities = msg.activities
            -- 补充开服活动
            ExecutePro:Fix_Activity()
            -- 重新处理活动数据
            Tips.setTipsOfAllActivity()
        end

        PushUI("Activity_Main","commonEffect")
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end
end

----时间赛跑请求任务
--function HXH_MainCity:ReqRaceMission()

--    local req = ExecutePro:CreateMessage(MissionListReqBody)
--    req.type = MissionType.MISSION_TYPE_RACE
--    ExecutePro:RegListener(self, self.ReqRaceMission_Visit, MissionListRespBody)
--    ExecutePro:ExecuteReq(req, MissionListReqBody)
--end

--function HXH_MainCity:ReqRaceMission_Visit(msg, result)

--    if result == EC.SUCCESS then
--        local ui = PushUI("Activity_TimeRaceMain", "commonEffect")
--        ui:SetInfoMsg(msg.infos)
--    else
--        GameCommon:ShowMessage(getErrorString(result), false)
--    end
--end

-- 扭蛋机
function HXH_MainCity:ReqEggInfo()
    local req = ExecutePro:CreateMessage(QueryIntegralReqBody)
    ExecutePro:RegListener(self, self.QueryIntegralReqBody_Visit, QueryIntegralRespBody)
    ExecutePro:ExecuteReq(req, QueryIntegralReqBody, true)
end

function HXH_MainCity:QueryIntegralReqBody_Visit( msg,result )
    if result == EC.SUCCESS then        
        PushUI("Activity_RandomBoom"):SetInfo()
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end
end 

-- 许愿屋
function HXH_MainCity:ReqXuyuanInfo()
    local req = ExecutePro:CreateMessage(QueryIntegralReqBody)
    ExecutePro:RegListener(self, self.QueryIntegralReqBody2_Visit, QueryIntegralRespBody)
    ExecutePro:ExecuteReq(req, QueryIntegralReqBody, true)
end

function HXH_MainCity:QueryIntegralReqBody2_Visit( msg,result )
    if result == EC.SUCCESS then        
        PushUI("Activity_XuyuanBoom"):SetInfo()
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end
end 

function HXH_MainCity:QueryIntegralReqBody()

    local req = ExecutePro:CreateMessage(QueryActivitysReqBody)
    req.type = ActivityType.ACT_TYPE_NONO
    ExecutePro:RegListener(self, self.ReqChargeAct_Visit, QueryActivitysRespBody)
    ExecutePro:ExecuteReq(req, QueryActivitysReqBody, true)
end
function HXH_MainCity:ReqChargeAct_Visit( msg, result )

    if result == EC.SUCCESS then
        do
            ExecutePro:LoadServerData_ActivitiesInfo(msg.activities)
            -- 重新处理活动数据
            Tips.setTipsOfAllActivity()
        end
        local charge_info = table.findr(msg.activities, function(k, v)
            return v.type == ActivityType.ACT_TYPE_CHARGERANK
        end)
        if charge_info ~= nil then
            self:PushUi("Rank_Charge", self.ButtonGoldCharge)
        else            
            GameCommon:ShowMessage(TextsConfig_Activity.Rank_Charge.over) 

        end
        
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end
end

function HXH_MainCity:ButtonRandom_OnTouchDown()
    getNodeScaleByClick(self.NodeRandom, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonRandom_OnTouchCancel()
    getNodeScaleByClick(self.NodeRandom, false, self._buttonScale)
end

function HXH_MainCity:ButtonXuyuan_OnTouchDown()
    getNodeScaleByClick(self.NodeXuyuan, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonXuyuan_OnTouchCancel()
    getNodeScaleByClick(self.NodeXuyuan, false, self._buttonScale)
end

function HXH_MainCity:ButtonNovice_OnTouchDown()
    getNodeScaleByClick(self.NodeNovice, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonNovice_OnTouchCancel()
    getNodeScaleByClick(self.NodeNovice, false, self._buttonScale)
end

function HXH_MainCity:ButtonBoon_OnTouchDown()
    getNodeScaleByClick(self.NodeBoon, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonBoon_OnTouchCancel()
    getNodeScaleByClick(self.NodeBoon, false, self._buttonScale)
end

function HXH_MainCity:ButtonSwitch_OnTouchDown()
    getNodeScaleByClick(self.NodeSwitch, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonSwitch_OnTouchCancel()
    getNodeScaleByClick(self.NodeSwitch, false, self._buttonScale)
end

function HXH_MainCity:ButtonMatch_OnTouchDown()
    getNodeScaleByClick(self.NodeMatch, true, self._buttonScale, 1.1)
end

function HXH_MainCity:ButtonMatch_OnTouchCancel()
    getNodeScaleByClick(self.NodeMatch, false, self._buttonScale)
end

--界面弹出
function HXH_MainCity:PushUi( ui, btn, ext1, ext2, is_AB_action_only )

 --按钮高亮
    self._button = btn
--    self._button:setEnabled(false)
--    self._button:setHighlighted(true)
    local button = self._button
    local buttons = self._buttons

    --关闭子窗口
    --self:PopSubUi()

    --界面加载
    local win = PushUI(ui, ext1, ext2)
    local pos= getWolrdPoint(button)
    win:SetFather(self)

    --更换界面关闭按钮函数
    win.ButtonClose_CallBack = function( root, cb )

        --按钮动作
        local action = cc.Sequence:create(
                cc.CallFunc:create(function() button:setHighlighted(true) end),
                cc.DelayTime:create(0.2),
                cc.CallFunc:create(function() button:setHighlighted(false) self:OnDisCover() end),
                cc.ScaleTo:create(0.1, 0.9),
                cc.ScaleTo:create(0.1, 1.0))
        button:runAction(action)

        --按钮重设
--        for v, k in pairs(buttons) do
--            k:setEnabled(true)
--            k:setHighlighted(false)
--        end

        --关闭界面
        UICloseAndScale(win, pos, cb)

        --教学
        Teach:addTeaching()
    end

    --界面弹出，弹出后加载数据
    UIOpenAndScale(win, pos, win.InitData, is_AB_action_only)

    return win
end

function HXH_MainCity:ButtonMol_CallBack( ... )

    cnn:CallPay("","",
    function(resultCode, resultVal)
        cclog(resultCode)
        for k,v in pairs(resultVal) do
            cclog(k .. "==" .. v)
        end
        GameCommon:SetLoading(false)
    end)
    if cnn.name == "aone_ios" or cnn.name == "aone_iosa" then
        GameCommon:SetLoading(true)
    end
end

function HXH_MainCity:OnTimer()
end

function HXH_MainCity:OnAbovePop()
    -- 教学检测

    -- 武将升星新手检测
    -- Teach:GeneralUpStarTeach()

    cclog(">>>>>  Teach.nOperateTeachPart == "..Teach.nOperateTeachPart)
    if Teach.nOperateTeachPart == -1 then
        Teach.bFirstTeachUpdata = true
        cclog(">>>>>  Teach.bFirstTeachUpdata = true")
    end
    --执照检测弹出
    -- todo

--    if Device.isReviewSwitch==false then 
--      if  Player.bCompleted == true then
--         missiondb.Completed()
--      end 
--    end 
    --执照星级
    if Player.vipInfo.licenceLevel==0 then 
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
        self.BoardTitle:setTexture(UIConfig_Task.board[2])
    elseif Player.vipInfo.licenceLevel > common.licence_max_level then
        self.BoardTitle:setTexture(UIConfig_Task.board[3])
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
    else
        self.BoardTitle:setTexture(UIConfig_Task.board[1])
        self.SpriteTitle:setTexture(UIConfig_Task.Title[Player.vipInfo.licenceLevel])
    end

--    self:SetMainMissionOnComeBack()
    
    self:SetButtonMatch()
    self:SetBossTip()
    self:LoadListMission()
end

function HXH_MainCity:AddChatMini()

    self._ui_chat_mini = self:AddSubWin("HXH_ChatMini", "subwin_chatMini", self.NodeChatMini)
    self._ui_chat_mini:SetFather(self)
end

-- 主场场景加载96
function HXH_MainCity:OnLoadingCompleted()
--    self:SetMainMissionAfterLogin()
end

-- 主线任务相关 登录后
function HXH_MainCity:SetMainMissionAfterLogin()
    local mission = missiondb.listForTask()
    if mission ~= nil and not mission.isFinish and not Device.isReviewSwitch then
        local mTable = missiondb.itemMain(mission.missionId)
        local mIndex = missiondb.itemIndex(mission.type,mission.sub_type)

        self.NodeDone:setVisible(false) -- 任务完成img
        -- 气泡文字
        local text = mTable.name
        if missiondb.itemCompleteForMain(mIndex).finish then -- 当前任务完成
            local viewOver = Device:GetSaveIntInfo(Player.baseInfo.id .. StringConfig_Save.main_mission_over_view , 0)
            if viewOver ~= mission.missionId then -- 没有查看过
--                self._talker:StartTalk(text)
--                return
            end
            self.NodeDone:setVisible(true)
            return
        end

        self._talker:StartTalk(text)
        local firstMainMission = Device:GetSaveBoolInfo(Player.baseInfo.id .. StringConfig_Save.main_mission_first , true)
        if not firstMainMission then -- 不是第一次接主线任务则定时关闭气泡
            self:SetTalkTimeOut(function() self._talker:StopTalk() end)
        end
    else
        self.NodeGrowUp:setVisible(false)
    end
end

-- 主线任务相关 回到主城界面
function HXH_MainCity:SetMainMissionOnComeBack()
    local mission = missiondb.listForTask()
    self.NodeOpen:setVisible(false)
    if mission ~= nil and not mission.isFinish and not Device.isReviewSwitch then
        local mTable = missiondb.itemMain(mission.missionId)
        local mIndex = missiondb.itemIndex(mission.type,mission.subType)

        local firstMainMission = Device:GetSaveBoolInfo(Player.baseInfo.id .. StringConfig_Save.main_mission_first , true)

        self.NodeDone:setVisible(false)
        if not missiondb.itemCompleteForMain(mIndex).finish then
            -- 第一次接主线任务
            if firstMainMission then
                self.NodeOpen:setVisible(true)
                self._talker:StartTalk(mTable.name)
            end
            return

        else
            -- 任务完成但未查看过
            local viewOver = Device:GetSaveIntInfo(Player.baseInfo.id .. StringConfig_Save.main_mission_over_view , 0)
            if viewOver ~= mission.missionId then
                self.NodeDone:setVisible(true)
--                self._talker:StartTalk(mTable.name)
            end
    
        end

        
    else
        self.NodeGrowUp:setVisible(false)
    end
end
-- 主线按钮
function HXH_MainCity:ButtonSwitch_CallBack()
    getNodeScaleByClick(self.NodeSwitch, false, self._buttonScale)
    self:OpenGrowUpUi()
end
-- 主线气泡
function HXH_MainCity:ButtonMain_CallBack()
    self:OpenGrowUpUi()
end
-- 任务完成Btn
function HXH_MainCity:ButtonDone_CallBack()
    self:OpenGrowUpUi()
end

function HXH_MainCity:OpenGrowUpUi()
    local ui = self:PushUi("HXH_GrowUp",self.ButtonMain)
    ui:SetInfo()
    ui:SetFather(self)
end

-- 主线领取奖励
function HXH_MainCity:MainGetReward( goods )
    Player.canSyncLevel = false
    --self.rootNode:setTouchEnabled(false)
    TipMgr:GetList(goods, self, ccbk(self, self.MainSetInfoGet))
end

function HXH_MainCity:MainSetInfoGet()
    function cb ()
        local mission = missiondb.listForTask()
        if mission ~= nil and not mission.isFinish then
            self:OpenGrowUpUi()
        end
    end
    -- 升级检测
    if Player.baseInfo.level > Player.baseInfo_pre.level then
        TipMgr:LevelUp(cb)
        Player.baseInfo_pre = Player.baseInfo
        Player.payInfo_pre = Player.payInfo
    else
        cb()
    end
end

function HXH_MainCity:SetTalkTimeOut(cb)
   local action = cc.Sequence:create(
        cc.DelayTime:create(5),
        cc.CallFunc:create(function() cb() end)
   )
    self.NodeGrowUp:runAction(action)
end

function HXH_MainCity:ButtonMatch_CallBack()
    PushUI("HXH_UnionBattleMain")
end

function HXH_MainCity:SetButtonMatch()
    self.LayerMatch:setVisible(false)
    if Player.baseInfo.leagueId ~= 0 and Player.leagueResp.info ~= nil and Player.leagueResp.info[1] ~= nil and Player.leagueResp.info[1].info.match_join and UnionBattleDB.IsTimeInBattle() and not  Player.UnionBattleInfo.isEmpty and (not Device.isReviewSwitch) then --有帮会 已报名 在战斗时间 没有轮空 
        self.LayerMatch:setVisible(true)
    end

    self.NodeTimeMatch:setVisible(false)
end

function HXH_MainCity:ButtonNovice1_CallBack()

    if Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_ONE].leftTime > 0 then
        PushUI("Activity_NoviceContinue", "noviceBase"):SetType( Enum.TableEnumNoviceIndex.NOVICE_ONE )
    elseif Player.progressMap[EProcessType.PROCESS_TYPE_MISSION_SEVEN].leftTime > 0 then
        PushUI("Activity_Novice", "noviceBase"):SetType( Enum.TableEnumNoviceIndex.NOVICE_NORMAL )
    end
end

function HXH_MainCity:ButtonNovice2_CallBack()
    PushUI("Activity_NoviceHigh", "noviceBase"):SetType( Enum.TableEnumNoviceIndex.NOVICE_TWO )
end

function HXH_MainCity:ButtonNovice3_CallBack()
   PushUI("Activity_NoviceHighNext", "noviceBase"):SetType( Enum.TableEnumNoviceIndex.NOVICE_MAQI )
end

function HXH_MainCity:ButtonNovice4_CallBack()
   PushUI("Activity_NoviceHighNext", "noviceBase"):SetType( Enum.TableEnumNoviceIndex.NOVICE_KUBI )
end

function HXH_MainCity:ButtonWeekMission_CallBack()
    local weekType = missiondb.itemMissionWeek( Player.missionInfo.weekIndex ).week_mission_type
    if Enum.WeekMissionTypeUI[weekType] == nil then return end
    PushUI(Enum.WeekMissionTypeUI[weekType], "weekActBase"):SetType( Player.missionInfo.weekIndex )
end

function HXH_MainCity:ButtonStoryInstance_CallBack()
    local status = otherdb.checkOpenTransformAndActivityStatus()
    if status then
        if status == 1 then
            PushUI("HXH_StoryInstanceMain")
        elseif status == 2 then
            PushUI("HXH_HunterTransformMain")
        elseif status == 3 then
        else
        end
    end
end
