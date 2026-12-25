
otherdb = {}

local _npctalk         = StringConfig_Table.talk
local _type_from       = StringConfig_Table.typeFrom
local _pay             = StringConfig_Table.pay
local _channel_pay     = StringConfig_Table.channel_pay
local _error           = StringConfig_Table.errorLua
local _wanted          = StringConfig_Table.wanted
local _wanted_enemy   = StringConfig_Table.wanted_Enamy
local _buff            = StringConfig_Table.buff
local _gift            = StringConfig_Table.gift
local _fund            = StringConfig_Table.fund
local _wonderland          = StringConfig_Table.wonderland

local _server_treasure = StringConfig_Table.chest
local _server_item     = StringConfig_Table.randItem
local _fish            = StringConfig_Table.leagueFish
local _league_instance = StringConfig_Table.leagueInstance

local _first_charge     = StringConfig_Table.firstcharge
local _evil_zone     = StringConfig_Table.evilZone
local _rank_reward     = StringConfig_Table.rankReward

local _lottery_reward   = "table_lottery_normal_reward"
local _consume          = "client_table_consume"
local _fb_share     = StringConfig_Table.facebookShare
local _pay_benefit     = StringConfig_Table.pay_benefit
local _title     =  StringConfig_Table.itemTitle

--help
local _help_info        = StringConfig_Table.help_info
local _help_big_type    = StringConfig_Table.help_big_type
local _help_small_type  =  StringConfig_Table.help_small_type

local _mission_general  =  StringConfig_Table.mission_general

local _activity_battle_instance = StringConfig_Table.activity_battle_instance
local _activity_battle = StringConfig_Table.activity_battle
-------------------------------------------------------------------------------
--查询错误码
-------------------------------------------------------------------------------
function getErrorString( result )
    local _table_error = CSV:GetTable(_error)
    if result == nil then
        return string.format("error")
    elseif _table_error[result] == nil then
        return string.format("%s[%d]", TextsConfig_Common.unknownError, result)
    elseif _table_error[result].des_custom ~= "" then
        return string.format("%s[%d]", _table_error[result].des_custom, result)
    else
        return string.format("%s[%d]", _table_error[result].des_default, result)
    end
end

-------------------------------------------------------------------------------
--查询npc
-------------------------------------------------------------------------------
function otherdb.NpcDialog( npcId, talkId )

    local info = dbii(_npctalk, npcId, _npctalk)
    local index = talkId or math.random(1, table.getn(info.dialog))
    local text = info.dialog[index]
    return text
end

function otherdb.MissionGeneral( id )

    return dbii(_mission_general, id, _mission_general)
end

-------------------------------------------------------------------------------
--查询产出
-------------------------------------------------------------------------------
function otherdb.From( id )

    return dbii(_type_from, id, _type_from)
end

-------------------------------------------------------------------------------
--查询阵型战斗力
-------------------------------------------------------------------------------
function otherdb.FormationValue( id )

    return getPowerFromFormation(Player.curFormations[id])
end

-------------------------------------------------------------------------------
--查询充值表
-------------------------------------------------------------------------------

function otherdb.payInstance( id )

    return dbii(_pay, id, _pay)
end

function otherdb.PayList()
    local _table_pay = CSV:GetTable(_pay)

    local _list = {}
    for _, v in pairsBykeys(_table_pay) do
        if v.channel_pay == oss.name
        or v.channel_pay == "ios"
        then
            table.insert(_list, v)
        end
    end
    return _list
end

--通过product_id查找Item
function otherdb.PayItem( id )
    local tbl_channel_pay = CSV:GetTable(_channel_pay)

    for k, v in pairs(tbl_channel_pay) do
        if v.product_id .. "" == id then
            local info = dbii(_pay, v.pay_index, _pay)
            if info~=nil and info.product_type == 2 then
                return info
            end
        end
    end
    return -1
end

