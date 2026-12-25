CSV.tables.table_league_donate={
[1]={1,0,60000,100,10,50,0,},
[2]={2,30,0,180,10,100,0,},
[3]={3,98,0,380,10,300,0,},
}
local tbl = CSV.tables.table_league_donate
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		type=curTable[1],
		consume_token=curTable[2],
		consume_money=curTable[3],
		reward_token=curTable[4],
		reward_contribution=curTable[5],
		reward_exp=curTable[6],
		reward_active=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
