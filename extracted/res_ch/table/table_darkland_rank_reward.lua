CSV.tables.table_darkland_rank_reward={
[1]={1,0,1,{{30915,3,},{35001,1,},{20001,100000,},},},
[2]={2,1,2,{{30915,2,},{35001,1,},{20001,80000,},},},
[3]={3,2,3,{{30915,1,},{35001,1,},{20001,50000,},},},
[4]={4,3,10,{{30913,1,},{35001,1,},{20001,30000,},},},
[5]={5,10,50,{{30913,1,},{20001,20000,},},},
[6]={6,50,9999,{{30911,1,},{20001,10000,},},},
}
local tbl = CSV.tables.table_darkland_rank_reward
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		rank_min=curTable[2],
		rank_max=curTable[3],
		rank_reward=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
