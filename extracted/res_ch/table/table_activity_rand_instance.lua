CSV.tables.table_activity_rand_instance={
[1]={1,'鼠运天降',100001,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[2]={2,'鼠运天降',100007,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[3]={3,'鼠运天降',100014,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[4]={4,'鼠运天降',100028,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[5]={5,'鼠运天降',100042,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[6]={6,'鼠运天降',100056,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[7]={7,'鼠运天降',100070,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[8]={8,'鼠运天降',100084,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[9]={9,'鼠运天降',100098,20,{666,},{{130405,1,},},6000,8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
}
local tbl = CSV.tables.table_activity_rand_instance
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		instance_id=curTable[1],
		name=curTable[2],
		open_instance=curTable[3],
		open_level=curTable[4],
		instance_stage=curTable[5],
		reward_goods=curTable[6],
		battle_value=curTable[7],
		battle_bg=curTable[8],
		feature=curTable[9],
		boss_roleId=curTable[10],
		instance_pic1=curTable[11],
		instance_pic2=curTable[12],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
