CSV.tables.client_table_help_big_type={
[1]={1,'角色','',{101,102,103,},},
[2]={2,'卡片','',{201,202,203,},},
[3]={3,'战斗','',{301,302,303,304,305,306,307,},},
}
local tbl = CSV.tables.client_table_help_big_type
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
