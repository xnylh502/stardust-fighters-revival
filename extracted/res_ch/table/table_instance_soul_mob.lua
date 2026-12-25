CSV.tables.table_instance_soul_mob={
[1]={1,'鼠运天降',{130101,130102,130103,},{},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[2]={2,'鼠运天降',{130101,130102,130103,},{},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[3]={3,'鼠运天降',{130101,130102,130103,},{},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[4]={4,'鼠运天降',{130101,130102,130103,},{},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[5]={5,'鼠运天降',{130101,130102,130103,},{},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[6]={6,'鼠运天降',{130101,130102,130103,},{{20002,100,},{20001,100,},},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[7]={7,'鼠运天降',{130101,130102,130103,},{{20002,100,},{20001,100,},},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[8]={8,'鼠运天降',{130101,130102,130103,},{{20002,100,},{20001,100,},},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
[9]={9,'鼠运天降',{130101,130102,130103,},{{20002,100,},{20001,100,},},{20002,20001,},{100,100,},{104,105,106,},8,{1140,1108,1134,1143,1111,},1135,'ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconElite_ac_1_1.png','ccbResources/common_ui/HXH_Instance/HXH_InfoIcon/IconInstanceInfomation_ac1.png',},
}
local tbl = CSV.tables.table_instance_soul_mob
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		instance_id=curTable[1],
		name=curTable[2],
		monster_stage=curTable[3],
		first_rewards=curTable[4],
		reward_goods=curTable[5],
		reward_count=curTable[6],
		rand_item=curTable[7],
		battle_bg=curTable[8],
		feature=curTable[9],
		boss_roleId=curTable[10],
		instance_pic1=curTable[11],
		instance_pic2=curTable[12],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
