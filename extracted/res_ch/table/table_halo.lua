CSV.tables.table_halo={
[101]={101,'光环·v1',1,{1,2,},{10,5,},801701,801700,0,'这是光环。','','',},
[201]={201,'光环·v2',1,{1,2,},{20,5,},801703,801702,0,'这是光环。','','',},
[301]={301,'光环·v3',1,{1,2,},{30,10,},801705,801704,0.05,'这是光环。','','',},
[401]={401,'光环·v4',1,{1,2,},{40,15,},801707,801706,0.1,'这是光环。','','',},
[501]={501,'光环·v5',1,{1,2,},{50,20,},801709,801708,0.15,'这是光环。','','',},
[601]={601,'光环·v0',1,{1,},{10,},801711,801710,0,'这是光环。','','',},
[701]={701,'光环·v6',1,{1,2,},{60,25,},804401,804402,0.2,'这是光环。','','',},
}
local tbl = CSV.tables.table_halo
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		is_battle=curTable[3],
		add_type=curTable[4],
		add_crit=curTable[5],
		halo_front_aniId=curTable[6],
		halo_back_aniId=curTable[7],
		scene_speed_add=curTable[8],
		extra=curTable[9],
		path=curTable[10],
		des=curTable[11],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
