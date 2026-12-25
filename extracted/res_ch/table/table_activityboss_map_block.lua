CSV.tables.table_activityboss_map_block={
[1044]={1044,300306,8000000,99,{1,},4,5,1,1120,240,{-80,0,160,320,},{0,0,200,250,},1,5,'',1,3065,'活动boss','ccbResources/common_ui/HXH_Wonderland/NPCname1.png',{0,300,},},
[1045]={1045,300306,8000001,99,{2,},4,5,1,1120,240,{-80,0,160,320,},{0,0,200,250,},1,5,'',1,3077,'活动boss','ccbResources/common_ui/HXH_Wonderland/NPCname1.png',{0,300,},},
}
local tbl = CSV.tables.table_activityboss_map_block
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		build_id=curTable[1],
		name=curTable[2],
		picId=curTable[3],
		level=curTable[4],
		show_scene=curTable[5],
		block_cell=curTable[6],
		build_type=curTable[7],
		be_attacked=curTable[8],
		build_x=curTable[9],
		build_y=curTable[10],
		balk_rt=curTable[11],
		touch_rt=curTable[12],
		is_mirror=curTable[13],
		draw_order=curTable[14],
		path=curTable[15],
		spine_scale=curTable[16],
		spine_id=curTable[17],
		des=curTable[18],
		name_path=curTable[19],
		name_pos=curTable[20],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
