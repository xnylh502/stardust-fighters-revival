
ExecutePro = {
    listener = {
        ui_class = {},
        ui_func = {},
        resp_def = {},
    },
    listenerMap = {},
    noticeMap = {},
    preMsg = nil,
    preDef = nil,
    bPreMissLoading = false,
    preHasResp = true,
    listener_save = {},
    tips_on = false,
    reconnectCount = 0,
    maxReconnectCount = 15,
}

-- 返回一个协议实例
function ExecutePro:CreateMessage(def)
    local msg = create_msg(def)
    -- if self:bDisconnectReq(def) then
    --     Gmgr.bInSceneFight = false
    -- end
    return msg
end

function ExecutePro:bDisconnectReq( def )
    return false
end

function ExecutePro:clearSave(param)
    if param == nil then
        self.listener_save = {}
        self.preMsg = nil
        self.preDef = nil
        self.bPreMissLoading = false
        self.preHasResp = true
    elseif type(param) == "table" then
        if tostring(self.listener_save) == tostring(param) then
            self.listener_save = {}
            self.preMsg = nil
            self.preDef = nil
            self.bPreMissLoading = false
            self.preHasResp = true
        end
    elseif type(param) == "number" then
        if self.preDef ~= nil and self.preDef.id + 1 == param then
            self.listener_save = {}
            self.preMsg = nil
            self.preDef = nil
            self.bPreMissLoading = false
            self.preHasResp = true
        end
    end
end

function ExecutePro:RegListener(ui_class, ui_func, resp_def)
    -- 之前的保留，用于处理NetError()
    self.listener = {}
    self.listener.ui_class = ui_class
    self.listener.ui_func = ui_func
    self.listener.resp_def = resp_def
    -- 新的回调方式，各自处理互不干扰
    local bExist = false
    for k, v in pairs(self.listenerMap) do
        if tostring(v.ui_class) == tostring(ui_class) and v.resp_def == resp_def then
            bExist = true
            break
        end
    end
    if bExist == false then
        local listener = {}
        listener.ui_class = ui_class
        listener.ui_func = ui_func
        listener.resp_def = resp_def
        table.insert(self.listenerMap, listener)
    end
end

function ExecutePro:RegNoticeListener(ui_class, ui_func, resp_def)
    local bExist = false
    for k, v in pairs(self.noticeMap) do
        if tostring(v.ui_class) == tostring(ui_class) and v.resp_def == resp_def then
            bExist = true
            break
        end
    end
    if bExist == false then
        local listener = {}
        listener.ui_class = ui_class
        listener.ui_func = ui_func
        listener.resp_def = resp_def
        table.insert(self.noticeMap, listener)
    end
end

function ExecutePro:ClearNoticeMap()
    self.noticeMap = {}
end

function ExecutePro:DisabelNormalListener(ui_class)
    for k, v in pairs(self.listenerMap) do
        if tostring(v.ui_class) == tostring(ui_class) then
            self.listenerMap[k] = nil
        end
    end
end

function ExecutePro:DisabelNoticeListener(ui_class)
    -- 留意此处用rootNode比较
    -- 因为有可能传进来的ui_class，有的项被改变了(赋值等)，所以直接比较ui_class不准确
    -- 2015/10/22 add by jm
    -- ui_class相当于地址，它的项改变的了话，地址并不会改变
    -- 如果是整体重新复制，那就不是同一个地址了，故去掉rootNode辅助判断
    for k, v in pairs(self.noticeMap) do
        if tostring(v.ui_class) == tostring(ui_class) then
            self.noticeMap[k] = nil
        end
    end
end

function ExecutePro:ConfirmCB()
    GameCommon:ReLogin()
end

function ExecutePro:ExitCB()
    CHelpTool:ExitGame()
end

