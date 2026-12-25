CSV.tables.table_lottery_normal_reward={
[1]={1,5,25,{10058,30002,20001,},{1,5,10000,},{1,0,0,},},
[2]={2,10,25,{20020,30002,20001,},{1,10,20000,},{1,0,0,},},
[3]={3,15,25,{10059,30002,20001,},{1,15,30000,},{1,0,0,},},
[4]={4,20,25,{190004,30003,20001,},{1,5,50000,},{1,0,0,},},
[5]={5,30,25,{31001,30003,20001,},{1,10,80000,},{1,0,0,},},
}
local tbl = CSV.tables.table_lottery_normal_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		lottery_time=curTable[2],
		lottery_consume=curTable[3],
		reward_goods=curTable[4],
		reward_count=curTable[5],
		show_type=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
