CSV.tables.client_table_npc={
}
local tbl = CSV.tables.client_table_npc
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		npc=curTable[2],
		spineId=curTable[3],
		aniName=curTable[4],
		aniScale=curTable[5],
		aniPath=curTable[6],
		icon=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
