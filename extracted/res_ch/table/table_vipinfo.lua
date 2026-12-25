CSV.tables.table_vipinfo={
[0]={0,'普通用户',{13,},{502,},60,0,0,0,3,0,0,0,1,1,0,5,0,1,0,0,1,0,0,5,1,},
[1]={1,'VIP1',{1,},{503,39,47,501,518,},240,60,0,0,5,0,0,0,1,2,1,10,0,2,0,0,1,1,1,5,1,},
[2]={2,'VIP2',{2,},{504,526,},200,300,0,0,6,0,0,0,1,2,1,20,0,2,0,0,1,1,1,5,4,},
[3]={3,'VIP3',{3,},{505,519,},500,500,0,0,7,0,0,0,1,2,1,30,0,2,0,0,1,1,1,5,4,},
[4]={4,'VIP4',{4,},{506,50,515,520,527,},1000,1000,0,0,8,0,0,0,2,2,2,40,0,3,0,0,1,1,1,5,7,},
[5]={5,'VIP5',{5,},{507,49,521,},1000,2000,0,0,9,0,0,1,2,3,2,50,0,3,0,0,1,1,1,5,7,},
[6]={6,'VIP6',{6,},{508,528,},2000,3000,0,0,10,0,0,1,2,3,2,60,0,3,0,0,1,1,1,5,10,},
[7]={7,'VIP7',{7,},{509,45,516,522,},2000,5000,0,5,11,0,0,1,2,3,3,70,0,4,0,0,1,1,1,5,10,},
[8]={8,'VIP8',{8,},{510,42,523,529,},3000,7000,0,5,12,0,0,1,2,3,3,80,10,4,0,0,1,1,1,5,13,},
[9]={9,'VIP9',{9,},{511,40,},10000,10000,0,5,13,0,0,1,2,4,3,90,10,4,0,0,1,1,1,5,13,},
[10]={10,'VIP10',{10,},{512,43,517,524,530,},10000,20000,0,5,14,0,0,1,2,4,4,100,20,5,0,0,1,1,1,5,16,},
[11]={11,'VIP11',{11,},{513,46,525,},20000,30000,0,10,15,0,0,1,2,4,4,110,20,5,0,0,1,1,1,5,16,},
[12]={12,'VIP12',{12,},{514,41,44,531,},0,50000,0,10,16,0,0,1,2,4,4,120,30,5,0,0,1,1,1,5,19,},
}
local tbl = CSV.tables.table_vipinfo
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		level=curTable[1],
		vipLevelName=curTable[2],
		text1=curTable[3],
		text2=curTable[4],
		charge=curTable[5],
		sum=curTable[6],
		power_speed=curTable[7],
		power_add=curTable[8],
		buy_power=curTable[9],
		instance_exp_add=curTable[10],
		wanted_coin_add=curTable[11],
		mall_free_time=curTable[12],
		buy_coin_free_time=curTable[13],
		runes_free_time=curTable[14],
		fishing_free_time=curTable[15],
		package_add=curTable[16],
		potato_add=curTable[17],
		craft_buy_time=curTable[18],
		scene_revive_time=curTable[19],
		sendchat=curTable[20],
		is_sweep=curTable[21],
		is_speed=curTable[22],
		is_direct_tower=curTable[23],
		ten_sweep_buy_time=curTable[24],
		ten_sweep_time=curTable[25],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
