CSV.tables.table_singlecraft_rank_self={
[1]={1,1,1,160011,{139010,30453,20001,33018,},{1,1,250000,20,},},
[2]={2,2,2,160010,{139010,30453,20001,33018,},{1,1,200000,18,},},
[3]={3,3,3,160009,{139010,30452,20001,33018,},{1,1,150000,15,},},
[4]={4,4,20,'',{139008,30452,20001,33018,},{1,1,100000,13,},},
[5]={5,21,100,'',{139008,30451,20001,33018,},{1,1,80000,10,},},
}
local tbl = CSV.tables.table_singlecraft_rank_self
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		rank_min=curTable[2],
		rank_max=curTable[3],
		title_id=curTable[4],
		reward_goods=curTable[5],
		reward_count=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
