CSV.tables.table_sign_reward={
[3]={3,30452,1,},
[7]={7,20020,1,},
[15]={15,20001,30000,},
[27]={27,10058,1,},
}
local tbl = CSV.tables.table_sign_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		reward_id=curTable[2],
		reward_count=curTable[3],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