-- 获取所有商品信息，Amount改为读表（ios）
function otherdb.GetAllProducts()

    local allProducts = {}
    AoneClient.AllProducts(function ( params )
        for k, v in pairs(params) do 
            cclog(k .. "==" .. v)
        end
        for k, v in pairs(params) do 
            local tableProducts = json.decode(v)
            table.insert(allProducts,tableProducts)
        end
    end)
    if otherdb.BChargeDiscount()~= nil and otherdb.BChargeDiscount()~= {} then
        for i=#allProducts, 1, -1 do
            if otherdb.payInstance( tonumber(allProducts[i].ID )).index_discount ~= nil and otherdb.payInstance( tonumber(allProducts[i].ID) ).index_discount ~= '' then
                table.remove(allProducts, i)
            end
        end
    else
        for i=#allProducts, 1, -1 do
            local info = otherdb.PayItemByID(  allProducts[i].ID )
            if (info == -1) or 
              (info.be_charge == 0) or 
              (info.be_charge == 2 and otherdb.BChargeDiscount()==nil) or
              (info.be_charge == 3 and otherdb.BChargeDiscount()==nil) then
                table.remove(allProducts, i)
            end
        end
    end
    local tbl_pay = CSV:GetTable(_pay)
    if true then
        for k, v in pairs(allProducts) do
            for kk, vv in pairs(tbl_pay) do
                if vv.index .. "" == v.ID then
                    v.Amount = vv.client_show_price
                    v.Coin = vv.raw_token
                end
            end
        end
    end

    return allProducts
end


--通过ID查找Item(普通商品)
function otherdb.PayItemByID( ID )

    local tbl_pay = CSV:GetTable(_pay)
    for k, v in pairs(tbl_pay) do
        if v.index .. "" == ID and v.product_type == 2 then
            return v
        end
    end
    return -1
end

--通过Coin(代币数)查找Item(活动商品)
function otherdb.BenefitPayItemByCoin( coin )

    local tbl_pay = CSV:GetTable(_pay)
    for k, v in pairs(tbl_pay) do
        if v.raw_token .. "" == coin and v.product_type == 101 then
            return v
        end
    end
    return -1
end


--通过product_id查找Item(活动商品)
function otherdb.BenefitPayItem( id )
    local tbl_channel_pay = CSV:GetTable(_channel_pay)

    for k, v in pairs(tbl_channel_pay) do
        if v.product_id .. "" == id then
            local info = dbii(_pay, v.pay_index, _pay)
            if info~=nil and info.product_type == 101 then
                return info
            end
        end
    end
    return -1
end

function otherdb.PayLogo( tag )

    return UIConfig_VIP.logo[tag]
end

function otherdb.WantedReward( wantedId, bBoss )

    local info = dbii(_wanted, wantedId, _wanted)
    local goods = {}

    local goods1 = bBoss and info.boss_goods or info.elite_goods
    for _, v in pairs(goods1) do
        table.insert(goods, {
            goodsId = v[1],
            count = v[2],
        })
    end
    local goods2 = bBoss and info.boss_lottery or info.elite_lottery
    for i = 1, 1 do
        table.insert(goods, {
            goodsId = Enum.MysteriousId, --第一个绿色,第二个灰色
            count = 0,
        })
    end
    return goods
end

function otherdb.WantedInstance( wantedId )

    return dbii(_wanted, wantedId, _wanted)
end

function otherdb.WantedInstanceGetFirstBlood( wantedId )
    -- 是否为首杀
    local getFirstBlood = -1
    if Player.wantedInfo.wantedFirstReward ~= nil then
        getFirstBlood =  table.findk(Player.wantedInfo.wantedFirstReward,wantedId)
    end
    return getFirstBlood == -1
end

function otherdb.WantedInstanceIsLast( wantedId )
    -- 关底(无此关卡)为true
    return otherdb.WantedInstance( wantedId ) == nil
end

function otherdb.WantedTypeInfo( type )

    local tbl = CSV:GetTable(StringConfig_Table.wanted)
    local wanted_tbl = {}
    for k,v in pairs(tbl) do
        if math.floor(v.wanted_id / 10000) == type then
            table.insert(wanted_tbl,v)
        end    
    end
    table.sort(wanted_tbl,function(a,b)
        return a.wanted_id < b.wanted_id
    end)
    return wanted_tbl
end

