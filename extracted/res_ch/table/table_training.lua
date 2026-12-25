CSV.tables.table_training={
[1]={1,'暗杀者',{1,},1,{{20002,50,},},25,9,1119,'ccbResources/common_ui/Train/TitleTip1.png','技能就绪后最好不要立刻释放，等敌人快落地再放，可延长敌人浮空时间哦~',},
[2]={2,'张飞',{1,},2,{{20002,50,},},60,6,1119,'ccbResources/common_ui/Train/TitleTip2.png','技能就绪后最好不要立刻释放，等敌人快落地再放，可延长敌人浮空时间哦~',},
[3]={3,'小乔',{1,},3,{{20002,50,},},90,8,1119,'ccbResources/common_ui/Train/TitleTip3.png','掌握技能释放时机，提升连斩数使无双状态不断进化，是今后克敌制胜的关键！',},
[4]={4,'司马懿',{1,},5,{{20002,50,},},120,6,1119,'ccbResources/common_ui/Train/TitleTip4.png','技能亮起后CD会继续走下一轮，最多可攒两个豆。多攒一攒再释放可更好地堆高连斩数！',},
[5]={5,'吕布',{1,},6,{{20002,100,},},150,5,1119,'ccbResources/common_ui/Train/TitleTip5.png','技能亮起后CD会继续走下一轮，最多可攒两个豆。多攒一攒再释放可更好地堆高连斩数！',},
}
local tbl = CSV.tables.table_training
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		instance_id=curTable[1],
		instance_name=curTable[2],
		instance_pack=curTable[3],
		challenge_level=curTable[4],
		reward_goods=curTable[5],
		combo_count=curTable[6],
		battle_bg=curTable[7],
		boss_roleId=curTable[8],
		instance_icon=curTable[9],
		instance_des=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
