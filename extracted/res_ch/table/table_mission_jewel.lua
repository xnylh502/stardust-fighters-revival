CSV.tables.table_mission_jewel={
[2]={2,'第二期',8,7,{1,2,5,},{1,2,3,4,5,6,},{2,2,5,8,8,0,},{0,3,3,8,15,15,},{130201,130202,},{1,6,},100,{{30003,3,},{20001,36000,},{31101,1,},{31102,1,},{30453,1,},{30506,3,},{139008,1,},{30813,1,},},{10,10,35,100,120,80,100,30,},{1,1,2,1,1,1,1,3,},{1,1,0,0,0,0,0,0,},7075,7038,},
[4]={4,'第四期',22,7,{3,4,5,},{1,2,3,4,5,6,},{0,6,15,30,0,0,},{0,0,6,15,30,30,},{130201,130202,},{1,6,},100,{{30003,3,},{20001,36000,},{31101,1,},{31102,1,},{30453,1,},{30506,3,},{139008,1,},{130202,1,},},{10,10,35,100,120,80,100,30,},{1,1,2,1,1,1,1,3,},{1,1,0,0,0,0,0,0,},7075,7018,},
}
local tbl = CSV.tables.table_mission_jewel
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		month_open_day=curTable[3],
		day_num=curTable[4],
		check_type=curTable[5],
		check_star=curTable[6],
		add_jewel_star=curTable[7],
		add_jewel_upstar=curTable[8],
		check_goods=curTable[9],
		add_jewel_goods=curTable[10],
		daily_limit=curTable[11],
		exchange_goods=curTable[12],
		exchange_jewel=curTable[13],
		exchange_count=curTable[14],
		exchange_daily_update=curTable[15],
		daily_mission=curTable[16],
		final_mission=curTable[17],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
