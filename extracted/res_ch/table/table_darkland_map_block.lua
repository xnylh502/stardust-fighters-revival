CSV.tables.table_darkland_map_block={
[1040]={1040,'安全区',{1,},4,5,0,0,540,{0,0,0,0,},{0,0,1060,600,},0,5,'ccbResources/common_ui/HXH_Wonderland/portLine.png','','','','',{},},
[1041]={1041,'安全区上方阻挡',{1,},4,5,0,250,1040,{0,0,0,0,},{0,0,240,320,},0,5,'ccbResources/common_ui/HXH_Wonderland/portUp.png','','','','',{},},
[1042]={1042,'安全区下方阻挡',{1,},4,5,0,0,530,{0,0,560,80,},{0,0,140,220,},0,5,'ccbResources/common_ui/HXH_Wonderland/portDown.png','','','','',{},},
[1043]={1043,'安全区上方阻挡2',{1,},4,5,0,250,1040,{0,0,320,160,},{0,0,240,320,},0,5,'ccbResources/common_ui/HXH_Wonderland/portUp2.png','','','','',{},},
}
local tbl = CSV.tables.table_darkland_map_block
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		build_id=curTable[1],
		build_name=curTable[2],
		show_scene=curTable[3],
		block_cell=curTable[4],
		build_type=curTable[5],
		be_attacked=curTable[6],
		build_x=curTable[7],
		build_y=curTable[8],
		balk_rt=curTable[9],
		touch_rt=curTable[10],
		is_mirror=curTable[11],
		draw_order=curTable[12],
		path=curTable[13],
		spine_scale=curTable[14],
		spine_id=curTable[15],
		des=curTable[16],
		name_path=curTable[17],
		name_pos=curTable[18],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
