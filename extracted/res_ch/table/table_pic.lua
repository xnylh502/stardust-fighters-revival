CSV.tables.table_pic={
[1]={1,'ccbResources/common_ui/HXH_Acitivity/WordsTipAddUp.png','ccbResources/common_ui/HXH_Acitivity/OrnUpTop.png','',},
[2]={2,'ccbResources/common_ui/HXH_Acitivity/WordsTipAddUp1.png','ccbResources/common_ui/HXH_Acitivity/OrnUpTop1.png','',},
[11]={11,'ccbResources/common_ui/HXH_Acitivity/WordsTipChange.png','ccbResources/hero_half/half_wj_jin.png','',},
[12]={12,'ccbResources/common_ui/HXH_Acitivity/WordsTipChange.png','ccbResources/hero_half/half_wj_xinchang.png','',},
[21]={21,'ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityName1.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityBoss1.png','',},
[22]={22,'ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityName2.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityBoss2.png','',},
}
local tbl = CSV.tables.table_pic
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		pic_id=curTable[1],
		path=curTable[2],
		path2=curTable[3],
		generalId=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
