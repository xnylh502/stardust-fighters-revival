CSV.tables.table_recovery={
[1]={1,20001,1,50,{30001,},'等级重生',},
[2]={2,20001,1,50,{30001,},'品阶重生',},
[3]={3,20001,1,50,{30001,},'技能重生',},
[4]={4,20001,1,50,{30001,},'天赋重生',},
[5]={5,20001,1,50,{30001,},'等级重生',},
[6]={6,20001,1,50,{30001,},'锻造重生',},
[7]={7,20001,1,50,{30001,},'刻印重生',},
}
local tbl = CSV.tables.table_recovery
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		consume_goods=curTable[2],
		consume_count=curTable[3],
		consume_token=curTable[4],
		back_goods=curTable[5],
		des=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
