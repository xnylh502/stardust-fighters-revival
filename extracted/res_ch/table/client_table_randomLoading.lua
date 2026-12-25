CSV.tables.client_table_randomLoading={
[1]={1,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_kulapika_w.png',},
[2]={2,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_kuluoluo_w.png',},
[3]={3,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_niteluo_w.png',},
[4]={4,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_qiya_w.png',},
[5]={5,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_wang_w.png',},
[6]={6,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_xiaodi_w.png',},
[7]={7,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_xiaojie_w.png',},
[8]={8,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_xisuo_w.png',},
[9]={9,'ccbResources/common_ui/HXH_Login/BoardLoading/Loading.png','ccbResources/common_ui/HXH_Login/BoardLoading/BoardLoading_yiermi_w.png',},
}
local tbl = CSV.tables.client_table_randomLoading
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		bg=curTable[2],
		text=curTable[3],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
