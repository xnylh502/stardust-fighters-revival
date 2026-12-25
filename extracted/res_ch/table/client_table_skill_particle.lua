CSV.tables.client_table_skill_particle={
[410110]={410110,1000,{0,320,},1,5000,1,{1,1,},},
[410111]={410111,1000,{480,640,},0,2500,1,{2,2,},},
[410112]={410112,1000,{480,100,},0,2500,1,{4.2,1.2,},},
[410113]={410113,1000,{100,320,},1,2000,1,{2,2,},},
[410114]={410114,1000,{100,320,},1,5000,1,{2.5,2.5,},},
}
local tbl = CSV.tables.client_table_skill_particle
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		source_id=curTable[2],
		play_pos=curTable[3],
		flip_x=curTable[4],
		play_time=curTable[5],
		blend_active=curTable[6],
		scale=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
