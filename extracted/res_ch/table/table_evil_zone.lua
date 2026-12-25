CSV.tables.table_evil_zone={
[1]={1,0,2,0,},
[2]={2,3,10,5,},
[3]={3,11,30,8,},
[4]={4,31,50,10,},
[5]={5,51,90,15,},
[6]={6,91,100,30,},
}
local tbl = CSV.tables.table_evil_zone
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		evil_id=curTable[1],
		evil_min=curTable[2],
		evil_max=curTable[3],
		revived_time=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
