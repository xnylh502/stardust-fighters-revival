CSV.tables.table_item_equip_forge={
}
local tbl = CSV.tables.table_item_equip_forge
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		quality=curTable[3],
		price=curTable[4],
		drop_count=curTable[5],
		drop_time=curTable[6],
		overdue_time=curTable[7],
		path=curTable[8],
		des=curTable[9],
		from=curTable[10],
		red_tips=curTable[11],
		use_tips=curTable[12],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
