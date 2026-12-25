CSV.tables.table_monthgift={
[10001]={10001,'角色月度特惠礼包',14400,432000,68,300,{20021,20020,30453,},{1,5,1,},{},1,1000501,'',0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/lieren1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',300,'每月限购1次，可获得钻石*300、高级相机*1、普通相机*5、龙虾*1。 网页充值专享额外赠送68钻石',},
[10002]={10002,'角色月度特惠礼包-豪华',14400,432000,648,3000,{20022,20020,30453,},{1,15,5,},{},1,1001001,'',1,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/lieren2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',3000,'每月限购1次，可获得钻石*3000、典藏相机*1、普通相机*15、龙虾*5。 网页充值专享额外赠送648钻石',},
[20001]={20001,'卡片月度特惠礼包',878400,432000,128,600,{139010,139008,30453,},{1,2,1,},{},2,1000701,'',0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/kapian1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',600,'每月限购1次，可获得钻石*600、荣誉卡包*1、高级卡包*2、龙虾大餐*1。 网页充值专享额外赠送128钻石',},
[20002]={20002,'卡片月度特惠礼包-豪华',878400,432000,648,3000,{139009,139008,30453,},{2,3,5,},{},2,1001001,'',1,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/kapian2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',3000,'每月限购1次，可获得钻石*3000、超级卡包*2、高级卡包*3、龙虾大餐*5。 网页充值专享额外赠送648钻石',},
[30001]={30001,'综合月度特惠礼包',1742400,432000,98,500,{190011,30507,30453,},{5,2,1,},{},3,1000601,'',0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zonghe1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',500,'每月限购1次，可获得钻石*500、精华自选礼盒*5、龙虾*1。 网页充值专享额外赠送98钻石',},
[30002]={30002,'综合月度特惠礼包-豪华',1742400,432000,648,3000,{139009,190011,30507,},{1,15,5,},{},3,1001001,'',1,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zonghe2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',3000,'每月限购1次，可获得钻石*3000、超级卡包*1、精华自选礼盒*15、技能卷轴*5。 网页充值专享额外赠送648钻石',},
[40001]={40001,'钻石1',432000,259200,0,0,{20020,20001,},{20,100000,},{},4,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',4000,0,},
[40002]={40002,'钻石2',432000,259200,0,0,{20009,20001,},{40,100000,},{},4,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',4000,0,},
[50001]={50001,'钻石1',1296000,259200,0,0,{20020,20001,},{20,100000,},{},5,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',4000,0,},
[50002]={50002,'钻石2',1296000,259200,0,0,{20009,20001,},{40,100000,},{},5,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',4000,0,},
[60001]={60001,'钻石1',2160000,259200,0,0,{20020,20001,},{20,100000,},{},6,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi1.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipOrdinary.png',4000,0,},
[60002]={60002,'钻石2',2160000,259200,0,0,{20009,20001,},{40,100000,},{},6,'',2888,0,'ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/icon/zuanshi2.png','ccbResources/common_ui/HXH_Acitivity/HXH_MouthGift/WordsTipLuxury.png',4000,0,},
}
local tbl = CSV.tables.table_monthgift
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		name=curTable[2],
		open_time=curTable[3],
		duration=curTable[4],
		price=curTable[5],
		raw_token=curTable[6],
		goods_id=curTable[7],
		goods_num=curTable[8],
		chargeback_goods=curTable[9],
		refrence=curTable[10],
		pay_index=curTable[11],
		token_price=curTable[12],
		h5_show_type=curTable[13],
		path=curTable[14],
		name_path=curTable[15],
		all_price=curTable[16],
		des=curTable[17],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
