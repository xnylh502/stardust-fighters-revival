CSV.tables.table_first_charge={
[1]={1,60,{10001,139001,20020,30004,20001,},{1,1,3,3,30000,},{1,1,1,0,0,},'ccbResources/common_ui/Activity/wu.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitle1.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitleSmall1.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/WordsTipInfo.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/BoardMain.png','ccbResources/common_ui/HXH_Mall/HXH_First/Words6Nor.png',},
[2]={2,300,{31001,10059,30812,30811,20001,},{1,4,10,10,100000,},{1,1,1,0,0,},'ccbResources/common_ui/Activity/wu.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitle2.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitleSmall2.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/WordsTipInfo1.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/BoardMain1.png','ccbResources/common_ui/HXH_Mall/HXH_First/Words30Nor.png',},
[3]={3,980,{100087,100030,100026,100056,100027,100049,},{1,1,1,1,1,1,},{1,1,1,1,1,1,},'ccbResources/common_ui/Activity/wu.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitle3.png','ccbResources/common_ui/HXH_Mall/HXH_First/WordsTitleSmall3.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/WordsTipInfo1.png','ccbResources/common_ui/HXH_Mall/HXH_Charge/BoardMain1.png','ccbResources/common_ui/HXH_Mall/HXH_First/Words128Nor.png',},
}
local tbl = CSV.tables.table_first_charge
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		token=curTable[2],
		reward_goods=curTable[3],
		reward_count=curTable[4],
		show_type=curTable[5],
		star_path=curTable[6],
		icon_path_title=curTable[7],
		icon_path_topic=curTable[8],
		icon_path_tip=curTable[9],
		role_pic=curTable[10],
		button_pic=curTable[11],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
