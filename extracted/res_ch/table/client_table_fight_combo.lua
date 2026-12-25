CSV.tables.client_table_fight_combo={
[1]={1,'连击',-1,-1,-1,},
[2]={2,'无双1级',10,700001,1,},
[3]={3,'无双2级',15,700001,2,},
[4]={4,'无双3级',20,700001,3,},
[5]={5,'无双4级',30,700001,4,},
[6]={6,'无双5级',40,700001,5,},
[7]={7,'无双6级',50,700001,6,},
[8]={8,'无双7级',65,700001,7,},
[9]={9,'无双8级',80,700001,8,},
[10]={10,'无双9级',100,700001,9,},
[11]={11,'无双10级',150,700001,10,},
[12]={12,'无双上限',999999,-1,-1,},
}
local tbl = CSV.tables.client_table_fight_combo
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		combo_lv=curTable[1],
		combo_des=curTable[2],
		combo_condition=curTable[3],
		buff_id=curTable[4],
		buff_lv=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
