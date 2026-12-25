
local PATCHER_RESULT = {
    SUCCESS       = 0,
    COMMON_ERROR  = 1,
    NETWORK_ERROR = 2,
    MD5_ERROR     = 3,
    ZLIB_ERROR    = 4,
    STORAGE_ERROR = 5,
    CANCEL        = 6,
    INVALID_ARG   = 7,
}

function Common_Trans:Ctor( node )

end

function Common_Trans:Init()
    self.lastPec   = 0
    self.curPec    = 0
    self.maxPec    = 0
    self.endPec    = 100
    self.protocols = {}
    self.update    = nil
    self.stopUpdate= false
    self.isHotUpdate = false
    self.errorCnt  = 0
    self.errorMax  = 5
    self.hasAgree  = false
    self:SetBGPic()
    self.updateTime= 0
    self.TTFTip:setString(self:GetRandomTip())
    self:LoadSpine()
    self._beginTime = 0
    self.timmer = self:SetTimmer(self.Update)
    gmsound.stopeff()
    _bgm_stop()
    self._size = self.SpriteBar:getContentSize()

    self.SpriteLogo:setVisible(false)

--    if cnn:getLogo() ~= -1 then
--        self.SpriteLogo:setTexture(cnn:getLogo())
--    elseif cnn:IsAoneIos() and UIConfig_Common.aone_ios_logo[cnn.name] ~= nil then
--        self.SpriteLogo:setTexture(UIConfig_Common.aone_ios_logo[cnn.name])
--    elseif cnn:IsTWIos() then
--        self.SpriteLogo:setTexture(UIConfig_Common.tw_ios_logo[cnn.name])
--    elseif cnn:IsKOIos() then
--        self.SpriteLogo:setTexture(UIConfig_Common.ko_logo[cnn.name])
--    elseif cnn:IsJAIos() then
--        self.SpriteLogo:setTexture(UIConfig_Common.ja_logo[cnn.name])
--    end

    set.HideForReview(self.TTFTip)
end

function Common_Trans:SetBGPic()

    if cnn:getLoadingPic() ~= -1 then
        --self.SpriteBG:setTexture(cnn:getLoadingPic())
        --self.SpriteBG:setScale(1.01)
    else
        if not self.isHotUpdate and Device.isReviewSwitch then
            --self.SpriteBG:setTexture(UIConfig_Hunter_Review_Resource.loading)
            --self.SpriteBG:setScale(1.01)
            --self.SpriteName:setVisible(false)
        else
            --local loadItem = self:GetRandomLoad()
            --self.SpriteBG:setTexture(loadItem.bg)
            --self.SpriteName:setVisible(true)
            --self.SpriteName:setTexture(loadItem.text)
        end
    end
end

function Common_Trans:LoadSpine()
    self.NodeSpine:setScale(Device.scaleFactor)
    local loadingSpine = resdb.SpineForLoading(10081)
    loadingSpine:clearTracks()
    loadingSpine:setAnimation(0, "0001_in", false)
    loadingSpine:addAnimation(0, "0002_loop", true)
    self.NodeSpine:addChild(loadingSpine)
end

function Common_Trans:setUpdateAni()
    local arm = resdb.UI(101300)
    if arm:getBone("Layer1") ~= nil then
        arm:getBone("Layer1"):getDisplayManager():setVisible(false)
    end    
    self.LoadingAniNode:addChild(arm)
    self.LoadingAniNode:setScale(0.35)
    self.TTFTip:setString(TextsConfig_Login.check_update)
    self:RefreshLoadingAni()
end

function Common_Trans:RefreshLoadingAni()
    local box = self.TTFTip:getBoundingBox()
    self.LoadingAniNode:setPosition(box.x-20,box.y+box.height/2)
end

function Common_Trans:SetUpdate()
    -- XCDS OFFLINE: skip dead hot-update CDN server
    self.update = nil
    self.isHotUpdate = false
    self.stopUpdate = true
    Gmgr.bTransContinue = true
    if self.TTFTip ~= nil then
        self.TTFTip:setVisible(false)
    end
    if self.TTFLoadingNum ~= nil then
        self.TTFLoadingNum:setVisible(true)
    end
