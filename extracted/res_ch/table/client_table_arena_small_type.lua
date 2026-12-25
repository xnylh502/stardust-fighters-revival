CSV.tables.client_table_arena_small_type={
[101]={101,'今日排名','',},
[102]={102,'本轮排名','',},
[103]={103,'上轮排名','',},
[201]={201,'今日排名','',},
[202]={202,'昨日排名','',},
[203]={203,'上赛季排名','',},
[204]={204,'赛区精英','',},
}
local tbl = CSV.tables.client_table_arena_small_type
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		small_id=curTable[1],
		help_id=curTable[2],
		path=curTable[3],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
