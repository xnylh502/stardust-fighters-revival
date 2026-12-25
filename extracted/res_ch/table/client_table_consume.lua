CSV.tables.client_table_consume={
[1]={1,'消耗钻石',1,'CONSUME_TYPE_TOKEN','消耗钻石送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计消耗:%s钻石','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计消耗</text><color>r=0,g=255,b=255</color><text> %d </text><text>钻石可领</text>',},
[2]={2,'消耗体力',2,'CONSUME_TYPE_POWER','消耗体力送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计消耗:%d体力','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计消耗</text><color>r=0,g=255,b=255</color><text> %d </text><text>体力可领</text>',},
[3]={3,'消耗金币',3,'CONSUME_TYPE_MONEY','消耗金币送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计消耗:%s金币','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计消耗</text><color>r=0,g=255,b=255</color><text> %s </text><text>金币可领</text>',},
[4]={4,'试炼场次数',4,'CONSUME_TYPE_WANTED','试炼场次数送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp2.png','已累计挑战:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计挑战试炼场</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
[6]={6,'本服格斗次数',6,'CONSUME_TYPE_LADDER','本服格斗次数送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp2.png','已累计挑战:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计挑战本服格斗</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
[9]={9,'采果子',9,'CONSUME_TYPE_WONDERLAND_FRUIT','采果子送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp1.png','已累计采集:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计采集果实</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
[10]={10,'普通相机次数',10,'CONSUME_TYPE_LOTTERY_BEER','普通相机次数送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计消耗普通相机:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计消耗普通相机</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
[12]={12,'大草原杀人',12,'CONSUME_TYPE_WONDERLAND_KILL','大草原杀人送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp2.png','已累计战胜:%d人','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计战胜玩家</text><color>r=0,g=255,b=255</color><text> %d </text><text>人可领</text>',},
[16]={16,'限时招募次数',16,'CONSUME_TYPE_INTEGRAL','限时招募次数送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计抓取:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计抓取</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
[17]={17,'许愿屋次数',17,'CONSUME_TYPE_XUYUAN','许愿屋次数送豪礼','ccbResources/common_ui/HXH_Acitivity/WordsTipTopUp.png','已累计许愿:%d次','ccbResources/common_ui/Activity/Tip15.png',-1,'<text>累计许愿</text><color>r=0,g=255,b=255</color><text> %d </text><text>次可领</text>',},
}
local tbl = CSV.tables.client_table_consume
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		info=curTable[2],
		type=curTable[3],
		consume=curTable[4],
		title=curTable[5],
		path=curTable[6],
		count=curTable[7],
		path_count=curTable[8],
		resource=curTable[9],
		acount=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