function otherdb.WantedEnemyInstance()
   return dbii(_wanted_enemy, id , _wanted_enemy)
end

function otherdb.Buff( id )

    return dbii(_buff, id, _buff)
end

function otherdb.GiftItem( id )

    return dbii(_gift, id, _gift)
end

function otherdb.GiftCount()

    local tbl = CSV:GetTable(_gift)
    return table.length(tbl)
end

function otherdb.FundItem( id )

    return dbii(_fund, id, _fund)
end

function otherdb.FundCount()
    local _table_fund = CSV:GetTable(_fund)
    return table.length(_table_fund)
end

function otherdb.FundReward()
    local _table_fund = CSV:GetTable(_fund)

    for i = 1, #_table_fund do
        if Player.baseInfo.level >= _table_fund[i].level_limit
        and not table.vIn(Player.mixUnitInfo.fund_reward, i)
        then
            return true
        end
    end
    return false
end

function otherdb.MonthType( id )
    local _table_pay = CSV:GetTable(_pay)

    local info = table.findr(_table_pay, function(k, v)
        return id == v.index
    end)

    return info ~= nil and info.month_type or -1
end


function otherdb.TreasureItem( boxType )
    local tbl_server_treasure = CSV:GetTable(_server_treasure)

    local list1 = {}
    for i = 1, table.length(tbl_server_treasure) do
        if boxType == nil and tbl_server_treasure[i].frame > 0 then
            table.insert(list1, tbl_server_treasure[i].lottery_id)
        elseif boxType == tbl_server_treasure[i].type then
            table.insert(list1, tbl_server_treasure[i].lottery_id)
        end
    end
    local list2 = {}
    for _, v in ipairs(list1) do
        local item = dbii(_server_item, v, _server_item)
        for kk, vv in pairs(item.item_ids) do
            table.insert(list2, {
                goodsId = item.item_ids[kk],
                count = item.item_count[kk],
                index = item.index,
                show_type = item.show_type[1],
            })
        end
    end
    return list2
end

function otherdb.FishItem( FishType )
    local tbl_fish = CSV:GetTable(_fish)

    local list1 = {}
    for _, v in pairs(tbl_fish) do
        if v.fish_id == FishType then
            table.insert(list1, v.rand_items[1])
            break
        end
    end
    local list2 = {}
    for _, v in pairs(list1) do
        local item = dbii(_server_item, v, _server_item)
        for kk, vv in pairs(item.item_ids) do
            table.insert(list2, {
                goodsId = item.item_ids[kk],
                count = item.item_count[kk],
                index = item.index,
                quality = item.quality,
            })
        end
    end
    table.sort(list2, function(a, b)
        if a.quality == b.quality then
            return a.goodsId < b.goodsId
        else
            return a.quality > b.quality
        end
    end)
    return list2
end

function otherdb.LeagueInstanceItem( instanceId )
    local tbl_league_instance = CSV:GetTable(_league_instance)

--    local list1 = {}

--    for _, v in pairs(leaguedb.InstanceInstance(instanceId).elite_lottery) do
--        table.insert(list1, v)
--    end
--    for _, v in pairs(leaguedb.InstanceInstance(instanceId).boss_lottery) do
--        table.insert(list1, v)
--    end

    local list2 = {}
--    for _, v in pairs(list1) do
--        local item = dbii(_server_item, v, _server_item)
--        for kk, vv in pairs(item.item_ids) do
--            local itemSet = itemdb.Set(item.item_ids[kk])
--            table.insert(list2, {
--                goodsId = item.item_ids[kk],
--                count = item.item_count[kk],
--                index = item.index,
--                quality = itemSet.Info.quality,
--            })
--        end
--    end
    for _, v in pairs(leaguedb.InstanceInstance(instanceId).elite_goods) do
        local itemSet = itemdb.Set(v[1])
        table.insert(list2, {
                goodsId = v[1],
                count = v[2]*6,
                quality = itemSet.Info.quality,
        })
    end
   for _, v in pairs(leaguedb.InstanceInstance(instanceId).boss_goods) do
        local itemSet = itemdb.Set(v[1])
        table.insert(list2, {
                goodsId = v[1],
                count = v[2],
                quality = itemSet.Info.quality,
        })
    end

    table.sort(list2, function(a, b)
        if a.quality == b.quality then
            return a.goodsId < b.goodsId
        else
            return a.quality > b.quality
        end
    end)
    return list2
