local SelectTransferId = 100213

-- 活动中插入签到，签到放首位0
function Activity_Main:Ctor( node )
end

function Activity_Main:Init()

    -- adapt
    self.AdaptBoard:setScale(Device.scaleFactor)
    UIOpenAndDown(self)
    -- ui
    self.tableViewType = self.ListActivityType
    self.spriteNodeAdd = self.SpriteNodeAdd
    self.nodeAdd = self.NodeAdd
    self.nodeAddBack = self.NodeAddBack
    -- var
    self._type_list = {}
    self._info_list  = {}

    -- init
    self.tableViewType:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableViewType:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

    -- init ui
    --self.nodeAdd:addChild(resdb.UI(114))
    --self.nodeAddBack:addChild(resdb.UI(115))

    -- set onetime
    Tips.tips_25_set(true)
    Tips.SetTipsOfId(Tips.TAG.ACTIVITY)

    -- init
    self:SetInfo()
end

function Activity_Main:LoadFromOutPut( index, cb )
    
    --self:UIOpenAndDownAndAppear( true, Enum.CommonUITitleBgType.LongBlue, true)
    self:SetInfoSwitch(index)

    self.tableViewType:focusItem(index)

    self._cb = cb
end

function Activity_Main:LoadToType( actType, cb )

    local  _, index = table.findr(self._data_list, function(k, v)
            return v.type == actType
    end) or 1
    
    self:LoadFromOutPut(index, cb)
end

function Activity_Main:LoadToGift(cb )

     local gift = table.findf(self._data_list, function(k, v)
          return v[1] == "gift bag"
     end)
     
     local index=1
     if  not gift  then
         self:LoadFromOutPut(index, cb)
     else
         for kk,vv in pairs(self._data_list) do 
             if vv[1] == "gift bag" then
                 index=kk
                 self:LoadFromOutPut(index, cb)
             end
         end 
     end
   
end

function Activity_Main:LoadToZhuGeLiang( cb )
    
    local _, index = table.findr(self._data_list, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_END
    end)

    self:LoadFromOutPut(index, cb)
end

function Activity_Main:LoadToDoubleMonth( cb )
    
    local _, index = table.findr(self._data_list, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_MONTHFIT
    end)

    self:LoadFromOutPut(index, cb)
end

function Activity_Main:LoadToKulolo( cb )
    
    local _, index = table.findr(self._data_list, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_CHARGEADD and _v.picId == 2
    end)

    self:LoadFromOutPut(index, cb)
end

function Activity_Main:LoadToCollect( id, cb )
    
    local info1, index1 = table.findr(self._data_list, function(k, v)
        return v.type == ActivityType.ACT_TYPE_COLLECT
    end)

    local info2, index2 = nil, nil

    if info1 ~= nil then
        info2, index2 = table.findr(info1.exchanges, function(k, v)
            return table.findf(v.exchangeInfo, function(kk, vv)
                return vv.goodsId == id
            end)
        end)
    end
    local toIndex = index1 or 1

    self:LoadFromOutPut(toIndex, cb)
end

function Activity_Main:InitData()
end

