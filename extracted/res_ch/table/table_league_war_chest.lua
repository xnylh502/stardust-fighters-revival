CSV.tables.table_league_war_chest={
[1]={1,{20002,},{100,},{1,},'帮战冠军宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest1.png',},
[2]={2,{20002,},{100,},{1,},'帮战亚军宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest2.png',},
[3]={3,{20002,},{100,},{1,},'帮战季军宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest3.png',},
[4]={4,{20002,},{100,},{1,},'帮战第4名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[5]={5,{20002,},{100,},{1,},'帮战第5名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[6]={6,{20002,},{100,},{1,},'帮战第6名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[7]={7,{20002,},{100,},{1,},'帮战第7名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[8]={8,{20002,},{100,},{1,},'帮战第8名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[9]={9,{20002,},{100,},{1,},'帮战第9名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[10]={10,{20002,},{100,},{1,},'帮战第10名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[11]={11,{20002,},{100,},{1,},'帮战第11名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[12]={12,{20002,},{100,},{1,},'帮战第12名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[13]={13,{20002,},{100,},{1,},'帮战第13名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[14]={14,{20002,},{100,},{1,},'帮战第14名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[15]={15,{20002,},{100,},{1,},'帮战第15名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
[16]={16,{20002,},{100,},{1,},'帮战第16名宝箱，每日可领取一次。','ccbResources/common_ui/League/Chest4.png',},
}
local tbl = CSV.tables.table_league_war_chest
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		reward_goods=curTable[2],
		reward_count=curTable[3],
		show_type=curTable[4],
		des=curTable[5],
		icon_path=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