function ExecutePro:ExecuteReq(msg, def, bMissLoading, hasResp)

    -- if def.id ~= ChallengeMobReqBody.id and
    -- def.id ~= ChallengeVillageReqBody.id and
    -- def.id ~= ChallengeTrainingReqBody.id and
    -- def.id ~= LadderBattleReqBody.id and
    -- def.id ~= MineBattleReqBody.id and
    -- def.id ~= TowerChallengeReqBody.id and
    -- def.id ~= WantedBattleReqBody.id and
    -- def.id ~= HeartBeatRespBody.id and
    -- def.id ~= ReconnectReqBody.id
    -- then
    --     if TipMgr:CheckReStart() then return end
    -- end

    if Gmgr.bReEntryWorldBoss == false and Gmgr.bReEntryUnionBoss == false then
        if def["id"] ~= HeartBeatReqBody.id and def["id"] ~= ReconnectReqBody.id then
            self.preMsg = msg
            self.preDef = def
            self.bPreMissLoading = bMissLoading
            self.preHasResp = hasResp
            self.listener_save = {}
            self.listener_save = self.listener
        end
    end

    if Gmgr.bDisconnectNet == true then
        cclog("ExecutePro:ExecuteReq ====== Gmgr.bDisconnectNet")
        Gmgr.bDisconnectNet = false
        if self:bDisconnectReq(def) then
            GameCommon:ShowReLogin()
        else
            if Device:ConnectServerGAME() then
                local req = ExecutePro:CreateMessage(ReconnectReqBody)
                req.sessionId = Device.sessionId
                ExecutePro:RegListener(self, self.Reconnect_Visit, ReconnectRespBody)
                ExecutePro:ExecuteReq(req, ReconnectReqBody)
            else
                GameCommon:ShowReLogin()
            end
        end    
        return
    end

    -- messageSeq
    if def["id"] ~= HeartBeatReqBody.id and def["id"] ~= ReconnectReqBody.id then
        Device:SetMessageSeq()
    end
    local bin = {}
    to_bin(msg, def, bin)
    local data = table.concat(bin)
    if hasResp == nil then
        hasResp = true
    end
    local ret_send = wqSendMsg(def["id"], data, #data, hasResp)
    if ret_send ~= nil and ret_send ~= 1 then
        cclog("-= [ send ] =- error ====== "..ret_send)
    end

    cclog("-= [ send ] =- protocol ====== "..def["id"])
    -- 设置loading状态
    if bMissLoading ~= true then
        GameCommon:SetLoading(true)
    end
end

function ExecutePro:Reconnect_Visit(msg, result)
    if result == EC.SUCCESS then
        self.tips_on = false
        if msg.messageSeq ~= nil and msg.messageSeq < Device.messageSeq then
            ExecutePro:ExecutePreReq(true)
        else
            ExecutePro:ExecutePreReq()
            wqHandleRevStr(msg.lastResponse, 0)
        end
    elseif result == EC.XG_INVALID_ROLEID_OR_SESSION
    or result == EC.XG_INVALID_LOGIN
    or result == EC.XG_INVALID_ARG
    or result == EC.XC_SERVER_ID_NOT_EXIST
    or result == EC.XG_SERVER_RESTART
    then
        Teach:Reset()
        GameCommon:Unlock()
        TipMgr:ShowConfirm(TextsConfig_Reconnect.errDes[result], self, self.ConfirmCB, 10)
    elseif result == EC.XG_PLUGIN_CHECK_SPEEDUP then
        TipMgr:ShowConfirm(TextsConfig_Reconnect.errDes[result], self, self.ExitCB, 10)
    else
        GameCommon:ShowMessage(TextsConfig_Reconnect.again, false, 11)
    end
end

function ExecutePro:ExecutePreReq(bNeedSend)
    if self.preMsg == nil or self.preMsg == {} then
        return
    end
    -- 针对聊天特殊处理
    if self.listener_save.resp_def.id == SendChatRespBody.id then
        local ui_name = self.listener_save.ui_class:GetUIName()
        local ui = GetUIByName(ui_name)
        if ui == nil then return end
    end

    self:RegListener(self.listener_save.ui_class, 
        self.listener_save.ui_func, 
        self.listener_save.resp_def)
    if bNeedSend == true then
        self:ExecuteReq(self.preMsg, self.preDef, self.bPreMissLoading)
    end
    if Gmgr.bReEntryWorldBoss == false and Gmgr.bReEntryUnionBoss == false then
        if self.preDef["id"] ~= HeartBeatReqBody.id and self.preDef["id"] ~= ReconnectReqBody.id then
            self.preMsg = self.preMsg
            self.preDef = self.preDef
            self.bPreMissLoading = self.bPreMissLoading
            self.preHasResp = self.preHasResp
            self.listener_save = {}
            self.listener_save = self.listener
        end
    end
end

function ExecutePro:ExecuteAck(data, protocol, result)
    GameCommon:SetLoading(false)
    if result == 0 then
        cclog("-= [ recv ] =- protocol ====== "..protocol.." success")
        self:DoNetSuccess(data, protocol, result)      
    else
        cclog("-= [ recv ] =- protocol ====== "..protocol.." error code "..result)
        self:DoNetError(result, protocol)
    end
end

function ExecutePro:DoNetSuccess(data, protocol, result)
    local msg = {}

    local listener = self.listener

    local tableMsg = CSV:GetTable("client_table_msg")
    local msgName = tableMsg[protocol].name
    local loadFuncName = tableMsg[protocol].loadFunc
    local msgTable = _G[msgName]
    local loadFuncTable = _G[loadFuncName]

    if msgTable ~= nil then
        msg, pos = parse_msg(data, msgTable, 1)
    end

    if protocol == MobsInfoRespBody.id then
        local function fun(str)
            msg, pos = parse_msg(str, ArmyStageZip, 1)
        end
        LuaHelp.Uncompress(msg.stageInfo, #msg.stageInfo, fun)

        --    elseif protocol == WantedQueryRespBody.id
        --    --or protocol == WantedRefreshRespBody.id
        --    or protocol == WantedBattleRespBody.id
        --    or protocol == WantedSweepRespBody.id
        --    then
        --        local function fun(str)
        --            local wantedInfos = parse_msg(str, WantedInfo, 1)
        --            msg.wantedItems = wantedInfos.wantedItems
        --            msg.sweepInfos = wantedInfos.sweepInfos
        --        end
        --        LuaHelp.Uncompress(msg.wantedInfos, #msg.wantedInfos, fun)

    elseif protocol == LoginGameserverRespBody.id
            or protocol == LoginByNameRespBody.id
            or protocol == ReconnectRespBody.id
            --or protocol == LoginPayRespBody.id
    then
        local function fun(str)
            local gameInfo = parse_msg(str, GameInfo, 1)
            msg.gameInfo = gameInfo
        end
        LuaHelp.Uncompress(msg.gameInfo, #msg.gameInfo, fun)

--    elseif protocol == QueryRoleOtherInfoRespBody.id then
--        local function fun(str)
--            local otherInfo = parse_msg(str, OtherGameInfo, 1)
--            msg.otherInfo = otherInfo
--        end
--        LuaHelp.Uncompress(msg.otherInfo, #msg.otherInfo, fun)

    elseif protocol == WonderlandCollideRespBody.id
            or protocol == LeagueWarCollideRespBody.id
            or protocol == BattleImitateResultNotice.id
            or protocol == SceneCollideRespBody.id
    then
        local function fun(str)
            local resultInfo = parse_msg(str, BattleImitateResult, 1)
            Player.rpgInfo.resultInfo = resultInfo
            --战报存储
            if resultInfo.sceneType == ESceneType.SCENE_TYPE_WONDERLAND then
                if #Player.wonderland.resultList<10 then
                    resultInfo.goods = msg.goodsInfo
                    table.insert(Player.wonderland.resultList,1,resultInfo)
                else
                    resultInfo.goods = msg.goodsInfo
                    table.remove(Player.wonderland.resultList)
                    table.insert(Player.wonderland.resultList,1,resultInfo)
                end
            elseif resultInfo.sceneType == ESceneType.SCENE_TYPE_DARKLAND then
                if #Player.darkland.resultList<10 then
                    resultInfo.goods = msg.goodsInfo
                    table.insert(Player.darkland.resultList,1,resultInfo)
                else
                    resultInfo.goods = msg.goodsInfo
                    table.remove(Player.darkland.resultList)
                    table.insert(Player.darkland.resultList,1,resultInfo)
                end
            elseif resultInfo.sceneType == ESceneType.SCENE_TYPE_LEAGUE_WAR then
                if #Player.leagueWar.resultList<10 then
                    table.insert(Player.leagueWar.resultList,1,resultInfo)
                else
                    table.remove(Player.leagueWar.resultList)
                    table.insert(Player.leagueWar.resultList,1,resultInfo)
                end
            end
        end
        LuaHelp.Uncompress(msg.battleResult, #msg.battleResult, fun)
    elseif protocol == BattleStartRespBody.id then
        local function fun1(str)
            local info = parse_msg(str, DetailFormationInfo, 1)
            msg.detailFormation = info
        end

        LuaHelp.Uncompress(msg.detailFormation, #msg.detailFormation, fun1)

        local function fun2(str)
            local info = parse_msg(str, LeagueInstanceStageInfo, 1)
            msg.stageInfos = info
        end
        LuaHelp.Uncompress(msg.stageInfos, #msg.stageInfos, fun2)
    elseif protocol == LeagueMatchFortressRespBody.id then
        local function fun(str)
            local info = parse_msg(str, SimpleMemberFormationZip, 1)
            msg.member_formations = info
        end

        LuaHelp.Uncompress(msg.member_formations, #msg.member_formations, fun)

    elseif protocol == QueryActivitysRespBody.id then
        local function fun(str)
            local info = parse_msg(str, ActivityInfoZip, 1)
            msg.activities = info.activities
        end
        LuaHelp.Uncompress(msg.activities, #msg.activities, fun)

    elseif protocol == GetMailListRespBody.id then
        local function fun(str)
            local info = parse_msg(str, MailInfoZip, 1)
            msg.mails = info and info.mails or {}
        end
        LuaHelp.Uncompress(msg.mails, #msg.mails, fun)

    elseif protocol == RankItemInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, RankRoleItemsZip, 1)
            msg.itemsInfo = info.items
            msg.rankItemsInfo = info.items
        end
        LuaHelp.Uncompress(msg.items, #msg.items, fun)
    elseif protocol == LeagueRankInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, RankLeagueItemsZip, 1)
            msg.items = info.items
        end
        LuaHelp.Uncompress(msg.items, #msg.items, fun)


--    elseif protocol == RankFormationRespBody.id then
--        local function fun(str)
--            local info = parse_msg(str, RankFormationItemsZip, 1)
--            msg.itemsInfo = info.itemsInfo
--        end
--        LuaHelp.Uncompress(msg.itemsInfo, #msg.itemsInfo, fun)
    elseif protocol == LeagueInstanceStageInfoRespBody.id
            or protocol == LeagueInstanceBattleRespBody.id
    then
        local function fun(str)
            local info = parse_msg(str, LeagueInstanceStageInfo, 1)
            msg.stageInfos = {info}
        end
        LuaHelp.Uncompress(msg.stageInfos, #msg.stageInfos, fun)
    elseif protocol == QueryRoleInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, QueryRoleInfo, 1)
            msg.baseInfo = info.baseInfo
            msg.generals = info.generals
--            msg.advisers = info.advisers
--            msg.artifacts = info.artifacts
            local fora = self:LoadServerData_FriendFormations(info)
            msg.formations = fora--info.formations
            msg.historyGenerals = info.historyGenerals
        end
        LuaHelp.Uncompress(msg.roleInfo, #msg.roleInfo, fun)
    elseif protocol == LeagueInfoRespBody.id
            or protocol == LeagueApplyRespBody.id
            or protocol == LeagueApplyDealRespBody.id
            or protocol == LeagueApplyQuickRespBody.id
    then
        local function fun(str)
            local info = parse_msg(str, LeagueInfo, 1)
            msg.info = {info}
        end
        LuaHelp.Uncompress(msg.info, #msg.info, fun)

    elseif protocol == RelationInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, RelationInfoZip, 1)
            msg.relationApplying = info.relationApplying
            msg.applys = info.applys
            msg.relations = info.relations
            msg.givepower = info.givepower
            msg.reward_power = info.reward_power
        end
        LuaHelp.Uncompress(msg.relationInfo, #msg.relationInfo, fun)
    elseif protocol == LeagueWarInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, LWAllInfo, 1)
            msg.lwInfo = info
        end
        LuaHelp.Uncompress(msg.lwInfo, #msg.lwInfo, fun)
    elseif protocol == PostListRespBody.id then
        local function fun(str)
            local info = parse_msg(str, PostInfosChunk, 1)
            msg.posts = info.infos
        end
        LuaHelp.Uncompress(msg.posts, #msg.posts, fun)
    elseif protocol == CraftRankListRespBody.id then
        local function fun(str)
            local info = parse_msg(str, CraftRoleInfoChunk, 1)
            msg.roles = info.roles
        end
        LuaHelp.Uncompress(msg.roles, #msg.roles, fun)
    elseif protocol == CraftElitesRankListRespBody.id then
        local function fun(str)
            local info = parse_msg(str, CraftElitesListChunk, 1)
            msg.items = info.items
        end
        LuaHelp.Uncompress(msg.items, #msg.items, fun)
    --[[
    elseif protocol == SceneItemPosInfoNotice.id then
        local function fun(str)
            local info = parse_msg(str, ScenePosInfoChunk, 1)
            msg.posInfos = info.posInfos
        end
        LuaHelp.Uncompress(msg.posInfos, #msg.posInfos, fun)
    ]]
    elseif protocol == ChatHistroyRespBody.id then
        local function fun(str)
            local info = parse_msg(str, ChatMessageChunk, 1)
            msg.chats = info.chats
        end
        LuaHelp.Uncompress(msg.chats, #msg.chats, fun)
    elseif protocol == GroupBattleQueryRespBody.id then
        local function fun(str)
            local info = parse_msg(str, SimpleRoleFormationZip, 1)
            msg.formations = info.formations
        end
        LuaHelp.Uncompress(msg.formations, #msg.formations, fun)
    elseif protocol == ContendQueryListRespBody.id then
        local function fun(str)
            local info = parse_msg(str, CraftRoleInfoChunk, 1)
            msg.battle_roles = info.roles
        end
        LuaHelp.Uncompress(msg.battle_roles, #msg.battle_roles, fun)
    elseif protocol == ContendRankInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, CraftRoleInfoChunk, 1)
            msg.roles = info.roles
        end
        LuaHelp.Uncompress(msg.roles, #msg.roles, fun)
    elseif protocol == SpringRankInfoRespBody.id then
        local function fun(str)
            local info = parse_msg(str, RankInfoChunk, 1)
            msg.rank = info.rankInfo
        end
        LuaHelp.Uncompress(msg.rank, #msg.rank, fun)
    end

    -- 同步数据
     self:LoadServerData(msg)
    -- 同步具体协议相关数据
    if loadFuncTable ~= nil and loadFuncTable[protocol] ~= nil then
        loadFuncTable[protocol](msg)
    end
    --最后设置红点数据
    self:LoadServerTips(msg, protocol)
    -- 处理notice
    for k, v in pairs(self.noticeMap) do
        if protocol == v.resp_def.id then
            v.ui_func(v.ui_class, msg, 0)
        end
    end
    -- 处理普通协议
    self:Visit_CB(result, protocol, msg)
    --Train:CheckProtocol(protocol) -- 新手引导检测
    
end

function ExecutePro:DoNetError( result, protocol )
    
    if self:DealRpgSenceError( result, protocol ) then
        return
    end

    self:Visit_CB(result, protocol, nil)
end

function ExecutePro:DealRpgSenceError( result, protocol )
    
    if result == EC.XG_LEAGUE_WAR_NOT_OPEN or  --联盟战异常处理
    result == EC.XG_LEAGUE_WAR_FINISH then
        if Gmgr.layerId == TableEnumLayerId.LAYER_LEAGUE_FIGHT then

            if GetUIByName("League_WarEndPop") ~= nil then
                return true
            end 
            if not self.tips_on then
                self.tips_on = true
                TipMgr:ShowConfirm(TextConfig_League.war_error_tips, self,  function()
                    StageSceneManager:ChangeScene(StageSceneLeague, function() self.tips_on = false end)
                end, 10)
            else
                return true
            end
        end
    end

    if result == EC.XSCENE_NOT_JION then  --黑暗大陆场景信息错误处理
        if Gmgr.layerId == TableEnumLayerId.LAYER_DARKLAND then

--            if GetUIByName("DarkLand_Choose") ~= nil then
--                return true
--            end 
            local msg = getErrorString(result)
            local function cb()
                local function cityCB()
                    PushUI("HXH_Wonderland")
                end
                StageSceneManager:ChangeScene(StageSceneCity, cityCB)
            end
            TipMgr:ShowConfirm(msg, self, cb)
        end
    end
    
    if result == EC.XG_SCENE_NOT_OPEN or result == EC.XG_SCENE_BOSS_DEAD then
        if Gmgr.layerId == TableEnumLayerId.LAYER_ZORKBOSS then
            local curScene = StageSceneManager:GetCurScene()
            if curScene.bEnding == true then
                return true
            end

            if GetUIByName("Zork_BossEnd") ~= nil then
                return true
            end 
            if not self.tips_on then
                self.tips_on = true 
                TipMgr:ShowConfirm(TextsConfig_WonderlandBoss.war_end_tips, self,  function()
                    StageSceneManager:ChangeScene(StageSceneCity, function() 
                        self.tips_on = false                         
                        Player.zorkBoss.inZorkBoss = false
                        PushUI("HXH_Wonderland")
                    end)
                end, 10)
            else
                return true
            end
        end
    end

    local function visit_func(host, msg, result)

        if result ~= EC.SUCCESS then
            if Gmgr.layerId == TableEnumLayerId.LAYER_LEAGUE_FIGHT and not self.tips_on then
                TipMgr:ShowConfirm(TextConfig_League.war_error_add_tips:format(getErrorString(result)), self,  function()
                    StageSceneManager:ChangeScene(StageSceneLeague, function() self.tips_on = false end)
                end, 10)
            elseif Gmgr.layerId == TableEnumLayerId.LAYER_WONDERLAND and not self.tips_on then
                TipMgr:ShowConfirm(TextConfig_League.war_error_add_tips:format(getErrorString(result)), self,  function()
                    StageSceneManager:ChangeScene(StageSceneCity, function()
                        self.tips_on = false 
                        Player.wonderland.inWonderland = false
                    end)
                end, 10)
            elseif Gmgr.layerId == TableEnumLayerId.LAYER_ZORKBOSS and not self.tips_on then
                 TipMgr:ShowConfirm(TextConfig_League.war_error_add_tips:format(getErrorString(result)), self,  function()
                    StageSceneManager:ChangeScene(StageSceneCity, function() 
                        self.tips_on = false 
                        Player.zorkBoss.inZorkBoss = false
                        PushUI("HXH_Wonderland")
                    end)
                end, 10)
            else
                self.tips_on = false 
            end
        else
            self.tips_on = false
            local scene = StageSceneManager:GetCurScene()
            if scene ~= nil and scene.ReConnetFun ~= nil then
                scene:ReConnetFun()
            end
        end
    end

    if result == EC.XG_SCENE_NOT_JOIN then
        if Gmgr.layerId == TableEnumLayerId.LAYER_LEAGUE_FIGHT and not self.tips_on then
            self.tips_on = true
            local req = ExecutePro:CreateMessage(LeagueWarEnterReqBody)
            ExecutePro:RegListener(self, visit_func, LeagueWarEnterRespBody)
            ExecutePro:ExecuteReq(req, LeagueWarEnterReqBody)
            return true
        elseif Gmgr.layerId == TableEnumLayerId.LAYER_WONDERLAND and not self.tips_on then
            self.tips_on = true
            local req = ExecutePro:CreateMessage(WonderlandEnterReqBody)
            req.id = Player.wonderland.wonderlandId
            ExecutePro:RegListener(self, visit_func, WonderlandEnterRespBody)
            ExecutePro:ExecuteReq(req, WonderlandEnterReqBody)
            return true
        elseif Gmgr.layerId == TableEnumLayerId.LAYER_ZORKBOSS and not self.tips_on and Player.zorkBoss.inZorkBoss == true then
            self.tips_on = true
            local curScene = StageSceneManager:GetCurScene()
            local req = ExecutePro:CreateMessage(BossEntryReqBody)
            req.scene_x = curScene.playerLeader.moveDistance
            req.scene_y = curScene.playerLeader.verDistance
            ExecutePro:RegListener(self, visit_func, BossEntryRespBody)
            ExecutePro:ExecuteReq(req, BossEntryReqBody)
            return true
        end
    end
    return false
end

function ExecutePro:Visit_CB(result, protocol, msg)
    self.listener = {}
    local delValue = {}
    for k, v in pairs(self.listenerMap) do
        if v.resp_def ~= nil and v.resp_def.id == protocol then
            self.listenerMap[k] = nil
            table.insert(delValue,v)
        end
    end
    for i,v in ipairs(delValue) do
        v.ui_func(v.ui_class, msg, result)
    end
    self:clearSave(protocol)
end

function ExecutePro:SimulateNetError(errorCode)
    CLuaBridge:CloseServer()
    ExecutePro:NetError(errorCode)
end

-- c call
function ExecutePro:NetError(errorCode)
    local function dealEvent()
        -- 断线统一处理
        if Gmgr.bInLoading == true then
            Gmgr.bDisconnectNet = true
        elseif Gmgr:getLayerId() == TableEnumLayerId.LAYER_LOGIN then
            GameCommon:ShowMessage(TextsConfig_Login.login_failed, false)
            Gmgr.bReturnLogin = true
        elseif Gmgr:bInAIFightType() == 0 then -- and next(Player.roleInfo) ~= nil
            if Gmgr.isAnnounceShow == true then
                Gmgr.bDisconnectNet = true
            else
                -- GameCommon:ShowReLogin()
                self:Reconnect_Req()
            end
        elseif Gmgr:bInAIFightType() == 1 then
            TipMgr:ShowConfirm(TextsConfig_Reconnect.disconnect, self, self.ConfirmCB, 10)
        elseif Gmgr:bInAIFightType() == 2 then
            -- GameCommon:ShowReLogin()
            self:Reconnect_Req()
        elseif Gmgr:bInAIFightType() == 3 then
            -- GameCommon:ShowReLogin()
            self:Reconnect_Req()
        elseif Gmgr:bInAIFightType() == 4 then
            -- GameCommon:ShowReLogin()
            self:Reconnect_Req()
        elseif Gmgr:bInAIFightType() == 5 then
            Gmgr.bDisconnectNet = true
            TipMgr:ShowConfirm(TextsConfig_Reconnect.disconnect, self, self.ConfirmCB, 10)
        else
            Gmgr.bDisconnectNet = true
        end
        self.listener = {}
    end

    -- 网络故障，取消事件锁定
    Teach:Reset()
    GameCommon:Unlock()
    if errorCode == ConstantConfig_XSockServer.DISCONNECTED then
        dealEvent()
    elseif errorCode == ConstantConfig_XSockServer.TIMEOUT then
        -- 监听者处理超时
        local listener = self.listener
        if listener.ui_class ~= nil and listener.ui_class.HandleNetError ~= nil then
            -- 删除listener
            self.listener = {}
            listener.ui_class.HandleNetError(listener.ui_class, errorCode)
            return
        end
        local bHandle = false
        for k, v in pairs(self.noticeMap) do
            if v.ui_class.HandleNetError ~= nil then
                v.ui_class.HandleNetError(v.ui_class, errorCode)
                bHandle = true
            end
        end
        if bHandle == false then
            CLuaBridge:CloseServer()
            -- GameCommon:ShowMessage(TextsConfig_Reconnect.timeout)
            dealEvent()
        end
    end
end

function ExecutePro:LoadServerData(msg)
    cclog("--- LoadServerData start ---")
    if msg.gameInfo ~= nil then      
        local infos = msg.gameInfo
        local count = 0

        count = table.getn(infos.baseInfo)
        if infos.baseInfo ~= nil and count > 0 then
            cclog("load baseInfo")
            self:LoadServerData_BaseInfo(infos.baseInfo[count])    -- 1角色基础数据(取最后一个元素)
        end

        count = table.getn(infos.mixUnitInfo)
        if infos.mixUnitInfo ~= nil and count > 0 then
            Player.mixUnitInfo = infos.mixUnitInfo[count]   -- 2数据杂项(取最后一个元素)
        end

--        count = table.getn(infos.monthInfos)
--        if infos.monthInfos ~= nil and count > 0 then
--            cclog("load monthInfo")
--            Player.monthInfo = infos.monthInfos             -- 3包月信息(覆盖)
--        end

        count = table.getn(infos.signInfo)
        if infos.signInfo ~= nil and count > 0 then
            cclog("load signInfo")
            Player.signInfo = infos.signInfo[count]         -- 4签到信息(取最后一个元素)
        end

        count = table.getn(infos.goodsInfo)
        if infos.goodsInfo ~= nil and count > 0 then
            cclog("load goodsInfo")
            self:LoadServerData_GoodsInfo(infos.goodsInfo)  -- 5物品信息(不覆盖)
        end

        count = table.getn(infos.delGoods)
        if infos.delGoods ~= nil and count > 0 then
            cclog("load delGoods")
            self:LoadServerData_DelGoods(infos.delGoods)    --6删除物品(删除没有的物品Id)
        end

--        count = table.getn(infos.delGiftIndexs)
--        if infos.delGiftIndexs ~= nil and count > 0 then
--            cclog("load delGifts")
--            self:LoadServerData_DelGifts(infos.delGiftIndexs)    --6删除礼包(删除没有的礼包index)
--        end

        count = table.getn(infos.licenceInfo)
        if infos.licenceInfo ~= nil and count > 0 then
            cclog("load vipInfo")
            Player.vipInfo = infos.licenceInfo[count]           -- 7VIP信息(取最后一个元素)
        end

        count = table.getn(infos.generals)
        if infos.generals ~= nil and count > 0 then
            cclog("load generals")
            self:LoadServerData_Generals(infos.generals)    -- 10武将信息(不覆盖)
        end

        count = table.getn(infos.mobInfos)
        if infos.mobInfos ~= nil and count > 0 then
            cclog("load mobInfos")
            self:LoadServerData_MobInfos(infos.mobInfos)    -- 11普通怪物信息(不覆盖)
        end

        count = table.getn(infos.instanceInfo)
        if infos.instanceInfo ~= nil and count > 0 then
            cclog("load instanceInfo")
            self:LoadServerData_InstanceInfo(infos.instanceInfo[count]) -- 12副本其他信息(取最后一个元素)
        end

        count = table.getn(infos.towerInfo)
        if infos.towerInfo ~= nil and count > 0 then
            cclog("load towerInfo")
            self:LoadServerData_TowerInfo(infos.towerInfo[count])   --13爬塔信息(取最后一个元素)
        end

        count = table.getn(infos.advisers)
        if infos.advisers ~= nil and count > 0 then
            cclog("load advisers")
            self:LoadServerData_Advisers(infos.advisers)      -- 14军师信息(不覆盖)
        end

        count = table.getn(infos.formations)
        if infos.formations ~= nil and count > 0 then
            cclog("load formations")
            self:LoadServerData_Formations(infos.formations) -- 16阵型信息(不覆盖)
        end

        count = table.getn(infos.progresses)
        if infos.progresses ~= nil and count > 0 then
            cclog("load progresses")
            self:LoadServerData_Progresses(infos.progresses) --17进程队列(不覆盖)
        end

        -- count = table.getn(infos.mineInfo)
        -- if infos.mineInfo ~= nil and count > 0 then
        --     cclog("load mineInfo")
        --     Player.mineInfo = infos.mineInfo[count]         -- 18采矿信息(取最后一个元素)
        -- end

        count = table.getn(infos.memberInfo)
        if infos.memberInfo ~= nil and count > 0 then
            cclog("load memberInfo")
            Player.leagueMember = infos.memberInfo[count]       -- 19联盟个人信息(取最后一个元素)
        end

        count = table.getn(infos.wantedInfo)                -- 20通缉令信息(取最后一个)
        if infos.wantedInfo ~= nil and count > 0 then
            cclog("load wantedInfo")
            --self:LoadServerData_WantedInfo(infos.wantedInfo)
            Player.wantedInfo = infos.wantedInfo[count]
        end

        count = table.getn(infos.activities)                -- 21所有活动信息(不覆盖)
        if infos.activities ~= nil and count > 0 then
            cclog("load activityInfo")
            self:LoadServerData_ActivitiesInfo(infos.activities)
        end

--        count = table.getn(infos.otherAttri)
--        if infos.otherAttri ~= nil and count > 0 then
--            cclog("load otherAttri")
--            Player.otherAttri = infos.otherAttri[count]     -- 22角色属性(取最后一个元素)
--        end

		count = table.getn(infos.payInfo)
		if infos.payInfo ~= nil and count > 0 then
			cclog("load payInfo")
			Player.payInfo = infos.payInfo[count]     -- 充值信息(取最后一个元素)
		end

		count = table.getn(infos.permitInfo)
		if infos.permitInfo ~= nil and count > 0 then
			cclog("load permitInfo")
			Player.permitInfo = infos.permitInfo[count]     -- 通行证信息(取最后一个元素)
		end

		count = table.getn(infos.missionGather)
		if infos.missionGather ~= nil and count > 0 then
			cclog("load missionGather")
            self:LoadServerData_MissionGather(infos.missionGather)
			Player.missionGather = infos.missionGather[count]     --任务信息(不覆盖)
		end

        count = table.getn(infos.missionInfo)
        if infos.missionInfo ~= nil and count > 0 then
            cclog("load mission Info")
            Player.missionInfo = infos.missionInfo[count]  --9其他任务信息(取最后一个元素)
            self:LoadServerData_MissionInfo(infos.missionInfo[count])
        end

		count = table.getn(infos.sprintInfo)
		if infos.sprintInfo ~= nil and count > 0 then
			cclog("load sprintInfo")
			Player.sprintInfo = infos.sprintInfo[count]     -- 圣泉(取最后一个元素)
		end
		
		--count = table.getn(infos.contendInfo)
		--if infos.contendInfo ~= nil and count > 0 then
		--    cclog("load contendInfo")
		--    Player.contendInfo = infos.contendInfo[count]     -- 32强(取最后一个元素)
		--end

		count = table.getn(infos.lotteryInfo)
		if infos.lotteryInfo ~= nil and count > 0 then
			cclog("load lotteryInfo")
			Player.lotteryInfo = infos.lotteryInfo[count]     -- 抽奖信息(取最后一个元素)
		end

		count = table.getn(infos.sharedInfo)
		if infos.sharedInfo ~= nil and count > 0 then
			cclog("load sharedInfo")
			Player.sharedInfo = infos.sharedInfo[count]     -- 分享信息(取最后一个元素)
		end

		count = table.getn(infos.teachInfo)
		if infos.teachInfo ~= nil and count > 0 then
			cclog("load teachInfo")
			Player.teachInfo = infos.teachInfo[count]     --教学相关(取最后一个元素)
            Teach.nServerPart = Player.teachInfo.teachItems
		end

--        count = table.getn(infos.missionInfo)
--        if infos.missionActive ~= nil and count > 0 then
--            cclog("load active Info")
--            Player.missionActive = infos.missionInfo[count]   -- 其他任务信息(取最后一个元素)
--        end

		count = table.getn(infos.missionItems)
		if infos.missionItems ~= nil and count > 0 then
			cclog("load missionItemsInfo")
			Player.missionItemsInfo = infos.missionItems     -- 其他任务信息(取最后一个元素)
            self:LoadServerData_MissionItems()
		end

--		count = table.getn(infos.artifacts)
--		if infos.artifacts ~= nil and count > 0 then
--			cclog("load artifacts")
--			self:LoadServerData_Artifacts(infos.artifacts)
--		end

--        count = table.getn(infos.contendInfo)
--        if infos.contendInfo ~= nil and count > 0 then              --23.群雄争霸信息(覆盖)
--            cclog("load contend")
--            if Player.contendInfoOld == nil then
--                Player.contendInfoOld = infos.contendInfo[1]
--            end
--            Player.contendInfo = infos.contendInfo[1]
--        end

        count = table.getn(infos.potatos)
        if infos.potatos ~= nil and count > 0 then              --24.宝物信息(不覆盖)
            cclog("load activityInfo")
            self:LoadServerData_PotatoInfo(infos.potatos)
        end

        count = table.getn(infos.picIds)
		if infos.picIds ~= nil and count > 0 then
			cclog("load picIds")
			Player.picIds = infos.picIds     -- 23.头像列表(覆盖)
		end

        count = table.getn(infos.picFrameIds)
		if infos.picFrameIds ~= nil and count > 0 then
			cclog("load picFrameIds")
			Player.picFrameIds = infos.picFrameIds     -- 24.头像框列表(覆盖)
		end

        count = table.getn(infos.titleIds)
		if infos.titleIds ~= nil and count > 0 then
			cclog("load titleIds")
			Player.titleIds = infos.titleIds     -- 25.称号列表(覆盖)
		end

        count = table.getn(infos.haloIds)
		if infos.haloIds ~= nil and count > 0 then
			cclog("load haloIds")
			Player.haloIds = infos.haloIds     -- 27.光环列表(覆盖)
		end

        count = table.getn(infos.generalFashion)
		if infos.generalFashion ~= nil and count > 0 then
			cclog("load generalFashion")
			Player.generalFashion = infos.generalFashion[count]     -- 34.武将形象(取最后一个元素)
		end
        

        if infos.potatos ~= nil then              -- 标识卡片“新”
            if Player.newCardExceptEquip.sysCardTime == 0 then
                Player.newCardExceptEquip.sysCardTime = Player.newCardExceptEquip.sysCardTime + 1
                for k,v in ipairs(infos.potatos) do
                    if v.index > Player.newCardExceptEquip.maxPocketIndex then
                        Player.newCardExceptEquip.maxPocketIndex = v.index
                    end
                end               
            end
        end

        --count = table.getn(infos.giftInfos)

        if infos.giftInfos ~= nil and count > 0 then              --24.礼包信息(不覆盖)
--            -- 增量加载礼包信息
--            for i = 1, table.getn(infos.giftInfos) do
--                local info, index = table.findr(Player.payInfo.giftInfos, function(k, v)
--                    return v.index == infos.giftInfos[i].index and v.gift_index == infos.giftInfos[i].gift_index
--                end)
--                if info and index then
--                    Player.payInfo.giftInfos[index] = infos.giftInfos[i]      
--                else
--                    table.insert(Player.payInfo.giftInfos, infos.giftInfos[i])           
--                end
--            end
            Player.giftInfos = {}
            self:LoadServerData_GiftInfos(infos.giftInfos)

            cclog("-------------------------- Gift Lose ---------------------")
            for k,v in ipairs(infos.giftInfos) do
                if giftdb.Instance_item(v.gift_index) ~= nil then
                    table.insert(Player.giftInfos, v)
                end
            end
            cclog("-------------------------- Gift Lose ---------------------")

        elseif Player.gift_num == -1 then
            if infos.giftInfos ~= nil then 
                self:LoadServerData_GiftInfos(infos.giftInfos)
            end
        end

        count = table.getn(infos.getGoods)
        if infos.getGoods ~= nil then
            cclog("load getGoods")
            Player.getGoods = infos.getGoods            -- 物品获得信息
        end

        
        count = table.getn(infos.petInfo)
        if infos.petInfo ~= nil and count > 0 then
            cclog("load advisers")
            self:LoadServerData_PetInfo(infos.petInfo)      -- 28宠物信息(不覆盖)
        end

        if infos.generalHistoryIds ~= nil and #infos.generalHistoryIds > 0 then
            Player.pokedexlistIndex={}
            if Player.generalHistoryIds ~= nil then
                if #Player.generalHistoryIds == #infos.generalHistoryIds or Device.isReviewSwitch then
                    Player.bPokedex=false
                else
                    Player.bPokedex=true
                    for kk,vv in pairs(infos.generalHistoryIds) do
                        local IsHave=table.findf(Player.generalHistoryIds,function(k,v)
                            return  v==vv
                        end)

                        if IsHave==false then
                            table.insert(Player.pokedexlistIndex,vv)
                        end
                    end
                end
            end
            Player.generalHistoryIds = infos.generalHistoryIds  -- 26猎人图鉴信息
        end

        if infos.potatoHistoryIds ~= nil and #infos.potatoHistoryIds > 0 then
            Player.potatoHistoryIds = infos.potatoHistoryIds  -- 27卡片图鉴
        end

--         count = table.getn(infos.vipInfo)
--        if infos.vipInfo ~= nil and count > 0 then
--            cclog("load vipInfo")
--            Player.lowVipInfo = infos.vipInfo[count]          -- 28vip信息(取最后一个元素)
--        end

    elseif msg.chatinfos ~= nil then
        local infos = msg.chatinfos
        self:LoadServerData_ChatInfos(infos)

        -- Only light chat badge if genuine non-radar chat messages remain
        if #infos > 0 then
            Tips.SetTipsOfId(Tips.TAG.CHAT)
        end
    end
    cclog("--- LoadServerData end ---")
end

function ExecutePro:LoadServerData_ChatInfos(data)
    -- 数据调整，丢弃过多的聊天信息
    local cnt_cur = #Player.chatInfos
    local cnt_add = 0
    --去除content_type为client_chat_role_6的信息 by leiye
    --去除屏蔽的玩家
    local ik = 1
    while ik <= #data do
        if data[ik].content_type == "client_radar_json" then
            local raw = tostring(data[ik].content or "")
            local jmod = json or require("scripts/engine/json")
            local ok, decoded = pcall(function() return jmod.decode(raw) end)
            if ok and type(decoded) == "table" then
                _G.RadarLeagueData = decoded
                if type(_G.OnRadarDataReceived) == "function" then
                    pcall(_G.OnRadarDataReceived, decoded)
                end
            end
            table.remove(data, ik)
        elseif data[ik].content_type == "client_chat_role_6" or table.findk( Player.chatShieldTbl, data[ik].sender_id ) ~= -1 then
            table.remove(data, ik)
        else
            ik = ik + 1
        end
    end

    for i = 1, table.getn(data) do
--        if data[i].type == EChatType.CHAT_TYPE_ANNOUNCEMENT then
--            -- do nth
--        else
            cnt_add = cnt_add + 1
--        end
    end
    if cnt_cur + cnt_add > 100 then
        local cnt_dt = cnt_cur + cnt_add - 100
        for i = 1, cnt_dt do
            table.remove(Player.chatInfos, 1)
        end
    end


    Player.bAddChats = false
    Player.leagueWar.bChatAdd = false
    Player.wonderland.bChatAdd = false
    Player.zorkBoss.bChatAdd = false
    Player.zork.bChatAdd = false
    for i = 1, table.getn(data) do
        if data[i].type == EChatType.CHAT_TYPE_ANNOUNCEMENT then
            -- todo deal with announce

        else
            table.insert(Player.chatInfos, data[i])      
            if data[i].type ~= EChatType.CHAT_CHANNEL_TYPE_WANTED                      
            and data[i].type ~= EChatType.CHAT_CHANNEL_TYPE_CHEST
            and data[i].type ~= EChatType.CHAT_CHANNEL_TYPE_SCENE_SYSTEM
            then
                Player:AddMiniChatInfo(data[i])
                Player.bAddChats = true
            elseif data[i].type == EChatType.CHAT_CHANNEL_TYPE_SCENE then
                -- 要区分场景id，看是否添加到mini界面 
                if Gmgr.layerId == TableEnumLayerId.LAYER_ZORK or Gmgr.layerId == TableEnumLayerId.LAYER_ZORKBOSS 
                    or Gmgr.layerId == TableEnumLayerId.LAYER_LEAGUE_FIGHT or Gmgr.layerId == TableEnumLayerId.LAYER_WONDERLAND then
                    Player:AddMiniChatInfo(data[i])
                    Player.bAddChats = true
                end
            end

            if data[i].type == EChatType.CHAT_TYPE_WORLD or data[i].type == CHAT_TYPE_SYSTEM then
--                Player.chatInfoCnt[2] =  1
--                Player.chatInfoCnt[1] =  1
            elseif data[i].type == EChatType.CHAT_TYPE_LEAGUE then
                Player.chatInfoCnt[3] =  1
--                Player.chatInfoCnt[1] =  1
                table.insert(Player.chatInfosScene, data[i])
--            elseif data[i].type == EChatType.CHAT_TYPE_PERSONAL then
--                Player.chatInfoCnt[4] =  1
--                Player.chatInfoCnt[1] =  1
            elseif data[i].type == EChatType.CHAT_TYPE_PERSONAL and data[i].receiver_id == Player.baseInfo.id then
                Player.chatInfoCnt[4] =  1
--            [[
--            elseif data[i].type == EChatType.CHAT_CHANNEL_TYPE_SCENE_SYSTEM then
--                Player.chatInfoCnt[4] = Player.chatInfoCnt[4] + 1   
--            ]]   
--            elseif data[i].type == EChatType.CHAT_CHANNEL_TYPE_SCENE_SYSTEM then
--                if data[i].show_uid == Player.zorkBoss.serverSceneId then
--                    Player:AddZorkBossChatInfo(data[i])
--                    Player.zorkBoss.bChatAdd = true
--                elseif data[i].uid == Player.wonderland.serverSceneId then
--                    Player:AddWonderlandChatInfo(data[i])
--                    Player.wonderland.bChatAdd = true
--                elseif data[i].uid == Player.leagueWar.serverSceneId then
--                    Player:AddLeagueWarChatInfo(data[i])
--                    Player.leagueWar.bChatAdd = true
--                end
            end          
        end
    end
end

function ExecutePro:LoadServerData_BaseInfo(data)
           
    -- 初始化
    if next(Player.baseInfo_pre) then
        local level_pre = Player.baseInfo_pre.level --角色等级
        local lowvipLevel = Player.baseInfo_pre.vipLevel --vip 等级
        Player.baseInfo_pre = table.copy(Player.baseInfo)
        if Player.canSyncLevel == false then
            Player.baseInfo_pre.level = level_pre
            Player.baseInfo_pre.lowvipLevel = lowvipLevel_pre
        end
    else
        Player.baseInfo_pre = data
        
        -- 首次登陆4级以上判定为老玩家（乐变分包）
        if data.level > 4 and CHelpTool.setOldPlayerLB ~= nil then
            CHelpTool:setOldPlayerLB()
        end
    end
     --充值之前VIP星耀等级
    local tbl= CSV:GetTable(StringConfig_Table.vipWeal)
    local chargeListPre={}
    local vipLevelPre=nil
    for kk,vv in pairs(tbl) do 
        if Player.payInfo_pre.chargeToken ~= nil and  Player.payInfo_pre.chargeToken >=vv.sum then 
             table.insert(chargeListPre,vv)  
        end 
    end 
    local vipLevelPre=#chargeListPre-1

    -- 本服格斗排行暂存
    local ladderRank = Player.baseInfo.ladderRank or 0
    local ladderMax  = Player.baseInfo.ladderMax or 0

    -- 角色基础数据(取最后一个元素)
    Player.baseInfo = data

    if data.ladderRank == 0 then
        Player.baseInfo.ladderRank = ladderRank
    end

    if data.ladderMax == 0 then
        Player.baseInfo.ladderMax = ladderMax
    end

    -- 检测分享
    if next(Player.baseInfo_pre) then
        if Player.payInfo_pre.vipLevel ~= nil and Player.payInfo_pre.vipLevel + 1 == data.vipLevel then
            TipMgr:CheckShareFB( EFacebookType.FACEBOOK_TYPE_VIP, data.vipLevel )
        end
    end

    -- 检测Vip等级是否发生变化，用来显示至尊星耀红点
    if next(Player.baseInfo_pre) then
        if Player.payInfo_pre.vipLevel ~= nil and Player.payInfo_pre.vipLevel + 1 == data.vipLevel then
            Player.lowVipLevel = true
            Player.lowVipLevelNum  = Player.lowVipLevelNum + 1 
        end
    end


    -- 设置资源映射到物品表
    local _tbl_res = CSV:GetTable(StringConfig_Table.itemRes)
    for k, v in pairs(_tbl_res) do
        Player.goodsMap[v.id].count = Player.baseInfo[v.tag]
    end

    -- 角色信息变化相关的量，如伏牛寨的当前怪
    for i = EInstanceType.MONEY, EInstanceType.EXP do
        Player.curInstances[i].curMobID = Player.baseInfo.level + i * 100000
    end


    --充值之后VIP星耀等级
    local chargeList={}
    for kk,vv in pairs(tbl) do 
        if Player.payInfo.chargeToken ~= nil and Player.payInfo.chargeToken >=vv.sum then 
             table.insert(chargeList,vv)  
        end 
    end 
    local vipLevel =#chargeList-1

    --判断星耀等级是否变化
    if vipLevel~=vipLevelPre then 
        Player.VipLevel =true
    end

    -- 体力回满推送
    PushNotice:PowerFull()
    insdb.FreshData()
end


function ExecutePro:LoadServerData_GoodsInfo(data)

    for i = 1, table.getn(data) do
        local bFind = false
        for j = 1, table.getn(Player.goodsInfo) do
            if data[i].goodsId == Player.goodsInfo[j].goodsId and not bFind then
                cclog("modified goods_id = "..data[i].goodsId)
                bFind = true
                Player.goodsInfo[j] = data[i]
            end
        end
        if not bFind then
            cclog("add goods_id = "..data[i].goodsId)
            table.insert(Player.goodsInfo, data[i])
        end
    end


    for i,goodsId in pairs(EGoodsId) do
        Player.OwnResource_pre[goodsId] = Player.OwnResource[goodsId]
    end
    --商店资源赋值
    for v, k in pairs(data) do
        for i,goodsId in pairs(EGoodsId) do
            if k.goodsId == goodsId then 
                Player.OwnResource[goodsId] = k.count
            end
        end
    end

    -- map with goodsId
    for v, k in pairs(Player.goodsInfo) do
        Player.goodsMap[k.goodsId] = k
    end

    -- 升星教学检测
    Teach:CheckDstTeach(teachBattle.teachPartID_STARUP)
end

function ExecutePro:LoadServerData_DelGoods(data)

    for i = 1, table.getn(data) do
        for j = 1, table.getn(Player.goodsInfo) do
            if data[i] == Player.goodsInfo[j].goodsId then
                cclog("remove goods_id = "..data[i])
                table.remove(Player.goodsInfo, j)
                
                -- map set 0
                Player.goodsMap[data[i]].count = 0
                break 
            end
        end
    end
end

function ExecutePro:LoadServerData_DelGifts(data)

    for i = 1, table.getn(data) do
        for j = 1, table.getn(Player.giftInfos) do
            if data[i] == Player.giftInfos[j].index then
                cclog("remove goods_id = "..data[i])
                table.remove(Player.giftInfos, j)
                
                break 
            end
        end
    end

    for i = 1, table.getn(data) do
        for j = 1, table.getn(Player.gift_pre) do
            if data[i] == Player.gift_pre[j].index then
                cclog("remove goods_id = "..data[i])
                table.remove(Player.gift_pre, j)
                
                break 
            end
        end
    end
end

function ExecutePro:LoadServerData_MissionGather(data)
    for _,v in ipairs(data) do
		for _, vv in ipairs(v.missions) do
			if missiondb.IsInTbl(vv.missionId) then
				-- 更新 MissionItem状态
				missiondb.SetMissionIdComplete( vv.missionId )
				Player.missionMap[vv.missionId] = vv
			end
		end
	end
end

function ExecutePro:LoadServerData_MissionInfo(data)
    for _,v in ipairs(Player.missionInfo.finishIds) do
		if Player.missionMap[v].isFinish == false then
			Player.missionMap[v].isFinish = true
			-- 更新 MissionItem状态
			missiondb.SetMissionIdComplete( v )
		end
	end
end

function ExecutePro:LoadServerData_MissionItems(data)
    for _,v in ipairs(Player.missionItemsInfo) do
		if missiondb.IsInTbl(v.missionId) then
			-- 更新 MissionItem状态
			missiondb.SetMissionIdComplete( v.missionId )
			Player.missionMap[v.missionId] = v
		end
	end
end

function ExecutePro:LoadServerData_Generals(data)
 
    for i = 1, table.getn(data) do
        local bFind = false
        for j = 1, table.getn(Player.generals) do
            if Player.generals[j].general_id == data[i].general_id and not bFind then
                cclog("modified general_id = "..data[i].general_id)
                bFind = true
                Player.generals[j] = data[i]
            end
        end
        if not bFind then
            cclog("add general_id = "..data[i].general_id)
            table.insert(Player.generals, data[i])
        end
    end

    -- to map
    for i = 1, table.getn(data) do
        Player.generalsMap[data[i].general_id] = data[i]
        if data[i].general_id >= common.general_id_to_index_multiple and Player.generalsMap[gnrdb.getGeneralId(data[i].general_id)] ~= nil then
             Player.generalsMap[gnrdb.getGeneralId(data[i].general_id)] = nil
        end
    end

    for kk,vv in pairs(data) do
        for pk,pv in ipairs(vv.potatoInfo) do
            vv.potatoInfo[pk].cStatus = Enum.PotatoStatus.host
            vv.potatoInfo[pk].cHostId = vv.general_id
            --Player.potatoGeneral[vv.general_id] = vv.potatoInfo[1]
        end
--        if next(vv.potatoInfo) then
--            vv.potatoInfo[1].cStatus = Enum.PotatoStatus.host
--            vv.potatoInfo[1].cHostId = vv.general_id
--            Player.potatoGeneral[vv.general_id] = vv.potatoInfo[1]
--        elseif next(Player.potatoGeneral) and Player.potatoGeneral[vv.general_id] ~= nil then
--            Player.potatoGeneral[vv.general_id] = nil
--        end
    end
   
end

function ExecutePro:LoadServerDataDelete_Generals(data)
    Player.generals = {}
    for i = 1, table.getn(data) do
        Player.generals[i] = data[i]
    end

    -- to map
    Player.generalsMap = {}
    for i = 1, table.getn(data) do
        Player.generalsMap[data[i].general_id] = data[i]
    end

    for v, k in pairsBykeys(CSV:GetTable(StringConfig_Table.baseGeneral)) do
        local general   = create_msg(GeneralInfo)
        general.def     = nil
        general.general_id = k.general_id
        local find = table.findf(Player.generalsMap,function(kk,vv)
            return kk % common.general_id_to_index_multiple == k    
        end)
        if not find then
            Player.generalsMap[k.general_id] = general
        end
    end

   
end

function ExecutePro:LoadServerData_Advisers(data)

    for i = 1, table.getn(data) do
        local bFind = false
        for j = 1, table.getn(Player.advisers) do
            if Player.advisers[j].adviserId == data[i].adviserId and not bFind then
                cclog("modified adviserId = "..data[i].adviserId)
                bFind = true
                Player.advisers[j] = data[i]
            end
        end
        if not bFind then
            cclog("add adviserId = "..data[i].adviserId)
            table.insert(Player.advisers, data[i])
        end
    end

    -- to map
    for i = 1, table.getn(data) do
        Player.advisersMap[data[i].adviserId] = data[i]
    end
end

function ExecutePro:LoadServerData_InstanceInfo(data)

    Player.instanceInfo = data
    -- 副本奖励领取状态
    Player.rewardMap = {}
    -- 普通副本
    Player.rewardMap[EInstanceType.NORMAL] = {}
    for i = 1, table.getn(data.normalReward) do
        Player.rewardMap[EInstanceType.NORMAL][data.normalReward[i].instanceId] = data.normalReward[i]
    end
    -- 精英副本
    Player.rewardMap[EInstanceType.ELITE] = {}
    for i = 1, table.getn(data.eliteReward) do
        Player.rewardMap[EInstanceType.ELITE][data.eliteReward[i].instanceId] = data.eliteReward[i]
    end

    --处理伏牛寨cd时间
    Player:loadBastilleTime()
    Player.bCompleted = true
end

function ExecutePro:LoadServerData_TowerInfo(data)
   

    Player.towerInfo = data
    Player.bCompleted = true 

end

function ExecutePro:LoadServerData_MobInfos(data)
    for i = 1, table.getn(data) do
        local bFind = false
        for j = 1, table.getn(Player.mobInfos) do
            if Player.mobInfos[j].mobId == data[i].mobId and not bFind then
                bFind = true
                cclog("modified mobInfo id = "..data[i].mobId)
                Player.mobInfos[j] = data[i]
            end
        end
        if not bFind then
            cclog("added mobInfo id = "..data[i].mobId)
            table.insert(Player.mobInfos, data[i])
        end
    end
    
    insdb.FreshData()
end

function ExecutePro:LoadServerData_Formations(data)
    Player.formations = data
    for i = 1, table.getn(data) do
        Player:EliminateRepeatGel( data[i] )
        if data[i].formationType == EFormationType.FORMATION_TYPE_CONTEND then --联赛阵型
            local bFind = false
            for k, v in pairs(Player.formatsDefine) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsDefine[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsDefine[data[i].formationIndex] = data[i]
            end
        elseif data[i].formationType == EFormationType.FORMATION_TYPE_CRAFT_DEFENCE then --跨服战阵型
            local bFind = false
            for k, v in pairs(Player.formatsSingleDefine) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsSingleDefine[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsSingleDefine[data[i].formationIndex] = data[i]
            end
        elseif data[i].formationType == EFormationType.FORMATION_TYPE_CONTEND_DEFENCE then --精英争霸阵型
            local bFind = false
            for k, v in pairs(Player.formatsElitePvpDefense) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsElitePvpDefense[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsElitePvpDefense[data[i].formationIndex] = data[i]
            end
        elseif data[i].formationType == EFormationType.FORMATION_TYPE_GROUP_ATTACK then --跨服战阵型
            local bFind = false
            for k, v in pairs(Player.formatsGroupFight) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsGroupFight[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsGroupFight[data[i].formationIndex] = data[i]
            end
        elseif data[i].formationType == EFormationType.FORMATION_TYPE_MATCH_DEFENSE then --跨服战阵型
            local bFind = false
            for k, v in pairs(Player.formatsMatchDefine) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsMatchDefine[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsMatchDefine[data[i].formationIndex] = data[i]
            end
        elseif data[i].formationType == EFormationType.FORMATION_TYPE_SPRING_DEFENSE then --圣泉
            local bFind = false
            for k, v in pairs(Player.formatsWaterDefind) do
                if k == data[i].formationIndex and not bFind then
                    bFind = true
                    Player.formatsWaterDefind[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsWaterDefind[data[i].formationIndex] = data[i]
            end
        else
            -- 服务器保存的阵型
            local bFind = false
            for k, v in pairs(Player.formatsServer) do
                if k == data[i].formationType and not bFind then
                    bFind = true
                    Player.formatsServer[k] = data[i]
                end
            end
            if not bFind then
                Player.formatsServer[data[i].formationType] = data[i]
            end
        end
    end
    -- 同步formatsServer到本地阵型中
    local tblIndex = {"generals", "reserves", "supports"}
    for k, v in pairs(Player.formatsServer) do
        for kk, vv in pairs(Player.curFormations) do
            if kk == k then
                -- 只赋值对应位置的值,服务器初始化时,无武将的位置是不传值的,不覆盖客户端的阵型值,避免出现阵型人数不对的情况
                for i = 1, table.getn(tblIndex) do
                    local idx = tblIndex[i]
                    for j = 1, table.getn(v[idx]) do
                        Player.curFormations[kk][idx][j] = v[idx][j]
                    end
                end

                -- Player.curFormations[kk] = v
            end
        end
    end
end

function ExecutePro:LoadServerData_Progresses(data) -- 未测试
    local tblProcess = CSV:GetTable(StringConfig_Table.process)
    for i = 1, table.getn(data) do
        -- progresses
        local bFind = false
        for j = 1, table.getn(Player.progresses) do
            if Player.progresses[j].type == data[i].type and Player.progresses[j].index == data[i].index and not bFind then
                bFind = true
                cclog("modified progresses info type = "..data[i].type)
                Player.progresses[j] = data[i]
            end
        end
        if bFind == false then
            cclog("added progresses info type = "..data[i].type)
            table.insert(Player.progresses, data[i])
        end
        -- progressMap
        if tblProcess[data[i].type] == nil then
            cclog("--------------error---------------")
            cclog("new process type, please update table_process")
        else
            if tblProcess[data[i].type].is_only == 1 then
                Player.progressMap[data[i].type] = data[i]
            else
                if Player.progressMap[data[i].type] == nil then
                    Player.progressMap[data[i].type] = {}
                end
                Player.progressMap[data[i].type][data[i].index] = data[i]
            end
        end
    end
end

function ExecutePro:LoadServerData_WantedInfo(data)

    --根据难度保存
    for i = 1, table.getn(data) do
        local wantedDiffInfo = data[i]
        local diff = wantedDiffInfo.wanted_id % 10000
        Player.wantedInfo[1] = wantedDiffInfo

        -- 加载章节信息
        for j = 1, #wantedDiffInfo.stageInfos do
            stagedb.Insert(wantedDiffInfo.stageInfos[j].stageInfo)
        end
        -- 加载武将信息
        Player.wantedGelsMap[diff] = {}
        for j = 1, #wantedDiffInfo.generalsCur do
            Player.wantedGelsMap[diff][ wantedDiffInfo.generalsCur[j].monster_id ] = wantedDiffInfo.generalsCur[j]
        end
    end
    Player.bCompleted = true
end

function ExecutePro:LoadServerData_ActivitiesInfo(data)
    -- 增量加载活动信息
    for i = 1, table.getn(data) do
        local info, index = table.findr(Player.activities, function(k, v)
            return v.type == data[i].type and v.index == data[i].index
        end)
        if info and index then
            cclog("modified activities t,y= "..data[i].type..","..data[i].index)
            Player.activities[index] = data[i]
        else
            cclog("add activities t,y = "..data[i].type..","..data[i].index)
            table.insert(Player.activities, data[i])
        end
    end

    -- 补充开服活动
    self:Fix_Activity()
end

function ExecutePro:LoadServerData_GiftInfo(data)
    -- 增量加载礼包信息
--    for i = 1, table.getn(data) do
--        local info, index = table.findr(Player.payInfo.giftInfos, function(k, v)
--            return v.index == data[i].index and v.gift_index == data[i].gift_index
--        end)
--        if info and index then
--            cclog("modified gifts t,y= "..data[i].index..","..data[i].index)
--            Player.payInfo.giftInfos[index] = data[i]
--            Player.gift_pre[index] = data[i]        
--        else
--            cclog("add gifts t,y = "..data[i].index..","..data[i].index)
--            table.insert(Player.payInfo.giftInfos, data[i])           
--            table.insert(Player.gift_pre, data[i])
--        end
--    end

    Player.giftInfos = {}
    Player.gift_pre = {}

    cclog("-------------------------- Gift Lose ---------------------")
    for k,v in ipairs(data) do
        if giftdb.Instance_item(v.gift_index) ~= nil then
            table.insert(Player.giftInfos, v)
            table.insert(Player.gift_pre, v)
        end
    end
    cclog("-------------------------- Gift Lose ---------------------")

    -- 删除超时或者超过等级礼包
    local copyGift = table.deepcopy(Player.giftInfos)
    for k,v in ipairs(copyGift) do
        local giftTbl = giftdb.Instance_item(v.gift_index)
        local _, _key = table.findr(Player.giftInfos, function(_k, _v)
            return _v.index == v.index
        end)

        if giftTbl.gift_form == 6 and giftTbl.limit_level ~= 0 then
            if _key ~= nil and Player.baseInfo.level >= giftTbl.limit_level and v.buy_times < 1 then
                table.remove(Player.giftInfos, _key)   
            end
        elseif giftTbl.duration ~= 0 and giftTbl.gift_form ~= 5 then
            if _key ~= nil and (v.trigger_time + giftTbl.duration < Player.curServerTime) and giftTbl.is_forever ~= 1 then
                table.remove(Player.giftInfos, _key)   
            end
        end
    end     
                
    local copyGift_pre = table.deepcopy(Player.gift_pre)
    for k,v in ipairs(copyGift_pre) do
        local giftTbl = giftdb.Instance_item(v.gift_index)
        local _, _key = table.findr(Player.gift_pre, function(_k, _v)
            return _v.index == v.index
        end)
        if giftTbl.gift_form == 6 and giftTbl.limit_level ~= 0 then
            if _key ~= nil and Player.baseInfo.level >= giftTbl.limit_level then
                table.remove(Player.gift_pre, _key)   
            end
        elseif giftTbl.duration ~= 0 and giftTbl.gift_form ~= 5 then
            if _key ~= nil and (v.trigger_time + giftTbl.duration < Player.curServerTime) then
                table.remove(Player.gift_pre, _key)   
            end
        end
    end             
end

function ExecutePro:LoadServerData_GiftInfos(data)
    if Player.gift_num == -1 then
        for i = 1, table.getn(data) do 
            table.insert(Player.gift_pre, data[i])
        end
        Player.gift_num = Player.gift_num + 1
    end 
end

function ExecutePro:LoadServerData_PotatoInfo(data)

    -- 加载宝物信息
    for i = 1, table.getn(data) do
        local key = data[i].index
        Player.potatoInfo[key] = data[i]
    end
       
end

function ExecutePro:Fix_Activity()

--    --客户端处理开服活动
--    if Player.progressMap[EProcessType.PROCESS_TYPE_LOTTERY_DOUBLE].leftTime > 0 then
--        --设置开服活动
--        local time_now = Player.curServerTime > 0 and Player.curServerTime or os.time()
--        local time_left = Player.progressMap[EProcessType.PROCESS_TYPE_LOTTERY_DOUBLE].leftTime
--        local time_all = common.activity_lottery_survival_time --开服酒馆抽猎人活动调整为2天
--        local info_visit = create_msg(ActivityInfo)
--        info_visit.def = nil
--        info_visit.type = ActivityType.ACT_TYPE_END --用end做类型
--        info_visit.index = 1
--        info_visit.openTime = Player.baseInfo.createTime
--        info_visit.closeTime = time_now + time_left
--        info_visit.stopTime = time_now + time_left
--        info_visit.rewards, info_visit.rewardZone = otherdb.openVisit()
--        info_visit.rewardIndex = Player.mixUnitInfo.lotteryRewards
--        local info, index = table.findr(Player.activities, function(k, v)
--            return v.type == info_visit.type and v.index == info_visit.index
--        end)
--        if info and index then
--            Player.activities[index] = info_visit
--        else
--            table.insert(Player.activities, info_visit)
--        end
--    else
--        --清空开服活动
--        local info, index = table.findf(Player.activities, function(k, v)
--            return v.type == ActivityType.ACT_TYPE_END
--        end)
--        if info and index then
--            Player.activities[index] = nil
--        end
--    end
end

function ExecutePro:LoadServerData_Artifacts(data)
    -- 加载神兵信息
    for i = 1, table.getn(data) do
        local key = data[i].artifactId % 1000
        if Player.artifacts[key] == nil
        or (Player.artifacts[key] ~= nil and data[i].artifactId >= Player.artifacts[key].artifactId)
        then
            Player.artifacts[key] = data[i]
        end
    end
end

function ExecutePro:LoadServerData_PetInfo(data)

    for i = 1, table.getn(data) do
        local bFind = false
        for j = 1, table.getn(Player.petInfo) do
            if Player.petInfo[j].pet_id == data[i].pet_id and not bFind then
                cclog("modified pet_id = "..data[i].pet_id)
                bFind = true
                Player.petInfo[j] = data[i]
            end
        end
        if not bFind then
            cclog("add pet_id = "..data[i].pet_id)
            table.insert(Player.petInfo, data[i])
        end
    end

    -- to map
    for i = 1, table.getn(data) do
        Player.petMap[data[i].pet_id] = data[i]
    end
end

function ExecutePro:LoadServerData_FriendFormations(data)
    local formations = {}
    for i = 1, table.getn(data.formations) do
        local formation = data.formations[i]
        local newFormation = {}
        newFormation.adviserId = formation.adviserId
        newFormation.formationIndex = formation.formationIndex
        newFormation.formationType = formation.formationType
        newFormation.supports = {}
        newFormation.reserves = {}
        newFormation.generals = {}
        for j,v in ipairs(formation.generals) do 
            local generalHero = {}
            if v ~= nil and v  ~= 0 then 
                local info,findk = table.findr(data.generals,function(_k,_v)
                    return _v.general_id == v
                end)
                if info ~= nil then 
                    generalHero = info
                end
            else 
                generalHero.general_id = 0
            end		
            table.insert(newFormation.generals,generalHero)
        end
        for j,v in ipairs(formation.reserves) do 
            local reserveHero = {}
            if v ~= nil and v  ~= 0 then 
                local info,findk = table.findr(data.generals,function(_k,_v)
                    return _v.general_id == v
                end)
                if info ~= nil then 
                    reserveHero = info
                end
            end		
            table.insert(newFormation.reserves,reserveHero)
        end
        for j,v in ipairs(formation.supports) do 
            local supportHero = {}
            if v ~= nil and v  ~= 0 then 
                local info,findk = table.findr(data.generals,function(_k,_v)
                    return _v.general_id == v
                end)
                if info ~= nil then 
                    supportHero = info
                end
            else 
                supportHero.general_id = 0
            end		
            table.insert(newFormation.supports,supportHero)
        end
        table.insert(formations,newFormation)
    end
    return formations
end

function ExecutePro:LoadServerTips(msg, protocol)
    
    if msg.gameInfo == nil then
        return
    end

    if protocol == OpenRelicChestRespBody.id then
        -- 遗迹提示
        Tips.SetTipsOfId(Tips.TAG.DarkLand, Tips.TAG.RELIC_INSTANCE)
        return
    end

    local infos = msg.gameInfo
    local time = {}
    ------------------------------------------------------- 设置提示信息 start
    do
        time[1] = os.clock()

        -- 红点避免重复

        if next(infos.baseInfo) or next(infos.goodsInfo) or next(infos.potatos) or next(infos.generals) then
            --武将提示
            for _, v in ipairs(Player.generals) do
                Tips.SetTipsOfHero(v.general_id)
            end
            Tips.setTipsOfAllHero()

            --卡片提示
            Tips.SetTipsOfId(Tips.TAG.POTATO)
        end       
        if next(infos.baseInfo) or next(infos.goodsInfo) or next(infos.generals) or next(infos.mixUnitInfo) then
            --猎人变身活动
            Tips.SetTipsOfId(Tips.TAG.ActivityBattle)
        end
        if next(infos.baseInfo) or next(infos.goodsInfo) or next(infos.delGoods) or next(infos.advisers) then
            -- 念兽 红点避免重复
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_GET)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_UP)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_AWARD)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_GET)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_UPSTAR)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_STEP)
            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_Hat)
        end

        if next(infos.baseInfo) then
            --宝箱提示
            Tips.SetTipsOfId(Tips.TAG.TREAUSER, Tips.TAG.TREAUSER_KEY)
            --首冲提示
            Tips.SetTipsOfId(Tips.TAG.FIRST)
            --帮会提示
            Tips.SetTipsOfId(Tips.TAG.LEAGUE, Tips.TAG.LEAGUE_DONATE)
            Tips.SetTipsOfId(Tips.TAG.LEAGUE, Tips.TAG.LEAGUE_APPLY)
            --魔域提示
            Tips.SetTipsOfId(Tips.TAG.ZORK, Tips.TAG.ZORK_Boss)
            Tips.SetTipsOfId(Tips.TAG.ZORK, Tips.TAG.ZORK_Runes)
            --冲榜提示
            Tips.SetTipsOfId(Tips.TAG.CHARGE)
            --领奖提示
            Tips.SetTipsOfId(Tips.TAG.AWARD)

            --军师提示
--            for _, v in pairs(Player.advisersMap) do
--                Tips.SetTipsOfAdviser(v.adviserId)
--            end
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_UP)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_AWARD)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_UPSTAR)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_STEP)
            --神兵提示
--            for k, v in pairs(Tips.Artifact) do
--                Tips.SetTipsOfArtifact(k)
--            end
            Tips.SetTipsOfId(Tips.TAG.ARTIFACT)
            --仙境
            Tips.SetTipsOfId(Tips.TAG.WONDERLAND)
            --教学提示
            Tips.SetTipsOfId(Tips.TAG.TEACH)
            --宝物
--            Tips.SetTipsOfId(Tips.TAG.POTATO)
            --通缉令
            Tips.SetTipsOfId(Tips.TAG.WANTED)
            --执照
            Tips.SetTipsOfId(Tips.TAG.LICENSE,Tips.TAG.LICENSE_REWARD)
            --福利
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_GATAWARD)
            --大v
            Tips.SetTipsOfId(Tips.TAG.VIPX,Tips.TAG.VipX_Right)
            --至尊礼包
            Tips.SetTipsOfId(Tips.TAG.NEWLOWGift,Tips.TAG.low_gift)
            --Tips.SetTipsOfId(Tips.TAG.NOVICE, 1)
            -- 遗迹提示
            Tips.SetTipsOfId(Tips.TAG.DarkLand, Tips.TAG.RELIC_INSTANCE)
            Tips.SetTipsOfId(Tips.TAG.NEWGIFT)
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_GETPOWER)
            Tips.SetTipsOfId(Tips.TAG.EGG)
            -- 通行证
            Tips.SetTipsOfId(Tips.TAG.PassBattle,Tips.TAG.PASS_AWARD)
            Tips.SetTipsOfId(Tips.TAG.PassBattle,Tips.TAG.PASS_MISSION)
        end

        if next(infos.mixUnitInfo) then

            --首冲提示
            Tips.SetTipsOfId(Tips.TAG.FIRST)

            --领奖提示
            Tips.SetTipsOfId(Tips.TAG.AWARD)

            --七天提示
            Tips.SetTipsOfId(Tips.TAG.SEVEN,Tips.TAG.SEVEN_Reward)
            Tips.SetTipsOfId(Tips.TAG.SEVEN,Tips.TAG.SEVEN_Gift)

            --活动提示
            Tips.setTipsOfAllActivity()

            --钓鱼提示
            Tips.SetTipsOfId(Tips.TAG.WONDERLAND,Tips.TAG.FISH)

            --双色果
            Tips.SetTipsOfId(Tips.TAG.WONDERLAND,Tips.TAG.DOUBLE)

            --首冲提示
            Tips.SetTipsOfId(Tips.TAG.EGG)

            -- 许愿屋
            Tips.SetTipsOfId(Tips.TAG.XUYUAN)
            --福利
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_GATAWARD)
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_UpStar)
            
            Tips.SetTipsOfId(Tips.TAG.Biography)

            --Tips.SetTipsOfId(Tips.TAG.NOVICE, 1)
            -- 分享
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_SHARE)
            -- 通行证
            Tips.SetTipsOfId(Tips.TAG.PassBattle,Tips.TAG.PASS_AWARD)
            Tips.SetTipsOfId(Tips.TAG.PassBattle,Tips.TAG.PASS_MISSION)
            Tips.SetTipsOfId(Tips.TAG.RedBag,Tips.TAG.GetRed)
        end
        
--        if next(infos.monthInfos) then

--            --领奖提示
--            Tips.SetTipsOfId(Tips.TAG.AWARD, Tips.TAG.AWARD_MONTH)
--        end

        if next(infos.signInfo) then
            
            --领奖提示
            Tips.SetTipsOfId(Tips.TAG.AWARD, Tips.TAG.AWARD_SIGN)
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_SIGN)
        end
        
        if next(infos.goodsInfo) then
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_UP)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_AWARD)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_UPSTAR)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_STEP)

            --背包提示
            Tips.SetTipsOfId(Tips.TAG.PACKAGE, 1)
            Tips.SetTipsOfId(Tips.TAG.MORE, 1)

            --活动提示（兑换活动，获得红陀螺时）
            Tips.setTipsOfAllActivity()
          --福利
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_GATAWARD)
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_UpStar)
            
            --宝物
--            Tips.SetTipsOfId(Tips.TAG.POTATO)
            --嘉年华
            Tips.SetTipsOfId(Tips.TAG.NOVICE, 1)
            Tips.SetTipsOfId(Tips.TAG.NOVICE1, 1)
            Tips.SetTipsOfId(Tips.TAG.NOVICE2, 1)

            -- 时装
            Tips.SetTipsOfId(Tips.TAG.WONDERLAND, Tips.TAG.FASHION)
            --至尊礼包
            Tips.SetTipsOfId(Tips.TAG.NEWLOWGift,Tips.TAG.low_gift)
        end

        if next(infos.potatos) then
            for _, v in ipairs(Player.generals) do
                Tips.SetTipsOfHero(v.general_id)
            end
            Tips.setTipsOfAllHero()
        end
        
        if next(infos.delGoods) then

            --背包提示
            Tips.SetTipsOfId(Tips.TAG.PACKAGE, 1)
            Tips.SetTipsOfId(Tips.TAG.MORE, 1)
            --宝物
--            Tips.SetTipsOfId(Tips.TAG.POTATO)

--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_UP)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_AWARD)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_UPSTAR)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_STEP)

            -- 时装
            Tips.SetTipsOfId(Tips.TAG.WONDERLAND, Tips.TAG.FASHION)
        end
        
        if next(infos.licenceInfo) then
            --竞技场提示
            Tips.SetTipsOfId(Tips.TAG.LADDER, Tips.TAG.LADDER_FIGHT)
            --无极塔提示
            Tips.SetTipsOfId(Tips.TAG.TOWER, Tips.TAG.TOWER_NUM)
            --酒馆提示
            Tips.SetTipsOfId(Tips.TAG.TAVERN, Tips.TAG.TAVERN_FREE)
            --矿洞提示
--            Tips.SetTipsOfId(Tips.TAG.MINE, 1)
--            Tips.SetTipsOfId(Tips.TAG.MINE, 2)
--            Tips.SetTipsOfId(Tips.TAG.MINE, 3)
            --争霸
            Tips.SetTipsOfId(Tips.TAG.LADDER, Tips.TAG.CONTEND_COUNT)
            -- 跨服战
            Tips.SetTipsOfId(Tips.TAG.LADDER,Tips.TAG.CHARGE_CHALLENGE)
        end
        
        if next(infos.missionInfo) then
            --任务提示
            Tips.SetTipsOfId(Tips.TAG.DAILY, Tips.TAG.DAILY_DAILY)
            Tips.SetTipsOfId(Tips.TAG.DAILY, Tips.TAG.DAILY_MAIN)
            Tips.SetTipsOfId(Tips.TAG.DAILY, Tips.TAG.DAILY_ACTIVE)
            Tips.SetTipsOfId(Tips.TAG.LICENSE,Tips.TAG.LICENSE_REWARD)
           -- Tips.SetTipsOfId(Tips.TAG.LICENSE,Tips.TAG.LICENSE_GETREWARD)
            Tips.SetTipsOfId(Tips.TAG.NOVICE, 1)
            Tips.SetTipsOfId(Tips.TAG.NOVICE1, 1)
            Tips.SetTipsOfId(Tips.TAG.NOVICE2, 1)

            Tips.SetTipsOfId(Tips.TAG.RACE,  Tips.TAG.RACEDAY)
            
            --宝石商店任务
            Tips.SetTipsOfId(Tips.TAG.Jewel,Tips.TAG.Jewel_Mission)
        end
        
--        if next(infos.missionActive) then
--            --任务提示
--            Tips.SetTipsOfId(Tips.TAG.DAILY, Tips.TAG.DAILY_GIFT)
--            Tips.SetTipsOfId(Tips.TAG.RACE,  Tips.TAG.RACEBOX)

--            --宝石商店
--            Tips.SetTipsOfId(Tips.TAG.Jewel,Tips.TAG.Jewel_Mall)
--        end
        
        if next(infos.generals) then
--            --武将提示设置
--            for _, v in ipairs(Player.generals) do
--                Tips.SetTipsOfHero(v.general_id)
--            end
--            --武将/装备/战力提示
--            Tips.setTipsOfAllHero()
            Tips.SetTipsOfId(Tips.TAG.SPECIAL,Tips.TAG.SPECIAL_UpStar)
        end
        
        if next(infos.mobInfos) 
        or next(infos.instanceInfo)
        then
            -- 副本提示
            Tips.SetTipsOfId(Tips.TAG.INSTANCE, Tips.TAG.INST_GIFT)
            -- 新手提示
            Tips.SetTipsOfId(Tips.TAG.TRAIN, 1)
            --教学提示
            Tips.SetTipsOfId(Tips.TAG.TEACH)

            -- 遗迹提示
            Tips.SetTipsOfId(Tips.TAG.DarkLand, Tips.TAG.RELIC_INSTANCE)
        end
        
        if next(infos.towerInfo) then
            --爬塔提示
            Tips.SetTipsOfId(Tips.TAG.TOWER)
        end
        
        --军师提示
        if next(infos.advisers) then
--            for _, v in pairs(Player.advisersMap) do
--                Tips.SetTipsOfAdviser(v.adviserId)
--            end
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_UP)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.ADVISER_AWARD)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_GET)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_UPSTAR)
--            Tips.SetTipsOfId(Tips.TAG.ADVISER,Tips.TAG.PET_STEP)

            --战力提示
           -- Tips.SetTipsOfAll()
        end

        -- 神兵提示
        -- if next(infos.artifacts) then
        --     for k, v in pairs(Tips.Artifact) do
        --         Tips.SetTipsOfArtifact(k)
        --     end
        --     Tips.SetTipsOfId(Tips.TAG.ARTIFACT)

        --     --武将提示
        --     for _, v in pairs(Player.generalsMap) do
        --         Tips.SetTipsOfHero(v.general_id, Tips.TAG.GENERAL_FATE)
        --     end
        --     Tips.setTipsOfAllHero()
        -- end
        
        if next(infos.formations) then
        end
        
        if next(infos.progresses) then
