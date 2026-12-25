CSV.tables.table_newgift={
[1002]={1002,1,2,'','',{},{100201,100202,100203,100204,100205,100214,100215,100216,100221,100222,100223,100224,100225,},'','2级触发','ccbResources/common_ui/HXH_Mall/icon/button/shouchongbutton.png',},
[1003]={1003,1,3,'','',{},{100302,100303,},'','3级触发','ccbResources/common_ui/HXH_Mall/icon/button/shouchongbutton.png',},
[1010]={1010,1,10,'','',{},{101001,101002,101003,},'','10级触发','ccbResources/common_ui/HXH_Mall/icon/button/xinshoubutton.png',},
[1015]={1015,1,15,'','',{},{101501,101502,101503,101504,101505,101506,},'','15级触发','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[1025]={1025,1,25,'','',{},{102501,102502,102504,102505,102506,102507,102508,},'','25级触发','ccbResources/common_ui/HXH_Mall/icon/button/chujibutton.png',},
[1035]={1035,1,35,'','',{},{103501,103502,103504,103505,103506,},'','35级触发','ccbResources/common_ui/HXH_Mall/icon/button/zhongjibutton.png',},
[1045]={1045,1,45,'','',{},{104501,104502,},'','45级触发','ccbResources/common_ui/HXH_Mall/icon/button/chaojibutton.png',},
[1055]={1055,1,55,'','',{},{105501,105502,105504,},'','55级','ccbResources/common_ui/HXH_Mall/icon/button/tejibutton.png',},
[2010]={2010,2,10,'','',{},{200501,},'','回归礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[4006]={4006,4,6,'','',{},{400601,},'','6星武将触发','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[5014]={5014,5,14,36,'',{},{500001,},'','每次获得S角色','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[6000]={6000,6,0,10000,'',{},{600001,600002,600003,600004,600005,},'','白色VIP礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6001]={6001,6,1,50000,'',{},{600104,600105,},'','5000元vip礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6002]={6002,6,2,100000,'',{},{600201,600202,600203,},'','1w元vip礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6003]={6003,6,3,300000,'',{},{600301,600302,},'','3w元vip礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6004]={6004,6,4,600000,'',{},{600401,},'','6w元vip礼包','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6005]={6005,6,5,1000000,'',{},{600501,600502,},'','10wan','ccbResources/common_ui/HXH_Mall/IconGemstone1.png',},
[6006]={6006,6,6,20000,'',{},{600104,},'','2000元vip礼包','',},
[6007]={6007,6,7,2000000,'',{},{600601,600602,},'','20w','',},
[8002]={8002,8,2,'','',{},{800001,},'','执照2级触发','ccbResources/common_ui/HXH_Mall/icon/button/chaozhibutton.png',},
[8003]={8003,8,3,'','',{},{800002,},'','执照3级触发','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[8004]={8004,8,4,'','',{},{800003,},'','执照4级触发','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[8005]={8005,8,5,'','',{},{800004,},'','执照4级触发','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[9001]={9001,9,1,'',36,{0,59,},{900002,},259200,'随机弹出的礼包','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[10014]={10014,10,14,'','',{},{1000001,},'','首次获得S角色','ccbResources/common_ui/HXH_Mall/icon/button/xianshibutton.png',},
[11001]={11001,11,1,50008,'',{},{1100001,},'','','',},
[11002]={11002,11,2,50012,'',{},{1100002,},'','','',},
}
local tbl = CSV.tables.table_newgift
for k, v in pairs(tbl) do
	local curTable=tbl[k]
	local attriTbl={
		index=curTable[1],
		gift_type=curTable[2],
		trigger=curTable[3],
		trigger_add=curTable[4],
		trigger_level=curTable[5],
		charge_token=curTable[6],
		trigger_gift=curTable[7],
		trigger_duration=curTable[8],
		des=curTable[9],
		pic=curTable[10],
	}
	setmetatable(tbl[k], {__index=attriTbl})
end
