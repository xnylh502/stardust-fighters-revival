CSV.tables.table_wonderland_map_block={
[1035]={1035,'果实收集者',{1,2,},4,5,1,1050,1130,{0,0,100,100,},{0,0,120,240,},1,5,'',0.65,10103,'果实收集者','ccbResources/common_ui/HXH_Wonderland/NPCname1.png',{0,200,},},
[1036]={1036,'猜拳',{},4,5,1,1380,1130,{0,0,100,100,},{0,0,120,240,},1,5,'',0.65,10102,'猜拳','ccbResources/common_ui/HXH_Wonderland/NPCname2.png',{0,205,},},
[1037]={1037,'钓鱼',{},4,5,1,1670,1130,{0,0,100,100,},{0,0,120,240,},1,5,'',0.65,10101,'钓鱼','ccbResources/common_ui/HXH_Wonderland/NPCname3.png',{0,220,},},
[1038]={1038,'传送门',{},4,5,1,120,940,{0,0,0,0,},{0,0,140,220,},0,5,'',0.8,300900,'','',{},},
[1039]={1039,'双色球',{1,2,},4,5,1,1670,1130,{0,0,100,100,},{0,0,120,240,},1,5,'',0.65,10100,'双色球','ccbResources/common_ui/HXH_Wonderland/NPCname4.png',{0,220,},},
}
local tbl = CSV.tables.table_wonderland_map_block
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
