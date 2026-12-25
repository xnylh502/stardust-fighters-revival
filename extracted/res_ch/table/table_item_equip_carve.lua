CSV.tables.table_item_equip_carve={
}
local tbl = CSV.tables.table_item_equip_carve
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
		compose_id=curTable[8],
		compose_count=curTable[9],
		client_transfer=curTable[10],
		compose_cost=curTable[11],
		path=curTable[12],
		des=curTable[13],
		from=curTable[14],
		red_tips=curTable[15],
		use_tips=curTable[16],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
