CSV.tables.table_runes={
[1]={1,'1胜5负',{20001,},{3000,},{0,},'我方1名选手取胜',},
[2]={2,'2胜4负',{20001,},{10000,},{0,},'我方2名选手取胜',},
[3]={3,'3胜3负',{20001,20015,},{10000,1,},{0,0,},'我方3名选手取胜',},
[4]={4,'4胜2负',{20001,20015,},{20000,2,},{0,0,},'我方4名选手取胜',},
[5]={5,'5胜1负',{20001,20015,139007,},{30000,2,1,},{0,1,0,},'我方5名选手取胜',},
[6]={6,'6胜0负',{20001,20015,139007,30451,},{50000,3,1,1,},{0,1,1,0,},'我方6名选手取胜',},
}
local tbl = CSV.tables.table_runes
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		reward_goods=curTable[3],
		reward_count=curTable[4],
		show_type=curTable[5],
		des=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
