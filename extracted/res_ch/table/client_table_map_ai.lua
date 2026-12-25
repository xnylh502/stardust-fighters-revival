CSV.tables.client_table_map_ai={
[1]={1,{1,0,},{1,0,},{1,0,},},
[601]={601,{2,0,},{2,0,},{2,0,},},
[602]={602,{2,0,},{2,0,},{2,0,},},
[603]={603,{2,0,},{2,0,},{2,0,},},
[604]={604,{2,0,},{1,0,},{1,0,},},
[605]={605,{1,0,},{1,0,},{1,0,},},
[606]={606,{1,0,},{1,0,},{1,0,},},
[607]={607,{1,0,},{1,0,},{1,0,},},
[608]={608,{2,60,},{2,40,},{2,10,},},
[609]={609,{1,0,},{10000,0,},{10000,0,},},
[610]={610,{2,100000,},{10000,0,},{10000,0,},},
}
local tbl = CSV.tables.client_table_map_ai
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		common_param=curTable[2],
		skill_param=curTable[3],
		death_param=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