end

function Common_Trans:ConfirmGoUpdate()
    local progress_cb = function (byte_done, byte_need)
        local t_mb    = (byte_need + 1023) / (1024 * 1024)
        local d_mb    = (byte_done + 1023) / (1024 * 1024)
        local detail  = string.format("%.2fMB/%.2fMB", d_mb / 1.0, t_mb)
        local percent = byte_done / byte_need
        local str     = string.format("%s(%d%%)", detail ,math.floor(percent * 100))
        self.TTFTip:setString(str)
        self:RefreshLoadingAni()
        --self.SpriteBarBG:setVisible(true)       
        self:SetPercent( percent * 100 )
    end
    local finish_cb = function ()
        self.stopUpdate = true
        self.update = nil
        Device:SetUpdateURL()
        CSV.tables = {}
        CHelpTool:ReLoadLua()
    end
    local error_cb = function (error_code)
        self.stopUpdate = true
        self.errorCnt   = self.errorCnt + 1
        if error_code == PATCHER_RESULT.STORAGE_ERROR then
            TipMgr:ShowConfirm( TextsConfig_Login.update_nospace, self, self.QuitGame, nil, "layerLoad", false )
        elseif error_code == PATCHER_RESULT.MD5_ERROR then
            TipMgr:ShowConfirm( TextsConfig_Login.update_md5Error, self, self.QuitGame, nil, "layerLoad", false )
        else
            -- 自动重试三次后，给玩家提示
            if self.errorCnt >= self.errorMax then
                self.errorCnt = 0
                TipMgr:ShowConfirm( TextsConfig_Login.update_failure, self, self.ReTryList, nil, "layerLoad", false )
            else
                self:ReTryList()
            end
        end
    end
    self.update.callback(progress_cb, finish_cb, error_cb)
    self.update.start()
    self.hasAgree = true
end

function Common_Trans:ReTryList()
    if self.update ~= nil then
        self.stopUpdate = false
        self:SetUpdate()
    end
end

function Common_Trans:ReTryUpdate()
    if self.update ~= nil then
        self.stopUpdate = false
        self:ConfirmGoUpdate()
    end
end

function Common_Trans:QuitGame()
    CHelpTool:ExitGame()
end

function Common_Trans:GetRandomTip()
    local randTotal = {}
    local tableTips = CSV:GetTable("client_table_randomTips")
    if next(Player.baseInfo) == nil then
        randTotal = tableTips
    else
        for k, v in pairs(tableTips) do
            if v.level <= Player.baseInfo.level then
                table.insert(randTotal, v)
            end
        end
    end
    if next(randTotal) == nil then
        randTotal = tableTips
    end
    local randNum = mtirand()
    local rowTips = (randNum % table.getn(randTotal)) + 1
    local tipRet = randTotal[rowTips].des

    return tipRet
end

function Common_Trans:GetHarmoniousLoad()
    local tableLoad = CSV:GetTable("client_table_randomLoading")
    ret = tableLoad[1]
    return ret
end

function Common_Trans:GetRandomLoad()
    local tableLoad = CSV:GetTable("client_table_randomLoading")
    ret = getRandItem(tableLoad)

    return ret
end

function Common_Trans:Update(dt)

    if self.update ~= nil then
        if not self.stopUpdate then
            self.update.notify()
            -- 计时切换背景图
            self.updateTime = self.updateTime + 1
            if self.updateTime > 15 * 30 then
                self.updateTime = 0
                self:SetBGPic()
            end
        end
        return
    end
    if Gmgr.bTransContinue == false then
        return
    end

    if self.curPec < self.maxPec then
        if self.curPec == 95 and self._beginTime == 0 then
            self._beginTime = os.time()
        end
        if self.curPec == 95 and StageSceneManager:isAsynLoading() == true and os.time() - self._beginTime < 10 then
            return
        end
        self.curPec = self.curPec + 5
        if self.curPec > self.maxPec then
            self.curPec = self.maxPec
        end
        self:SetPercent(self.curPec)
