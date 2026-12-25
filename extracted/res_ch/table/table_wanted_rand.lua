CSV.tables.table_wanted_rand={
[1]={1,3,'BBBA',{101001,101001,101001,101002,},55,},
[2]={2,3,'BBAA',{101001,101001,101002,101002,},40,},
[3]={3,3,'BAAA',{101001,101002,101002,101002,},5,},
}
local tbl = CSV.tables.table_wanted_rand
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		type=curTable[2],
		desc=curTable[3],
		rand_items=curTable[4],
		rand_power=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
