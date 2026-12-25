CSV.tables.table_activity_wishtree={
[1]={1,0,{20002,20002,20002,},{50,40,30,},{10,10,10,},1,{1,0,0,},},
[2]={2,0,{20002,20002,20002,},{50,40,30,},{10,10,10,},1,{1,0,0,},},
[3]={3,0,{20002,20002,20002,},{50,40,30,},{10,10,10,},1,{1,0,0,},},
[4]={4,0,{20002,20002,20002,},{50,40,30,},{10,10,10,},1,{1,0,0,},},
[5]={5,0,{20002,20002,20002,},{50,40,30,},{10,10,10,},1,{1,0,0,},},
}
local tbl = CSV.tables.table_activity_wishtree
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		vip_level=curTable[2],
		reward_goods=curTable[3],
		reward_count=curTable[4],
		rand_power=curTable[5],
		rand_count=curTable[6],
		show_type=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