end

function otherdb.LeagueInstanceReward( instanceId, bBoss )

    local info = dbii(_league_instance, instanceId, _league_instance)
    local goods = {}

    local goods1 = bBoss and info.boss_goods or info.elite_goods
    for _, v in pairs(goods1) do
        table.insert(goods, {
            goodsId = v[1],
            count = v[2],
        })
    end
--    local list1 = {}
--    local goods2 = bBoss and info.boss_lottery or info.elite_lottery
--    for k, v in pairs(goods2) do
--        table.insert(list1, v)
--    end
--    for _, v in pairs(list1) do
--        local item = dbii(_server_item, v, _server_item)
--        for kk, vv in pairs(item.item_ids) do
--            local itemSet = itemdb.Set(item.item_ids[kk])
--            table.insert(goods, {
--                goodsId = item.item_ids[kk],
--                count = item.item_count[kk],
--                index = item.index,
--                quality = itemSet.Info.quality,
--            })
--        end
--    end

    return goods
end

function otherdb.firstChargeNum()

    local tbl = CSV:GetTable(_first_charge)
    return #tbl
end

function otherdb.firstCharge()

    local START = 1
    local END = otherdb.firstChargeNum()
    local ret = {}
    for i = START, END do
        ret[i] = dbii(_first_charge, i, _first_charge)
    end
    return ret
end

function otherdb.openVisit()

    local tbl = CSV:GetTable(_lottery_reward)
    local ret1 = {}
    local ret2 = {}

    for i = 1, #tbl do
        local goodses = {}
        for k, v in pairs(tbl[i].reward_goods) do
            local goods = create_msg(GoodsInfo)
            goods.def = nil
            goods.goodsId = tbl[i].reward_goods[k]
            goods.count = tbl[i].reward_count[k]
            goods.showType = tbl[i].show_type[k]
            table.insert(goodses, goods)
        end
        table.insert(ret1, goodses)
        table.insert(ret2, tbl[i].lottery_time)
    end

    return ret1, ret2
end

function otherdb.consume_Instance( id )

    return dbii(_consume, id, _consume)
end

function otherdb.get_wonderland()

    local tbl = CSV:GetTable(StringConfig_Table.wonderland)
    local result = {}
    for lk,lv in ipairs(tbl) do
        if --Player.baseInfo.level >= lv.mix_level and
           --Player.baseInfo.level <= lv.max_level and
        lv.wonderland_id ~= 1 then
            table.insert(result,lv)
        end
    end
    return result
end

function otherdb.WonderlandInstance( id )

    return dbii(_wonderland, id, _wonderland)
end

function otherdb.WonderlandUseHalo( id )
    id = id or Player.wonderland.wonderlandId

    local tbl = otherdb.WonderlandInstance( id )
    if tbl == nil then
        return false
    else
        return tbl.is_halo == 1
    end
end

function otherdb.getWonderlandDieTimeAdd( value )

    local tbl = CSV:GetTable(_evil_zone)

    for tk,tv in ipairs(tbl) do
        if value >= tv.evil_min and value <= tv.evil_max then
            return tv.revived_time
        end
    end
end

function otherdb.getRankReward( value )

    local tbl = dbii(_rank_reward, value, _rank_reward)
    local goods = {}

    for k,v in ipairs(tbl.reward_goods) do
        table.insert(goods,{
            goodsId = v,
            count = tbl.reward_count[k],
        })
    end
    
    return goods
end

function otherdb.checkFaceBookShare( share_type, value )

    local tbl = CSV:GetTable(_fb_share)
    local typeTbl = {}

    for tk,tv in ipairs(tbl) do
        if tv.trigger_type == share_type and value == tv.trigger_condition then
            return tv
        end
    end
    return false
end

function otherdb.titleInstance( id )

    if ckid(id) then return nil end
    return dbii(StringConfig_Table.itemTitle,id,StringConfig_Table.itemTitle)
