CSV.tables.table_league_fish={
[1]={1,'青石斑',1,100,180,{30001,},'ccbResources/common_ui/HXH_Fishing/WordsFishingName1.png','ccbResources/common_ui/HXH_Fishing/fish1.png',135,'ccbResources/common_ui/HXH_Fishing/FrameFishing1.png',},
[2]={2,'犬牙斑',2,80,300,{30002,},'ccbResources/common_ui/HXH_Fishing/WordsFishingName2.png','ccbResources/common_ui/HXH_Fishing/fish2.png',136,'ccbResources/common_ui/HXH_Fishing/FrameFishing2.png',},
[3]={3,'老虎斑',3,60,480,{30003,},'ccbResources/common_ui/HXH_Fishing/WordsFishingName3.png','ccbResources/common_ui/HXH_Fishing/fish3.png',137,'ccbResources/common_ui/HXH_Fishing/FrameFishing3.png',},
[4]={4,'沼泽之王',4,45,600,{30004,},'ccbResources/common_ui/HXH_Fishing/WordsFishingName4.png','ccbResources/common_ui/HXH_Fishing/fish4.png',138,'ccbResources/common_ui/HXH_Fishing/FrameFishing4.png',},
}
local tbl = CSV.tables.table_league_fish
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		fish_id=curTable[1],
		fish_name=curTable[2],
		fish_quality=curTable[3],
		rand_power=curTable[4],
		fishing_duration=curTable[5],
		rand_items=curTable[6],
		image_title=curTable[7],
		fish_image=curTable[8],
		fish_ani=curTable[9],
		image_board=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
