CSV.tables.table_share_reward_new={
[10001]={10001,'收藏有礼',2,{20020,30452,30003,},{2,1,5,},'收藏有礼',},
[20001]={20001,'登录送VIP',1,{20012,},{50,},'登录送VIP',},
[20002]={20002,'登录送VIP1',2,{20012,},{60,},'登录送VIP1',},
[20003]={20003,'登录送VIP2',2,{20012,},{190,},'登录送VIP2',},
[20004]={20004,'登录送VIP3',2,{20012,},{250,},'登录送VIP3',},
}
local tbl = CSV.tables.table_share_reward_new
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		type=curTable[1],
		name=curTable[2],
		refresh_type=curTable[3],
		reward_goods=curTable[4],
		reward_count=curTable[5],
		des=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
