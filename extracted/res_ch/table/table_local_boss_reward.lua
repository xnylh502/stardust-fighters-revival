CSV.tables.table_local_boss_reward={
[1]={1,0,200,0,1,{20002,20001,130101,},{200,150000,2,},},
[2]={2,0,200,1,3,{20002,20001,130101,},{150,100000,1,},},
[3]={3,0,200,3,10,{20002,20001,130102,},{100,80000,3,},},
[4]={4,0,200,10,20,{20002,20001,130102,},{75,60000,2,},},
[5]={5,0,200,20,50,{20002,20001,130102,},{50,50000,1,},},
[6]={6,0,200,50,100,{20002,20001,130102,},{40,30000,1,},},
[7]={7,0,200,100,1000,{20002,20001,},{30,10000,},},
}
local tbl = CSV.tables.table_local_boss_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		bosslevel_min=curTable[2],
		bosslevel_max=curTable[3],
		rank_min=curTable[4],
		rank_max=curTable[5],
		reward_goods=curTable[6],
		reward_count=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
