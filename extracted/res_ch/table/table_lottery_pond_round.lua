CSV.tables.table_lottery_pond_round={
[1]={1,{20002,},{10,50,200,400,},400,1000,1,{{20028,1,},{20028,10,},{20002,300,},{20002,2700,},},{1,10,1,10,},{20002,150,},{20014,1,},{},{},'lottery_pond_rand_addpower',},
}
local tbl = CSV.tables.table_lottery_pond_round
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		round_index=curTable[1],
		special_ids=curTable[2],
		lottery_group=curTable[3],
		jump_count=curTable[4],
		lottery_limit=curTable[5],
		lottery_item=curTable[6],
		consume_good=curTable[7],
		rand_time=curTable[8],
		discount_good=curTable[9],
		give_prop=curTable[10],
		extra_rand=curTable[11],
		extra_power=curTable[12],
		use_formula=curTable[13],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
