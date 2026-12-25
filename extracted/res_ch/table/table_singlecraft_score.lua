CSV.tables.table_singlecraft_score={
[1]={1,'一段',0,'',10,8,1000,{20001,20019,},{10000,80,},{20002,20019,},{50,200,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade1.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic1.png',},
[2]={2,'二段',1200,'',16,10,1100,{20001,20019,20003,},{20000,100,10,},{20002,20019,},{100,300,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade2.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic2.png',},
[3]={3,'三段',1400,'',20,12,1150,{20001,20019,20003,},{30000,120,20,},{20002,20019,},{150,400,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade3.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic3.png',},
[4]={4,'四段',1600,'',20,12,1200,{20001,20019,20003,},{30000,150,25,},{20002,20019,},{200,500,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade4.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic4.png',},
[5]={5,'五段',1800,'',22,12,1250,{20001,20019,20003,},{40000,180,30,},{20002,20019,},{300,600,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade5.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic5.png',},
[6]={6,'六段',2000,'',22,12,1300,{20001,20019,20003,},{40000,200,35,},{20002,20019,},{400,700,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade6.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic6.png',},
[7]={7,'七段',2200,160002,24,15,1400,{20001,20019,20003,},{50000,220,40,},{20002,20019,},{500,800,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade7.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic7.png',},
[8]={8,'八段',2400,160003,24,15,1500,{20001,20019,20003,},{50000,240,45,},{20002,20019,},{600,900,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade8.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic8.png',},
[9]={9,'九段',2600,160004,25,16,1600,{20001,20019,20003,},{60000,280,50,},{20002,20019,},{800,1000,},'ccbResources/common_ui/HXH_Arena/HXH_Grade/WordsDailyGrade9.png','ccbResources/common_ui/HXH_Arena/HXH_Grade/WordGradepic9.png',},
}
local tbl = CSV.tables.table_singlecraft_score
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		section_score=curTable[3],
		title_id=curTable[4],
		win_coin=curTable[5],
		fail_coin=curTable[6],
		reset_down=curTable[7],
		reward_goods=curTable[8],
		reward_count=curTable[9],
		season_reward_goods=curTable[10],
		season_reward_count=curTable[11],
		icon_num=curTable[12],
		title=curTable[13],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