--            --商铺提示
--            Tips.SetTipsOfId(Tips.TAG.MALL, 2)
--            --领奖提示
--            Tips.SetTipsOfId(Tips.TAG.AWARD)
--            --宝箱提示
--            Tips.SetTipsOfId(Tips.TAG.TREAUSER, Tips.TAG.TREAUSER_KEY)
--            --竞技场提示
--            Tips.SetTipsOfId(Tips.TAG.LADDER) 
            Tips.SetTipsOfId(Tips.TAG.RedBag,Tips.TAG.GetRed)          
        end
        
--        if next(infos.mineInfo) then
--            --矿洞提示
----            Tips.SetTipsOfId(Tips.TAG.MINE, 3)
--        end
        

        if next(infos.wantedInfo) then
            Tips.SetTipsOfId(Tips.TAG.WANTED)
            Tips.SetTipsOfId(Tips.TAG.DarkLand, Tips.TAG.GROUPFIGHT)
        end

        if next(infos.activities) then
            --活动红点
            Tips.setTipsOfAllActivity()
        end
        
--        if next(infos.otherAttri) then
--        end

        if next(infos.getGoods) then
        end

--        -- 礼包提示
--        if next(infos.giftInfos) then
--            Tips.SetTipsOfId(Tips.TAG.NEWGIFT)
--            Tips.SetTipsOfId(Tips.TAG.VIPX,Tips.TAG.VipXGift)
--        end

        if next(infos.generalHistoryIds) then
            Tips.SetTipsOfId(Tips.TAG.Biography)
        end