end

function otherdb.wonderlandInstance( id )

    if ckid(id) then return nil end
    return dbii(StringConfig_Table.wonderland, id, StringConfig_Table.wonderland)
end

function otherdb.inPeaceWonderlandCutTime()
    local hour = timeFormatBeijing("*t", Player.curServerTime).hour
    local can_fight = otherdb.wonderlandInstance(Player.wonderland.wonderlandId).is_battle == 1
    if can_fight then
        return true
    end
    for k,v in ipairs(common.reward_power_time) do
        if v[1] <= v[2] then
            if hour >= v[1] / 3600 and hour < v[2] / 3600 then
                return true
            end
        else
            if hour >= v[1] / 3600 or hour < v[2] / 3600 then
                return true
            end    
        end        
    end
    return false
end

function otherdb.inPeaceWonderlandLastTime()
    local time = timeFormatBeijing("*t", Player.curServerTime)

    local quantum = nil

    local hour = time.hour
    for k,v in ipairs(common.reward_power_time) do
        if hour >= math.floor(v / 3600) then
            quantum = k
        end   
    end
    if (quantum == nil) and hour < math.floor(common.reward_power_time[1] / 3600) then
        quantum = #common.reward_power_time 
    end

    if quantum == nil then
        return false 
    end

    local nextQuanTum = (quantum % #common.reward_power_time) + 1
    local nextTimeHour = common.reward_power_time[nextQuanTum]
    local minusTime = (nextTimeHour + 24 * 3600 - (time.hour*3600 + time.min*60 + time.sec)) % (24*3600)
    local _str = formatMsTime3(minusTime)
    local _tmp = string.format(TextsConfig_Wonderland.fruit_mature_time_label, _str) 
    return _tmp
end

function otherdb.inPeaceWonderlandNotPick( id ) -- 和平仙境在采集阶段未采集
    local quantum = nil

    local hour = timeFormatBeijing("*t", Player.curServerTime).hour
    for k,v in ipairs(common.reward_power_time) do
        if hour >= math.floor(v / 3600) then
            quantum = k
        end   
    end
    if (quantum == nil) and hour < (common.reward_power_time[1] / 3600) then
        quantum = #common.reward_power_time 
    end

    if quantum == nil then return false end

    local find = table.findf(Player.mixUnitInfo.collectionFruit,function (k,v)
        return v.key == quantum and v.value == id
    end)    
    return not find
end

function otherdb.inPeaceWonderlandStageSetSundry(id) -- 设置杂项
    if otherdb.wonderlandInstance(Player.wonderland.wonderlandId).is_battle == 1 then return end
    
    local quantum = nil
    local hour = timeFormatBeijing("*t", Player.curServerTime).hour
    for k,v in ipairs(common.reward_power_time) do
        if v[1] <= v[2] then
            if hour >= v[1] / 3600 and hour < v[2] / 3600 then
                quantum = k
            end
        else
            if hour >= v[1] / 3600 or hour < v[2] / 3600 then
                quantum = k
            end    
        end        
    end
    if quantum == nil then return false end -- 不在采集阶段

    table.insert(Player.mixUnitInfo.collectionFruit,{key = quantum,value = id})
end


function otherdb.getCpExtJson(ext_index, secret_mallId, activityIndex)
    local cp_ext
    if secret_mallId == nil then
        cp_ext = {
            info = {
                [1] = {index = "" .. ext_index,count = 1}
            }
        }
    else
        cp_ext = {
            info = {
                [1] = {secret_mall = "" .. secret_mallId, count = ext_index, index = "" .. activityIndex}
            }
        }
    end
    return json.encode(cp_ext)
end

--help
function otherdb.helpSmallTypeInstance( id )

    if ckid(id) then return nil end
    return dbii(StringConfig_Table.help_small_type,id,StringConfig_Table.help_small_type)
end

function otherdb.helpInstance( id )

    if ckid(id) then return nil end
    return dbii(StringConfig_Table.help_info,id,StringConfig_Table.help_info)
end

function otherdb.helpBigTypeInstance( id )

    if ckid(id) then return nil end
    return dbii(StringConfig_Table.help_big_type,id,StringConfig_Table.help_big_type)
end

function otherdb.getHelpBySmallType( smallType )

    local ret = {}

    local smallTypeTbl = otherdb.helpSmallTypeInstance( smallType )
    for i,v in ipairs(smallTypeTbl.help_ids) do
        table.insert(ret, otherdb.helpInstance( v ))
    end
    return ret
end

function otherdb.getHelpListByBigType( bigType )

    local ret = {}
    local _table_big_type = CSV:GetTable(StringConfig_Table.help_big_type)
    local _cur_small_types = otherdb.helpBigTypeInstance( bigType ).small_ids

    for i,v in ipairs(_table_big_type) do
        table.insert(ret,v)
        if v.big_id == bigType then
            for ii,vv in ipairs(_cur_small_types) do
                table.insert(ret,otherdb.helpSmallTypeInstance( vv ))
            end
        end
    end
    return ret
end

function otherdb.getActivityUI()

    local data = {}
    for k, v in pairs(Player.activities) do
        if v.stopTime > Player.curServerTime then
            if v.type == ActivityType.ACT_TYPE_UPLEVEL              -- 冲级
            or v.type == ActivityType.ACT_TYPE_CONTINUELOGIN        -- 七天连续登陆
            then
                table.insert(data, v)
            elseif v.type == ActivityType.ACT_TYPE_MISSION then     -- 专题与升星挑战
                table.insert(data, v)
            elseif v.type == ActivityType.ACT_TYPE_END then     -- 開服活動
                if #Player.mixUnitInfo.lotteryRewards ~= #v.rewardZone then
                    table.insert(data, v)
                end
            end
        end
    end
    return data
end

function otherdb.getActivityInShow(activityType, index)
    local allShowActivity = otherdb.getActivityUI()

    local find = table.findf(allShowActivity, function(_k, _v)
        return _v.type == activityType and _v.index == index
    end)

    return find
end

function otherdb.getSecretMallInfo()
    local giftInfos = {}
    local mallInfo = {}
    -- 活动开启
    local activityInfo = table.findr(Player.activities, function(_k, _v)
        return _v.type == ActivityType.ACT_TYPE_SECRET_MALL
    end) 

    -- 等级限制运营要求修改
    if activityInfo == nil or Player.baseInfo.level < 32 then
        return giftInfos
    end

    -- 开启时间
    if not ((activityInfo.openTime < Player.curServerTime) and (Player.curServerTime <= activityInfo.closeTime)) then
        return giftInfos
    end

    if activityInfo.secretMalls == nil then
        return giftInfos
    end

    -- 查找商店
    mallInfo = table.findr(activityInfo.secretMalls, function(_k, _v)
        return _v.mall_id == activityInfo.daysIndex
    end)

    if mallInfo == nil then
        return giftInfos
    end

    for k,v in ipairs(mallInfo.items) do
        local buyInfo = table.findr(activityInfo.kvInfos, function(_k, _v)
            return _v.key == k - 1
        end)

        if buyInfo ~= nil then
            local nextGiftInfo = v.tributeInfo[buyInfo.value + 2]
            if nextGiftInfo == nil then
                local curGiftInfo = v.tributeInfo[buyInfo.value + 1]

                -- 最后一个显示当前礼包
                if curGiftInfo ~= nil then
                    curGiftInfo.bBought = 1
                    curGiftInfo.reference = k - 1
                    curGiftInfo.gift_pay_index = buyInfo.value
                    table.insert(giftInfos, curGiftInfo)
                end
            else
                -- 下一个礼包
                nextGiftInfo.bBought = 0
                nextGiftInfo.reference = k - 1
                nextGiftInfo.gift_pay_index = buyInfo.value + 1
                table.insert(giftInfos, nextGiftInfo)
            end
        else
            -- 第一个礼包
            local nextGiftInfo = v.tributeInfo[1]
            if nextGiftInfo ~= nil then
                nextGiftInfo.bBought = 0
                nextGiftInfo.reference = k - 1
                nextGiftInfo.gift_pay_index = 0
                table.insert(giftInfos, nextGiftInfo)
            end
        end
    end

    table.sort(giftInfos, function(a, b)
        if a.bBought == b.bBought then  
            return a.reference < b.reference 
        else
            return a.bBought < b.bBought 
        end
    end)
    if otherdb.BChargeDiscount()~= nil and otherdb.BChargeDiscount()~= {} then
        for k,v in pairs(giftInfos) do
            local discout = otherdb.PayItemByID(v.pay_index.."")
            if discout~= nil and discout~= -1 and discout.index_discount ~= nil and discout.index_discount ~= "" then 
                v.pay_index = discout.index_discount
            end
        end
    end
    return giftInfos
end

function otherdb.exchangeTips()
    local exchange = CSV:GetTable(StringConfig_Table.convert)
    local types = {}
    for k,v in pairs(exchange) do
        local typeExit = table.findf(types,function (_k,_v)
            return _v == v.type
        end)
        if not typeExit then
            table.insert(types,v.type)
            local b_convert = convertdb.Tips( v.type )
            if b_convert then return true end
        end
    end
    return false    
end

function otherdb.GetTitleFightSkill( titleId )
    local result = {} 
    if titleId == 0 or titleId == -1 then return result end

    local tbl = CSV:GetTable(StringConfig_Table.itemTitle)
    if tbl[titleId] ~= nil then
        local ret = {}
        ret.skillId = tbl[titleId].skill_normal
        ret.skillLevel = 1    
        table.insert(result, ret) 
    end
    return result
end

-- 是否需要弹出上期双色球中奖情况
function otherdb.NeedPushLastDouble()
    local function split(str, delimiter)
        if str==nil or str=='' or delimiter==nil then
            return nil
        end

        local result = {}
        for match in (str..delimiter):gmatch("(.-)"..delimiter) do
            table.insert(result, match)
        end
        return result
    end

    local yesterdayTime = getTM(Player.curServerTime - 86400)
    local lastDay = string.format("%04d%02d%02d", yesterdayTime.year, yesterdayTime.month, yesterdayTime.day)
    local curSec = yesterdayTime.hour * 3600 + yesterdayTime.min * 60 + yesterdayTime.sec
    local inTime = curSec < common.double_fruit_bet_time[1] and curSec >= common.double_fruit_bet_time[2]
    local lastTimeIsYes = lastDay == Player.lastDoubleInfo.lastTime
    local canPush = Player.lastDoubleInfo.bPushed == false
    local bBet = not table.vIn(split(Player.lastDoubleInfo.doubleInfo, "&"), "0")
    
    return inTime and lastTimeIsYes and canPush and bBet
end

-- local _activity_battle_instance = StringConfig_Table.activity_battle_instance
-- local _activity_battle = StringConfig_Table.activity_battle

function otherdb.getActivityByTypeAndIndex( type, index )

    for k, v in pairs(Player.activities) do
        if v.index == index and v.type == type then
            return v
        end
    end
    return nil
end

function otherdb.checkOpenTransformAndActivityStatus()
    local _transferTab = CSV:GetTable(StringConfig_Table.hunter_transfer) 
    local transformData = {}
    if lvdb.FunOpenTo(lvdb.FUNC.TRANSFORM) then
        for k,v in pairs(_transferTab) do
            if v.general_add == 1 then
                table.insert(transformData, v)
            end
        end
        if next(transformData) ~= nil then --开启转职新界面 
            return TableTransformStatus.ShowTransform
        else
            if next(otherdb.getActivityBattle()) ~= nil then
                return TableTransformStatus.OnlyShowActivity
            else
                return TableTransformStatus.AllClosed
            end
        end
    else
        if next(otherdb.getActivityBattle()) ~= nil then
            return TableTransformStatus.OnlyShowActivity
        else
            return TableTransformStatus.AllClosed
        end
    end
end
function otherdb.getActivityBattle()

    local data = {}
    for k, v in pairs(Player.activities) do
        if v.stopTime > Player.curServerTime then
            if v.type == ActivityType.ACT_TYPE_INSTANCE_BATTLE then
                local tbl = otherdb.ActivityBattleInstance( v.buffValue )
                if tbl.open_level <= Player.baseInfo.level then
                    table.insert(data, v)
                end
            end
        end
    end
    return data
end
function otherdb.getActivityBattleCondition()
    local conditionState = 0
    for k, v in pairs(Player.activities) do
        if v.stopTime > Player.curServerTime then
            if v.type == ActivityType.ACT_TYPE_INSTANCE_BATTLE then
                local tbl = otherdb.ActivityBattleInstance( v.buffValue )
                if tbl.open_level <= Player.baseInfo.level then
                    return true
                end
            
            end
        else
            if conditionState == 2 then
            else
                conditionState = 1
            end
        end
    end

    return conditionState
end
function otherdb.ActivityBattleInstance( id )

    return dbii(_activity_battle, id, _activity_battle)
end

function otherdb.ActivityBattleInstanceInstance( id )

    return dbii(_activity_battle_instance, id, _activity_battle_instance)
end

function otherdb.ActivityBattleGetCurStar( info )
    
    local starInfo = info.dailyAddItems
    local curStar = 0
    for i,v in ipairs(starInfo) do
        curStar = curStar + #v.rewardIndex
    end
    return curStar
end

function otherdb.ActivityBattleGetInstanceStarDes( id )

    local tbl = otherdb.ActivityBattleInstanceInstance( id )
    local ret = {}
    for i,v in ipairs(tbl.check_type) do
        if v == ActivityInstanceStarType.ACT_INSTANCE_TYPE_BATTLE_WIN then
            if i == 1 then
                table.insert(ret,TextsConfig_Activity.battleStar1)
            else
                table.insert(ret,TextsConfig_Activity.battleStarX)
            end
        elseif v == ActivityInstanceStarType.ACT_INSTANCE_TYPE_GENERAL_TYPE then
            table.insert(ret,TextsConfig_Activity.battleStar2:format(TextsConfig_Hunter.hunter_type[tbl.check_value[i]]))
        elseif v == ActivityInstanceStarType.ACT_INSTANCE_TYPE_GENERAL_ID then
            table.insert(ret,TextsConfig_Activity.battleStar3:format(gnrdb.Table( tbl.check_value[i] ).general_name))
        end
    end
    return ret
end

function otherdb.ActivityBattleGetCurStarById( info, instanceId )
    
    local starInfo = info.dailyAddItems
    for i,v in ipairs(starInfo) do
        if v.index == instanceId then
            return v.rewardIndex
        end
    end
    return {}
end


function otherdb.BChargeDiscount()
    local function _IS_IOS_OR_QA()
        local find1 = string.find(cnn.name,"quick_youwen") ~= nil
        local find2 = string.find(cnn.name,"quick_youwen_ios_xuanwan") ~= nil
        local find3  = string.find(cnn.name,"quick_youwen_ios_maiyou") ~= nil
        local find4  = string.find(cnn.name,"quick_youwen_ios_jiuyoutang") ~= nil
        local find5 = string.find(cnn.name,"quick_youwen_ios_jh") ~= nil
        local find6  = string.find(cnn.name,"quick_youwen_ios_guopan") ~= nil 
        --[[local find7  = string.find(cnn.name,"test") ~= nil 
--]]        return find1 or find2 or find3 or find4 or find5 or find6
    end
    if _IS_IOS_OR_QA() == false then 
        for kk, vv in pairs(Player.activities) do
            if (vv.openTime < Player.curServerTime and vv.closeTime > Player.curServerTime and vv.type == ActivityType.ACT_TYPE_CHARGE_DISCOUNT) then
                return vv
            end
        end  
    end
    return nil      
end
function otherdb.getShowProcotolName()
    local name = ""
    if cnn.name == "huawei" or cnn.name == "lenovo" or cnn.name == "test" then 
        name = UserConfig.CompanyName[1]
    elseif cnn.name == "oppo" or cnn.name == "meizu" or cnn.name == "gionee" or cnn.name == "xiaomi" or cnn.name == "vivo" or cnn.name == "aligame" then 
        name = UserConfig.CompanyName[2]
    end
    return name
end