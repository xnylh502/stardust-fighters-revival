CSV.tables.table_integral_egg={
[1]={1,'承太郎',{121001,},{10,},{{40033,1,},{40017,1,},{31102,1,},{31101,1,},{30813,1,},{30812,1,},{20020,1,},{20021,1,},{190024,1,},},{20,20,40,15,20,10,80,500,20,},{150,100,20,50,50,100,80,1,120,},1,10,{{20024,10,},{30003,3,},{20001,30000,},},2500,140002,140001,10,259200,1728000,'ccbResources/common_ui/HXH_Acitivity/HXH_Random/WordsRandomTitle4.png',{{10033,1,},{10017,1,},{40033,1,},{30813,1,},{30812,1,},{31102,1,},{31101,1,},{10007,1,},{10011,1,},{10003,1,},{10002,1,},{10008,1,},{10022,},{10032,},},'ccbResources/common_ui/HXH_Acitivity/HXH_Random/IconGift.png','ccbResources/hero_half/half_wj_33.png','ccbResources/common_ui/JJ_Recruit/Board_left1.png',},
[2]={2,'玛莱雅',{121003,},{10,},{{40004,1,},{130005,1,},{31102,1,},{31101,1,},{30813,1,},{30812,1,},{20020,1,},{20021,1,},{190024,1,},},{20,5,40,15,20,10,80,500,20,},{150,100,20,50,50,100,80,1,120,},1,10,{{20024,10,},{30003,3,},{20001,30000,},},2500,140004,140001,10,259200,1728000,'ccbResources/common_ui/HXH_Acitivity/HXH_Random/WordsRandomTitle3.png',{{10004,1,},{10043,1,},{40004,1,},{30813,1,},{30812,1,},{31102,1,},{31101,1,},{10005,1,},{10001,1,},{10014,1,},{10002,1,},{10008,1,},{10022,},{10032,},},'ccbResources/common_ui/HXH_Acitivity/HXH_Random/IconGift.png','ccbResources/hero_half/half_wj_4.png','ccbResources/common_ui/JJ_Recruit/Board_left1_1.png',},
[3]={3,'西撒',{121004,},{10,},{{40035,1,},{130003,1,},{31102,1,},{31101,1,},{30813,1,},{30812,1,},{20020,1,},{20021,1,},{190024,1,},},{20,5,40,15,20,10,80,500,20,},{150,100,20,50,50,100,80,1,120,},1,10,{{20024,10,},{30003,3,},{20001,30000,},},2500,140005,140001,10,259200,1728000,'ccbResources/common_ui/HXH_Acitivity/HXH_Random/WordsRandomTitle1.png',{{10035,1,},{10013,1,},{40035,1,},{30813,1,},{30812,1,},{31102,1,},{31101,1,},{10029,1,},{10026,1,},{10034,1,},{10002,1,},{10008,1,},{10022,},{10032,},},'ccbResources/common_ui/HXH_Acitivity/HXH_Random/IconGift.png','ccbResources/hero_half/half_wj_35.png','ccbResources/common_ui/JJ_Recruit/Board_left1_2.png',},
}
local tbl = CSV.tables.table_integral_egg
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		rand_item=curTable[3],
		rand_power=curTable[4],
		exchange_goods=curTable[5],
		exchange_integral=curTable[6],
		exchange_count=curTable[7],
		consume_token=curTable[8],
		consume_token_ten=curTable[9],
		gift_content=curTable[10],
		gift_consume=curTable[11],
		first_rand=curTable[12],
		ten_rand=curTable[13],
		get_integral=curTable[14],
		subject_duration=curTable[15],
		exchange_time=curTable[16],
		background=curTable[17],
		client_goods=curTable[18],
		path=curTable[19],
		show_path=curTable[20],
		type_hero=curTable[21],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
