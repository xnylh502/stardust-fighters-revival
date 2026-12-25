CSV.tables.table_wonderland={
[1]={1,'安多尼拔（新手）',{0,86400,},15,200,1,0,0,0,0,0,{{31001,1120,480,},},{100,150,},{850,50,},{' ',},'ccbResources/talent_word/wu.png','ccbResources/talent_word/wu.png',18,1,{206,238,241,},},
[2]={2,'安多尼拔',{0,86400,},15,200,0,0,1,0,0,50,{{11001,1120,480,},{11002,1600,400,},{11003,2000,560,},{11004,880,400,},{12004,800,720,},{13004,1520,240,},{14004,2240,720,},{11005,1120,320,},{12005,1360,800,},{13005,1840,320,},{14005,1760,800,},},{100,150,},{850,50,},{},'ccbResources/talent_word/wu.png','ccbResources/talent_word/wu.png',18,1,{206,238,241,},},
[3]={3,'大草原',{0,86400,},16,200,0,1,1,0,0,50,{{21001,960,720,},{22001,1440,720,},{23001,1920,720,},{24001,960,400,},{25001,1440,400,},{26001,1920,400,},{21002,720,880,},{22002,1680,880,},{23002,1200,560,},{24002,2160,560,},{25002,720,240,},{26002,1680,240,},{21003,1200,880,},{22003,2160,880,},{23003,720,560,},{24003,1680,560,},{25003,1200,240,},{26003,2160,240,},},{100,150,},{850,50,},{},'ccbResources/talent_word/wu.png','ccbResources/talent_word/wu.png',21,1,{207,239,242,},},
[4]={4,'大草原（新手）',{0,86400,},16,200,1,0,0,0,0,0,{{41001,800,800,},},{100,150,},{850,50,},{},'ccbResources/talent_word/wu.png','ccbResources/talent_word/wu.png',21,1,{207,239,242,},},
}
local tbl = CSV.tables.table_wonderland
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		wonderland_id=curTable[1],
		wonderland_name=curTable[2],
		open_time=curTable[3],
		mix_level=curTable[4],
		max_level=curTable[5],
		is_novice=curTable[6],
		is_battle=curTable[7],
		is_halo=curTable[8],
		optimize_degree=curTable[9],
		max_people=curTable[10],
		branch_condition=curTable[11],
		tree_pos=curTable[12],
		revive_x=curTable[13],
		revive_y=curTable[14],
		mobs_produce=curTable[15],
		back_img=curTable[16],
		name_img=curTable[17],
		map_id=curTable[18],
		block_index=curTable[19],
		ani_id=curTable[20],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
