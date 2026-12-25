CSV.tables.table_league_animals={
[1]={1,'天堂制造-迪奥',1,360,10,{1,50,},{601001,601100,},{0.3,0.4,},{'天堂制造-迪奥','天堂制造-迪奥',},{101,107,},6,},
}
local tbl = CSV.tables.table_league_animals
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		animal_id=curTable[1],
		name=curTable[2],
		limit_level=curTable[3],
		consume_res=curTable[4],
		init_level=curTable[5],
		max_grow=curTable[6],
		zone_bosses=curTable[7],
		boss_ratio=curTable[8],
		map_roleName=curTable[9],
		feature=curTable[10],
		battle_bg=curTable[11],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
