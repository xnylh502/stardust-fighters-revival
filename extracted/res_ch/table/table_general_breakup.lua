CSV.tables.table_general_breakup={
[1]={1,0,6,0,{30506,50,},{1,},{1,},{5,},{0,},300000,1,0,1,0,0,},
[2]={2,1,6,0,{30506,200,},{1,1,},{30,30,},{5,5,},{1,1,},600000,2,0,1,0,0,},
[3]={3,1,6,5,{30506,400,},{1,1,1,},{40,40,40,},{5,5,5,},{2,2,2,},1000000,3,0,1,0,0,},
}
local tbl = CSV.tables.table_general_breakup
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		condition_level=curTable[2],
		condition_star=curTable[3],
		condition_awaken=curTable[4],
		exchange_store=curTable[5],
		exchange_generals=curTable[6],
		exchange_level=curTable[7],
		exchange_star=curTable[8],
		exchange_awaken=curTable[9],
		consume=curTable[10],
		add_level=curTable[11],
		add_step=curTable[12],
		add_skillLevel=curTable[13],
		halo_front_aniId=curTable[14],
		halo_back_aniId=curTable[15],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
