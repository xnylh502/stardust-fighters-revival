CSV.tables.client_table_arena_big_type={
[1]={1,'本服排行榜','',{101,102,103,},},
[2]={2,'世界排行榜','',{201,202,203,204,},},
}
local tbl = CSV.tables.client_table_arena_big_type
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		big_id=curTable[1],
		name=curTable[2],
		path=curTable[3],
		small_ids=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
