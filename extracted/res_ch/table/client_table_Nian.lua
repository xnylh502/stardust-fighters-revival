CSV.tables.client_table_Nian={
[8000000]={8000000,'ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BossName.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityBoss1.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/WordsBossTipnianshou.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/Boss.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonHongbaoNor.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonHongbaoSel.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonHongbaoDis.png',1,},
[8000001]={8000001,'ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BossNameshu.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BoardActivityBoss2.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/WordsBossTipshuwang.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/BOSSshu.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonFuDaiNor.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonFuDaiSel.png','ccbResources/common_ui/HXH_Acitivity/Activity_Boss/ButtonFuDaiDis.png',2,},
}
local tbl = CSV.tables.client_table_Nian
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		boss_id=curTable[1],
		name_path=curTable[2],
		act_path=curTable[3],
		boss_title_path=curTable[4],
		boss_icon_path=curTable[5],
		botton_nor=curTable[6],
		botton_sel=curTable[7],
		botton_dis=curTable[8],
		build_id=curTable[9],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
