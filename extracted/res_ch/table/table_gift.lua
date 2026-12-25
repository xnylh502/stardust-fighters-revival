CSV.tables.table_gift={
[1]={1,'VIP0特权礼包',4,0,1,400,60,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[2]={2,'VIP1特权礼包',4,1,1,400,80,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[3]={3,'VIP2特权礼包',4,2,1,900,128,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[4]={4,'VIP3特权礼包',4,3,1,1400,268,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[5]={5,'VIP4特权礼包',4,4,1,2400,398,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[6]={6,'VIP5特权礼包',4,5,1,3400,580,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[7]={7,'VIP6特权礼包',4,6,1,4400,698,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[8]={8,'VIP7特权礼包',4,7,1,6400,880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoB.png',},
[9]={9,'VIP8特权礼包',4,8,1,8400,1080,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[10]={10,'VIP9特权礼包',4,9,1,11400,1680,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[11]={11,'VIP10特权礼包',4,10,1,13400,1880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[12]={12,'VIP11特权礼包',4,11,1,16900,2280,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[13]={13,'VIP12特权礼包',4,12,1,24400,2880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[14]={14,'VIP13特权礼包',4,13,1,34400,3880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[15]={15,'VIP14特权礼包',4,14,1,54400,5880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[16]={16,'VIP15特权礼包',4,15,1,104400,8880,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
[17]={17,'VIP16特权礼包',4,16,1,104400,8888,1,{30452,30003,20001,},{1,10,30000,},'必买!超级优惠的VIP折扣大礼包哦~','ccbResources/item_icon/LibaoA.png',},
}
local tbl = CSV.tables.table_gift
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		gift_id=curTable[1],
		gift_name=curTable[2],
		quality=curTable[3],
		vip_level=curTable[4],
		pic_id=curTable[5],
		fornt_price=curTable[6],
		discount_price=curTable[7],
		show_type=curTable[8],
		goodses=curTable[9],
		count=curTable[10],
		des=curTable[11],
		path=curTable[12],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
