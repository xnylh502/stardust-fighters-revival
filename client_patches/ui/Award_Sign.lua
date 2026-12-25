
function Award_Sign:Ctor( node )
end

function Award_Sign:Init()
    --ab
    --self.rootNode:setScale(Device.scaleFactor)
    -- ui
    self.tableViewDay   = self.TableViewDay
    self.buttonVip      = self.ButtonVip
    self.buttonSign     = self.ButtonSign
    self.textCount      = self.TextCount
    self.textMiss       = self.TextMiss
    self.textFix        = self.TextFix

    -- var
    self._is_init       = false
    self._day_list      = {}    --签到列表
    
    -- init
    self.tableViewDay:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableViewDay:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

    self.rootNode:setVisible(false)

    set.HideForReview(self["ButtonRule"])

    cclog("sign_index = " .. Player.signInfo.sign_index)
    cclog("already_sign_index = " .. Player.signInfo.already_sign_index)
    
end

function Award_Sign:SetSelect( enable )
    
    self.rootNode:setVisible(enable)
    self.rootNode:setTouchEnabled(enable)
end

--[[
	实际补签次数 = table_vip_sign + supply_ex - supply_time
	uint32 sign_index;				// 签到索引
	uint32 already_sign_index;		// 已签索引
	uint32 supply_time;				// 已补签次数
	bool already_sign_today;		// 今日是否签到过 	0：未签 1：已签
--]]
function Award_Sign:SetInfo()
    --self:ReqSignList()

    if Player.signItemInfo == nil or #Player.signItemInfo == 0 then
        return
    end
    if self.tableViewDay.clear ~= nil then
        self.tableViewDay:clear()
    end
    self.tableViewDay:setList(cc.size(102, 140),6)
    self.tableViewDay:addList("Award_SignItem", #Player.signItemInfo, function(id)
        return id, self
    end)
    self._day_list = self.tableViewDay:getList()

    self:RefreshInfo()
end


function Award_Sign:RefreshInfo()
    
    self:SetInfoSignList()
    self:SetInfoCount()
end

--设置领奖是否
function Award_Sign:SetInfoSignList()
    
    for _, v in pairs(self._day_list) do
        v:RefreshInfo()
    end
    if Player.signInfo ~= nil and Player.signInfo.already_sign_index > 0 and #self._day_list > 0 then
        self.tableViewDay:focusItem(math.min(Player.signInfo.already_sign_index, #self._day_list))
    end
end

--vip领奖按钮
function Award_Sign:SetButtonVip()

    if Player.vipInfo.licenceLevel == 0 then
        self.buttonVip:setEnabled(false)
    else
        local bVipFix = table.findf(table.initn(Player.signInfo.already_sign_index), function(k, v)
            local item = Player.signItemInfo[k]
            local cond = (not item.vip_sign and 0 < item.vip_limit and item.vip_limit <= Player.vipInfo.licenceLevel)
            return cond
        end)
        self.buttonVip:setEnabled(bVipFix)
    end
    --set.HideForReview(self["ButtonVip"])
end

--签到/补签按钮
function Award_Sign:SetButtonSign()

    -- already_sign_today 今日是否签到过
    local bSign = Player.signInfo.already_sign_today
    -- 漏签
    local miss = Player.signInfo.sign_index - Player.signInfo.already_sign_index
    -- 可补签
    local fix = vipdb.Level().sign_supply_time + Player.baseInfo.supplySign - Player.signInfo.supply_time
    local path = UIConfig_Award.sign_word
    set.ButtonBackground(self.buttonSign, path[1], path[2], path[3])
    self.buttonSign:setEnabled(not bSign)
end

--次数
function Award_Sign:SetInfoCount()
    
    local all = Player.signInfo.already_sign_index
    local str_all = TextsConfig_Award.hasSign:format(all)
end

function Award_Sign:ButtonRule_CallBack()

    TipMgr:ShowRule(RuleConfig.sign, self._father)
end

function Award_Sign:ButtonSign_CallBack()    
    self:ReqSign()
end

function Award_Sign:ButtonVip_CallBack()
    
    self:ReqVipSign()
end

--请求签到 
function Award_Sign:ReqSign( isSupply )
    
    local req = ExecutePro:CreateMessage(SignReqBody)
    --req.isSupply = isSupply
    ExecutePro:RegListener(self, self.ReqSign_Visit, SignRespBody)
    ExecutePro:ExecuteReq(req, SignReqBody)
end

function Award_Sign:ReqSign_Visit( msg, result )
    
    if result == EC.SUCCESS then
        Player.signItemInfo = msg.items
        Tips.SetTipsOfId(Tips.TAG.AWARD, Tips.TAG.AWARD_SIGN)
        TipMgr:GetList(msg.gameInfo.getGoods)
        self:RefreshInfo()
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end   
end

--vip补领
function Award_Sign:ReqVipSign()

    local req = ExecutePro:CreateMessage(SignVipReqBody)
    ExecutePro:RegListener(self, self.ReqVipSign_Visit, SignVipRespBody)
    ExecutePro:ExecuteReq(req, SignVipReqBody)
end

function Award_Sign:ReqVipSign_Visit( msg, result )
    
    if result == EC.SUCCESS then
        Player.signItemInfo = msg.items
        Tips.SetTipsOfId(Tips.TAG.AWARD, Tips.TAG.AWARD_SIGN)
        TipMgr:GetList(msg.gameInfo.getGoods)
        self:RefreshInfo()  
    else
        GameCommon:ShowMessage(getErrorString(result), false)
    end
end
