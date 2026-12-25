CSV.tables.table_pay_reward={
[1]={1,'专享礼包1',20000,{20002,30453,139008,},{2000,1,1,},},
[2]={2,'专享礼包2',80000,{20002,30453,139009,},{5000,2,1,},},
[3]={3,'专享礼包3',200000,{20002,30453,139009,},{10000,3,2,},},
[4]={4,'专享礼包4',500000,{20002,30453,139009,},{20000,6,3,},},
[5]={5,'专享礼包5',1000000,{20002,30453,139009,},{30000,10,5,},},
[6]={6,'专享礼包6',2000000,{20002,30453,139009,},{50000,20,10,},},
}
local tbl = CSV.tables.table_pay_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		charge_token=curTable[3],
		reward_goods=curTable[4],
		reward_count=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
