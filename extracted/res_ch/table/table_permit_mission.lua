CSV.tables.table_permit_mission={
[1]={1,1,'',{20027,50,},'每日登录游戏',},
[2]={2,2,'',{20027,50,},'拥有高级通行证',},
[3]={3,3,50,{20027,100,},'每日任务活跃度达到50点',},
[4]={4,3,100,{20027,100,},'每日任务活跃度达到100点',},
[5]={5,3,150,{20027,100,},'每日任务活跃度达到150点',},
}
local tbl = CSV.tables.table_permit_mission
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		type=curTable[2],
		value=curTable[3],
		reward_goods=curTable[4],
		des=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