--        if gmsound.bgmVolume() ~= 0 and self.curPec < 100 then
--            gmsound.bgmVolume((100 - self.curPec) / 100)
--        end
    end
    if self.curPec >= 100 then
        if self.bHideLoad == true then
            sceneGame.layerMask:setVisible(false)
        end
        PopUI("layerLoad")
        self:EndTimmer(self.timmer)
--        if gmsound.bgmVolume() ~= 0 then
--            gmsound.bgmVolume(1)
--        end
        if self.finishCB ~= nil then
            self.finishCB()
        end
    end
end

-- 切换类型
function Common_Trans:SetTransType(typeLua)
    if typeLua == StageSceneCity or typeLua == StageSceneFightTeach then
        self.transType = ETransType.JUSTLOGIN
    end
end
-- 切换完成回调:finishCB,载入中回调:loadingCB
function Common_Trans:SetCB(finishCB, loadingCB)
    self.finishCB = finishCB
    self.loadingCB = loadingCB
end

-- 保留参数,去掉进度条实现效果
function Common_Trans:SetbHideLoad(bHideLoad)
    if bHideLoad == true then
        for k, v in pairs(self.rootNode:getChildren()) do
            v:setVisible(false)
        end
    else
        self.sizePec = self.SpriteBar:getContentSize()
        self.SpriteBar:setVisible(false)
    end
    
    self.bHideLoad = bHideLoad
end

function Common_Trans:StartTrans()
    if self.bHideLoad == true then
        sceneGame.layerMask:setVisible(true)
        sceneGame.layerMask:setOpacity(0)
        local action = cc.FadeIn:create(0.5)
        local funCall = cc.CallFunc:create(createCallback(self, self.Start))
        local seq = cc.Sequence:create(action, funCall)
        sceneGame.layerMask:runAction(seq)
    else
        self:Start()
    end
end

function Common_Trans:Start()
    -- init protocols
    self.protocols = {}
    -- add  protocols
    
    -- run  protocols
    self:RunProtocol()
end

function Common_Trans:AddProtocol(cbFunc)
    table.insert(self.protocols, cbFunc)
end

function Common_Trans:RunProtocol()
    if #self.protocols ~= 0 then
        self.maxPec = self.maxPec + 5
        if self.maxPec > 100 then self.maxPec = 100 end

        self.protocols[1]()
        table.remove(self.protocols, 1)
    else
        self.maxPec = 100
    end
end

function Common_Trans:SetPercent(percent)
    local scale = percent / 100
    if scale > 1 then scale = 1 end

    if self.bHideLoad == true then
        sceneGame.layerMask:setVisible(true)
        sceneGame.layerMask:setOpacity(255 * (1 - scale))
    else
        local w = self.sizePec.width * scale
        local h = self.sizePec.height
--        if scale < 0.5 then 
--            self.SpriteBar:setScaleX(scale)
--        else 
--            self.SpriteBar:setScaleX(1)
--            self.SpriteBar:setContentSize(w, h)
--        end
        self.SpriteBar:setContentSize(w, h)
        
        local rect_exp      = getPercentSize(self._size, scale)     
        --self.SpriteBar:setTextureRect(rect_exp)
        self.SpriteBar:setVisible(true)
    end
    -- 载入回调
    if self.loadingCB ~= nil then
        for i = self.lastPec + 1, percent do
            self.loadingCB(i)
        end
    end

    self.lastPec = percent
    if not Device.isReviewSwitch then
        self.TTFLoadingNum:setString(TextsConfig_Login.beLoading:format(self.lastPec))
    else
        -- 评审显示完善
        local randomSize = 5.2
        self.TTFLoadingNum:setString(TextsConfig_Login.reviewLodingTip:format(self.lastPec, randomSize))
    end
end