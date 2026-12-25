CSV.tables.table_potato_break={
[1]={1,{34001,100,},0,0,100000,},
[2]={2,{34002,150,},1,0,200000,},
[3]={3,{34003,200,},1,0,400000,},
[4]={4,{34004,250,},1,0,600000,},
[5]={5,{34005,300,},2,0,900000,},
}
local tbl = CSV.tables.table_potato_break
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		exchange_prop=curTable[2],
		exchange_count=curTable[3],
		exchange_level=curTable[4],
		consume=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
