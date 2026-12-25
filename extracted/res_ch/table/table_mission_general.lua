CSV.tables.table_mission_general={
[10010]={10010,'假船长',20,5,3,1,},
[10011]={10011,'阿布德尔',20,5,4,1,},
[10056]={10056,'小麦',20,5,4,1,},
[10057]={10057,'二星大笨蛋',1,0,2,0,},
[10058]={10058,'三星大笨蛋',1,0,3,0,},
[10059]={10059,'四星大笨蛋',1,0,4,0,},
[10074]={10074,'五星大笨蛋',1,0,5,0,},
}
local tbl = CSV.tables.table_mission_general
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		name=curTable[2],
		level=curTable[3],
		step=curTable[4],
		star=curTable[5],
		awaken_level=curTable[6],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
