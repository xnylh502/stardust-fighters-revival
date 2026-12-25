CSV.tables.table_activity_mission_item={
[1]={1,'采集果子',5,20,{{30002,},{1,},},10,30,0,},
[2]={2,'切磋次数',40,10,{{30002,},{1,},},10,30,0,},
[3]={3,'将几个猎人升到五星',38,1,{{30002,},{1,},},10,0,0,},
}
local tbl = CSV.tables.table_activity_mission_item
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		mission_type=curTable[3],
		condition=curTable[4],
		reward_goods=curTable[5],
		score=curTable[6],
		open_level=curTable[7],
		open_instance=curTable[8],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
