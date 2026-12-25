CSV.tables.table_mission_active={
[1]={1,2,20,{{20001,3000,},{30002,1,},},'ccbResources/common_ui/HXH_Daily/IconActvityAwardA.png',},
[2]={2,2,40,{{20001,5000,},{20003,25,},{30002,2,},},'ccbResources/common_ui/HXH_Daily/IconActvityAwardA.png',},
[3]={3,2,60,{{20001,5000,},{20003,25,},{20002,20,},},'ccbResources/common_ui/HXH_Daily/IconActvityAwardA.png',},
[4]={4,2,80,{{20001,10000,},{20003,50,},{30003,1,},},'ccbResources/common_ui/HXH_Daily/IconActvityAwardA.png',},
[5]={5,2,100,{{20001,10000,},{20015,3,},{20002,50,},},'ccbResources/common_ui/HXH_Daily/IconActvityAwardB.png',},
}
local tbl = CSV.tables.table_mission_active
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		id=curTable[1],
		mission_type=curTable[2],
		score=curTable[3],
		reward_goods=curTable[4],
		path=curTable[5],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
