CSV.tables.table_lottery_draw={
[1]={1,'普通普通相机卡池',1,2,1,{10006,},'',{{20020,1,},{20020,10,},},{1,10,},{20002,150,},{20014,10,},'lottery_beer_rand_addpower',{10001,100064,},'ui://Lottery/ButtonDrawMain1','ui://Lottery/LotteryGacha0',{10001,100064,},{10,30,},},
[2]={2,'普通相机卡池',2,2,0,{},'',{{20021,1,},},{1,},{20002,150,},{20014,20,},'lottery_beer_rand_addpower',{10001,100064,},'ui://Lottery/ButtonDrawMain1','ui://Lottery/LotteryGacha0',{10001,100064,},{10,30,},},
[3]={3,'普通典藏相机卡池',3,2,0,{},'',{{20022,1,},},{1,},{20002,150,},{20014,30,},'lottery_beer_rand_addpower',{10001,100064,},'ui://Lottery/ButtonDrawMain1','ui://Lottery/LotteryGacha0',{10001,100064,},{10,30,},},
}
local tbl = CSV.tables.table_lottery_draw
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		lottery_item=curTable[3],
		step_rand_index=curTable[4],
		first_is_free=curTable[5],
		first_lottery_general=curTable[6],
		first_rand=curTable[7],
		consume_good=curTable[8],
		rand_time=curTable[9],
		discount_good=curTable[10],
		give_prop=curTable[11],
		use_formula=curTable[12],
		client_special_ids=curTable[13],
		client_title=curTable[14],
		client_backURL=curTable[15],
		client_item_ids=curTable[16],
		client_rand_power=curTable[17],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
