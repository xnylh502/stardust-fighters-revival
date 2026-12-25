CSV.tables.client_table_monthgift_index={
[1]={1,'角色礼包','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/lieren.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon2.png',},
[2]={2,'卡片礼包','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/kapian.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon1.png',},
[3]={3,'综合礼包','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zonghe.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon4.png',},
[4]={4,'超值特供','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon6.png',},
[5]={5,'超值特供','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon6.png',},
[6]={6,'超值特供','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipCommon6.png',},
}
local tbl = CSV.tables.client_table_monthgift_index
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		pic=curTable[3],
		name_path=curTable[4],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
