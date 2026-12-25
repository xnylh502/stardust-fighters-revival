CSV.tables.table_league_boss_reward={
[1]={1,1,0,1,{20007,20001,30003,},{200,50000,2,},0,0,},
[2]={2,1,1,3,{20007,20001,30003,},{180,30000,2,},0,0,},
[3]={3,1,3,10,{20007,20001,30002,},{150,20000,2,},0,0,},
[4]={4,1,10,20,{20007,20001,30002,},{125,15000,2,},0,0,},
[6]={6,1,20,999,{20007,20001,30002,},{100,10000,2,},0,0,},
}
local tbl = CSV.tables.table_league_boss_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		boss_grow=curTable[2],
		rank_min=curTable[3],
		rank_max=curTable[4],
		reward_goods=curTable[5],
		reward_count=curTable[6],
		reward_gift=curTable[7],
		reward_exp=curTable[8],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