function Activity_Main:SetInfo()
    
    cclog("Activity_Num = " .. #Player.activities+1)

    self:SetSort()
    self:SetInit()
    self:SetInfoType()
    self:SetUpdateTime()
    self:SetInfoSwitch()
    self:SetInfoTypeTips()
    self:SetEndTime()
    self:SetTimmer(self.SetEndTime)
end

function Activity_Main:SetSort()

    function sortByValue(a,b) 
        
        local itemA = Activity_Main:GetLoginTime(a.openTime, a.closeTime)
        local itemB = Activity_Main:GetLoginTime(b.openTime, b.closeTime)
        if a.topTime == b.topTime then
            if  itemA == itemB then  
                if a.type==b.type then
                     return a.index<b.index 
                else
                     return a.type<b.type
                end
            else
                return itemA < itemB
            end
        else
            return a.topTime > b.topTime
        end
    end
    table.sort(Player.activities,  sortByValue)
end

function Activity_Main:SetInit()
    self._data_list = otherdb.getActivityUI()
    local max_count = #self._data_list
   
    for k,v in ipairs(self._data_list) do
        self._data_list[k].quality = 1
        if v.type ~= nil then
            if v.topTime ~= nil and v.topTime ~= 0 then
                self._data_list[k].quality = 4    
            end
        end
    end

    function sortByValue(a,b) 
        -- topTime > 客户端活动有红点 > 其他服务器活动 >  客户端活动没红点
        local itemA = Activity_Main:GetLoginTime(a.openTime, a.closeTime)
        local itemB = Activity_Main:GetLoginTime(b.openTime, b.closeTime)
        a.topTime = a.topTime == nil and 0 or a.topTime
        b.topTime = b.topTime == nil and 0 or b.topTime

        if a.quality == b.quality then
                if a.topTime == b.topTime then
                    if itemA > 0 and itemB > 0 then
                        return itemA < itemB
                    else
                        return itemA > itemB
                    end
                else
                    return a.topTime > b.topTime
                end
            else
                return a.quality > b.quality
            end
        end
        table.sort(self._data_list,  sortByValue)
end

function Activity_Main:SetInfoType()
    for k, v in ipairs(self._data_list) do
        local item = self.tableViewType:addItem("Activity_MainItem")
        item:SetFather(self)
        item:SetInfo(k,v)
        table.insert(self._type_list, item)      
    end
end

function Activity_Main:SetUpdateTime()
    
    local function _update(dt)
        for k, v in pairs(self._type_list) do
            v:SetInfoTime()
        end
    end
    self:SetTimmer(_update, 0.99)
end

function Activity_Main:GetIsVisible1()
    return  self.NodeActivity1:isVisible()
end
function Activity_Main:GetIsVisible2()
    return  self.NodeActivity2:isVisible()
end
function Activity_Main:GetIsVisible3()
    return  self.NodeActivity3:isVisible()
end
function Activity_Main:GetIsVisible4()
    return  self.NodeActivity4:isVisible()
end

function Activity_Main:GetIsVisible5()
    return  self.NodeMonday:isVisible()
end

function Activity_Main:GetIsVisible6()
    return  self.NodeTuesday:isVisible()
end
function Activity_Main:GetIsVisible7()
    return  self.NodeFriday:isVisible()
end

function Activity_Main:SetRightInfo( index )
      self.NodeActivity1:setVisible(false)
      self.NodeActivity2:setVisible(false)
      self.NodeActivity3:setVisible(false)
      self.NodeActivity4:setVisible(false)
      self.NodeActivity5:setVisible(false)

      local info = self._data_list[index]
      if info == nil then return end
      local cur_index =0 
      for _k,_v in pairs(Player.activities ) do 
         if _v.index == info.index and _v.type == info.type then 
             cur_index = _k
         end
      end 
        
      local curTime = timeFormatBeijing("*t", Player.curServerTime)
      local wDay = curTime.wday
      if wDay == 1 then 
          wDay = 7 
      else
          wDay = wDay - 1
      end
      if info.type ==  ActivityType.ACT_TYPE_CONTINUELOGIN then  --七天登录
            self.NodeActivity4:setVisible(true)        
            if self.ListEveryDay.clear then self.ListEveryDay:clear() end
            self.ListEveryDay:setList(cc.size(490, 105))
            self.ListEveryDay:addList("Activity_MainRewardEveryDay", #Player.activities[cur_index].rewardZone, function(id)
                return id, Player.activities[cur_index].rewards[id].goodsInfo, cur_index,self,4
            end)
      elseif info.type ==  ActivityType.ACT_TYPE_MISSION then 
            for k,v in pairs(info.missions) do 
                if v.mission_type ~= 37 and v.mission_type ~= 38 and v.mission_type ~= 49 and v.mission_type ~= 43 and v.mission_type ~= 42  then --专题献礼
                    self.NodeActivity5:setVisible(true)
                    self.NodeMonday:setVisible(wDay == 1)
                    self.NodeTuesday:setVisible(wDay >1 and wDay <=4 )
                    self.NodeFriday:setVisible(wDay >4 and wDay <=7)
                    if wDay == 1 then 
                        if self.ListMonday.clear then self.ListMonday:clear() end
            self.ListMonday:setList(cc.size(490, 105))
                        self.ListMonday:addList("Activity_MainReward", #info.missions, function(id)
                            return id, info.missions[id], cur_index,self,5
                        end)
                    elseif wDay >1 and wDay <=4 then
                        if self.ListTuesday.clear then self.ListTuesday:clear() end
            self.ListTuesday:setList(cc.size(490, 105))
                        self.ListTuesday:addList("Activity_MainReward", #info.missions, function(id)
                            return id, info.missions[id], cur_index,self,6
                        end)
                    else
                        if self.ListFriday.clear then self.ListFriday:clear() end
            self.ListFriday:setList(cc.size(490, 105))
                        self.ListFriday:addList("Activity_MainReward", #info.missions, function(id)
                            return id, info.missions[id], cur_index,self,7
                        end)
                    end
                else  --升星挑战
                    self.NodeActivity3:setVisible(true)
                    if self.ListUpStar.clear then self.ListUpStar:clear() end
            self.ListUpStar:setList(cc.size(490, 105))
                    self.ListUpStar:addList("Activity_MainReward", #info.missions, function(id)
                        return id, info.missions[id], cur_index,self,3
                    end)
               end
               break
            end          
      elseif info.type ==  ActivityType.ACT_TYPE_UPLEVEL then  --冲级活动         
           self.NodeActivity2:setVisible(true)
           local _curNum = info.uplevelReward
           
           for i=1 ,#info.uplevelItems do
                  if i ==1 then 
                      for k,v in pairs(info.uplevelItems) do
                          if k==1  then 
                               if info.uplevelReward >=v.rewardCount then 
                                   _curNum = 10
                               else
                                   _curNum = info.uplevelReward
                               end
                          end
                      end
                  elseif i ==2 then 
                     for k,v in pairs(info.uplevelItems) do
                          if  k == 1 then 
                               _curNum = info.uplevelReward
                               _curNum = _curNum - v.rewardCount
                               if _curNum <= 0 then
                                    _curNum = 0
                               end
                          end
                      end
                  else
                      for k,v in pairs(info.uplevelItems) do
                          if  k == 2  then 
                               if info.uplevelReward >info.uplevelItems[1].rewardCount+ info.uplevelItems[2].rewardCount then 
                                   _curNum = info.uplevelReward - (info.uplevelItems[1].rewardCount+ info.uplevelItems[2].rewardCount)
                                   if _curNum <= 0 then
                                        _curNum = 0
                                   end
                               else
                                   _curNum = 0
                               end
                          end
                      end
                  end

                  if _curNum > info.uplevelItems[i].rewardCount then
                      _curNum = info.uplevelItems[i].rewardCount
                  end
                  self["TTFRewardNum"..i]:setString(TextsConfig_Activity.get:format(_curNum,info.uplevelItems[i].rewardCount))
           end
      elseif info.type ==  ActivityType.ACT_TYPE_END then  --开服
           self.NodeActivity1:setVisible(true)          
           self.viewList:setList(cc.size(505, 105))
           self.viewList:addList("Activity_MainReward", #Player.activities[cur_index].rewards, function(i)
               return i, Player.activities[cur_index][i].rewards, self,1
           end)
      end
end

function Activity_Main:ButtonDetails1_CallBack()
      TipMgr:ShowActivity(self._data_list[self._index].uplevelItems[1].goodsInfo)
end
function Activity_Main:ButtonDetails2_CallBack()
      TipMgr:ShowActivity(self._data_list[self._index].uplevelItems[2].goodsInfo)
end
function Activity_Main:ButtonDetails3_CallBack()
      TipMgr:ShowActivity(self._data_list[self._index].uplevelItems[3].goodsInfo)
end
function Activity_Main:SetEndTime()
      local info = self._data_list[self._index]
      if info == nil then return end
      local curTime =  info.closeTime-Player.curServerTime
      if curTime < 0 then 
          curTime = 0
      end
      local num = 7
      for i=1,num do 
           self["TTFActivityTime"..i]:setString(set.TimeLeave(curTime))
      end
end
function Activity_Main:ButtonPlayerName_CallBack()
      local info = self._data_list[self._index]
      local cur_index =0 
      for _k,_v in pairs(Player.activities ) do 
         if _v.index == info.index and _v.type == info.type then 
             cur_index = _k
         end
      end 
        
      PushUI("Activity_UpLevelActivityPop"):LoadFrom(self, Player.activities[cur_index].index, Player.activities[cur_index].uplevelItems,Player.activities[cur_index].uplevel)
end

function Activity_Main:SetInfoTypeTips()
    
    local function _set_tip()
        for k, v in pairs(self._type_list) do
            v:SetInfoTip()
        end
    end

    _set_tip()
    self:SetTimmer(_set_tip, 0.99)
end

function Activity_Main:SetInfoSwitch( index )

    if index == nil then
        for k, v in ipairs(self._data_list) do
            self._index = k
            break
        end
    else
        self._index = index
    end

    for k, v in ipairs(self._type_list) do
        v:SetSelect(v._index == self._index)
    end

    for k, v in pairs(self._info_list) do
        v:SetSelect(false)
    end

    self:SetRightInfo(self._index)

--    if self._info_list[self._index] == nil then
--        self._info_list[self._index] = self:InitUI(self._index)
--    end

    if self._data_list[self._index] == nil then return end
    local _, activity_index = table.findr(Player.activities,function(_k,_v)
        return _v.index == self._data_list[self._index].index and _v.type == self._data_list[self._index].type
    end) 

--    self._info_list[self._index]:SetSelect(true)
--    if activity_index ~= nil then
--        self._info_list[self._index]:SetInfo(activity_index)
--    end
    
    if self._data_list[self._index] == nil then return end
    if self._data_list[self._index].type ~= nil and self._data_list[self._index].bClient ~= true then
        -- 已经开启，点击后，红点消失
        if Player.curServerTime > 0
        and Player.activities[activity_index].openTime <= Player.curServerTime
        and Player.activities[activity_index].closeTime > Player.curServerTime
        then
            --设置活动被点击
            Tips.tips_activity_set(self._data_list[self._index].type, self._data_list[self._index].index)
            --设置活动红点
            Tips.SetTipsOfId(Tips.TAG.ACTIVITY)
        end
    end   
end

function Activity_Main:SetInfoSwitchTo( index )
    self:SetInfoSwitch(index)
    self.tableViewType:focusItem(index, true)
end

function Activity_Main:GetItemUi( index )
   
    local _END = ActivityType.ACT_TYPE_END
    local _UI_NAME = {

        [0] = "Award_Sign",                 --签到界面
        [1] = "Activity_StartServer",       --七天登陆活动
        [2] = "Activity_ChargeActivity",    --每日充值送好礼
        [3] = "Activity_TopUpActivity",     --累积充值送好礼
        [4] = "Activity_SecondBuffActivity",--buff活动
        [5] = "Activity_CommonActivity",    --其他线下活动(只有文本描述)
        [6] = "Activity_ExchangeActivity",  --搜集道具
        [7] = "Activity_ConsumptionActivity", --消耗类活动
        [8] = "Activity_UpLevelActivity",   --冲级活动
        [9] = "Activity_VipActivity",       --VIP商城
        [10] = "Activity_ItemActivity",     --打折商城
        [11] = "Activity_DayChargeActivity",--每日累计充值
        [12] = "Activity_Tree",           --广告
        [13] = "Activity_Other",            --真情回馈（其他入口）（注意）
        [14] = "Activity_Other",            --许愿树树（其他入口）（注意）
        [15] = "Activity_ThemeGift",        --主题活动
        [16] = "Activity_Benefit",        --主题活动
        [18] = "Activity_DoubleMouthCard", -- 双月卡活动
        [19] = "Activity_DoubleTaver", -- 双月卡活动
        [22] = "Activity_ActivityBoss", -- 活动BOSS
        [24] = "Activity_RebateActivity", -- 消费返利
        [26] = "Activity_RechargeGiftActivity", -- 礼包买赠
        [27] = "Activity_ChargeDiscount",          --充值折扣
        [28] = "Activity_ActivityMouse",          --随机副本
        [29] = "Activity_RedBag",          -- 抢红包
        [_END] = "Activity_Visit",          --开服寻访（手动加入）（注意）
    }
    local info = self._data_list[index]
    local ui = nil
    if index == 0 then
        ui = _UI_NAME[0]
    elseif info.type == nil then
        -- 非服务器活动
        if info[1] == "gift bag" then
            -- n选1礼盒
            ui = "Activity_FourSelectedOne"
        elseif info[1] == "double token" then
            -- 双倍钻石
            ui = "Activity_DoublGemstone"
        else
            ui = _UI_NAME[0]
        end
    elseif info.type == ActivityType.ACT_TYPE_BUFFS and info.buffType == ActivityBuffType.ACTIVITY_BUFF_TYPE_LOTTERYSCORE then
        -- 酒馆双倍积分翻倍
        ui = "Activity_DoubleTaver"
    elseif info.type == ActivityType.ACT_TYPE_COLLECT and info.bClient then
        -- 酒馆双倍积分翻倍
        ui = "Activity_Drop"
    else
        ui = _UI_NAME[info.type] or _UI_NAME[0]    
    end
    return ui
end

function Activity_Main:GetLoginTime( _open, _close )
    _open = _open == nil and Player.curServerTime or _open
    _close = _close == nil and Player.curServerTime or _close

    local _start = _open - Player.curServerTime
    local _stop = _close - Player.curServerTime
    local _str, _color = nil, nil

    if _start > 0 then --活动未开启 
        return -_start
    else                -- 活动已开启 
        return _stop
    end
end

function Activity_Main:ButtonClose_CallBack()

    UICloseAndUp(self)

    if self._cb ~= nil and type(self._cb) == "function" then
        self._cb()
    end
end

function Activity_Main:ButtonCloseAndGo()

    TipMgr:ShowCharge(self._father, Enum.Vip.CHARGE, ccbk(self, self.Refresh))
end

-- child ui ani
function Activity_Main:GetAwardAni( node )
    local _start_scale = node:getScale()
    local _end_scale = _start_scale * 0.9
    local angle = 3
    local action = cc.RepeatForever:create(
        cc.Sequence:create(            
            cc.Spawn:create(
                -- 压缩
                cc.Sequence:create(
                    cc.DelayTime:create(1.7),
                    cc.EaseSineInOut:create(cc.ScaleTo:create(0.5, _start_scale, _end_scale))
                ),
                cc.EaseSineIn:create(cc.ScaleTo:create(0.5, _start_scale, _start_scale)),
                cc.EaseSineInOut:create(cc.JumpBy:create(2.2, cc.p(0, 0), 35, 1)),
                cc.Sequence:create(
                    cc.EaseSineIn:create(cc.RotateTo:create(0.1, -angle*2)),
                    cc.EaseSineOut:create(cc.RotateTo:create(0.2, angle*1.5)),
                    cc.EaseSineOut:create(cc.RotateTo:create(0.2, -angle)),
                    cc.EaseSineInOut:create(cc.RotateTo:create(0.1, 0))))))
                    
    node:stopAllActions()
    node:runAction(action)       
end

function Activity_Main:GetAwardReset( node, pos, scale)
    local action = cc.Sequence:create(
        cc.MoveTo:create(0, cc.p(pos.x, pos.y)),
        cc.ScaleTo:create(0, scale),
        cc.RotateTo:create(0, 0))

    node:stopAllActions()
    node:runAction(action)
end


function Activity_Main:SetInfoAward()
end
