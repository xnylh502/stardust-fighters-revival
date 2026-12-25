CSV.tables.table_vipinfo_weal={
[0]={0,'普通用户',50000,0,0,0,{0,},{0,},},
[1]={1,'绿色星耀',50000,50000,101,150006,{20021,20002,20006,},{1,600,180,},},
[2]={2,'蓝色星耀',200000,100000,201,150002,{139009,20002,20006,},{1,1000,360,},},
[3]={3,'紫色星耀',300000,300000,301,150003,{139009,20002,20006,},{3,3600,600,},},
[4]={4,'橙色星耀',400000,600000,401,150004,{139009,20002,20006,},{6,6600,800,},},
[5]={5,'红色星耀','',1000000,501,150005,{139009,20002,20006,},{10,10000,1000,},},
}
local tbl = CSV.tables.table_vipinfo_weal
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		level=curTable[1],
		starLevelName=curTable[2],
		charge=curTable[3],
		sum=curTable[4],
		halo_id=curTable[5],
		picFrame_id=curTable[6],
		weal_award=curTable[7],
		weal_count=curTable[8],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
