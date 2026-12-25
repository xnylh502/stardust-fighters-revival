CSV.tables.table_praise_reward={
[0]={0,10,{20002,},{1,},{0,},},
[1]={1,5,{20002,},{1,},{0,},},
[2]={2,20,{20002,},{3,},{0,},},
[3]={3,100,{20002,},{1,},{1,},},
}
local tbl = CSV.tables.table_praise_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		praise_min=curTable[2],
		reward_goods=curTable[3],
		reward_count=curTable[4],
		show_type=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
