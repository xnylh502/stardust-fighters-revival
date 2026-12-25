CSV.tables.table_league_instance={
[1]={1,'银色战车',0,1,0,{500001,},8,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{50,10000,},{75,15000,},{100,25000,},},{{20007,50,},},{{20007,50,},},{103,107,},'18|4|22','8～10人',30000,1,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD1.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD1_Unopened.png','',},
[2]={2,'暗蓝之月',0,1,0,{500002,},11,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{60,12000,},{80,18000,},{120,30000,},},{{20007,50,},},{{20007,50,},},{101,},'18|4|22','8～10人',50000,2,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD2.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD2_Unopened.png','',},
[3]={3,'黑檀木恶魔',0,1,0,{500003,},2,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{70,16000,},{90,24000,},{150,40000,},},{{20007,50,},},{{20007,50,},},{103,107,},'21|2|11','10～12人',80000,3,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD3.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD3_Unopened.png','',},
[4]={4,'皇帝',0,1,0,{500004,},4,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{80,20000,},{100,30000,},{160,50000,},},{{20007,50,},},{{20007,50,},},{103,107,},'21|2|11','10～12人',150000,4,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD4.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD4_Unopened.png','',},
[5]={5,'正义',0,1,0,{500005,},2,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{90,24000,},{120,36000,},{180,60000,},},{{20007,50,},},{{20007,50,},},{101,},'28|19|14','12～14人',250000,5,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD5.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD5_Unopened.png','',},
[6]={6,'死神13',0,1,0,{500006,},9,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{100,28000,},{130,42000,},{200,70000,},},{{20007,50,},},{{20007,50,},},{101,},'28|19|14','12～14人',400000,6,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD6.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD6_Unopened.png','',},
[7]={7,'女教皇',0,1,0,{500007,},12,{0.3,0.6,1,},{{20007,20001,},{20007,20001,},{20007,20001,},},{{120,32000,},{150,48000,},{225,80000,},},{{20007,50,},},{{20007,50,},},{101,},'9|15|16','14～16人',600000,7,'ccbResources/common_ui/JJ_Guild/GuildTravis/SD7.png','ccbResources/common_ui/JJ_Guild/GuildTravis/SD7_Unopened.png','',},
}
local tbl = CSV.tables.table_league_instance
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		instance_id=curTable[1],
		instance_name=curTable[2],
		instance_type=curTable[3],
		open_level=curTable[4],
		consume_power=curTable[5],
		boss_mobs=curTable[6],
		battle_bg=curTable[7],
		reward_zone=curTable[8],
		boss_goods=curTable[9],
		boss_count=curTable[10],
		battle_win_reward=curTable[11],
		battle_lose_reward=curTable[12],
		feature=curTable[13],
		boss_roleId=curTable[14],
		recommend_number=curTable[15],
		recommend_power=curTable[16],
		instance_des=curTable[17],
		back_img=curTable[18],
		name_img=curTable[19],
		back_big_img=curTable[20],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
