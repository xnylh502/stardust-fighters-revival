CSV.tables.table_newgift_super={
[2000001]={2000001,0,30,1,1,1,100301,},
[2000002]={2000002,6,30,2,1,2,100302,},
[2000003]={2000003,30,30,1,1,3,100303,},
[2000004]={2000004,128,30,2,1,4,101002,},
[2000005]={2000005,328,30,1,1,5,101003,},
[2000006]={2000006,648,30,2,2,6,102502,},
[2000007]={2000007,2000,50,1,2,7,102503,},
[2000008]={2000008,5000,50,2,2,8,103502,},
[2000009]={2000009,10000,50,1,2,9,103503,},
[2000010]={2000010,20000,50,2,2,10,104502,},
[2000011]={2000011,50000,50,1,2,11,104503,},
[2000012]={2000012,100000,50,2,2,12,100201,},
}
local tbl = CSV.tables.table_newgift_super
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		charge_token=curTable[2],
		role_level=curTable[3],
		pay_level=curTable[4],
		unpay_duration=curTable[5],
		trigger_type=curTable[6],
		gift_id=curTable[7],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
