CSV.tables.client_table_world_boss={
[1]={1,'吉良吉影',10,{1,50,},{791001,791100,},{'吉良吉影',},{301,208,1031,},5,'',1,},
[8000000]={8000000,'秘宝猛兽',60,{1,50,},{800000,},{'秘宝猛兽',},{1108,1134,1111,},22,800,0,},
[8000001]={8000001,'遥控鼠王',60,{1,50,},{800001,},{'秘宝猛兽',},{1140,1141,1142,1108,1134,1111,},22,1133,1,},
}
local tbl = CSV.tables.client_table_world_boss
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		animal_id=curTable[1],
		name=curTable[2],
		init_level=curTable[3],
		max_grow=curTable[4],
		zone_bosses=curTable[5],
		map_roleName=curTable[6],
		feature=curTable[7],
		battle_bg=curTable[8],
		map_role=curTable[9],
		is_attack=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