--        if next(infos.contendInfo) then
--            Tips.SetTipsOfId(Tips.TAG.LADDER, Tips.TAG.CONTEND_AWARD)
--            Tips.SetTipsOfId(Tips.TAG.LADDER, Tips.TAG.CONTEND_COUNT)
--        end
        
        Tips.setTipsOfMail()
        time[2] = os.clock()        
        cclog("------ load tips time : [%f] --------", time[2] - time[1])
        ------------------------------------------------------- 设置提示信息 end
        --[[
        cclog("---------------------------------------------------")
        collectgarbage()              
        cclog("---------------------------------------------------")
        cclog(string.format("LUA VM MEMORY USED: %0.2f KB", collectgarbage("count")))            
        cclog("---------------------------------------------------")
        ]]
    end
end

function ExecutePro:Reconnect_Req()
    GameCommon:SetLoading(true)
    if Device:ConnectServerGAME() then
        self.reconnectCount = 0
        cclog("ExecutePro:Device.sessionId =============== "..Device.sessionId)
        local req = ExecutePro:CreateMessage(ReconnectReqBody)
        req.sessionId = Device.sessionId
        ExecutePro:RegListener(self, self.Reconnect_Visit, ReconnectRespBody)
        ExecutePro:ExecuteReq(req, ReconnectReqBody)
    else
        if self.reconnectCount < self.maxReconnectCount then
            self.reconnectCount = self.reconnectCount + 1
            cclog("reconnectCount =============== "..self.reconnectCount)
            sceneGame:runAction(cc.Sequence:create(
                cc.DelayTime:create(1),
                cc.CallFunc:create(function()
                    self:Reconnect_Req()
                end)
                ))
        else
            self.reconnectCount = 0
            GameCommon:ShowReLogin()
            GameCommon:SetLoading(false)
        end
    end
end

function ExecutePro:Reconnect_Visit(msg, result)
    GameCommon:SetLoading(false)
    if result == EC.SUCCESS then
        ExecutePro.tips_on = false
        if msg.messageSeq ~= nil and msg.messageSeq < Device.messageSeq then
            ExecutePro:ExecutePreReq(true)
        else
            ExecutePro:ExecutePreReq()
            wqHandleRevStr(msg.lastResponse, 0)
        end
    elseif result == EC.XG_INVALID_ROLEID_OR_SESSION
    or result == EC.XG_INVALID_LOGIN
    or result == EC.XG_INVALID_ARG
    or result == EC.XC_SERVER_ID_NOT_EXIST
    or result == EC.XG_SERVER_RESTART
    then
        Teach:Reset()
        GameCommon:Unlock()
        TipMgr:ShowConfirm(TextsConfig_Reconnect.errDes[result], self, self.ConfirmCB, 10)
    elseif result == EC.XG_PLUGIN_CHECK_SPEEDUP then
        TipMgr:ShowConfirm(TextsConfig_Reconnect.errDes[result], self, self.ExitCB, 10)
    else
        GameCommon:ShowReLogin()
    end
end
